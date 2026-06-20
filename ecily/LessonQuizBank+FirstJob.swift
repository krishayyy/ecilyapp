//  LessonQuizBank+FirstJob.swift
//  ecily
//
//  Quiz questions for First Job. Split out of LessonQuizBank.swift
//  (one file per world; main file keeps the lookup + registry).

import Foundation

extension LessonQuizBank {

    // MARK: - First Job

    static let fj01: [QuizQuestion] = [
        QuizQuestion(id: "fj_01_q1", question: "How long should a first job resume be?",
            options: ["One clean page", "As many pages as it takes to list everything", "Exactly three pages, one per section", "Half a page, since shorter is always better"],
            correctIndex: 0,
            explanation: "A resume is a one-page document that shows a boss why to hire you. Keep it to one clean page so the most important stuff is easy to find fast.",
            difficulty: .easy,
            optionExplanations: [
                "Right. One clean page is the standard for a first resume, so what matters most is easy to spot quickly.",
                "Piling on pages buries your best stuff. A boss skims fast, so a one-page resume keeps the strongest points up front where they get seen.",
                "Three pages is way too long for a first job, and there is no one-page-per-section rule. Keep the whole thing to a single page.",
                "Half a page can look thin and leave out real wins like clubs or skills. One full, focused page is the target, not the shortest one."
            ]),
        QuizQuestion(id: "fj_01_q2", question: "You have never had a paying job. What can you still put on your resume?",
            options: ["Nothing yet, so you should wait until you get hired first", "School clubs, volunteer work, skills, and awards", "Only paid jobs count, so leave the page mostly blank", "Made-up jobs, since bosses rarely check the details"],
            correctIndex: 1,
            explanation: "Even with no job history you can list school clubs, volunteer work, skills like coding or languages, and awards. These show a boss what you are good at and that you show up.",
            difficulty: .medium,
            optionExplanations: [
                "Waiting traps you: you need a resume to get hired in the first place. Clubs, volunteering, and skills give a boss plenty to judge you on.",
                "Right. Clubs, volunteer work, skills, and awards all belong on a first resume and show what you are good at before any paycheck.",
                "A blank page just gives a boss nothing. Clubs, volunteering, and skills are real, listable proof of what you can do.",
                "Lying gets you fired or blacklisted when it surfaces. You have honest material already: clubs, volunteer work, skills, and awards."
            ]),
        QuizQuestion(id: "fj_01_q3", question: "Which resume bullet is strongest?",
            options: ["I helped customers out at the store sometimes", "Was responsible for helping customers when needed", "Assisted 50+ customers daily in retail", "Good with customers and a hard worker overall"],
            correctIndex: 2,
            explanation: "Action verbs plus specifics make a bullet stronger. Instead of 'I helped customers' write 'Assisted 50+ customers daily,' so a number proves the work instead of just claiming it.",
            difficulty: .hard,
            optionExplanations: [
                "'I helped customers' is vague and passive. Swapping in an action verb and a number, like 'Assisted 50+ customers daily,' proves the work.",
                "'Responsible for' and 'when needed' sound weak and add no numbers. A stronger bullet leads with an action verb and a real figure.",
                "Right. An action verb plus a specific number (50+ customers daily) turns a flat claim into proof of what you actually did.",
                "Adjectives like 'good' and 'hard worker' claim a lot but prove nothing. A number-backed action verb does the convincing for you."
            ]),
    ]

