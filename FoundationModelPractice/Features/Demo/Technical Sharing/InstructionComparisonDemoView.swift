import SwiftUI

struct InstructionComparisonDemoView: View {
    @EnvironmentObject var store: DemoStore
    @Environment(\.dismiss) var dismiss

    // MARK: - State
    @State private var instruction: String = DemoStrings.InstructionComparison.instruction
    @State private var prompt: String = DemoStrings.InstructionComparison.prompt

    @State private var leftResult: String = ""
    @State private var rightResult: String = ""
    @State private var isProcessingLeft: Bool = false
    @State private var isProcessingRight: Bool = false

    // MARK: - Layout
    var body: some View {
        ZStack {
            store.state.theme.palette.backgroundBase.ignoresSafeArea()

            VStack(spacing: 0) {
                headerView()
                sharedInputsView()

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
extension InstructionComparisonDemoView {

    // MARK: - Components

    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            Text("INSTRUCTION COMPARISON")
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
    private func sharedInputsView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("SHARED INPUTS")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            HStack(spacing: 16) {
                // System Instruction
                VStack(alignment: .leading, spacing: 4) {
                    Text("System Instruction")
                        .font(.demoCaption(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)

                    TextEditor(text: $instruction)
                        .font(.system(size: 11, design: .monospaced))
                        .scrollContentBackground(.hidden)
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                        )
                }
                .frame(maxHeight: 120)

                // User Prompt
                VStack(alignment: .leading, spacing: 4) {
                    Text("User Prompt")
                        .font(.demoCaption(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)

                    TextEditor(text: $prompt)
                        .font(.system(size: 11, design: .monospaced))
                        .scrollContentBackground(.hidden)
                        .background(Color.black.opacity(0.3))
                        .cornerRadius(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                        )
                }
                .frame(maxHeight: 120)
            }
        }
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private func leftSideView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LEFT: With Instruction")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)
                .padding(.bottom, 4)

            strategyLabel(text: "Instruction → session instruction\nPrompt → respond(to:)")

            Button(action: processLeft) {
                HStack {
                    if isProcessingLeft {
                        ProgressView().scaleEffect(0.6)
                    }
                    Text(isProcessingLeft ? "Processing..." : "Run With Instruction")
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

            outputView(text: leftResult)
        }
    }

    @ViewBuilder
    private func rightSideView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("RIGHT: No Instruction")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)
                .padding(.bottom, 4)

            strategyLabel(text: "Prompt only (no instruction)")

            Button(action: processRight) {
                HStack {
                    if isProcessingRight {
                        ProgressView().scaleEffect(0.6)
                    }
                    Text(isProcessingRight ? "Processing..." : "Run No Instruction")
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

            outputView(text: rightResult)
        }
    }

    @ViewBuilder
    private func strategyLabel(text: String) -> some View {
        Text(text)
            .font(.system(size: 11, design: .monospaced))
            .foregroundColor(store.state.theme.palette.textSecondary)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.black.opacity(0.2))
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(store.state.theme.palette.surfacePanel.opacity(0.3), lineWidth: 1)
            )
    }

    @ViewBuilder
    private func outputView(text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Output")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            ScrollView {
                Text(text)
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(store.state.theme.palette.textPrimary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color.black.opacity(0.3))
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
            )
        }
    }
}

// MARK: - Logic
extension InstructionComparisonDemoView {

    private func processLeft() {
        isProcessingLeft = true
        leftResult = ""

        Task {
            do {
                let output = try await DemoFoundationModelRunner.runGreedy(
                    instruction: instruction,
                    prompt: prompt
                )
                await MainActor.run {
                    leftResult = output
                    isProcessingLeft = false
                }
            } catch {
                await MainActor.run {
                    leftResult = "[Error: \(error.localizedDescription)]"
                    isProcessingLeft = false
                }
            }
        }
    }

    private func processRight() {
        isProcessingRight = true
        rightResult = ""

        Task {
            do {
                let output = try await DemoFoundationModelRunner.runGreedy(
                    instruction: "",
                    prompt: prompt
                )
                await MainActor.run {
                    rightResult = output
                    isProcessingRight = false
                }
            } catch {
                await MainActor.run {
                    rightResult = "[Error: \(error.localizedDescription)]"
                    isProcessingRight = false
                }
            }
        }
    }

}

#Preview {
    InstructionComparisonDemoView()
        .frame(width: 1000, height: 800)
        .environmentObject(DemoStore())
}
