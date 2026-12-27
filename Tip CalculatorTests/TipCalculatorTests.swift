import Testing
@testable import Tip_Calculator

struct TipCalculatorTests {
    private func calculator(bill: Double, tip: Double, people: Int = 1, roundsUp: Bool = true) -> TipCalculator {
        TipCalculator(billAmount: bill, tipPercent: tip, peopleCount: people, roundsUpTip: roundsUp)
    }

    private func isClose(_ a: Double, _ b: Double) -> Bool { abs(a - b) < 0.000_001 }

    @Test func tipIsExactWhenRoundingIsOff() {
        let exact = calculator(bill: 86.40, tip: 18, roundsUp: false)
        #expect(isClose(exact.tipAmount, 15.552))
        #expect(isClose(exact.total, 101.952))
    }

    @Test func roundingIsOffByDefault() {
        #expect(!TipCalculator(billAmount: 10, tipPercent: 15, peopleCount: 1).roundsUpTip)
    }

    @Test func roundsUpToNextWholeDollar() {
        #expect(calculator(bill: 86.40, tip: 18).tipAmount == 16)
        // Up even when the nearest dollar is below: $15.12 becomes $16.
        #expect(calculator(bill: 84, tip: 18).tipAmount == 16)
        // Just one cent over: $3.01 becomes $4.
        #expect(calculator(bill: 15.05, tip: 20).tipAmount == 4)
    }

    @Test func totalAndSplitUseRoundedTip() {
        let split = calculator(bill: 86.40, tip: 18, people: 4)
        #expect(isClose(split.total, 102.40))
        #expect(isClose(split.amountPerPerson, 25.60))
    }

    @Test func wholeDollarTipStaysPut() {
        #expect(calculator(bill: 15, tip: 20).tipAmount == 3)
        // $3.002 displays as $3.00, so it must not become $4.
        #expect(calculator(bill: 15.01, tip: 20).tipAmount == 3)
        // $3.005 also displays as $3.00.
        #expect(calculator(bill: 12.02, tip: 25).tipAmount == 3)
    }

    /// Bills whose tip is a whole dollar but can pick up floating-point error in the math.
    @Test func floatingPointErrorNeverAddsADollar() {
        for percent in 1...50 {
            for dollars in 1...50 {
                let bill = Double(dollars) * 100 / Double(percent)
                #expect(calculator(bill: bill, tip: Double(percent)).tipAmount == Double(dollars))
            }
        }
    }

    @Test func zeroTipStaysZero() {
        #expect(calculator(bill: 0, tip: 18).tipAmount == 0)
        #expect(calculator(bill: 50, tip: 0).tipAmount == 0)
        #expect(calculator(bill: -20, tip: 18).tipAmount == 0)
    }

    @Test func effectivePercentShowsWhatRoundingDid() throws {
        #expect(isClose(try #require(calculator(bill: 86.40, tip: 18).effectiveTipPercent), 18.5))
        #expect(isClose(try #require(calculator(bill: 86.40, tip: 20).effectiveTipPercent), 20.8))
    }

    @Test func effectivePercentIsHiddenWhenItAddsNothing() {
        #expect(calculator(bill: 86.40, tip: 18, roundsUp: false).effectiveTipPercent == nil)
        #expect(calculator(bill: 15, tip: 20).effectiveTipPercent == nil)
        #expect(calculator(bill: 0, tip: 18).effectiveTipPercent == nil)
        #expect(calculator(bill: 50, tip: 0).effectiveTipPercent == nil)
        // The rate is 19.9998%, which would display as the chosen 20%.
        #expect(calculator(bill: 1000.01, tip: 20).effectiveTipPercent == nil)
    }
}