    static let fj02: [QuizQuestion] = [
        QuizQuestion(id: "fj_02_q1", question: "What is one thing you should do before the interview even starts?",
            options: ["Show up early and figure out the job on the spot", "Memorize one perfect answer to use for everything", "Research the company beforehand", "Bring extra resumes and skip the research entirely"],
            correctIndex: 2,
            explanation: "Researching the company before you walk in shows you actually care about this specific job. It also lets you ask thoughtful questions, which interviewers notice.",
            difficulty: .easy,
            optionExplanations: [
                "Showing up early is good, but learning the company on the spot looks unprepared. Real research before the interview is what stands out.",
                "One canned answer cannot fit every question, and it sounds rehearsed. Researching the company is the prep that actually moves the needle.",
                "Right. Researching the company beforehand shows you care about this specific role and sets you up to ask thoughtful questions.",
                "Extra resumes are a nice touch, but skipping research is the real miss. Knowing the company is what makes you stand out."
            ]),
        QuizQuestion(id: "fj_02_q2", question: "The STAR method is a way to answer behavioral interview questions. What do the letters stand for?",
            options: ["Smile, Talk, Ask, then Repeat back", "Situation, Task, Action, Result", "Start, Test, Adjust, then Review", "Story, Theme, Angle, then Reason"],
            correctIndex: 1,
            explanation: "STAR stands for Situation, Task, Action, Result. It gives you a clear structure for behavioral questions: set the scene, say your job, what you did, and how it turned out.",
            difficulty: .medium,
            optionExplanations: [
                "Smile and talk are fine interview habits, but that is not STAR. The four letters are Situation, Task, Action, Result.",
                "Right. STAR is Situation, Task, Action, Result, a clean structure for telling a behavioral story start to finish.",
                "Start, Test, Adjust, Review sounds like a process, but STAR is about telling a story: Situation, Task, Action, Result.",
                "Story, Theme, Angle, Reason is a guess off the word 'story.' STAR actually stands for Situation, Task, Action, Result."
            ]),
        QuizQuestion(id: "fj_02_q3", question: "Asked 'Tell me about a challenge you overcame,' which answer uses STAR best?",
            options: ["Two deadlines clashed, so I prioritized and hit both", "I am just really good at handling pressure in general", "I do not really get challenged much, to be honest", "Challenges happen to everyone, so I just push through"],
            correctIndex: 0,
            explanation: "A STAR answer names the Situation (two deadlines clashed), the Task (finish both), the Action (prioritize and communicate), and the Result (both done on time). That structure turns a vague claim into a real story.",
            difficulty: .hard,
            optionExplanations: [
                "Right. This walks through Situation, Task, Action, and Result, which is exactly how STAR turns one event into a convincing answer.",
                "Saying you are good at pressure is a claim with no story behind it. STAR wants a real situation, action, and result.",
                "Saying you do not get challenged dodges the question and gives the interviewer nothing. A STAR story with a real result is what lands.",
                "A general 'I push through' has no Situation or Result. STAR asks you to name a specific moment and how it actually turned out."
            ]),
    ]

    static let fj03: [QuizQuestion] = [
        QuizQuestion(id: "fj_03_q1", question: "What is the difference between gross pay and net pay?",
            options: ["They are two different names for the exact same amount", "Gross is earnings, net is take-home after deductions", "Net is bigger because it adds your taxes back on top", "Gross is only your tips, and net is everything else"],
            correctIndex: 1,
            explanation: "Gross pay is what you earned. Net pay is what you take home after taxes, FICA, and any deductions come out. Net is always the smaller, real number that lands in your account.",
            difficulty: .easy,
            optionExplanations: [
                "They feel the same until your first check lands smaller than the wage math. That gap is exactly what makes gross and net different.",
                "Right. Gross is what you earned, net is what you keep after taxes and deductions, so net is the smaller take-home number.",
                "Backwards. Net is gross AFTER subtractions, so it can only be smaller. Taxes come out, they do not get added back.",
                "Tips are just one part of gross pay. Gross means all your earnings before anything comes out, not only tips."
            ]),
        QuizQuestion(id: "fj_03_q2", question: "FICA is the chunk taken out for Social Security and Medicare. What are those two rates on your paycheck?",
            options: ["10% for Social Security and 5% for Medicare", "1.45% for Social Security and 6.2% for Medicare", "5% for each, so 10% total", "6.2% for Social Security and 1.45% for Medicare"],
            correctIndex: 3,
            explanation: "FICA is Social Security at 6.2% plus Medicare at 1.45%, which adds up to 7.65% taken out of your pay. It comes out of every paycheck before you ever see the money.",
            difficulty: .medium,
            optionExplanations: [
                "10% and 5% are round guesses, but the real FICA rates are 6.2% for Social Security and 1.45% for Medicare.",
                "The numbers are correct but flipped. Social Security is the bigger 6.2%, and Medicare is the smaller 1.45%.",
                "5% each is a tidy guess that misses the real split: 6.2% for Social Security and 1.45% for Medicare, or 7.65% total.",
                "Right. Social Security is 6.2% and Medicare is 1.45%, which together is the 7.65% FICA bite on every paycheck."
            ]),
        QuizQuestion(id: "fj_03_q3", question: "A CA resident earning $2,000 a month sees FICA (about $153), federal tax (about $200), and CA tax (about $60) come out. About what is the effective tax rate?",
            options: ["About 20%", "About 5%", "About 35%", "About 50%"],
            correctIndex: 0,
            explanation: "Add the deductions: $153 + $200 + $60 is about $413 out of $2,000, which is roughly 20%. So take-home is around $1,587, about 80% of gross.",
            difficulty: .hard,
            optionExplanations: [
                "Right. About $413 comes out of $2,000, which is roughly a 20% effective rate, leaving about $1,587 take-home.",
                "5% would leave almost the whole check intact, but the deductions add up to about $413 of $2,000, which is closer to 20%.",
                "35% overshoots. The three deductions total around $413, not $700, so the effective rate is closer to 20%.",
                "Half your check is not gone. The deductions total about $413 of $2,000, an effective rate near 20%, not 50%."
            ]),
    ]

