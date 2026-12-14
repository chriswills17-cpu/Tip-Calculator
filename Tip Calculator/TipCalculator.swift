import Foundation

/// Pure tip math, kept separate from the UI so it is easy to verify.
struct TipCalculator {
    var billAmount: Double
    var tipPercent: Double
    var peopleCount: Int

    private var safeBill: Double { max(billAmount, 0) }
    private var safePeople: Int { max(peopleCount, 1) }

    var tipAmount: Double {
        safeBill * max(tipPercent, 0) / 100
    }

    var total: Double {
        safeBill + tipAmount
    }

    var amountPerPerson: Double {
        total / Double(safePeople)
    }
}
