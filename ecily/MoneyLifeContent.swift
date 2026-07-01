//
//  MoneyLifeContent.swift
//  ecily
//
//  The event deck for Your Money Life. THIS is the tone: group-chat dry,
//  absurd-but-real, a little unhinged. Every event has a losable choice. The
//  money lesson is ONE line under the joke — if it reads like a textbook,
//  rewrite it. The funniest outcomes are the ones a teen would screenshot.
//
//  Add events by appending to `deck`. Numbers are play-money; keep them
//  teen-scaled ($4 burritos, $40 hoodies, $100 from grandma), not adult.
//

import Foundation

enum MoneyLifeContent {

    static let deck: [LifeEvent] = [

        // 1 — crypto from a friend (the flagship delayed-payoff gag)
        LifeEvent(
            id: "ml_coin",
            eyebrow: "GROUP CHAT",
            icon: "bubble.left.and.bubble.right.fill",
            title: "Jaylen found a \u{201C}guaranteed\u{201D} coin",
            body: "\u{201C}bro it's literally about to 10x, my cousin's already up.\u{201D} The chart looks like a heartbeat.",
            choices: [
                LifeChoice(
                    id: "allin", label: "Send it. $50 all in.",
                    fine: "a coin named after a frog", icon: "flame.fill",
                    result: "You aped in. The line went up for exactly four hours and your group chat declared you a genius.",
                    lesson: "Feeling rich for an afternoon is not the same as being right.",
                    verdict: .mid, cashDelta: -50, netDelta: 0, vibeDelta: 1,
                    payoff: LifePayoff(
                        afterDays: 2, eyebrow: "THE RUG", title: "About that coin\u{2026}",
                        result: "The dev deleted the Discord and his face. Your $50 is now worth $1.12. Jaylen's cousin was the dev.",
                        lesson: "If a stranger guarantees a 10x, you're the exit.",
                        cashDelta: 0, netDelta: -49, vibeDelta: -2, verdict: .loss)
                ),
                LifeChoice(
                    id: "ten", label: "Throw $10 at it for the bit",
                    fine: "money you'd lose at a vending machine", icon: "dollarsign.circle",
                    result: "You put in $10 you won't miss and muted the chat. Healthy.",
                    lesson: "A bet you can fully lose without flinching is the only kind worth making here.",
                    verdict: .mid, cashDelta: -10, netDelta: -10, vibeDelta: 0,
                    payoff: LifePayoff(
                        afterDays: 2, eyebrow: "THE RUG", title: "The coin did a coin thing",
                        result: "It rugged. You lost $10 and the moral high ground over everyone who lost $50.",
                        lesson: "Small bets turn disasters into stories.",
                        cashDelta: 0, netDelta: -9, vibeDelta: 0, verdict: .mid)
                ),
                LifeChoice(
                    id: "pass", label: "\u{201C}that's a Discord scam man\u{201D}",
                    fine: nil, icon: "hand.raised.fill",
                    result: "You left them on read and kept your $50. Mild social damage. You'll live.",
                    lesson: "\u{201C}No\u{201D} is a complete financial strategy.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 1,
                    payoff: LifePayoff(
                        afterDays: 2, eyebrow: "VINDICATION", title: "Told you",
                        result: "The coin rugged. Jaylen is down $50 and now calls you \u{201C}the smart one.\u{201D} You did nothing. That was the move.",
                        lesson: "Skipping the loss IS the gain. It just doesn't post as well.",
                        cashDelta: 0, netDelta: 0, vibeDelta: 2, verdict: .win)
                )
            ]
        ),

        // 2 — resale hype hoodie
        LifeEvent(
            id: "ml_hoodie",
            eyebrow: "THE DROP",
            icon: "tshirt.fill",
            title: "Limited hoodie. 200 made.",
            body: "Everyone swears it resells for triple. It is, structurally, a normal gray hoodie.",
            choices: [
                LifeChoice(
                    id: "buy2", label: "Cop two. Flip one.",
                    fine: "$40 each, $80 total", icon: "cart.fill",
                    result: "You bought two to flip one. Bold. Now you own two gray hoodies.",
                    lesson: "\u{201C}It'll resell\u{201D} is a hope, not a plan.",
                    verdict: .loss, cashDelta: -80, netDelta: -40, vibeDelta: -1,
                    payoff: LifePayoff(
                        afterDays: 3, eyebrow: "THE RESELL", title: "Your flip flopped",
                        result: "Turns out 200 people had the same idea. Resale price: $22. You sold at a loss to a guy named Greg.",
                        lesson: "When everyone's flipping, there's no one left to flip to.",
                        cashDelta: 22, netDelta: 0, vibeDelta: -1, verdict: .loss)
                ),
                LifeChoice(
                    id: "buy1", label: "Just buy one. To wear.",
                    fine: "$40, like a normal person", icon: "checkmark.seal.fill",
                    result: "You bought one hoodie and wore it. It's a nice hoodie. Revolutionary.",
                    lesson: "Buying things to use them is allowed.",
                    verdict: .mid, cashDelta: -40, netDelta: -25, vibeDelta: 1),
                LifeChoice(
                    id: "skip", label: "It's a gray hoodie.",
                    fine: nil, icon: "eye.slash.fill",
                    result: "You closed the app. You already own a gray hoodie. You own three, actually.",
                    lesson: "The cheapest flex is not needing the flex.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 0)
            ]
        ),

        // 3 — doordash math
        LifeEvent(
            id: "ml_dd",
            eyebrow: "11:40 PM",
            icon: "bag.fill",
            title: "The $4 burrito situation",
            body: "It's $4 at the shop 6 minutes away. On the app, delivered, it is somehow $19.",
            choices: [
                LifeChoice(
                    id: "deliver", label: "Order it. I'm in pajamas.",
                    fine: "$4 burrito + $15 of vibes", icon: "scooter",
                    result: "You paid $19 to not put on pants. The burrito was, honestly, a 6.",
                    lesson: "Fees, service, tip, and surge are the real menu.",
                    verdict: .loss, cashDelta: -19, netDelta: -19, vibeDelta: 1),
                LifeChoice(
                    id: "walk", label: "Walk the 6 minutes",
                    fine: "$4, plus fresh air apparently", icon: "figure.walk",
                    result: "You walked, got the $4 burrito, and pocketed $15. Main character behavior.",
                    lesson: "Convenience is a subscription you pay per craving.",
                    verdict: .win, cashDelta: -4, netDelta: -4, vibeDelta: 1),
                LifeChoice(
                    id: "fridge", label: "Eat what's in the fridge",
                    fine: nil, icon: "refrigerator.fill",
                    result: "You ate leftover rice standing up. Saved $19. Slightly sad. Net positive.",
                    lesson: "The fridge is a restaurant you already paid for.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: -1)
            ]
        ),

        // 4 — venmo guilt
        LifeEvent(
            id: "ml_venmo",
            eyebrow: "VENMO",
            icon: "arrow.left.arrow.right",
            title: "Marcus still owes you $30",
            body: "It's been three weeks. He just posted a story from a theme park. With churros.",
            minDay: 2,
            choices: [
                LifeChoice(
                    id: "ask", label: "Send the polite reminder",
                    fine: "the \u{201C}hey no rush but\u{201D} text", icon: "paperplane.fill",
                    result: "You asked. He Venmo'd you back in 4 minutes with a clown emoji. You're $30 richer.",
                    lesson: "Money you're owed isn't yours until you ask for it.",
                    verdict: .win, cashDelta: 30, netDelta: 30, vibeDelta: 1),
                LifeChoice(
                    id: "wait", label: "He'll get me back eventually",
                    fine: "narrator: he would not", icon: "hourglass",
                    result: "You said nothing to keep the peace. Marcus has spiritually decided the $30 never existed.",
                    lesson: "Silence is how small debts quietly become gifts.",
                    verdict: .loss, cashDelta: 0, netDelta: -30, vibeDelta: -1)
            ]
        ),

        // 5 — the thrift lick (a genuine win that feels great)
        LifeEvent(
            id: "ml_thrift",
            eyebrow: "THE LICK",
            icon: "hanger",
            title: "$6 jacket, real leather",
            body: "Back of the thrift store. The tag says $6. The brand, quietly, does not make $6 jackets.",
            minDay: 2,
            choices: [
                LifeChoice(
                    id: "buy", label: "Buy it. Obviously.",
                    fine: "$6 now, list it for $70", icon: "sparkles",
                    result: "You bought a $70 jacket for $6. You are, briefly, the smartest person in this zip code.",
                    lesson: "Value is what you can sell it for, not what you paid.",
                    verdict: .win, cashDelta: -6, netDelta: 30, vibeDelta: 2,
                    payoff: LifePayoff(
                        afterDays: 2, eyebrow: "THE FLIP", title: "Jacket update",
                        result: "Sold the jacket for $64 to someone who 'had to have it.' That's a 10x. A REAL one this time.",
                        lesson: "The best returns are boring effort, not lottery tickets.",
                        cashDelta: 64, netDelta: 34, vibeDelta: 1, verdict: .win)
                ),
                LifeChoice(
                    id: "leave", label: "Eh, not my size",
                    fine: nil, icon: "arrow.uturn.left",
                    result: "You left a $70 jacket on the rack over six dollars and a vibe. A guy behind you sprinted for it.",
                    lesson: "Sometimes the risk is NOT spending $6.",
                    verdict: .mid, cashDelta: 0, netDelta: 0, vibeDelta: -1)
            ]
        ),

        // 6 — free trial trap
        LifeEvent(
            id: "ml_trial",
            eyebrow: "REMINDER",
            icon: "creditcard.fill",
            title: "Your free trial ends tonight",
            body: "That app you downloaded for one meme template charges $14.99/mo at midnight.",
            choices: [
                LifeChoice(
                    id: "cancel", label: "Cancel it right now",
                    fine: "takes 40 seconds", icon: "xmark.circle.fill",
                    result: "You canceled before midnight. $14.99 a month stays in your pocket. That's $180 a year you just didn't lose.",
                    lesson: "Cancel the day you subscribe — not the day you remember.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 1),
                LifeChoice(
                    id: "later", label: "I'll cancel later",
                    fine: "the four most expensive words", icon: "clock.badge.exclamationmark",
                    result: "Midnight came. So did the charge. And next month's. You've now paid $30 for one meme.",
                    lesson: "Subscriptions don't forget. That's the entire business model.",
                    verdict: .loss, cashDelta: -15, netDelta: -15, vibeDelta: -1,
                    payoff: LifePayoff(
                        afterDays: 4, eyebrow: "AGAIN?", title: "It charged you. Again.",
                        result: "You forgot. Again. Another $14.99 gone to an app you've opened once.",
                        lesson: "A forgotten subscription is a tax on not checking.",
                        cashDelta: -15, netDelta: -15, vibeDelta: -1, verdict: .loss)
                )
            ]
        ),

        // 7 — extra shift vs the party
        LifeEvent(
            id: "ml_shift",
            eyebrow: "THE JOB",
            icon: "fork.knife",
            title: "Manager wants you Friday",
            body: "Extra shift. $80 for the night. It's also the night of the only party anyone's talked about all week.",
            minDay: 3,
            choices: [
                LifeChoice(
                    id: "work", label: "Take the shift",
                    fine: "+$80, miss the party", icon: "banknote.fill",
                    result: "You worked. Made $80. The party was, by all accounts, 'mid' and someone cried.",
                    lesson: "Money is just choices you make visible.",
                    verdict: .win, cashDelta: 80, netDelta: 80, vibeDelta: -1),
                LifeChoice(
                    id: "party", label: "Party. You're 16 once.",
                    fine: "$0 earned, memories gained", icon: "party.popper.fill",
                    result: "You went. It was actually a night. No regrets, no $80 either.",
                    lesson: "Spending time has a price too — just make it on purpose.",
                    verdict: .mid, cashDelta: 0, netDelta: 0, vibeDelta: 2),
                LifeChoice(
                    id: "swap", label: "Work, then show up late",
                    fine: "+$80 AND the afterparty", icon: "bolt.fill",
                    result: "You closed the shift, banked $80, and rolled in for the back half. Optimization king.",
                    lesson: "\u{201C}Either/or\u{201D} is sometimes \u{201C}both, in order.\u{201D}",
                    verdict: .win, cashDelta: 80, netDelta: 80, vibeDelta: 1)
            ]
        ),

        // 8 — gacha banner
        LifeEvent(
            id: "ml_gacha",
            eyebrow: "LIMITED BANNER",
            icon: "gamecontroller.fill",
            title: "0.6% for the character",
            body: "The game put your favorite on a banner. The pull rate is 0.6%. The game knows exactly what it's doing.",
            choices: [
                LifeChoice(
                    id: "whale", label: "Buy the $50 gem pack",
                    fine: "0.6% is basically a promise right", icon: "diamond.fill",
                    result: "You spent $50, pulled three duplicates of a character you hate, and did NOT get the one. The math was never on your side.",
                    lesson: "\u{201C}Low odds, real money\u{201D} is a slot machine with cuter art.",
                    verdict: .loss, cashDelta: -50, netDelta: -50, vibeDelta: -2),
                LifeChoice(
                    id: "free", label: "Pull with saved-up free gems",
                    fine: "$0, just patience", icon: "gift.fill",
                    result: "You used the gems you grinded for free. Didn't get them either — but it cost you nothing but time.",
                    lesson: "If you're gonna gamble, gamble with the free stuff.",
                    verdict: .mid, cashDelta: 0, netDelta: 0, vibeDelta: 0),
                LifeChoice(
                    id: "skip", label: "Close the game",
                    fine: nil, icon: "power",
                    result: "You logged off with your $50. The character will be back on a banner in six weeks. They always come back.",
                    lesson: "FOMO is the product. The character is the bait.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 1)
            ]
        ),

        // 9 — grandma money / pay yourself first
        LifeEvent(
            id: "ml_grandma",
            eyebrow: "BIRTHDAY",
            icon: "envelope.fill",
            title: "Grandma sent $100",
            body: "Cash in a card with a cat on it. Mom says \u{201C}save some of that.\u{201D} The mall is RIGHT there.",
            choices: [
                LifeChoice(
                    id: "save50", label: "Stash $50, spend $50",
                    fine: "pay yourself first", icon: "leaf.fill",
                    result: "You moved $50 to savings before you could feel it leave, then spent the rest guilt-free.",
                    lesson: "Save first, spend what's left — not the other way around.",
                    verdict: .win, cashDelta: 50, netDelta: 100, vibeDelta: 1),
                LifeChoice(
                    id: "spendall", label: "It's my birthday. Spend it.",
                    fine: "$100, gone by Tuesday", icon: "creditcard.fill",
                    result: "By Tuesday the $100 was a phone case, two boba runs, and a thing you can't remember buying.",
                    lesson: "\u{201C}It's a treat\u{201D} four times in a week is just a budget.",
                    verdict: .loss, cashDelta: 0, netDelta: 0, vibeDelta: 0),
                LifeChoice(
                    id: "saveall", label: "Bank all of it",
                    fine: "$100 straight to savings", icon: "building.columns.fill",
                    result: "You saved every dollar. Disciplined. Also you wanted nothing, which is its own kind of suspicious.",
                    lesson: "Saving everything you'll just spend later isn't saving — but this counts.",
                    verdict: .win, cashDelta: 100, netDelta: 100, vibeDelta: -1)
            ]
        ),

        // 10 — sketchy deal
        LifeEvent(
            id: "ml_plug",
            eyebrow: "DM REQUEST",
            icon: "shippingbox.fill",
            title: "AirPods. $40. \u{201C}Brand new.\u{201D}",
            body: "Kid from third period says they \u{201C}fell off a truck.\u{201D} Retail is $180. He needs Cash App now and can't meet up.",
            minDay: 3,
            choices: [
                LifeChoice(
                    id: "pay", label: "Send the $40",
                    fine: "pay first, trust vibes", icon: "paperplane.fill",
                    result: "You sent it. He sent back a photo of AirPods from Google Images and then blocked you.",
                    lesson: "Pay-first-meet-never is the oldest trick there is.",
                    verdict: .loss, cashDelta: -40, netDelta: -40, vibeDelta: -2),
                LifeChoice(
                    id: "meet", label: "\u{201C}Cool, meet at school\u{201D}",
                    fine: "verify before you pay", icon: "person.2.fill",
                    result: "You said pay-on-pickup. He went quiet and 'sold them to someone else.' Sure he did.",
                    lesson: "If they won't meet, the deal was the scam.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 1),
                LifeChoice(
                    id: "block", label: "Block him",
                    fine: nil, icon: "hand.raised.fill",
                    result: "You blocked him and kept your $40. Boring. Correct.",
                    lesson: "Too good + too urgent = walk away.",
                    verdict: .win, cashDelta: 0, netDelta: 0, vibeDelta: 0)
            ]
        )
    ]

    /// Events eligible on a given day that haven't been seen yet.
    static func pool(day: Int, seen: Set<String>) -> [LifeEvent] {
        deck.filter { $0.minDay <= day && !seen.contains($0.id) }
    }
}
