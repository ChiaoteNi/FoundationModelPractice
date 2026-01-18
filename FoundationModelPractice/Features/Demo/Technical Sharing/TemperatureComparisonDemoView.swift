import SwiftUI

struct TemperatureComparisonDemoView: View {
    @EnvironmentObject var store: DemoStore
    @Environment(\.dismiss) var dismiss

    // MARK: - State
    @State private var promptText: String = DemoStrings.TemperatureComparison.prompt
    @State private var leftTemperature: Double = 0.2
    @State private var rightTemperature: Double = 0.8
    @State private var topK: Double = 40
    @State private var topP: Double = 0.9
    @State private var leftResults: [String] = []
    @State private var rightResults: [String] = []
    @State private var isProcessingLeft: Bool = false
    @State private var isProcessingRight: Bool = false
    @State private var runCount: Int = 3
    @State private var showCompareMode: Bool = true

    // MARK: - Layout
    var body: some View {
        ZStack {
            store.state.theme.palette.backgroundBase.ignoresSafeArea()

            VStack(spacing: 0) {
                headerView()
                promptInputView()
                samplingControlsView()

                HStack(spacing: 20) {
                    leftSideView()

                    Rectangle()
                        .fill(store.state.theme.palette.primaryAccent.opacity(0.3))
                        .frame(width: 1)

                    rightSideView()
                }
                .padding()
            }
            .padding()
        }
    }
}

// MARK: - ViewBuilders
extension TemperatureComparisonDemoView {

    // MARK: - Components

    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            Text("TEMPERATURE COMPARISON")
                .font(.demoTitle())
                .foregroundColor(store.state.theme.palette.primaryAccent)

            Spacer()

            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(store.state.theme.palette.textSecondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 20)
    }

    @ViewBuilder
    private func leftSideView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LEFT: Low Temperature")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)
                .padding(.bottom, 4)

            temperatureControlView(value: $leftTemperature)

            Button(action: processLeft) {
                HStack {
                    if isProcessingLeft {
                        ProgressView().scaleEffect(0.6)
                    }
                    Text(isProcessingLeft ? "Processing..." : "Run Low Temp")
                        .font(.demoCaption(size: 14))
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(store.state.theme.palette.primaryAccent)
                .foregroundColor(.black)
                .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(isProcessingLeft)

            outputView(results: leftResults)
        }
    }

    @ViewBuilder
    private func rightSideView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RIGHT: High Temperature")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)
                .padding(.bottom, 4)

            temperatureControlView(value: $rightTemperature)

            Button(action: processRight) {
                HStack {
                    if isProcessingRight {
                        ProgressView().scaleEffect(0.6)
                    }
                    Text(isProcessingRight ? "Processing..." : "Run High Temp")
                        .font(.demoCaption(size: 14))
                }
                .frame(maxWidth: .infinity)
                .padding(8)
                .background(store.state.theme.palette.primaryAccent)
                .foregroundColor(.black)
                .cornerRadius(4)
            }
            .buttonStyle(.plain)
            .disabled(isProcessingRight)

            outputView(results: rightResults)
        }
    }

    @ViewBuilder
    private func promptInputView() -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("User Prompt (Shared)")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            TextEditor(text: $promptText)
                .font(.system(size: 12, design: .monospaced))
                .scrollContentBackground(.hidden)
                .background(Color.black.opacity(0.3))
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                )
        }
        .frame(maxHeight: 150)
        .padding()
    }

    @ViewBuilder
    private func samplingControlsView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SAMPLING PARAMETERS (Applied to Both)")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            HStack(spacing: 16) {
                // TopK Slider
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Top-K")
                            .font(.demoCaption(size: 10))
                            .foregroundColor(store.state.theme.palette.textSecondary)

                        Spacer()

                        Text("\(Int(topK))")
                            .font(.demoCaption(size: 10))
                            .foregroundColor(store.state.theme.palette.textPrimary)
                    }

                    Slider(value: $topK, in: 1.0...100.0, step: 1.0)
                        .tint(store.state.theme.palette.primaryAccent)
                }

                // TopP Slider
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Top-P")
                            .font(.demoCaption(size: 10))
                            .foregroundColor(store.state.theme.palette.textSecondary)

                        Spacer()

                        Text(String(format: "%.2f", topP))
                            .font(.demoCaption(size: 10))
                            .foregroundColor(store.state.theme.palette.textPrimary)
                    }

                    Slider(value: $topP, in: 0.0...1.0, step: 0.05)
                        .tint(store.state.theme.palette.primaryAccent)
                }
            }

            // Run controls
            HStack(spacing: 16) {
                Stepper("Runs: \(runCount)", value: $runCount, in: 1...5)
                    .font(.demoCaption(size: 12))
                    .foregroundColor(store.state.theme.palette.textPrimary)

                Toggle("Highlight Diff", isOn: $showCompareMode)
                    .font(.demoCaption(size: 12))
                    .foregroundColor(store.state.theme.palette.textPrimary)
                    .toggleStyle(.switch)
            }
            .padding(.top, 8)
        }
        .padding()
    }

    @ViewBuilder
    private func temperatureControlView(value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Temperature")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)

                Spacer()

                Text(String(format: "%.2f", value.wrappedValue))
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textPrimary)
            }

            Slider(value: value, in: 0.0...1.0, step: 0.05)
                .tint(store.state.theme.palette.primaryAccent)
        }
    }

    @ViewBuilder
    private func outputView(results: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Output")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            if !results.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(results.enumerated()), id: \.offset) { index, result in
                            resultRow(index: index, result: result, allResults: results)
                        }

                        varianceAnalysis(results)
                    }
                    .padding(8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.3))
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                )
            }
        }
    }

    @ViewBuilder
    private func resultRow(index: Int, result: String, allResults: [String]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Run \(index + 1)")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            if showCompareMode && allResults.count > 1, let reference = allResults.first {
                highlightedResultView(result: result, reference: reference)
            } else {
                Text(result)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(store.state.theme.palette.textPrimary)
                    .padding(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.2))
                    .cornerRadius(3)
            }
        }
    }

    @ViewBuilder
    private func highlightedResultView(result: String, reference: String) -> some View {
        let diffSegments = computeWordDiff(result: result, reference: reference)

        VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 2) {
                ForEach(Array(diffSegments.enumerated()), id: \.offset) { _, segment in
                    Text(segment.text)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(
                            segment.isDifferent
                                ? .black
                                : store.state.theme.palette.textPrimary
                        )
                        .background(
                            segment.isDifferent
                                ? Color.yellow.opacity(0.8)
                                : Color.clear
                        )
                        .cornerRadius(2)
                }
            }
            .padding(6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.2))
            .cornerRadius(3)
        }
    }

    @ViewBuilder
    private func varianceAnalysis(_ results: [String]) -> some View {
        let uniqueResults = Set(results)
        let varianceRatio = Double(uniqueResults.count) / Double(results.count)

        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: uniqueResults.count == 1 ? "checkmark.circle.fill" : "shuffle")
                    .foregroundColor(varianceColor(unique: uniqueResults.count, total: results.count))
                    .font(.system(size: 10))

                Text(uniqueResults.count == 1
                    ? "Deterministic: All \(results.count) runs identical"
                    : "Variance: \(uniqueResults.count) unique outputs from \(results.count) runs")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)
            }

            // Variance bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(height: 6)
                        .cornerRadius(3)

                    Rectangle()
                        .fill(varianceColor(unique: uniqueResults.count, total: results.count))
                        .frame(width: geo.size.width * varianceRatio, height: 6)
                        .cornerRadius(3)
                }
            }
            .frame(height: 6)
        }
        .padding(.top, 4)
    }

    private func varianceColor(unique: Int, total: Int) -> Color {
        if unique == 1 {
            return .green
        } else if unique == total {
            return .orange
        } else {
            return .yellow
        }
    }
}

    // MARK: - Logic