    static let fj04: [QuizQuestion] = [
        QuizQuestion(id: "fj_04_q1", question: "Why can the same job pay hundreds of dollars more per month in one state than another?",
            options: ["The federal minimum wage is set differently in every state", "Bigger states are simply required to pay everyone more", "Pay only depends on the company, and never on the state", "States set their own minimum wage, often above federal"],
            correctIndex: 3,
            explanation: "States can set their own minimum wage, and many set it well above the federal floor. California's is more than double what Texas requires, so the same hours can mean hundreds more per month. Where you live matters.",
            difficulty: .easy,
            optionExplanations: [
                "The federal minimum is one number nationwide. What changes is each STATE'S own minimum, which can sit far above the federal floor.",
                "Size is not the rule. A state's minimum wage law is what drives the gap, not how big the state is.",
                "Companies set pay, but they cannot go below the state minimum, and that legal floor is exactly what differs from state to state.",
                "Right. States set their own minimum wage, often above federal, so the same job can pay much more in California than in Texas."
            ]),
        QuizQuestion(id: "fj_04_q2", question: "Under federal rules, a tipped worker can be paid as little as $2.13/hour. What is the catch that protects them?",
            options: ["Tips do not count, so the $2.13 is just the worker's full pay", "If tips fall short of minimum wage, the boss covers the gap", "The worker has to file a special form to get the rest of it", "There is no catch at all, $2.13 is simply legal and final"],
            correctIndex: 1,
            explanation: "Federally a tipped worker can be paid $2.13/hour ONLY if tips bring them up to the full minimum wage. If tips fall short, the employer must legally make up the difference. That 'must' gets skipped a lot, which is wage theft.",
            difficulty: .medium,
            optionExplanations: [
                "Tips absolutely count toward the rule. The whole point is that tips plus the $2.13 have to reach the full minimum wage.",
                "Right. If tips do not lift a worker to the full minimum, the employer is legally required to make up the gap.",
                "No special form makes the employer pay up. The law already requires them to cover any shortfall to reach minimum wage.",
                "There is a real catch: $2.13 is legal only when tips fill the gap to minimum wage, and if they do not, the employer must."
            ]),
        QuizQuestion(id: "fj_04_q3", question: "Your boss in California pays you the federal $7.25 even though California's minimum is much higher. What can you do?",
            options: ["Report it to your state labor board, since that pay is illegal", "Nothing at all, since $7.25 is the federal minimum and is legal", "Quit quietly, since you really have no protection here at all", "Ask your coworkers to chip in to cover the missing difference"],
            correctIndex: 0,
            explanation: "When your state minimum is higher than federal, your employer must pay the state rate. Paying $7.25 in California is illegal, and you can report it to your state labor board for free. You have protection, and retaliation for filing is itself illegal.",
            difficulty: .hard,
            optionExplanations: [
                "Right. In California the state minimum applies, so $7.25 is illegal, and your state labor board takes that complaint for free.",
                "Federal $7.25 is not legal everywhere. In a state with a higher minimum, your employer must pay the state rate, not the federal floor.",
                "You are not powerless. Underpaying below the state minimum is wage theft, and your state labor board exists to handle exactly this.",
                "Coworkers covering the gap lets the boss off the hook. The employer broke state law, so the fix is reporting it, not crowdfunding it."
            ]),
    ]

