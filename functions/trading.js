// trading.js — Competitive trade execution (challenges & leagues)
//
// Trust & Safety: competitive trades must NEVER fill at a client-supplied
// price — a modified client could fabricate fills in duels/leagues between
// minors. The client sends only {action, id, symbol, shares}; this function
// resolves the live market price itself and performs the portfolio write with
// the Admin SDK. firestore.rules block direct client writes to challenge
// portfolios and league member docs, so this is the ONLY trade path.
//
// Quote source mirrors the iOS StockService (Yahoo Finance v8 chart) so both
// sides of the app price off the same feed.

const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

const SYMBOL_RE = /^[A-Z0-9][A-Z0-9.\-]{0,9}$/;
const MAX_SHARES = 1000000;
const SELL_EPSILON = 0.00001; // tolerate float drift on "sell all"
const DUST_SHARES = 0.0001;   // below this, drop the position entirely

// Teen-readable messages — surfaced verbatim by the iOS trade sheet.
const MSG_PRICE_UNAVAILABLE =
  "Couldn't confirm the live price. Try again in a moment.";
const MSG_NO_CASH = "Not enough cash in your challenge portfolio.";
const MSG_NO_SHARES = "You don't own that many shares.";

const TRADE_RATE_LIMIT = 120; // trades per hour per user — generous for humans
const TRADE_RATE_WINDOW_MS = 60 * 60 * 1000;

async function fetchLivePrice(symbol) {
  const url =
    "https://query1.finance.yahoo.com/v8/finance/chart/" +
    encodeURIComponent(symbol) +
    "?interval=1d&range=1d";
  let res;
  try {
    res = await fetch(url, {
      headers: {
        "User-Agent":
          "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15",
      },
    });
  } catch (err) {
    throw new HttpsError("unavailable", MSG_PRICE_UNAVAILABLE);
  }
  if (!res.ok) throw new HttpsError("unavailable", MSG_PRICE_UNAVAILABLE);
  const json = await res.json().catch(() => null);
  const price = json?.chart?.result?.[0]?.meta?.regularMarketPrice;
  if (typeof price !== "number" || !Number.isFinite(price) || price <= 0) {
    throw new HttpsError("unavailable", MSG_PRICE_UNAVAILABLE);
  }
  return price;
}

function portfolioValue(p) {
  const holdings = Array.isArray(p?.holdings) ? p.holdings : [];
  return (Number(p?.cash) || 0) + holdings.reduce(
    (sum, h) => sum + (Number(h?.shares) || 0) * (Number(h?.currentPrice) || 0),
    0
  );
}

// Mutates `portfolio` in place. Mirrors SocialService.challengeBuy/leagueBuy.
function applyBuy(portfolio, symbol, shares, price) {
  const cost = shares * price;
  if (!(Number(portfolio.cash) >= cost)) {
    throw new HttpsError("failed-precondition", MSG_NO_CASH);
  }
  portfolio.cash = Number(portfolio.cash) - cost;
  if (!Array.isArray(portfolio.holdings)) portfolio.holdings = [];
  const idx = portfolio.holdings.findIndex((h) => h?.symbol === symbol);
  if (idx >= 0) {
    const h = portfolio.holdings[idx];
    const totalShares = Number(h.shares) + shares;
    const avgPrice =
      (Number(h.avgBuyPrice) * Number(h.shares) + price * shares) / totalShares;
    portfolio.holdings[idx] = {
      symbol, shares: totalShares, avgBuyPrice: avgPrice, currentPrice: price,
    };
  } else {
    portfolio.holdings.push({
      symbol, shares, avgBuyPrice: price, currentPrice: price,
    });
  }
}

