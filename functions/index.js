const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");

initializeApp();

const GROQ_API_URL = "https://api.groq.com/openai/v1/chat/completions";
const GROQ_MODEL = "llama-3.3-70b-versatile";

// Rate limit: 20 calls per hour per user
const RATE_LIMIT = 20;
const RATE_WINDOW_MS = 60 * 60 * 1000; // 1 hour

exports.callGroq = onCall(
  { secrets: ["GROQ_API_KEY"], region: "us-central1" },
  async (request) => {
    // Require authenticated user
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Must be signed in to use Cily.");
    }

    const uid = request.auth.uid;
    const {
      messages,
      systemPrompt,
      maxTokens = 280,
      temperature = 0.75,
    } = request.data;

    if (!messages || !Array.isArray(messages)) {
      throw new HttpsError("invalid-argument", "messages must be an array.");
    }

    // Clamp to safe ranges
    const safeTokens = Math.min(Math.max(maxTokens, 1), 2048);
    const safeTemp = Math.min(Math.max(temperature, 0), 1);

    // Rate limiting via Firestore
    const db = getFirestore();
    const usageRef = db
      .collection("users")
      .doc(uid)
      .collection("_meta")
      .doc("groqUsage");

    await db.runTransaction(async (tx) => {
      const doc = await tx.get(usageRef);
      const now = Date.now();

      if (doc.exists) {
        const { count, windowStart } = doc.data();
        if (now - windowStart < RATE_WINDOW_MS) {
          if (count >= RATE_LIMIT) {
            throw new HttpsError(
              "resource-exhausted",
              "You've reached the hourly limit for Cily. Try again in a bit."
            );
          }
          tx.update(usageRef, { count: FieldValue.increment(1) });
        } else {
          // New window — reset
          tx.set(usageRef, { count: 1, windowStart: now });
        }
      } else {
        tx.set(usageRef, { count: 1, windowStart: now });
      }
    });

    // Build message array
    const allMessages = [
      ...(systemPrompt ? [{ role: "system", content: systemPrompt }] : []),
      ...messages,
    ];

    // Call Groq
    const response = await fetch(GROQ_API_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${process.env.GROQ_API_KEY}`,
      },
      body: JSON.stringify({
        model: GROQ_MODEL,
        messages: allMessages,
        max_tokens: safeTokens,
        temperature: safeTemp,
      }),
    });

    if (!response.ok) {
      const text = await response.text();
      console.error("Groq error:", response.status, text);
      throw new HttpsError("internal", "AI service unavailable. Please try again.");
    }

    const json = await response.json();
    const content = json.choices?.[0]?.message?.content ?? "";
    if (!content) {
      throw new HttpsError("internal", "Empty response from AI service.");
    }

    return { content };
  }
);