    static let fj05: [QuizQuestion] = [
        QuizQuestion(id: "fj_05_q1", question: "What counts as a side hustle?",
            options: ["Only a second full-time job that has its own separate boss", "Any spending you happen to do on weekends and holidays", "Money your parents give you for doing chores at home", "Earning extra money outside a regular job, like tutoring"],
            correctIndex: 3,
            explanation: "A side hustle is making extra money outside of a regular job. Selling stuff, lawn care, tutoring, and content creation all count. Some even grow into full businesses.",
            difficulty: .easy,
            optionExplanations: [
                "A side hustle is not a second full-time job. It is smaller, flexible extra income like tutoring, lawn care, or selling stuff.",
                "Spending is the opposite of a side hustle. A side hustle is about EARNING extra money, not spending it.",
                "Allowance from your parents is not a side hustle. A side hustle is income you earn from your own work or sales outside a regular job.",
                "Right. A side hustle is extra money you make outside a regular job, like tutoring, lawn care, or selling things online."
            ]),
        QuizQuestion(id: "fj_05_q2", question: "When you earn side hustle income, how does the IRS treat you for taxes?",
            options: ["As an employee, so the taxes always get taken out for you", "As self-employed, so the taxes are your responsibility", "As tax-free, since side income is too small to count", "As a dependent, so your income just never gets taxed"],
            correctIndex: 1,
            explanation: "Side hustle income makes you self-employed. No employer takes taxes out for you, so reporting and paying them is your job. That is the trade-off for running your own income stream.",
            difficulty: .medium,
            optionExplanations: [
                "An employer withholds taxes for employees, but a side hustle has no employer doing that. You are self-employed and on your own for taxes.",
                "Right. Side hustle income makes you self-employed, so no one withholds taxes for you and reporting them is your responsibility.",
                "Side income is not tax-free just because it is small. The IRS treats you as self-employed and expects its share.",
                "Being a dependent affects whose return you go on, not whether income is taxed. Side hustle income is still self-employment income."
            ]),
        QuizQuestion(id: "fj_05_q3", question: "Side income counts as self-employment. About what is the self-employment tax rate on top of regular income tax?",
            options: ["About 7.65%", "About 25%", "About 15.3%", "About 3%"],
            correctIndex: 2,
            explanation: "Self-employment income on Schedule C is subject to self-employment tax of about 15.3% on top of regular income tax. That is because you pay both the employee and employer halves of Social Security and Medicare yourself.",
            difficulty: .hard,
            optionExplanations: [
                "7.65% is only the employee half of FICA. As self-employed you pay BOTH halves, which is about 15.3%.",
                "25% is closer to a combined income-plus-SE guess. The self-employment tax piece itself is about 15.3%.",
                "Right. Self-employment tax is about 15.3%, since you cover both the employee and employer sides of Social Security and Medicare.",
                "3% is far too low for self-employment tax. The real rate is about 15.3%, both halves of FICA combined."
            ]),
    ]