// Mutates `portfolio` in place. Mirrors SocialService.challengeSell/leagueSell.
function applySell(portfolio, symbol, shares, price) {
  const holdings = Array.isArray(portfolio.holdings) ? portfolio.holdings : [];
  const idx = holdings.findIndex((h) => h?.symbol === symbol);
  if (idx < 0 || Number(holdings[idx].shares) < shares - SELL_EPSILON) {
    throw new HttpsError("failed-precondition", MSG_NO_SHARES);
  }
  portfolio.cash = (Number(portfolio.cash) || 0) + shares * price;
  const remaining = Number(holdings[idx].shares) - shares;
  if (remaining < DUST_SHARES) {
    holdings.splice(idx, 1);
  } else {
    holdings[idx] = {
      symbol,
      shares: remaining,
      avgBuyPrice: Number(holdings[idx].avgBuyPrice),
      currentPrice: price,
    };
  }
  portfolio.holdings = holdings;
}

// Per-uid Firestore rate limit — same pattern as groqUsage above. Bounds both
// Yahoo traffic and Firestore write spend if a client loops trades.
async function checkTradeRateLimit(db, uid) {
  const ref = db.collection("users").doc(uid).collection("_meta").doc("tradeUsage");
  await db.runTransaction(async (tx) => {
    const doc = await tx.get(ref);
    const now = Date.now();
    if (doc.exists) {
      const { count, windowStart } = doc.data();
      if (now - windowStart < TRADE_RATE_WINDOW_MS) {
        if (count >= TRADE_RATE_LIMIT) {
          throw new HttpsError(
            "resource-exhausted",
            "Whoa, that's a lot of trades this hour. Take a breather and try again soon."
          );
        }
        tx.update(ref, { count: FieldValue.increment(1) });
      } else {
        tx.set(ref, { count: 1, windowStart: now });
      }
    } else {
      tx.set(ref, { count: 1, windowStart: now });
    }
  });
}

// Mark-to-market both challenge portfolios at server-fetched prices and settle
// the duel if its clock ran out. Mirrors SocialService.refreshChallengePrices,
// which now delegates here — clients can no longer write currentPrice either,
// closing the "inflate my mark, win the duel" variant of the same exploit.
async function refreshChallenge(db, uid, challengeID) {
  const ref = db.collection("challenges").doc(challengeID);
  const pre = await ref.get();
  if (!pre.exists) throw new HttpsError("not-found", "Challenge not found.");
  const c0 = pre.data();
  if (c0.creatorID !== uid && c0.opponentID !== uid) {
    throw new HttpsError("permission-denied", "You're not part of this challenge.");
  }
  if (c0.status !== "active") return { refreshed: false };

  const symbols = new Set(
    [...(c0.creatorPortfolio?.holdings ?? []), ...(c0.opponentPortfolio?.holdings ?? [])]
      .map((h) => h?.symbol)
      .filter((s) => typeof s === "string" && SYMBOL_RE.test(s))
  );
  const prices = {};
  await Promise.all(
    [...symbols].map(async (s) => {
      try { prices[s] = await fetchLivePrice(s); } catch { /* keep stale mark */ }
    })
  );

  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) return;
    const c = snap.data();
    if (c.status !== "active") return;

    const mark = (p) => {
      const out = { cash: Number(p?.cash) || 0, holdings: [] };
      out.holdings = (Array.isArray(p?.holdings) ? p.holdings : []).map((h) => ({
        symbol: h?.symbol,
        shares: Number(h?.shares) || 0,
        avgBuyPrice: Number(h?.avgBuyPrice) || 0,
        currentPrice: prices[h?.symbol] ?? (Number(h?.currentPrice) || 0),
      }));
      return out;
    };
    const creator = mark(c.creatorPortfolio);
    const opponent = mark(c.opponentPortfolio);
    const updates = { creatorPortfolio: creator, opponentPortfolio: opponent };

    const endsAt = c.endsAt && typeof c.endsAt.toDate === "function" ? c.endsAt.toDate() : null;
    if (endsAt && endsAt < new Date()) {
      const creatorWon = portfolioValue(creator) >= portfolioValue(opponent);
      updates.status = "completed";
      updates.winnerID = creatorWon ? c.creatorID : c.opponentID;
    }
    tx.update(ref, updates);
  });
  return { refreshed: true };
}

