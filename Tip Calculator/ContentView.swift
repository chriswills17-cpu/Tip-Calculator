import SwiftUI

struct ContentView: View {
    /// Optional so the field starts empty (showing its placeholder) instead of "$0.00".
    @State private var billAmount: Double?
    @State private var tipPercent: Double = 18
    @State private var peopleCount: Int = 1
    @FocusState private var isBillFocused: Bool
    @State private var consent = AdsConsent.shared

    private let presetTips: [Double] = [15, 18, 20, 25]
    private let tipRange: ClosedRange<Double> = 0...50
    private let peopleRange: ClosedRange<Int> = 1...20
    private let currencyCode = Locale.current.currency?.identifier ?? "USD"

    private var calculator: TipCalculator {
        TipCalculator(billAmount: billAmount ?? 0, tipPercent: tipPercent, peopleCount: peopleCount)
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
                // Keep a comfortable reading width on iPad.
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Tip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Link(destination: AppConfig.privacyPolicyURL) {
                            Label("Privacy Policy", systemImage: "hand.raised")
                        }
                        if consent.isPrivacyOptionsRequired {
                            Button {
                                Task { await consent.presentPrivacyOptions() }
                            } label: {
                                Label("Privacy Settings", systemImage: "slider.horizontal.3")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .accessibilityLabel("More")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", action: reset)
                        .disabled(billAmount == nil && tipPercent == 18 && peopleCount == 1)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isBillFocused = false }
                }
            }
            // The ad is anchored below the content in its own band, never overlapping
            // the inputs. It collapses while typing so it doesn't ride up above the
            // keyboard; collapsing (rather than removing) keeps the loaded ad.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // No ad is requested until consent allows it.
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
        VStack(spacing: 6) {
            Text(peopleCount == 1 ? "Total" : "Each person pays")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text(peopleCount == 1 ? calculator.total : calculator.amountPerPerson,
                 format: .currency(code: currencyCode))
                .font(.system(size: 52, weight: .bold, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            HStack(spacing: 20) {
                summaryItem("Tip", calculator.tipAmount)
                if peopleCount > 1 {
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
            Text("Bill")
                .font(.subheadline)
                .foregroundStyle(.secondary)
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
                Text("Tip")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                StepperControl(
                    label: "\(Int(tipPercent))%",
                    canDecrement: tipPercent > tipRange.lowerBound,
                    canIncrement: tipPercent < tipRange.upperBound,
                    decrement: { tipPercent -= 1 },
                    increment: { tipPercent += 1 }
                )
                .accessibilityLabel("Tip percentage")
                .accessibilityValue("\(Int(tipPercent)) percent")
            }

            HStack(spacing: 8) {
                ForEach(presetTips, id: \.self) { percent in
                    let isSelected = tipPercent == percent
                    Button {
                        tipPercent = percent
                    } label: {
                        Text("\(Int(percent))%")
                            .font(.body.weight(.medium))
                            .frame(maxWidth: .infinity, minHeight: 40)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                    .background(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill.tertiary),
                                in: .rect(cornerRadius: 10))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .sensoryFeedback(.selection, trigger: tipPercent)
        }
    }

    private var splitCard: some View {
        card {
            HStack {
                Text("Split")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                StepperControl(
                    label: "\(peopleCount) \(peopleCount == 1 ? "person" : "people")",
                    canDecrement: peopleCount > peopleRange.lowerBound,
                    canIncrement: peopleCount < peopleRange.upperBound,
                    decrement: { peopleCount -= 1 },
                    increment: { peopleCount += 1 }
                )
                .accessibilityLabel("Number of people")
                .accessibilityValue("\(peopleCount)")
            }
            .sensoryFeedback(.selection, trigger: peopleCount)
        }
    }

    // MARK: - Helpers

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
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
            tipPercent = 18
            peopleCount = 1
        }
        isBillFocused = false
    }
}

/// Compact − value + control used for tip percentage and party size.
private struct StepperControl: View {
    let label: String
    let canDecrement: Bool
    let canIncrement: Bool
    let decrement: () -> Void
    let increment: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            button("minus", enabled: canDecrement, action: decrement)
            Text(label)
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .frame(minWidth: 72)
                .contentTransition(.numericText())
            button("plus", enabled: canIncrement, action: increment)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if canIncrement { increment() }
            case .decrement: if canDecrement { decrement() }
            @unknown default: break
            }
        }
    }

    private func button(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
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
