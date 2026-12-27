# Round up tip: design and plan

**Goal:** a switch that rounds the tip up to a whole dollar, for leaving a clean tip amount.

## Behavior

- "Round up tip" switch in the Tip card, under the percentage buttons. Off by default.
- The tip only ever goes up. A tip that displays as a whole dollar ($3.00) stays put; zero stays zero.
- Total and per-person amounts follow from the rounded tip. The whole tip is rounded, not each share.
- The chosen percentage is still shown as picked. When rounding changes the rate, the result
  card shows the real one after the tip: `Tip $16.00 (18.5%)`.
- The switch and tip percentage are remembered between launches. Reset clears only the bill
  and split.
- Other currencies round to the next whole unit.

Not included: rounding the total, a version bump.

## Approaches

- **Round in `TipCalculator` (chosen):** tip, total and split always agree, and the math can be tested.
- Round only the displayed tip: rejected, because total and split would disagree with it.

## Plan

1. Add a `Tip CalculatorTests` unit test target with failing tests for the rounding.
2. Add `roundsUpTip: Bool = false` to `TipCalculator`. Round to cents first, then up, so
   floating-point noise or a hidden fraction of a cent never adds a dollar.
3. Add the switch to `ContentView`, and include it in `isAtDefaults` and `reset()`
   (later replaced: tip settings are now stored with `@AppStorage` and Reset leaves them alone).
4. Run the tests, then check the switch, split and Reset in the simulator.