exports.executeTrade = onCall({ region: "us-central1" }, async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "You need to be signed in.");
  }
  const uid = request.auth.uid;
  const { action, id, symbol, shares } = request.data ?? {};

  const ACTIONS = new Set([
    "challengeBuy", "challengeSell", "leagueBuy", "leagueSell", "challengeRefresh",
  ]);
  if (!ACTIONS.has(action)) {
    throw new HttpsError("invalid-argument", "Unknown trade action.");
  }
  if (typeof id !== "string" || id.length === 0 || id.length > 128 || id.includes("/")) {
    throw new HttpsError("invalid-argument", "Invalid document id.");
  }

  const db = getFirestore();
  await checkTradeRateLimit(db, uid);

  if (action === "challengeRefresh") return refreshChallenge(db, uid, id);

  const sym = String(symbol ?? "").trim().toUpperCase();
  if (!SYMBOL_RE.test(sym)) {
    throw new HttpsError("invalid-argument", "That ticker doesn't look right.");
  }
  const qty = Number(shares);
  if (!Number.isFinite(qty) || qty <= 0 || qty > MAX_SHARES) {
    throw new HttpsError("invalid-argument", "Enter a valid number of shares.");
  }

  // The authoritative fill price — fetched HERE, never taken from the client.
  const price = await fetchLivePrice(sym);
  const isBuy = action === "challengeBuy" || action === "leagueBuy";

  if (action.startsWith("challenge")) {
    await db.runTransaction(async (tx) => {
      const ref = db.collection("challenges").doc(id);
      const snap = await tx.get(ref);
      if (!snap.exists) throw new HttpsError("not-found", "Challenge not found.");
      const c = snap.data();
      const key =
        c.creatorID === uid ? "creatorPortfolio" :
        c.opponentID === uid ? "opponentPortfolio" : null;
      if (!key) {
        throw new HttpsError("permission-denied", "You're not part of this challenge.");
      }
      if (c.status !== "active") {
        throw new HttpsError("failed-precondition", "This challenge isn't active right now.");
      }

      const portfolio = c[key] ?? { cash: 0, holdings: [] };
      if (isBuy) applyBuy(portfolio, sym, qty, price);
      else applySell(portfolio, sym, qty, price);

      const updates = { [key]: portfolio };

      // First-to-target settlement (server-judged, same math as the client UI)
      const starting = Number(c.startingAmount) || 0;
      const target = c.targetReturnPct;
      if (typeof target === "number" && starting > 0) {
        const myReturn = ((portfolioValue(portfolio) - starting) / starting) * 100;
        if (myReturn >= target) {
          updates.status = "completed";
          updates.winnerID = uid;
        }
      }
      tx.update(ref, updates);
    });
  } else {
    await db.runTransaction(async (tx) => {
      const leagueRef = db.collection("leagues").doc(id);
      const memberRef = leagueRef.collection("members").doc(uid);
      const [leagueSnap, memberSnap] = await Promise.all([
        tx.get(leagueRef), tx.get(memberRef),
      ]);
      if (!leagueSnap.exists) throw new HttpsError("not-found", "League not found.");
      const memberIDs = leagueSnap.data().memberIDs ?? [];
      if (!memberIDs.includes(uid)) {
        throw new HttpsError("permission-denied", "You're not in this league.");
      }
      if (!memberSnap.exists) {
        throw new HttpsError("not-found", "Member data not found.");
      }

      const stats = memberSnap.data();
      const portfolio = stats.portfolio ?? { cash: 0, holdings: [] };
      if (isBuy) applyBuy(portfolio, sym, qty, price);
      else applySell(portfolio, sym, qty, price);
      tx.update(memberRef, { portfolio });
    });
  }

  return { price, symbol: sym, shares: qty };
});

module.exports = { executeTrade: exports.executeTrade };