    static let fj06: [QuizQuestion] = [
        QuizQuestion(id: "fj_06_q1", question: "A boss makes you a job offer. Is it okay to ask for more money?",
            options: ["No, asking for more will get the offer pulled instantly", "Only if you already have another written offer in hand", "No, the first offer is always going to be the final number", "Yes, asking nicely and professionally usually works"],
            correctIndex: 3,
            explanation: "You can ask for more money. Most people never ask, but asking nicely and professionally usually works. The first offer is rarely the best one.",
            difficulty: .easy,
            optionExplanations: [
                "Offers rarely get pulled for a polite ask. Most bosses expect some back and forth, so asking nicely usually works.",
                "Another offer can help, but you do not need one to ask. A respectful, researched request stands on its own.",
                "The first offer is rarely final. Asking politely is normal and usually gets you a better number.",
                "Right. You can ask for more, and asking professionally usually works, because the first offer is rarely the best one."
            ]),
        QuizQuestion(id: "fj_06_q2", question: "What is the best thing to bring into a pay negotiation?",
            options: ["Market rate research and a specific number in mind", "A long story about why you really need the money", "An ultimatum that they match your number or you walk", "Nothing, since confidence alone is what closes the deal"],
            correctIndex: 0,
            explanation: "Know your market rate and have a number in mind. Research what roles like yours pay (sites like Glassdoor help), then ask with data. Data removes emotion and makes your ask easy to say yes to.",
            difficulty: .medium,
            optionExplanations: [
                "Right. Research the market rate and walk in with a specific number, because data removes emotion and backs up your ask.",
                "Needing the money is not leverage. What moves a boss is market data showing the role pays more, plus a clear number.",
                "An ultimatum can blow up the offer. Researched data and a clear target get you more without the standoff.",
                "Confidence helps, but with no research behind it your number sounds made up. Bring market data and a specific figure."
            ]),
        QuizQuestion(id: "fj_06_q3", question: "A boss offers $12/hour. Which response is the strongest way to ask for more?",
            options: ["Honestly $12 is kind of low, can you please just do better", "Based on my research, would $13.50 be possible here?", "I really need at least $13.50, or this will not work for me", "Whatever you think is fair is honestly fine with me, I trust you"],
            correctIndex: 1,
            explanation: "Lead with enthusiasm, point to your research, and name a specific number. 'I'm really excited about this opportunity. Based on my research and the responsibilities, would $13.50 be possible?' is simple, respectful, and it works.",
            difficulty: .hard,
            optionExplanations: [
                "Calling the pay 'low' with no backup sounds like a complaint. Pairing enthusiasm with research and a specific number works better.",
                "Right. Enthusiasm plus research plus a specific number ($13.50) is the respectful ask the lesson teaches, and it works.",
                "Leading with 'I need' makes it about you, not the role's value. Tie the ask to your research and a clear number instead.",
                "Handing the decision back means you never asked. Naming a researched number like $13.50 is how you actually get more."
            ]),
    ]

    static let fj07: [QuizQuestion] = [
        QuizQuestion(id: "fj_07_q1", question: "You drive for DoorDash or Uber Eats. Who takes taxes out of your gig pay?",
            options: ["The gig app handles all your taxes automatically", "The IRS waits and bills you nothing until you are 18", "Your bank withholds the taxes when the deposit lands", "Nobody, so setting taxes aside is your job now"],
            correctIndex: 3,
            explanation: "Gig work makes you self-employed, so nobody takes taxes out for you. The apps withhold nothing, which means saving for taxes is entirely your job. Ignore it and you get a nasty surprise in April.",
            difficulty: .easy,
            optionExplanations: [
                "Gig apps withhold nothing. They pay you the full amount and leave the taxes entirely up to you.",
                "Age does not pause taxes. Self-employment income is taxable, and the gig apps still withhold nothing for you.",
                "Banks just hold your deposit, they do not withhold taxes. As a self-employed gig worker, that responsibility is yours.",
                "Right. Nobody withholds gig taxes for you, so setting money aside yourself is the whole job now."
            ]),
        QuizQuestion(id: "fj_07_q2", question: "You earn $3,000 doing DoorDash over the summer. About how much do you owe in self-employment tax alone?",
            options: ["About $0, since gig income is too small to tax", "About $1,500", "About $460", "About $50"],
            correctIndex: 2,
            explanation: "Self-employment tax is 15.3%, so $3,000 of gig income means about $460 in SE tax alone, plus income tax on top. The fix is to set aside 25-30% of every gig payout so April does not wipe you out.",
            difficulty: .medium,
            optionExplanations: [
                "$3,000 is plenty to be taxed. At 15.3% self-employment tax, you owe roughly $460, not nothing.",
                "$1,500 would be about half your earnings, way too high. The 15.3% SE tax on $3,000 is roughly $460.",
                "Right. $3,000 at the 15.3% self-employment rate is about $460 in SE tax alone, before any income tax.",
                "$50 is far too low. Self-employment tax is 15.3%, so $3,000 means about $460 owed."
            ]),
        QuizQuestion(id: "fj_07_q3", question: "Which of these is a deductible expense that lowers the tax on your gig income?",
            options: ["The groceries you bought for yourself this week at the store", "The miles you drove for deliveries, at the IRS rate", "Your monthly streaming subscriptions that you use at home", "A new gaming console you bought for yourself with earnings"],
            correctIndex: 1,
            explanation: "Deductible gig expenses include mileage at the IRS standard rate (roughly 70 cents a mile), the work share of your phone bill, insulated delivery bags, and parking fees. These reduce your taxable income, so tracking every mile adds up to real savings.",
            difficulty: .hard,
            optionExplanations: [
                "Personal groceries are not a business expense. Work-driven miles, on the other hand, are deductible at the IRS mileage rate.",
                "Right. Miles driven for deliveries are deductible at the IRS rate (about 70 cents a mile), which lowers your taxable gig income.",
                "Home streaming is personal, not a gig cost. Delivery miles, work phone use, and delivery bags are what you can deduct.",
                "A gaming console is a personal purchase, not a delivery expense. Your deductible costs are things like mileage and delivery bags."
            ]),
    ]