extension TemperatureComparisonDemoView {

    private func processLeft() {
        isProcessingLeft = true
        leftResults = []

        Task {
            var results: [String] = []

            for _ in 0..<runCount {
                do {
                    let output = try await DemoFoundationModelRunner.runRandom(
                        instruction: "You are a helpful assistant.",
                        prompt: promptText,
                        temperature: leftTemperature,
                        topK: Int(topK),
                        topP: topP
                    )
                    results.append(output)
                } catch {
                    results.append("[Error: \(error.localizedDescription)]")
                }
            }

            await MainActor.run {
                leftResults = results
                isProcessingLeft = false
            }
        }
    }

    private func processRight() {
        isProcessingRight = true
        rightResults = []

        Task {
            var results: [String] = []

            for _ in 0..<runCount {
                do {
                    let output = try await DemoFoundationModelRunner.runRandom(
                        instruction: "You are a helpful assistant.",
                        prompt: promptText,
                        temperature: rightTemperature,
                        topK: Int(topK),
                        topP: topP
                    )
                    results.append(output)
                } catch {
                    results.append("[Error: \(error.localizedDescription)]")
                }
            }

            await MainActor.run {
                rightResults = results
                isProcessingRight = false
            }
        }
    }

}

// MARK: - Diff Computation
extension TemperatureComparisonDemoView {

    struct DiffSegment {
        let text: String
        let isDifferent: Bool
    }

    private func computeWordDiff(result: String, reference: String) -> [DiffSegment] {
        let resultWords = tokenize(result)
        let referenceWords = Set(tokenize(reference))

        var segments: [DiffSegment] = []

        for word in resultWords {
            let isDifferent = !referenceWords.contains(word)
            segments.append(DiffSegment(text: word, isDifferent: isDifferent))
        }

        return segments
    }

    private func tokenize(_ text: String) -> [String] {
        var tokens: [String] = []
        var currentToken = ""

        for char in text {
            if char.isWhitespace || char.isPunctuation {
                if !currentToken.isEmpty {
                    tokens.append(currentToken)
                    currentToken = ""
                }
                tokens.append(String(char))
            } else {
                currentToken.append(char)
            }
        }

        if !currentToken.isEmpty {
            tokens.append(currentToken)
        }

        return tokens
    }
}

// MARK: - FlowLayout for word wrapping
private struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(proposal: proposal, subviews: subviews)

        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: ProposedViewSize(subviews[index].sizeThatFits(.unspecified))
            )
        }
    }

    private func arrangeSubviews(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)

            if currentX + size.width > maxWidth && currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }

            positions.append(CGPoint(x: currentX, y: currentY))

            currentX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
            totalWidth = max(totalWidth, currentX)
            totalHeight = max(totalHeight, currentY + lineHeight)
        }

        return (CGSize(width: totalWidth, height: totalHeight), positions)
    }
}

#Preview {
    TemperatureComparisonDemoView()
        .frame(width: 1000, height: 800)
        .environmentObject(DemoStore())
}
