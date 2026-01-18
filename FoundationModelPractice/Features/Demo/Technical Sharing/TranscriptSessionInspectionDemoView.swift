import SwiftUI

#if canImport(FoundationModels)
import FoundationModels
#endif

/// Demo view that demonstrates transcript structure by showing 3 conversation rounds and their JSON representation
struct TranscriptSessionInspectionDemoView: View {
    @EnvironmentObject var store: DemoStore
    @Environment(\.dismiss) var dismiss

    // MARK: - State
    @State private var currentPrompt: String = ""
    @State private var conversationRounds: [ConversationRound] = []
    @State private var isProcessing: Bool = false
    @State private var transcriptJSON: String = ""
    @State private var showTranscript: Bool = false

    private let maxRounds = 3

    // MARK: - Layout
    var body: some View {
        ZStack {
            store.state.theme.palette.backgroundBase.ignoresSafeArea()

            VStack(spacing: 0) {
                headerView()

                HStack(spacing: 20) {
                    // Left: Conversation
                    conversationArea()

                    // Right: Transcript JSON
                    if showTranscript {
                        transcriptArea()
                    }
                }
                .padding()
            }
            .padding()
        }
    }
}

// MARK: - ViewBuilders
extension TranscriptSessionInspectionDemoView {
    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("TRANSCRIPT INSPECTOR")
                    .font(.demoTitle())
                    .foregroundColor(store.state.theme.palette.primaryAccent)

                Text("Chat 3 times to see the Transcript JSON structure")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)
            }

            Spacer()

            if conversationRounds.count > 0 {
                Button("Reset") {
                    resetConversation()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(store.state.theme.palette.primaryAccent.opacity(0.3))
                .foregroundColor(store.state.theme.palette.textPrimary)
                .cornerRadius(4)
            }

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
    private func conversationArea() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("CONVERSATION (\(conversationRounds.count)/\(maxRounds))")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(conversationRounds.enumerated()), id: \.offset) { index, round in
                        conversationRoundView(round: round, index: index + 1)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            if conversationRounds.count < maxRounds {
                inputArea()
            } else {
                Text("✓ 3 conversations completed! See Transcript JSON →")
                    .font(.demoCaption(size: 12))
                    .foregroundColor(store.state.theme.palette.primaryAccent)
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(store.state.theme.palette.primaryAccent.opacity(0.2))
                    .cornerRadius(8)
            }
        }
        .padding(16)
        .frame(maxWidth: showTranscript ? 400 : .infinity)
        .background(store.state.theme.palette.surfacePanel.opacity(0.3))
        .cornerRadius(12)
    }

    @ViewBuilder
    private func conversationRoundView(round: ConversationRound, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // User prompt
            HStack {
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("You (#\(index))")
                        .font(.demoCaption(size: 9))
                        .foregroundColor(store.state.theme.palette.textSecondary)
                    Text(round.prompt)
                        .font(.system(size: 11))
                        .foregroundColor(store.state.theme.palette.textPrimary)
                        .padding(8)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)
                }
                .frame(maxWidth: 250, alignment: .trailing)
            }

            // Assistant response
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Assistant")
                        .font(.demoCaption(size: 9))
                        .foregroundColor(store.state.theme.palette.textSecondary)
                    Text(round.response)
                        .font(.system(size: 11))
                        .foregroundColor(store.state.theme.palette.textPrimary)
                        .padding(8)
                        .background(store.state.theme.palette.surfacePanel.opacity(0.5))
                        .cornerRadius(8)
                }
                .frame(maxWidth: 250, alignment: .leading)
                Spacer()
            }
        }
    }

    @ViewBuilder
    private func inputArea() -> some View {
        HStack(spacing: 8) {
            TextField("Type your message...", text: $currentPrompt)
                .textFieldStyle(.plain)
                .padding(10)
                .background(Color.black.opacity(0.3))
                .cornerRadius(8)
                .disabled(isProcessing)

            Button(action: sendMessage) {
                if isProcessing {
                    ProgressView()
                        .scaleEffect(0.7)
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundColor(store.state.theme.palette.primaryAccent)
                }
            }
            .buttonStyle(.plain)
            .disabled(isProcessing || currentPrompt.isEmpty)
        }
    }

    @ViewBuilder
    private func transcriptArea() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("TRANSCRIPT JSON")
                .font(.demoBody())
                .foregroundColor(store.state.theme.palette.textPrimary)

            Text("This is the complete Transcript structure sent to FoundationModels")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            ScrollView {
                Text(transcriptJSON)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(store.state.theme.palette.textPrimary)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
            .background(Color.black.opacity(0.4))
            .cornerRadius(8)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(store.state.theme.palette.surfacePanel.opacity(0.3))
        .cornerRadius(12)
    }
}

