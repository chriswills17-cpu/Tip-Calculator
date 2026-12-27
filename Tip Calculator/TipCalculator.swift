import Foundation

/// Pure tip math, kept separate from the UI so it is easy to verify.
struct TipCalculator {
    var billAmount: Double
    var tipPercent: Double
    var peopleCount: Int
    /// Rounds the tip (not the total) up to a whole currency unit.
    var roundsUpTip = false

    private var safeBill: Double { max(billAmount, 0) }
    private var safePeople: Int { max(peopleCount, 1) }

    var tipAmount: Double {
        let exactTip = safeBill * max(tipPercent, 0) / 100
        guard roundsUpTip else { return exactTip }
        // Round to cents first, the way the tip is displayed, so a tip shown as $3.00
        // never becomes $4 because of a hidden fraction of a cent.
        let cents = (exactTip * 100).rounded(.toNearestOrEven)
        return (cents / 100).rounded(.up)
    }

    /// The rate the rounded tip works out to, to one decimal. Nil when it would display
    /// the same as the chosen rate.
    var effectiveTipPercent: Double? {
        guard roundsUpTip, safeBill > 0, tipAmount > 0 else { return nil }
        let percent = (tipAmount / safeBill * 1000).rounded() / 10
        return abs(percent - tipPercent) < 0.05 ? nil : percent
    }

    var total: Double {
        safeBill + tipAmount
    }

    var amountPerPerson: Double {
        total / Double(safePeople)
    }
}
