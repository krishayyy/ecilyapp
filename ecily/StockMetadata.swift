//
//  StockMetadata.swift
//  ecily
//
//  Company metadata: logo domains, teen-friendly descriptions, sector labels.
//  Internal access — shared across TradingView, PlaylistViews, and all future features.

import Foundation

// MARK: - Logo Domains (Clearbit)

let stockDomains: [String: String] = [
    "AAPL": "apple.com",          "MSFT": "microsoft.com",      "GOOGL": "google.com",
    "AMZN": "amazon.com",         "NVDA": "nvidia.com",          "META":  "meta.com",
    "TSLA": "tesla.com",          "NFLX": "netflix.com",         "AMD":   "amd.com",
    "ORCL": "oracle.com",         "CRM":  "salesforce.com",      "ADBE":  "adobe.com",
    "INTC": "intel.com",          "QCOM": "qualcomm.com",        "PLTR":  "palantir.com",
    "COIN": "coinbase.com",       "JPM":  "jpmorganchase.com",   "BAC":   "bankofamerica.com",
    "GS":   "goldmansachs.com",   "MS":   "morganstanley.com",   "V":     "visa.com",
    "MA":   "mastercard.com",     "WFC":  "wellsfargo.com",      "C":     "citigroup.com",
    "AXP":  "americanexpress.com","BRK.B":"berkshirehathaway.com",
    "SPY":  "ssga.com",           "QQQ":  "invesco.com",         "VTI":   "vanguard.com",
    "VOO":  "vanguard.com",       "IWM":  "blackrock.com",       "GLD":   "spdrgoldshares.com",
    "TLT":  "ishares.com",        "ARKK": "ark-invest.com",      "DIA":   "ssga.com",
    "XLK":  "ssga.com",           "XOM":  "exxonmobil.com",      "CVX":   "chevron.com",
    "COP":  "conocophillips.com", "SLB":  "slb.com",             "OXY":   "oxy.com",
    "PSX":  "phillips66.com",     "MPC":  "marathonpetroleum.com",
    "WMT":  "walmart.com",        "TGT":  "target.com",          "COST":  "costco.com",
    "MCD":  "mcdonalds.com",      "SBUX": "starbucks.com",       "NKE":   "nike.com",
    "DIS":  "thewaltdisneycompany.com", "HD": "homedepot.com",
]

// MARK: - Teen-Friendly Descriptions

let stockDescriptions: [String: String] = [
    "AAPL": "Makes iPhone, iPad, Mac & AirPods",
    "MSFT": "Windows, Xbox, Office & Azure cloud",
    "GOOGL": "Google Search, YouTube & Android",
    "AMZN": "Online shopping, AWS cloud & Alexa",
    "NVDA": "AI chips powering ChatGPT & gaming",
    "META": "Owns Instagram, Facebook & WhatsApp",
    "TSLA": "Electric cars, solar & Autopilot AI",
    "NFLX": "Streaming movies & TV shows worldwide",
    "AMD":  "Computer chips competing with NVIDIA",
    "ORCL": "Business software & cloud databases",
    "CRM":  "Software that helps companies track customers",
    "ADBE": "Photoshop, Illustrator & PDF tools",
    "INTC": "CPU chips inside most laptops",
    "QCOM": "Makes the chips inside most Android phones",
    "PLTR": "AI data tools for governments & businesses",
    "COIN": "The biggest US crypto exchange",
    "JPM":  "Largest US bank — Chase is theirs",
    "BAC":  "Bank of America — one of the Big 4",
    "GS":   "Goldman Sachs — elite investment bank",
    "MS":   "Morgan Stanley — wealth management giant",
    "V":    "Visa payment network — not a bank",
    "MA":   "Mastercard — processes trillions in payments",
    "WFC":  "Wells Fargo — major US retail bank",
    "C":    "Citigroup — global banking giant",
    "AXP":  "American Express — premium credit cards",
    "BRK.B":"Warren Buffett's investing conglomerate",
    "SPY":  "Tracks the 500 biggest US companies",
    "QQQ":  "Tracks the top 100 tech companies",
    "VTI":  "Owns a tiny piece of the entire US market",
    "VOO":  "Vanguard version of the S&P 500",
    "IWM":  "Small US companies — more risk, more reward",
    "GLD":  "Tracks the price of real gold",
    "TLT":  "US government bonds — safe but slow",
    "ARKK": "Cathie Wood's bet on future tech",
    "XOM":  "ExxonMobil — world's largest oil company",
    "CVX":  "Chevron — oil, gas & energy giant",
    "COP":  "ConocoPhillips — major oil producer",
    "WMT":  "Walmart — world's largest retailer",
    "TGT":  "Target — retail stores across the US",
    "COST": "Costco — bulk warehouse shopping",
    "MCD":  "McDonald's — 40,000+ restaurants globally",
    "SBUX": "Starbucks — coffee & cafés worldwide",
    "NKE":  "Nike — sneakers, gear & sports apparel",
    "DIS":  "Disney — Marvel, Star Wars, theme parks",
    "HD":   "Home Depot — home improvement stores",
    "SLB":  "Schlumberger — oilfield services giant",
    "OXY":  "Occidental — oil & chemicals company",
]

// MARK: - Sector Labels

let stockSectors: [String: String] = [
    "AAPL": "Technology",       "MSFT": "Technology",       "GOOGL": "Technology",
    "AMZN": "E-Commerce",       "NVDA": "Semiconductors",   "META":  "Social Media",
    "TSLA": "Electric Vehicles","NFLX": "Streaming",        "AMD":   "Semiconductors",
    "ORCL": "Enterprise SW",    "CRM":  "CRM Software",     "ADBE":  "Creative SW",
    "INTC": "Semiconductors",   "QCOM": "Semiconductors",   "PLTR":  "AI Analytics",
    "COIN": "Crypto Exchange",  "JPM":  "Banking",          "BAC":   "Banking",
    "GS":   "Investment Bank",  "MS":   "Wealth Mgmt",      "V":     "Payments",
    "MA":   "Payments",         "WFC":  "Banking",          "C":     "Banking",
    "AXP":  "Credit Cards",     "BRK.B":"Diversified",
    "SPY":  "S&P 500 ETF",      "QQQ":  "Nasdaq 100 ETF",  "VTI":   "Total Market ETF",
    "VOO":  "S&P 500 ETF",      "IWM":  "Small Cap ETF",   "GLD":   "Gold ETF",
    "TLT":  "Treasury ETF",     "ARKK": "Innovation ETF",
    "XOM":  "Oil & Gas",        "CVX":  "Oil & Gas",        "COP":   "Oil & Gas",
    "WMT":  "Retail",           "TGT":  "Retail",           "COST":  "Retail",
    "MCD":  "Fast Food",        "SBUX": "Coffee & Food",    "NKE":   "Sportswear",
    "DIS":  "Entertainment",    "HD":   "Home Improvement",
]