// MARK: - Logic
extension TranscriptSessionInspectionDemoView {
    private func sendMessage() {
        guard !currentPrompt.isEmpty else { return }

        let prompt = currentPrompt
        currentPrompt = ""
        isProcessing = true

        Task {
            do {
                #if canImport(FoundationModels)
                let response = try await runConversation(prompt: prompt)

                await MainActor.run {
                    conversationRounds.append(ConversationRound(prompt: prompt, response: response))

                    // After 3 rounds, show transcript
                    if conversationRounds.count == maxRounds {
                        Task {
                            await generateTranscriptJSON()
                        }
                    }

                    isProcessing = false
                }
                #else
                await MainActor.run {
                    conversationRounds.append(ConversationRound(
                        prompt: prompt,
                        response: "[Error: FoundationModels framework not available]"
                    ))
                    isProcessing = false
                }
                #endif
            } catch {
                await MainActor.run {
                    conversationRounds.append(ConversationRound(
                        prompt: prompt,
                        response: "[Error: \(error.localizedDescription)]"
                    ))
                    isProcessing = false
                }
            }
        }
    }

    #if canImport(FoundationModels)
    private func runConversation(prompt: String) async throws -> String {
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }

        let model = SystemLanguageModel.default

        // Build entries from conversation history
        var entries: [Transcript.Entry] = []

        // Add instruction entry (first time only)
        if conversationRounds.isEmpty {
            let instruction = Transcript.Instructions(
                segments: [textSegment(from: "You are a helpful assistant. Keep responses brief (1-2 sentences).")],
                toolDefinitions: []
            )
            entries.append(.instructions(instruction))
        }

        // Add all previous conversation rounds
        for round in conversationRounds {
            let promptEntry = Transcript.Prompt(
                id: UUID().uuidString,
                segments: [textSegment(from: round.prompt)],
                options: GenerationOptions(sampling: .greedy),
                responseFormat: nil
            )
            entries.append(.prompt(promptEntry))

            let responseEntry = Transcript.Response(
                id: UUID().uuidString,
                assetIDs: [],
                segments: [textSegment(from: round.response)]
            )
            entries.append(.response(responseEntry))
        }

        // Create session and run
        let transcript = Transcript(entries: entries)
        let session = LanguageModelSession(model: model, transcript: transcript)
        let options = GenerationOptions(sampling: .greedy)
        let response = try await session.respond(to: prompt, options: options)

        return String(response.content).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func generateTranscriptJSON() async {
        guard #available(iOS 26.0, macOS 26.0, *) else { return }

        var entries: [Transcript.Entry] = []

        // Add instruction
        let instruction = Transcript.Instructions(
            segments: [textSegment(from: "You are a helpful assistant. Keep responses brief (1-2 sentences).")],
            toolDefinitions: []
        )
        entries.append(.instructions(instruction))

        // Add all conversation rounds
        for round in conversationRounds {
            let promptEntry = Transcript.Prompt(
                id: UUID().uuidString,
                segments: [textSegment(from: round.prompt)],
                options: GenerationOptions(sampling: .greedy),
                responseFormat: nil
            )
            entries.append(.prompt(promptEntry))

            let responseEntry = Transcript.Response(
                id: UUID().uuidString,
                assetIDs: [],
                segments: [textSegment(from: round.response)]
            )
            entries.append(.response(responseEntry))
        }

        let transcript = Transcript(entries: entries)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        if let data = try? encoder.encode(transcript),
           let json = String(data: data, encoding: .utf8) {
            await MainActor.run {
                transcriptJSON = json
                showTranscript = true
            }
        } else {
            await MainActor.run {
                transcriptJSON = "Failed to encode transcript"
            }
        }
    }

    private func textSegment(from content: String) -> Transcript.Segment {
        let segment = Transcript.TextSegment(
            id: UUID().uuidString,
            content: content
        )
        return .text(segment)
    }
    #endif

    private func resetConversation() {
        conversationRounds = []
        transcriptJSON = ""
        showTranscript = false
        currentPrompt = ""
    }
}

// MARK: - Models
private struct ConversationRound: Identifiable {
    let id = UUID()
    let prompt: String
    let response: String
}

#Preview {
    TranscriptSessionInspectionDemoView()
        .frame(width: 1200, height: 800)
        .environmentObject(DemoStore())
}
