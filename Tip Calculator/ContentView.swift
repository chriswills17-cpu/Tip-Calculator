import SwiftUI

struct ContentView: View {
    private static let defaultTip = 18
    private static let presetTips = [15, 18, 20, 25]

    /// Optional so the field starts empty (showing its placeholder) instead of "$0.00".
    @State private var billAmount: Double?
    @State private var tipPercent = defaultTip
    @State private var peopleCount = 1
    @FocusState private var isBillFocused: Bool

    private let consent = AdsConsent.shared
    private let currencyCode = Locale.current.currency?.identifier ?? "USD"

    private var calculator: TipCalculator {
        TipCalculator(billAmount: billAmount ?? 0, tipPercent: Double(tipPercent), peopleCount: peopleCount)
    }

    private var isAtDefaults: Bool {
        billAmount == nil && tipPercent == Self.defaultTip && peopleCount == 1
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    resultCard
                    billCard
                    tipCard
                    splitCard
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .frame(maxWidth: 560) // comfortable width on iPad
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Tip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { moreMenu }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", action: reset)
                        .disabled(isAtDefaults)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isBillFocused = false }
                }
            }
            // The ad sits in its own band below the content and is only requested once
            // consent allows it. While typing it collapses (keeping the loaded ad)
            // so it doesn't ride up above the keyboard.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if consent.canRequestAds {
                    BannerAdView()
                        .frame(height: isBillFocused ? 0 : nil)
                        .clipped()
                        .accessibilityHidden(isBillFocused)
                }
            }
        }
        .task { await consent.gatherConsent() }
    }

    // MARK: - Cards

    private var resultCard: some View {
        let isSplit = peopleCount > 1
        return VStack(spacing: 6) {
            cardTitle(isSplit ? "Each person pays" : "Total")

            Text(isSplit ? calculator.amountPerPerson : calculator.total, format: .currency(code: currencyCode))
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            HStack(spacing: 20) {
                summaryItem("Tip", calculator.tipAmount)
                if isSplit {
                    summaryItem("Total", calculator.total)
                }
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(.tint.opacity(0.12), in: .rect(cornerRadius: 20))
        .animation(.snappy, value: calculator.total)
        .animation(.snappy, value: peopleCount)
        .accessibilityElement(children: .combine)
    }

    private var billCard: some View {
        card {
            cardTitle("Bill")
            TextField("Enter amount", value: $billAmount, format: .currency(code: currencyCode))
                .keyboardType(.decimalPad)
                .focused($isBillFocused)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
        }
        .contentShape(.rect)
        .onTapGesture { isBillFocused = true }
    }

    private var tipCard: some View {
        card {
            HStack {
                cardTitle("Tip")
                Spacer()
                StepperControl("Tip percentage", value: $tipPercent, in: 0...50) { "\($0)%" }
            }

            HStack(spacing: 8) {
                ForEach(Self.presetTips, id: \.self) { percent in
                    presetButton(percent)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: tipPercent)
    }

    private var splitCard: some View {
        card {
            HStack {
                cardTitle("Split")
                Spacer()
                StepperControl("Number of people", value: $peopleCount, in: 1...20) {
                    $0 == 1 ? "1 person" : "\($0) people"
                }
            }
        }
        .sensoryFeedback(.selection, trigger: peopleCount)
    }

    private var moreMenu: some View {
        Menu {
            Link(destination: AppConfig.privacyPolicyURL) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            if consent.isPrivacyOptionsRequired {
                Button("Privacy Settings", systemImage: "slider.horizontal.3") {
                    Task { await consent.presentPrivacyOptions() }
                }
            }
        } label: {
            Image(systemName: "ellipsis.circle")
                .accessibilityLabel("More")
        }
    }

    // MARK: - Helpers

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
    }

    private func cardTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    private func presetButton(_ percent: Int) -> some View {
        let isSelected = tipPercent == percent
        return Button {
            tipPercent = percent
        } label: {
            Text("\(percent)%")
                .font(.body.weight(.medium))
                .frame(maxWidth: .infinity, minHeight: 40)
        }
        .buttonStyle(.plain)
        .foregroundStyle(isSelected ? Color.white : Color.primary)
        .background(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill.tertiary),
                    in: .rect(cornerRadius: 10))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func summaryItem(_ title: String, _ value: Double) -> some View {
        HStack(spacing: 4) {
            Text(title).foregroundStyle(.secondary)
            Text(value, format: .currency(code: currencyCode))
                .fontWeight(.medium)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .font(.subheadline)
    }

    private func reset() {
        withAnimation(.snappy) {
            billAmount = nil
            tipPercent = Self.defaultTip
            peopleCount = 1
        }
        isBillFocused = false
    }
}

/// Compact − value + control for a whole number within a range.
private struct StepperControl: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let format: (Int) -> String

    init(_ title: String, value: Binding<Int>, in range: ClosedRange<Int>,
         format: @escaping (Int) -> String) {
        self.title = title
        self._value = value
        self.range = range
        self.format = format
    }

    var body: some View {
        HStack(spacing: 12) {
            stepButton("minus", by: -1)
            Text(format(value))
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 72)
                .contentTransition(.numericText())
            stepButton("plus", by: 1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(format(value))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: step(by: 1)
            case .decrement: step(by: -1)
            @unknown default: break
            }
        }
    }

    private func canStep(by delta: Int) -> Bool {
        range.contains(value + delta)
    }

    private func step(by delta: Int) {
        guard canStep(by: delta) else { return }
        withAnimation(.snappy) { value += delta }
    }

    private func stepButton(_ symbol: String, by delta: Int) -> some View {
        let enabled = canStep(by: delta)
        return Button { step(by: delta) } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: 36, height: 36)
                .background(.fill.tertiary, in: .circle)
        }
        .buttonStyle(.plain)
        .foregroundStyle(enabled ? AnyShapeStyle(.tint) : AnyShapeStyle(.tertiary))
        .disabled(!enabled)
        .buttonRepeatBehavior(.enabled)
    }
}

#Preview {
    ContentView()
}
