//  LessonQuizBank+MoneyMindset.swift
//  ecily
//
//  Quiz questions for Money Mindset. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - Money Mindset

    static let mm01: [QuizQuestion] = [
        QuizQuestion(id: "mm_01_q1", question: "Behavioral finance found that the pain of losing $20 compared to the joy of gaining $20 is roughly:",
            options: ["Twice as strong on the losing side", "About the same size in both directions", "Stronger on the winning side", "Too small to change any real decision"],
            correctIndex: 0,
            explanation: "This is loss aversion: a loss feels about twice as bad as the same size gain feels good. That lopsided feeling is why you might pay $20 just to avoid losing $20, but won't walk ten minutes to save the same $20. Smart people make this 'dumb' move because the brain is wired for it.",
            difficulty: .easy,
            optionExplanations: [
                "Right. Losses feel roughly twice as strong as equal gains, which quietly warps choices even smart people make.",
                "It would be rational if losses and gains felt equal, but they don't. That's the whole point behavioral finance uncovered.",
                "Backwards. The sting of losing outweighs the buzz of winning, not the other way around.",
                "It's big enough to drive panic selling and overpaying for 'protection.' This bias moves real money."
            ]),
        QuizQuestion(id: "mm_01_q2", question: "When the market crashed in March 2020, many people panic-sold, then bought back later near the top. Which bias best explains that?",
            options: ["Loss aversion, fearing any drop at all", "Recency bias, weighting the latest scary move too heavily", "Herd mentality, copying whatever the crowd does", "Disposition effect, holding losers far too long"],
            correctIndex: 1,
            explanation: "Recency bias makes the most recent event feel like the future. After a sharp drop, the brain assumes more drops are coming, so people sell low and then chase the recovery and buy high. The market actually recovered about 70% within a year, the opposite of what panic predicted.",
            difficulty: .medium,
            optionExplanations: [
                "Loss aversion is in the mix, but the specific error here is treating one recent crash as proof of more crashes.",
                "Right. Recency bias makes the latest scary move feel permanent, so people sell low and buy back high.",
                "Herd mentality can pile on, but the core mistake is letting a recent event overweight your read of the future.",
                "The disposition effect is selling winners early and holding losers, almost the reverse of dumping everything in a panic."
            ]),
        QuizQuestion(id: "mm_01_q3", question: "The 'disposition effect' describes a common, irrational investing pattern. What is it?",
            options: ["Buying only stocks that are already going up", "Spreading money across many assets to lower risk", "Selling winners too early and clinging to losers too long", "Refusing to ever sell anything no matter what"],
            correctIndex: 2,
            explanation: "People sell winners early to lock in the good feeling, and hold losers too long to avoid the pain of admitting a loss. It's the exact opposite of the tax-smart move, and it's pure loss aversion in action. Naming the pattern is the first step to outvoting it.",
            difficulty: .hard,
            optionExplanations: [
                "That's momentum chasing, a different mistake. The disposition effect is about how you SELL, not what you buy.",
                "That's diversification, a smart move. The disposition effect is the irrational selling pattern, not risk spreading.",
                "Right. Cash in winners too soon, refuse to sell losers, all to dodge the pain of a realized loss.",
                "Never selling isn't it. The effect is selective: quick to dump winners, painfully slow to release losers."
            ]),
    ]

    static let mm02: [QuizQuestion] = [
        QuizQuestion(id: "mm_02_q1", question: "What is 'lifestyle inflation'?",
            options: ["Prices rising on the things you already buy", "Saving more automatically as you earn more", "Your spending creeping up every time your income does", "A tax that hits people who earn higher salaries"],
            correctIndex: 2,
            explanation: "Lifestyle inflation is when every raise gets eaten by upgrades: a nicer apartment, a better car, more nights out. You earn more but your net worth stays flat, because the extra income vanishes into a fancier life instead of into savings.",
            difficulty: .easy,
            optionExplanations: [
                "That's regular inflation, the economy raising prices. Lifestyle inflation is YOUR spending rising right alongside your pay.",
                "That's the cure, not the trap. Lifestyle inflation is spending creeping up, not saving creeping up.",
                "Right. As income climbs, spending climbs to match, so the raise disappears and your net worth barely moves.",
                "It isn't a tax. It's a self-inflicted pattern: lifestyle upgrades quietly swallowing every income bump."
            ]),
        QuizQuestion(id: "mm_02_q2", question: "A new job pays you $20k more a year. Why can someone earning $100k end up just as broke as someone earning $30k?",
            options: ["Because higher earners always owe much higher taxes", "Because upgrades to the apartment, car, and nights out absorb the raise", "Because $100k simply is not very much money anymore", "Because higher pay automatically lowers your savings rate"],
            correctIndex: 1,
            explanation: "Picture the raise getting spent: $500 more on rent, $400 on a nicer car, $300 on eating out, and the extra $1,200 a month is gone. That's lifestyle creep. Net worth, what you actually keep, can stay flat at any salary if spending rises to meet income.",
            difficulty: .medium,
            optionExplanations: [
                "Taxes take a bite, but they don't explain a $100k earner with nothing saved. Spending rising to meet income does.",
                "Right. A nicer apartment, car, and more eating out can eat the whole raise, leaving net worth flat.",
                "Plenty of people build wealth on far less. The problem isn't the number, it's letting spending swallow every raise.",
                "Nothing automatic forces it. Lifestyle creep is a choice that feels like a default, not a rule about higher pay."
            ]),
        QuizQuestion(id: "mm_02_q3", question: "The '50% rule' is a way to beat lifestyle inflation. What does it actually say to do?",
            options: ["Save or invest half of every raise or bonus automatically", "Cut your current spending in half starting today", "Spend no more than 50% of your take-home pay", "Put 50% of your whole net worth into the market"],
            correctIndex: 0,
            explanation: "The 50% rule lets your life improve while still building wealth: when a raise hits, half of it goes straight to saving or investing on autopilot, and you only get to upgrade your lifestyle with the other half. You lived without the money before, so banking half barely stings.",
            difficulty: .hard,
            optionExplanations: [
                "Right. Half of every raise and bonus goes to saving or investing automatically, before lifestyle creep can claim it.",
                "It's not about slashing today's budget. The rule only governs NEW money, splitting each raise before you adjust.",
                "That's a budgeting ratio, a different idea. The 50% rule is specifically about how you split each raise.",
                "It isn't about lump-sum investing. It's a rule for splitting the extra income that arrives with every raise."
            ]),
    ]

    static let mm03: [QuizQuestion] = [
        QuizQuestion(id: "mm_03_q1", question: "Delayed gratification means being able to:",
            options: ["Earn a reward instantly with no waiting at all", "Wait for a bigger reward instead of grabbing a smaller one now", "Spend freely as long as you feel good about it", "Avoid every reward so you never get tempted"],
            correctIndex: 1,
            explanation: "Delayed gratification is the skill of passing on a small reward now to get a bigger one later. With money that looks like investing $100 today instead of spending it, so it can grow into far more down the road. It's one of the strongest predictors of financial success.",
            difficulty: .easy,
            optionExplanations: [
                "Instant rewards are the thing you're resisting. Delayed gratification is choosing to wait, not to grab now.",
                "Right. Pass on the smaller reward now to collect the bigger one later, which is what builds wealth over time.",
                "Free spending is the opposite. The skill is holding off on a reward, not chasing whatever feels good.",
                "It isn't about dodging rewards forever. It's about timing them: a bigger payoff later beats a small one now."
            ]),
        QuizQuestion(id: "mm_03_q2", question: "In the famous Stanford marshmallow study, kids could eat one treat now or wait and get two. What did researchers find decades later?",
            options: ["The kids who waited and the kids who didn't turned out the same", "Waiting only helped the kids who were already wealthy", "Kids who could wait tended to have better life outcomes later", "Eating the treat right away predicted more success"],
            correctIndex: 2,
            explanation: "Children who could wait for the second marshmallow tended to do better years later. The lesson isn't that one test seals your fate, it's that the ability to delay a reward is a learnable skill that pays off again and again, especially with money.",
            difficulty: .medium,
            optionExplanations: [
                "If outcomes were identical the study would be forgotten. The waiters showed a real edge later on.",
                "The pattern showed up beyond wealth. The point is that the waiting skill itself matters and can be built.",
                "Right. Kids who held out for the second marshmallow tended to have better outcomes years down the line.",
                "Backwards. Grabbing the treat instantly is the impulsive choice, and it didn't predict the better outcomes."
            ]),
        QuizQuestion(id: "mm_03_q3", question: "Waiting is hard because the brain overvalues rewards it can have right now. What's the smartest way to win at delayed gratification?",
            options: ["Use commitment devices like automated investing so it happens by default", "Just try harder to resist temptation each time", "Wait until you feel motivated before saving anything", "Keep tempting spending options easy to reach but promise to resist"],
            correctIndex: 0,
            explanation: "Pure willpower runs out, because the brain irrationally overvalues rewards it can grab today. Commitment devices flip the default: automatic investing, a separate savings account for a goal, a cooling-off pause before a purchase. You set the system up once, and future-you wins without a fight.",
            difficulty: .hard,
            optionExplanations: [
                "Right. Commitment devices make the patient choice the automatic one, so you don't have to win it every single time.",
                "Willpower is a limited battery that drains all day. Relying on it alone is exactly why most people lose this fight.",
                "Motivation comes and goes, so waiting for it means saving rarely. Automation works whether you feel inspired or not.",
                "Easy temptation plus a promise is a recipe for caving. The trick is removing temptation, not white-knuckling past it."
            ]),
    ]

    static let mm04: [QuizQuestion] = [
        QuizQuestion(id: "mm_04_q1", question: "What makes a SMART financial goal effective?",
            options: ["It means spending your money in a smart way", "It's Specific, Measurable, Achievable, Relevant, Time-bound", "It always includes both saving and investing", "It has to be set for you by a financial advisor"],
            correctIndex: 1,
            explanation: "SMART goals work because vague goals stay vague. 'Save money' vs 'Save $3,000 for emergencies by December 31 at $250 a month': the second one has a plan. Specific goals with deadlines are far more likely to actually get done.",
            difficulty: .easy,
            optionExplanations: [
                "'Spending smartly' is a pun, not the framework. SMART is an acronym for how to STRUCTURE a goal so it happens.",
                "Right. Specific, Measurable, Achievable, Relevant, Time-bound. Vague goals stay wishes, SMART goals become plans.",
                "Saving and investing might be IN a goal, but SMART is about the goal's shape: specific, measurable, deadline-driven.",
                "No advisor required. SMART is a free structure anyone can apply to any goal, from a $500 fund to retirement."
            ]),
        QuizQuestion(id: "mm_04_q2", question: "You want to buy a $1,200 laptop in 8 months. Using SMART goal principles, what's your monthly savings target?",
            options: ["Whatever you can", "$100/month for 12 months", "$150/month for 8 months", "$1,200 all at once"],
            correctIndex: 2,
            explanation: "$1,200 ÷ 8 months = $150 a month. That's SMART: Specific (a $1,200 laptop), Measurable ($150 a month), Achievable (a reasonable amount), Relevant (a real need), Time-bound (8 months). Splitting goals into monthly amounts makes them doable.",
            difficulty: .medium,
            optionExplanations: [
                "'Whatever you can' is the anti-SMART answer: no number, no deadline, no way to know if you're on track.",
                "$100 for 12 months gets you $1,200, but four months LATE. The deadline is part of the goal, so 8 months means $150.",
                "Right. $1,200 ÷ 8 = $150 a month: specific, measurable, and time-bound enough to put on autopilot.",
                "Saving $1,200 at once isn't a plan, it's a hope. Breaking it into $150 monthly chunks is what makes it achievable."
            ]),
        QuizQuestion(id: "mm_04_q3", question: "What are 'implementation intentions' and why do they dramatically improve goal achievement?",
            options: ["Plans drawn up for you by financial professionals", "'If this happens, then I do that' decisions made ahead", "Intentions to sign up for new financial products", "A specific strategy for picking investments"],
            correctIndex: 1,
            explanation: "Peter Gollwitzer's research found 'if it's the first of the month, then I transfer $200 to savings' works 2 to 3x better than just 'I'll save $200 a month.' Pre-deciding removes the decision moment. Habits don't need willpower once they're automatic.",
            difficulty: .hard,
            optionExplanations: [
                "Nothing professional about it. Implementation intentions are a free psychology tool: pre-deciding WHEN and WHERE you'll act.",
                "Right. 'If it's payday, then transfer $200' pre-makes the decision, and pre-made decisions don't need willpower.",
                "Signing up for products isn't the concept. It's pre-scripting BEHAVIOR: deciding your action before temptation shows up.",
                "Not an investment strategy, a behavior strategy that works 2 to 3x better than vague intentions, per Gollwitzer's research."
            ]),
    ]

    static let mm05: [QuizQuestion] = [
        QuizQuestion(id: "mm_05_q1", question: "What is a 'scarcity mindset' about money?",
            options: ["The belief that money is a skill you can learn and grow", "A budgeting method for tracking every dollar", "The feeling that there's never enough, no matter what", "A plan to slowly build wealth over many years"],
            correctIndex: 2,
            explanation: "A scarcity mindset is the constant feeling that there's never enough, which leads to fear-driven choices. An abundance mindset sees money as a skill you can learn and grow. One mindset traps you in panic, the other opens room to plan ahead.",
            difficulty: .easy,
            optionExplanations: [
                "That's the abundance mindset, the hopeful flip side. Scarcity is the fearful sense that there's never enough.",
                "It isn't a budgeting tool. Scarcity vs abundance is about how you THINK about money, not how you track it.",
                "Right. Scarcity is the never-enough feeling that drives fear-based money choices instead of calm planning.",
                "That's abundance thinking in action. Scarcity tends to block long-term planning by keeping you stuck in fear."
            ]),
        QuizQuestion(id: "mm_05_q2", question: "Two people both have little money right now. One thinks 'I'll never have money,' the other thinks 'I don't have it yet, but I'm learning to build it.' What's the key difference?",
            options: ["Their income, since only the second one earns more", "Their mindset, where one has a plan and one has a prison", "Their luck, since the second one just got lucky", "Nothing real, since both are equally broke today"],
            correctIndex: 1,
            explanation: "Same bank balance, completely different path. The scarcity thought ('I'll never have money') shuts down planning, while the abundance thought ('not yet, but I'm learning') keeps the door open to growth. Mindset shapes the decisions that decide where each person ends up.",
            difficulty: .medium,
            optionExplanations: [
                "Income isn't the split here. Both start broke. The difference is whether the mind sees a path forward or a dead end.",
                "Right. One mindset is a plan you can act on, the other is a prison that blocks the next move.",
                "Luck isn't the lesson. The abundance thinker chooses to keep learning, which changes the odds over time.",
                "Today's balance is equal, but the mindsets point them at very different futures. That gap is the whole point."
            ]),
        QuizQuestion(id: "mm_05_q3", question: "Researchers studying scarcity found that worrying about not having enough money tends to:",
            options: ["Eat up mental bandwidth and worsen decisions across the board", "Sharpen people's focus so they make better long-term calls", "Have no measurable effect on how people think", "Only affect spending, never any other type of choice"],
            correctIndex: 0,
            explanation: "Scarcity research found that money stress consumes mental bandwidth, the brainpower you need for good decisions, so it hurts choices well beyond money. That's part of why scarcity can be self-reinforcing. Learning how money works restores that bandwidth and breaks the cycle.",
            difficulty: .hard,
            optionExplanations: [
                "Right. Money worry drains mental bandwidth, dragging down decisions everywhere, which is how scarcity feeds itself.",
                "Scarcity does narrow focus, but onto immediate needs, which crowds out the long view rather than sharpening it.",
                "The effect is very real and measurable. Financial stress measurably taxes the brainpower good choices depend on.",
                "It spills past spending. Bandwidth drained by money stress shows up in decisions across many areas of life."
            ]),
    ]

    static let mm06: [QuizQuestion] = [
        QuizQuestion(id: "mm_06_q1", question: "You've now learned across all the worlds. Why does knowing this stuff actually put you ahead of most adults?",
            options: ["Because most adults secretly know it but ignore it", "Because most adults never got this kind of money education", "Because the knowledge guarantees you'll be rich", "Because adults are simply worse at math than teens"],
            correctIndex: 1,
            explanation: "Most adults never received real financial education, so understanding budgeting, investing, taxes, credit, and how to think about money genuinely puts you ahead. That head start is real power, as long as you actually use it.",
            difficulty: .easy,
            optionExplanations: [
                "Most adults don't quietly know it. They were never taught it, which is exactly the gap you've now closed.",
                "Right. This kind of money education is rare, so learning it early puts you ahead of most grown adults.",
                "Knowing isn't the same as being rich. Knowledge is the head start, but you still have to act on it.",
                "It's not about math skill. The edge comes from getting an education most adults never received."
            ]),
        QuizQuestion(id: "mm_06_q2", question: "Across everything you've learned, which combo tends to build the most wealth over time?",
            options: ["Chasing one hot investment as hard as you can", "Earning a huge salary while spending all of it", "Saving early, investing steadily, and avoiding high-interest debt", "Waiting until your forties to start taking money seriously"],
            correctIndex: 2,
            explanation: "The boring trio wins: start saving early so compounding has time, invest steadily instead of chasing hype, and avoid high-interest debt that quietly drains you. None of it is flashy, but together it beats a big salary that gets fully spent.",
            difficulty: .medium,
            optionExplanations: [
                "One hot bet is a gamble, not a plan. Steady habits beat hype because they don't depend on getting lucky.",
                "A big salary fully spent builds nothing. What you keep and invest matters more than what you earn.",
                "Right. Saving early, investing consistently, and dodging high-interest debt is the combo that compounds into real wealth.",
                "Starting late costs you compounding's best years. Early and steady beats a late, frantic catch-up."
            ]),
        QuizQuestion(id: "mm_06_q3", question: "You finished the course knowing a ton. Where is wealth actually built or lost from here?",
            options: ["In learning even more theory before doing anything", "In picking the single perfect investment first", "In waiting for the ideal moment to begin", "In the gap between knowing it and consistently acting on it", "In memorizing every detail you covered"],
            correctIndex: 3,
            explanation: "Knowledge only counts when it becomes action. The real divide is between people who understand money and people who consistently apply it: opening the account, automating the saving, checking the credit. The gap between knowing and doing is where wealth gets built or lost.",
            difficulty: .hard,
            optionExplanations: [
                "More theory without action changes nothing. You already know enough to start, and starting is what matters.",
                "There's no single perfect pick. Consistent action across the basics beats hunting for one flawless investment.",
                "The 'ideal moment' rarely comes. Starting imperfectly now beats waiting for perfect conditions that never arrive.",
                "Right. Wealth is built or lost in the gap between knowing this stuff and actually, consistently doing it.",
                "Memorizing details isn't the point. Applying the core ideas consistently is where the real results show up."
            ]),
    ]

    static let mm07: [QuizQuestion] = [
        QuizQuestion(id: "mm_07_q1", question: "A company refuses to refund you after a scam tied to your bank or credit card. Which government agency is built to help with banking and credit complaints?",
            options: ["The CFPB (Consumer Financial Protection Bureau)", "The FTC (Federal Trade Commission)", "Your local police department", "The IRS (Internal Revenue Service)"],
            correctIndex: 0,
            explanation: "The CFPB handles complaints about banks, credit cards, debt collectors, and mortgages. You file free at cfpb.gov, and companies tend to respond because a regulator is watching. It's one of the most useful and underused tools you have.",
            difficulty: .easy,
            optionExplanations: [
                "Right. The CFPB covers banks, credit cards, debt collectors, and mortgages, and filing at cfpb.gov is free.",
                "The FTC fights fraud and scams broadly, but banking and credit complaints are the CFPB's specific job.",
                "Police handle crimes, not financial-product complaints. For banking and credit issues, the CFPB is the agency to use.",
                "The IRS is taxes only. A banking or credit dispute goes to the CFPB, not the tax agency."
            ]),
        QuizQuestion(id: "mm_07_q2", question: "You spot an inaccurate item on your credit report. Under the Fair Credit Reporting Act (FCRA), what right do you have?",
            options: ["You can sue the lender right away for damages", "You can dispute it, and the bureau has 30 days to investigate", "You must pay a fee before the bureau will look into it", "You have to simply wait until the item ages off on its own"],
            correctIndex: 1,
            explanation: "The FCRA lets you dispute inaccurate items for free, and the credit bureau has 30 days to investigate. If they can't verify the item, they must remove it. It's a federal right, not a favor, and you don't need to pay anyone to use it.",
            difficulty: .medium,
            optionExplanations: [
                "Lawsuits are a last resort, not the first step. The FCRA gives you a free dispute process and a 30-day investigation.",
                "Right. You dispute it for free, and the bureau has 30 days to investigate and remove anything it can't verify.",
                "No fee required. The FCRA dispute right is free, which is part of why 'credit repair' fees are usually a rip-off.",
                "You don't have to wait it out. The FCRA gives you the right to dispute inaccurate items and get them removed."
            ]),
        QuizQuestion(id: "mm_07_q3", question: "You paid for something with your credit card and got scammed or never received it. What's the powerful consumer tool for getting your money back?",
            options: ["Filing your taxes early to claim the loss", "Reporting the seller to the FDCPA hotline", "A chargeback through your card issuer", "Simply asking the merchant nicely and hoping"],
            correctIndex: 2,
            explanation: "A chargeback means you dispute the charge with your card issuer, the issuer contacts the merchant, and the merchant has to respond with evidence. For clear fraud the win rate is high. Chargebacks are a consumer protection right, not a favor the bank is doing you.",
            difficulty: .hard,
            optionExplanations: [
                "Taxes have nothing to do with a bad purchase. For a card charge gone wrong, the chargeback is the real tool.",
                "The FDCPA limits how debt collectors contact you, a different protection. Getting card money back is a chargeback.",
                "Right. A chargeback puts the burden on the merchant to prove the charge, and clear fraud wins at a high rate.",
                "Asking nicely sometimes works, but your card issuer's chargeback process is the actual right you can fall back on."
            ]),
    ]

    static let mm08: [QuizQuestion] = [
        QuizQuestion(id: "mm_08_q1", question: "Inflation is 6% and your savings account pays 1%. What is really happening to your money?",
            options: ["It's actually growing 1% in real, spendable terms", "It's losing about 5% of its buying power each year", "Nothing bad, because savings accounts are always safe", "It's growing about 7% once you add it all up"],
            correctIndex: 1,
            explanation: "Real return is interest minus inflation: 1% minus 6% equals negative 5%. Your balance rises on paper but buys 5% less stuff each year. That's why inflation is called the silent tax, and why long-term money has to beat inflation to truly grow.",
            difficulty: .easy,
            optionExplanations: [
                "The 1% is nominal, an illusion. Subtract 6% inflation and your real return is negative 5%. The balance rises, buying power falls.",
                "Right. 1% earned minus 6% inflation is a negative 5% real return. The silent tax eats quietly while the balance looks fine.",
                "'Safe' means insured against bank failure, not inflation. Buying power can shrink even when the number never moves.",
                "7% comes from adding instead of subtracting. Inflation works AGAINST your interest: 1% minus 6% is negative 5% real."
            ]),
        QuizQuestion(id: "mm_08_q2", question: "When the Federal Reserve raises interest rates, what typically happens?",
            options: ["Borrowing gets cheaper and prices climb even faster", "Borrowing costs more, spending cools, savings pay more", "The stock market is basically guaranteed to go up", "Your taxes go up automatically along with the rates"],
            correctIndex: 1,
            explanation: "Higher Fed rates ripple out: mortgages, car loans, and credit cards cost more, which slows spending and cools inflation. The upside is that savings accounts and CDs start paying real interest. Fed policy hits your money in both directions.",
            difficulty: .medium,
            optionExplanations: [
                "Backwards. Raising rates makes borrowing MORE expensive to slow spending. Cheaper borrowing is what rate CUTS do.",
                "Right. Pricier loans cool spending and inflation, and your savings APY finally earns something. Both sides of your wallet.",
                "Markets often DROP on rate hikes. Expensive money squeezes profits and valuations. No guarantees in either direction.",
                "Taxes are Congress's lever, not the Fed's. The Fed steers interest rates, which reprices loans and savings, not your taxes."
            ]),
        QuizQuestion(id: "mm_08_q3", question: "A recession hits and your investments drop 30%. Historically, what has been the best move for a long-term investor?",
            options: ["Sell it all now before the drop gets any worse", "Keep buying on schedule, since shares are on sale", "Move everything into crypto for a faster rebound", "Wait for the news to call the recession over, then buy"],
            correctIndex: 1,
            explanation: "Panic selling locks in losses, and waiting for the 'all clear' means buying back higher because markets move before headlines do. Investors who kept buying through the March 2020 crash were whole within a year. Time in the market beats timing it.",
            difficulty: .hard,
            optionExplanations: [
                "Selling in a panic turns a temporary drop into a permanent loss, the classic mistake the scary headline is built to provoke.",
                "Right. Every US recession has ended, and steady buying through the dip means buying shares on sale.",
                "Fleeing one crashed asset for a MORE volatile one is fear in a strategy costume. Crypto tends to drop harder in risk-off markets.",
                "Waiting for the official all-clear means buying back after the recovery. Markets bottom while the headlines are still terrible."
            ]),
    ]

    static let mm09: [QuizQuestion] = [
        QuizQuestion(id: "mm_09_q1", question: "In the financial order of operations, what comes FIRST?",
            options: ["Putting your money into index funds right away", "A basic budget plus a starter emergency fund", "Buying a house to start building equity", "Picking individual stocks you believe in"],
            correctIndex: 1,
            explanation: "The order matters: budget first, then a starter emergency fund, then kill high-interest debt, then invest for the long term. Skip steps and you end up selling investments at a loss to cover a surprise bill. Each step makes the next one safe.",
            difficulty: .easy,
            optionExplanations: [
                "Investing first feels productive, but with no cash buffer the first emergency forces a sale, maybe at a loss. Foundation first.",
                "Right. A budget plus a starter emergency fund makes every later step safe. Skip them and one bad month undoes everything.",
                "A house is a much later chapter. It needs the budget, the fund, and a clean debt picture already in place.",
                "Stock picking is the LAST stop, if ever. The order exists because each early step protects the next."
            ]),
        QuizQuestion(id: "mm_09_q2", question: "You have a 401k with a 100% employer match up to 4%, and credit card debt at 22% APR. You can't fully fund both. What's the standard order?",
            options: ["Pay the card first, since debt always beats investing", "Grab the full match first, then attack the 22% card", "Max out the whole 401k before touching the debt", "Split every dollar evenly between the two of them"],
            correctIndex: 1,
            explanation: "A 100% match is a guaranteed instant double, and even 22% debt can't beat that. After the match, paying off a 22% card is a guaranteed 22% 'return,' which beats the market's typical 7 to 10%. Match first, then high-interest debt, then broader investing.",
            difficulty: .medium,
            optionExplanations: [
                "'Debt always first' is usually right, except a 100% match is a guaranteed instant double that even 22% APR can't outrun.",
                "Right. Grab the 100% match (nothing beats an instant double), then turn the full firehose on the 22% card.",
                "Maxing the 401k past the match earns maybe 7 to 10% while you pay 22%. After the match, the card is the better 'investment.'",
                "Splitting evenly feels fair but optimizes nothing. Money should chase the highest guaranteed return: match, then the 22% debt."
            ]),
        QuizQuestion(id: "mm_09_q3", question: "What does it mean that a financial advisor is a 'fiduciary'?",
            options: ["They do the work for you completely free of charge", "They're legally bound to put your interests first", "They are employed and paid by the government", "They guarantee the returns on your investments"],
            correctIndex: 1,
            explanation: "Non-fiduciary advisors can legally push products that pay them best at your expense. Ask any advisor 'are you a fiduciary at all times?' Fee-only fiduciary CFPs charge a flat or hourly fee with no commissions, so their incentives line up with yours.",
            difficulty: .hard,
            optionExplanations: [
                "Fiduciaries definitely charge. The difference is HOW: clear fees instead of hidden commissions on products they push.",
                "Right. Fiduciary means legally bound to your best interest. Always ask 'are you a fiduciary at all times?'",
                "Not a government job, a legal STANDARD any advisor can be held to. Fee-only fiduciary CFPs are the gold standard.",
                "Nobody can guarantee returns. Anyone who does is waving a red flag. Fiduciary promises loyalty, not performance."
            ]),
    ]

    static let mm10: [QuizQuestion] = [
        QuizQuestion(id: "mm_10_q1", question: "A TikTok creator says 'this coin is about to 100x, sign up with my link!' What's the biggest red flag?",
            options: ["Nothing, a big enough account can't afford to lie", "They get paid when you follow it, a clear conflict", "Only that it's crypto, a stock tip would be fine", "That they posted it in public instead of in private"],
            correctIndex: 1,
            explanation: "Always ask: does this person profit if I follow their advice? Affiliate links, referral codes, and paid promos mean you're watching marketing, not advice. Pair that with a 'guaranteed' return and you've got the full scam starter pack.",
            difficulty: .easy,
            optionExplanations: [
                "'Big accounts can't lie' has it backwards. Big accounts are exactly who promoters pay, and audience size isn't a credential.",
                "Right. When the recommender profits from your click, you're watching an ad. Add a 'guaranteed 100x' and it's the full scam kit.",
                "The asset isn't the issue. A stock tip with a referral code has the SAME conflict. Follow the incentive, not the ticker.",
                "Public vs private changes nothing. The red flag is the money behind the 'advice,' wherever it's posted."
            ]),
        QuizQuestion(id: "mm_10_q2", question: "Which of these is a PRIMARY source for tax information?",
            options: ["A finance influencer's video", "A screenshot shared in a group chat", "IRS.gov", "A friend who 'knows taxes'"],
            correctIndex: 2,
            explanation: "Primary sources like IRS.gov for taxes and CFPB and SEC.gov for consumer and investment rules are authoritative and free. Influencers and friends may mean well, but trace any financial claim back to the primary source before you act on it.",
            difficulty: .medium,
            optionExplanations: [
                "Influencers summarize and sometimes mangle primary sources. Useful pointers at best, never the authority itself.",
                "A screenshot is a photocopy of a rumor: no author, no date, no accountability. Trace claims to the source before acting.",
                "Right. IRS.gov is the primary source: free, authoritative, and where every tax claim should be checked.",
                "A knowledgeable friend is a secondary source with good intentions. Verify against IRS.gov before money moves."
            ]),
        QuizQuestion(id: "mm_10_q3", question: "Before trusting a financial advisor, which tool shows their registration, complaints, and disciplinary history?",
            options: ["Their Instagram follower count", "FINRA BrokerCheck (brokercheck.finra.org)", "Google reviews", "Their personal website's testimonials page"],
            correctIndex: 1,
            explanation: "BrokerCheck is the official, free registry: licenses, employment history, customer complaints, and disciplinary actions. Verify CFPs at cfp.net. Anyone legitimate shows up in these databases. Anyone who doesn't is an automatic no.",
            difficulty: .hard,
            optionExplanations: [
                "Follower counts measure marketing, not integrity. Some of the biggest financial frauds had the best content.",
                "Right. BrokerCheck is the free official registry of licenses, complaints, and discipline. Legit advisors all appear there.",
                "Google reviews can be bought, filtered, and faked. Regulatory records can't. Check the registry, then the reviews.",
                "Testimonial pages are curated by the person being vetted. The regulatory database is curated by regulators. Big difference."
            ]),
    ]

    // Accuracy note: every figure below is computed inside its own question
    // (independent-event products, -110 payout asymmetry, 0.99^100), no
    // prevalence statistics, per the content audit's no-invented-numbers rule.
    static let mm11: [QuizQuestion] = [
        QuizQuestion(id: "mm_11_q1", question: "A game's loot box shows a flat 1% drop rate for the top prize, no guarantee counter. You've opened 99 boxes without a hit. What's true about box #100?",
            options: ["Guaranteed, because 100 boxes at 1% adds to 100%", "Still 1%, because each box is fully independent", "Better than 1%, because the odds build after misses", "Worse than 1%, because games lower odds on big spenders"],
            correctIndex: 1,
            explanation: "Each pull is its own 1-in-100 longshot, so odds don't add up. Run it: 100 pulls that each miss 99% of the time leave you with nothing about 37% of the time (0.99 multiplied by itself 100 times). That 'almost there' feeling is the design, which is why some countries regulate loot boxes as gambling.",
            difficulty: .easy,
            optionExplanations: [
                "Percentages don't stack across independent tries. 100 pulls at 1% still leave you empty about 37% of the time (0.99 to the 100th). Some games add a separate 'pity' guarantee, but that's a printed rule, not the odds building.",
                "Right. Every box is its own 1-in-100 longshot. No memory, no momentum, no 'due.' The near-miss feeling is engineered, not mathematical.",
                "That's the gambler's fallacy in a loot box skin. Random events don't owe you anything. The 99 misses bought you nothing but receipts.",
                "Disclosed rates are fixed where law requires disclosure. The trap isn't secret rate-rigging, it's that a flat 1% is far worse than your brain wants to believe."
            ]),
        QuizQuestion(id: "mm_11_q2", question: "A standard sports bet is priced -110: you stake $110 to win $100 on roughly a coin flip. If you bet this line over and over and win exactly half the time, what happens?",
            options: ["You break even, since half win and half lose", "You slowly lose, about $5 a bet on average", "You come out ahead, since half is a solid hit rate", "It depends on streaks, where a hot run beats the price"],
            correctIndex: 1,
            explanation: "Half the time you're up $100, half the time you're down $110, which averages to negative $5 per bet, about 4.5 cents lost per dollar staked. The asymmetry IS the house edge: you can win half your bets and still bleed money. Parlays grow that edge with every leg.",
            difficulty: .medium,
            optionExplanations: [
                "Feels like it should, but the payouts aren't symmetric. +$100 on wins and negative $110 on losses nets out to negative $5 per bet at a 50% win rate. The edge hides in the pricing, not the picks.",
                "Right. The book wins on the pricing gap, automatically, on volume. To merely break even at -110 you'd need to win about 52.4% of the time (110 ÷ 210).",
                "Winning half only works when wins pay at least what losses cost. At -110 they don't, and that missing $10 per win is the sportsbook's entire business model.",
                "Streaks are real as experiences and useless as math. Over many bets, results converge on the built-in negative $5 average. The book prices for the long run, and the long run always shows up."
            ]),
        QuizQuestion(id: "mm_11_q3", question: "A fair coin lands heads 5 times straight. Your friend bets big on tails because it's 'due.' What's the actual chance of tails on flip six?",
            options: ["Well above 50%, since tails has to catch up", "Exactly 50%, since the coin has no memory", "Below 50%, since heads is on a hot streak", "Unknowable without watching a lot more flips"],
            correctIndex: 1,
            explanation: "Each flip is independent: 50/50 every time, no matter the history. 'Due' is the gambler's fallacy, and 'hot streak' is the same error flipped around. Five straight heads was unlikely in advance (1 in 32), but it already happened, and flip six starts from scratch.",
            difficulty: .hard,
            optionExplanations: [
                "'Due' is the gambler's fallacy. The law of large numbers works by drowning streaks in volume over thousands of flips, not by correcting them on the next one.",
                "Right. Independence is the whole lesson. The coin doesn't know, the roulette wheel doesn't know, and the betting app is counting on you feeling otherwise.",
                "The 'hot streak' read is the mirror-image mistake. Past flips of a fair coin carry zero information about the next one, in either direction.",
                "More flips would only confirm what's already knowable: a fair coin is 50/50 by definition, on every single flip, forever."
            ]),
    ]

}
