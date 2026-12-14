import SwiftUI

struct ContentView: View {
    /// Optional so the field starts empty (showing its placeholder) instead of "$0.00".
    @State private var billAmount: Double?
    @State private var tipPercent: Double = 18
    @State private var peopleCount: Int = 1
    @FocusState private var isBillFocused: Bool

    private let presetTips: [Double] = [10, 15, 18, 20, 25]
    private let currencyCode = Locale.current.currency?.identifier ?? "USD"

    private var calculator: TipCalculator {
        TipCalculator(billAmount: billAmount ?? 0, tipPercent: tipPercent, peopleCount: peopleCount)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Bill") {
                    TextField("Amount", value: $billAmount, format: .currency(code: currencyCode))
                        .keyboardType(.decimalPad)
                        .focused($isBillFocused)
                }

                Section {
                    Picker("Tip", selection: $tipPercent) {
                        ForEach(presetTips, id: \.self) { percent in
                            Text(percent, format: .number).tag(percent)
                        }
                    }
                    .pickerStyle(.segmented)

                    Slider(value: $tipPercent, in: 0...30, step: 1) {
                        Text("Tip percentage")
                    }
                } header: {
                    Text("Tip: \(tipPercent, format: .number)%")
                }

                Section("Split") {
                    Stepper("\(peopleCount) \(peopleCount == 1 ? "person" : "people")",
                            value: $peopleCount, in: 1...20)
                }

                Section("Summary") {
                    LabeledContent("Tip", value: calculator.tipAmount, format: .currency(code: currencyCode))
                    LabeledContent("Total", value: calculator.total, format: .currency(code: currencyCode))
                    LabeledContent("Each person pays", value: calculator.amountPerPerson, format: .currency(code: currencyCode))
                        .fontWeight(.semibold)
                }
            }
            .navigationTitle("Tip Calculator")
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isBillFocused = false }
                }
            }
            // The ad sits below the form and never overlaps the inputs.
            // It collapses while typing so it doesn't ride up above the keyboard;
            // collapsing (rather than removing) keeps the loaded ad instead of refetching.
            .safeAreaInset(edge: .bottom) {
                BannerAdView()
                    .frame(height: isBillFocused ? 0 : nil)
                    .clipped()
                    .accessibilityHidden(isBillFocused)
            }
        }
    }
}

#Preview {
    ContentView()
}