    static let fj08: [QuizQuestion] = [
        QuizQuestion(id: "fj_08_q1", question: "A boss offers you $12/hour for a first job. What is the smart first move?",
            options: ["Take it right away so that you do not ever seem difficult", "Turn it down completely because $12 is always far too low", "Accept silently and just hope they raise it on their own later", "Ask politely for more, since first offers rarely are the best"],
            correctIndex: 3,
            explanation: "The first offer is rarely the best. Asking nicely and professionally, backed by a little research, usually works, and most people never ask at all. A polite request for $13.50 is simple and respectful.",
            difficulty: .easy,
            optionExplanations: [
                "Grabbing the first number leaves money on the table. A polite, researched ask usually nudges it up.",
                "$12 is not automatically too low, and walking away skips the easy win. Asking professionally for more is the better move.",
                "Bosses rarely raise pay on their own. The first offer is rarely the best, so you have to actually ask.",
                "Right. The first offer is rarely the best, so asking politely for more, with a number in mind, is the smart opening move."
            ]),
        QuizQuestion(id: "fj_08_q2", question: "Your first paycheck says $500 gross but only about $400 lands in your account. Why?",
            options: ["Taxes and FICA came out, so net pay is less than gross", "The boss made a mistake and shorted your hours this week", "The bank holds part of every paycheck for the first few weeks", "Gross pay is actually supposed to be smaller than net pay"],
            correctIndex: 0,
            explanation: "Gross is what you earned, net is what you take home after taxes and FICA come out. On a $500 gross check, FICA and federal and state withholding can pull it down to around $400. That gap is normal, not an error.",
            difficulty: .medium,
            optionExplanations: [
                "Right. Taxes and FICA come out before you get paid, so net is smaller than gross, often by around $100 on a $500 check.",
                "A shorted check is possible, but the usual reason is taxes and FICA, which always pull net below gross.",
                "Banks do not skim paychecks. The shrink from $500 to $400 is taxes and FICA being withheld, which is normal.",
                "Backwards. Gross is the bigger before-tax number, and net is the smaller take-home after taxes come out."
            ]),
        QuizQuestion(id: "fj_08_q3", question: "Your boss offers to pay for a $1,500 certification while you work there. Why is saying yes smart?",
            options: ["It mostly just helps the company, but it is rude to refuse", "The credential raises your value and follows you to the next job", "Only worth taking it if it matches your exact job title today", "Better to just ask them for the full $1,500 in straight cash instead"],
            correctIndex: 1,
            explanation: "Employer-paid education is a benefit worth claiming. The certification builds your skills and market value, and it stays on your resume long after you leave, which strengthens your next negotiation.",
            difficulty: .hard,
            optionExplanations: [
                "It is not just politeness. The certification is real value that lives on YOUR resume and follows you everywhere.",
                "Right. The credential raises your market value and stays with you to the next job, making future raises and offers easier.",
                "It does not have to match your title exactly. New skills broaden what you can do next, so a free credential is still a win.",
                "Companies rarely swap education budgets for cash, so asking usually just loses the benefit. Take the credential, it outlasts the job."
            ]),
    ]

}
