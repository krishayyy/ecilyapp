//
//  USState.swift
//  ecily
//
//  Created by Krishay on 4/29/26.
//


import SwiftUI

enum USState: String, Codable, CaseIterable, Identifiable {
    case alabama, alaska, arizona, arkansas, california
    case colorado, connecticut, delaware, florida, georgia
    case hawaii, idaho, illinois, indiana, iowa
    case kansas, kentucky, louisiana, maine, maryland
    case massachusetts, michigan, minnesota, mississippi, missouri
    case montana, nebraska, nevada, newHampshire, newJersey
    case newMexico, newYork, northCarolina, northDakota, ohio
    case oklahoma, oregon, pennsylvania, rhodeIsland, southCarolina
    case southDakota, tennessee, texas, utah, vermont
    case virginia, washington, westVirginia, wisconsin, wyoming
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .alabama: return "Alabama"
        case .alaska: return "Alaska"
        case .arizona: return "Arizona"
        case .arkansas: return "Arkansas"
        case .california: return "California"
        case .colorado: return "Colorado"
        case .connecticut: return "Connecticut"
        case .delaware: return "Delaware"
        case .florida: return "Florida"
        case .georgia: return "Georgia"
        case .hawaii: return "Hawaii"
        case .idaho: return "Idaho"
        case .illinois: return "Illinois"
        case .indiana: return "Indiana"
        case .iowa: return "Iowa"
        case .kansas: return "Kansas"
        case .kentucky: return "Kentucky"
        case .louisiana: return "Louisiana"
        case .maine: return "Maine"
        case .maryland: return "Maryland"
        case .massachusetts: return "Massachusetts"
        case .michigan: return "Michigan"
        case .minnesota: return "Minnesota"
        case .mississippi: return "Mississippi"
        case .missouri: return "Missouri"
        case .montana: return "Montana"
        case .nebraska: return "Nebraska"
        case .nevada: return "Nevada"
        case .newHampshire: return "New Hampshire"
        case .newJersey: return "New Jersey"
        case .newMexico: return "New Mexico"
        case .newYork: return "New York"
        case .northCarolina: return "North Carolina"
        case .northDakota: return "North Dakota"
        case .ohio: return "Ohio"
        case .oklahoma: return "Oklahoma"
        case .oregon: return "Oregon"
        case .pennsylvania: return "Pennsylvania"
        case .rhodeIsland: return "Rhode Island"
        case .southCarolina: return "South Carolina"
        case .southDakota: return "South Dakota"
        case .tennessee: return "Tennessee"
        case .texas: return "Texas"
        case .utah: return "Utah"
        case .vermont: return "Vermont"
        case .virginia: return "Virginia"
        case .washington: return "Washington"
        case .westVirginia: return "West Virginia"
        case .wisconsin: return "Wisconsin"
        case .wyoming: return "Wyoming"
        }
    }
    
    var abbreviation: String {
        switch self {
        case .alabama: return "AL"
        case .alaska: return "AK"
        case .arizona: return "AZ"
        case .arkansas: return "AR"
        case .california: return "CA"
        case .colorado: return "CO"
        case .connecticut: return "CT"
        case .delaware: return "DE"
        case .florida: return "FL"
        case .georgia: return "GA"
        case .hawaii: return "HI"
        case .idaho: return "ID"
        case .illinois: return "IL"
        case .indiana: return "IN"
        case .iowa: return "IA"
        case .kansas: return "KS"
        case .kentucky: return "KY"
        case .louisiana: return "LA"
        case .maine: return "ME"
        case .maryland: return "MD"
        case .massachusetts: return "MA"
        case .michigan: return "MI"
        case .minnesota: return "MN"
        case .mississippi: return "MS"
        case .missouri: return "MO"
        case .montana: return "MT"
        case .nebraska: return "NE"
        case .nevada: return "NV"
        case .newHampshire: return "NH"
        case .newJersey: return "NJ"
        case .newMexico: return "NM"
        case .newYork: return "NY"
        case .northCarolina: return "NC"
        case .northDakota: return "ND"
        case .ohio: return "OH"
        case .oklahoma: return "OK"
        case .oregon: return "OR"
        case .pennsylvania: return "PA"
        case .rhodeIsland: return "RI"
        case .southCarolina: return "SC"
        case .southDakota: return "SD"
        case .tennessee: return "TN"
        case .texas: return "TX"
        case .utah: return "UT"
        case .vermont: return "VT"
        case .virginia: return "VA"
        case .washington: return "WA"
        case .westVirginia: return "WV"
        case .wisconsin: return "WI"
        case .wyoming: return "WY"
        }
    }
    
    // Financial data per state
    // Figures verified as of StatePFLData.verifiedAsOf (June 2026).
    // Indexed states change every January (Oregon: July) — keep in sync
    // with the fact strings in StatePFLData.swift.
    var minimumWage: Double {
        switch self {
        case .california: return 16.90      // 2026, indexed; fast food $20.00
        case .washington: return 17.13      // 2026, indexed
        case .newYork: return 16.00         // 2026 upstate; $17.00 NYC/LI/Westchester
        case .massachusetts: return 15.00   // unchanged since 2023
        case .colorado: return 15.16        // 2026, indexed
        case .arizona: return 15.15         // 2026, indexed
        case .maine: return 15.10           // 2026, indexed
        case .newJersey: return 15.92       // 2026, indexed
        case .connecticut: return 16.94     // 2026, indexed
        case .illinois: return 15.00        // since Jan 2025
        case .maryland: return 15.00        // since Jan 2024
        case .rhodeIsland: return 16.00     // since Jan 2026; $17.00 in Jan 2027
        case .vermont: return 14.42         // 2026, indexed
        case .michigan: return 13.73        // Jan 2026; $15.00 in Jan 2027
        case .minnesota: return 11.41       // 2026, one statewide rate, indexed
        case .nevada: return 12.00          // fixed; no tip credit allowed
        case .oregon: return 15.05          // standard rate Jul 2025; Portland metro higher
        case .hawaii: return 16.00          // Jan 2026; $18 by 2028
        case .delaware: return 15.00        // since Jan 2025
        case .newMexico: return 12.00       // unchanged since 2023
        case .florida: return 14.00         // Sep 2025; $15.00 in Sep 2026
        case .missouri: return 15.00        // 2026 per Prop A
        case .ohio: return 11.00            // 2026, indexed
        case .southDakota: return 11.85     // 2026, indexed
        case .nebraska: return 15.00        // since Jan 2026 (ballot initiative)
        case .alaska: return 13.00          // Jul 2025; $14.00 in Jul 2026
        case .virginia: return 12.77        // 2026, CPI-indexed
        case .montana: return 10.85         // 2026, indexed
        case .arkansas: return 11.00        // unchanged since 2021
        case .westVirginia: return 8.75
        // States at federal minimum
        default: return 7.25
        }
    }
    
    var hasStateIncomeTax: Bool {
        switch self {
        case .texas, .florida, .nevada, .washington, .wyoming, .southDakota, .alaska:
            return false
        case .tennessee, .newHampshire:
            return false // Only on dividends/interest (mostly eliminated)
        default:
            return true
        }
    }
    
    var stateIncomeTaxRate: String {
        switch self {
        case .texas, .florida, .nevada, .washington, .wyoming, .southDakota, .alaska, .tennessee, .newHampshire:
            return "0% (No state income tax!)"
        case .california: return "1% - 13.3%"
        case .newYork: return "4% - 10.9%"
        case .newJersey: return "1.4% - 10.75%"
        case .oregon: return "4.75% - 9.9%"
        case .minnesota: return "5.35% - 9.85%"
        case .massachusetts: return "5% flat (+4% surtax over $1M)"
        case .illinois: return "4.95% flat"
        case .georgia: return "4.99% flat"
        case .colorado: return "4.4% flat"
        case .utah: return "4.5% flat"
        case .michigan: return "4.25% flat"
        case .iowa: return "3.8% flat"
        case .kentucky: return "3.5% flat"
        case .pennsylvania: return "3.07% flat"
        case .louisiana: return "3% flat"
        case .indiana: return "2.95% flat"
        case .ohio: return "2.75% flat"
        case .arizona: return "2.5% flat"
        case .northCarolina:
            return "3.99% flat"
        default: return "Varies"
        }
    }
    
    var salesTaxRate: String {
        switch self {
        case .oregon, .montana, .newHampshire, .delaware, .alaska:
            return "0% (No sales tax!)"
        case .california: return "7.25% + local"
        case .tennessee: return "7% + local (up to 9.75%)"
        case .louisiana: return "5% + local"
        case .arkansas: return "6.5% + local"
        case .washington: return "6.5% + local"
        case .alabama: return "4% + local"
        case .texas: return "6.25% + local"
        case .newYork: return "4% + local"
        case .florida: return "6% + local"
        default: return "Varies"
        }
    }
    
    var teenLaborNotes: String {
        switch self {
        case .california:
            return "CA has strict teen labor laws. Under 16: max 3hrs on school days, 8hrs non-school. Work permits required until 18."
        case .newYork:
            return "NY requires working papers for teens under 18. Under 16: max 3hrs on school days."
        case .texas:
            return "TX follows federal child labor laws. Under 16: max 3hrs on school days, 18hrs per school week."
        case .florida:
            return "FL has no state work-permit system, but employers must keep proof of age for minors. Under 16: max 3hrs on school days, 15hrs per school week."
        default:
            return "Follows federal child labor laws. Under 16: max 3hrs on school days, 18hrs per school week."
        }
    }
    
    // World color accent per state region
    var regionAccent: Color {
        switch self {
        case .california, .oregon, .washington, .nevada, .alaska, .hawaii:
            return EcilyDesign.Colors.cryptoNeon
        case .newYork, .newJersey, .connecticut, .massachusetts, .rhodeIsland, .vermont, .newHampshire, .maine:
            return Color(.systemYellow)
        case .texas, .oklahoma, .louisiana, .arkansas, .mississippi:
            return EcilyDesign.Colors.jobOrange
        case .florida, .georgia, .southCarolina, .northCarolina, .virginia:
            return EcilyDesign.Colors.creditPink
        default:
            return EcilyDesign.Colors.budgetTeal
        }
    }
    
    // Coordinate for map display
    var coordinate: (lat: Double, lon: Double) {
        switch self {
        case .alabama: return (32.8067, -86.7911)
        case .alaska: return (61.3707, -152.4040)
        case .arizona: return (33.7298, -111.4312)
        case .arkansas: return (34.9697, -92.3731)
        case .california: return (36.1162, -119.6816)
        case .colorado: return (39.0598, -105.3111)
        case .connecticut: return (41.5978, -72.7554)
        case .delaware: return (39.3185, -75.5071)
        case .florida: return (27.7663, -81.6868)
        case .georgia: return (33.0406, -83.6431)
        case .hawaii: return (21.0943, -157.4983)
        case .idaho: return (44.2405, -114.4788)
        case .illinois: return (40.3495, -88.9861)
        case .indiana: return (39.8494, -86.2583)
        case .iowa: return (42.0115, -93.2105)
        case .kansas: return (38.5266, -96.7265)
        case .kentucky: return (37.6681, -84.6701)
        case .louisiana: return (31.1695, -91.8678)
        case .maine: return (44.6939, -69.3819)
        case .maryland: return (39.0639, -76.8021)
        case .massachusetts: return (42.2302, -71.5301)
        case .michigan: return (43.3266, -84.5361)
        case .minnesota: return (45.6945, -93.9002)
        case .mississippi: return (32.7416, -89.6787)
        case .missouri: return (38.4561, -92.2884)
        case .montana: return (46.9219, -110.4544)
        case .nebraska: return (41.1254, -98.2681)
        case .nevada: return (38.3135, -117.0554)
        case .newHampshire: return (43.4525, -71.5639)
        case .newJersey: return (40.2989, -74.5210)
        case .newMexico: return (34.8405, -106.2485)
        case .newYork: return (42.1657, -74.9481)
        case .northCarolina: return (35.6301, -79.8064)
        case .northDakota: return (47.5289, -99.7840)
        case .ohio: return (40.3888, -82.7649)
        case .oklahoma: return (35.5653, -96.9289)
        case .oregon: return (44.5720, -122.0709)
        case .pennsylvania: return (40.5908, -77.2098)
        case .rhodeIsland: return (41.6809, -71.5118)
        case .southCarolina: return (33.8191, -80.9066)
        case .southDakota: return (44.2998, -99.4388)
        case .tennessee: return (35.7478, -86.6923)
        case .texas: return (31.0545, -97.5635)
        case .utah: return (40.1500, -111.8624)
        case .vermont: return (44.0459, -72.7107)
        case .virginia: return (37.7693, -78.1700)
        case .washington: return (47.4009, -121.4905)
        case .westVirginia: return (38.4912, -80.9545)
        case .wisconsin: return (44.2685, -89.6165)
        case .wyoming: return (42.7559, -107.3024)
        }
    }
}
