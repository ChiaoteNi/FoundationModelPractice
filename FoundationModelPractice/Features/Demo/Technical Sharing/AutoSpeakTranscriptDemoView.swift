import SwiftUI

#if canImport(FoundationModels)
import FoundationModels
#endif

/// Demo view comparing AutoSpeak output with different Transcript entry types.
/// This allows testing how different transcript context affects character speech generation.
struct AutoSpeakTranscriptDemoView: View {
    @EnvironmentObject var store: DemoStore
    @Environment(\.dismiss) var dismiss

    // MARK: - State
    @State private var selectedSpeciesId: String = "avikan"
    @State private var selectedCase: AutoSpeakTranscriptCase = .instructions
    @State private var casePayloads: [AutoSpeakTranscriptCase: String] = AutoSpeakTranscriptCase.defaultPayloads

    @State private var baselineResult: String = ""
    @State private var baselinePrompt: String = ""
    @State private var instructionText: String = ""
    @State private var withTranscriptResult: String = ""
    @State private var isProcessingBaseline: Bool = false
    @State private var isProcessingWithTranscript: Bool = false

    @State private var showDebugJSON: Bool = false
    @State private var debugJSON: String = ""

    private var selectedSpecies: SpeciesLore {
        SpeciesLore.lore(for: selectedSpeciesId) ?? .avikan
    }

    // MARK: - Layout
    var body: some View {
        ZStack {
            store.state.theme.palette.backgroundBase.ignoresSafeArea()

            VStack(spacing: 0) {
                headerView()
                configSection()
                comparisonSection()
            }
            .padding()
        }
        .onChange(of: selectedSpeciesId) { _ in
            resetBaselineCache()
            prepareData()
        }
        .onAppear {
            prepareData()
        }
    }
}

// MARK: - ViewBuilders
extension AutoSpeakTranscriptDemoView {

    @ViewBuilder
    private func headerView() -> some View {
        HStack {
            Text("AUTOSPEAK × TRANSCRIPT")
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
    private func configSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("CONFIGURATION")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            HStack(spacing: 16) {
                // Species Picker
                VStack(alignment: .leading, spacing: 4) {
                    Text("Species")
                        .font(.demoCaption(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)

                    Picker("Species", selection: $selectedSpeciesId) {
                        ForEach(SpeciesLore.all) { species in
                            Text(species.displayName).tag(species.species)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(store.state.theme.palette.primaryAccent)
                }

                // Transcript Type Picker
                VStack(alignment: .leading, spacing: 4) {
                    Text("Transcript Entry Type")
                        .font(.demoCaption(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)

                    Picker("Entry Type", selection: $selectedCase) {
                        ForEach(AutoSpeakTranscriptCase.allCases) { demoCase in
                            Text(demoCase.title).tag(demoCase)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(store.state.theme.palette.primaryAccent)
                }

                Spacer()
            }

            // Payload Editor
            VStack(alignment: .leading, spacing: 4) {
                Text("Transcript Payload for \(selectedCase.title)")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)

                TextEditor(text: payloadBinding(for: selectedCase))
                    .font(.system(size: 11, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                    )
                    .frame(height: 60)
                
                // Documentation Description
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedCase.officialDocumentationDescription)
                        .font(.system(size: 10))
                        .foregroundColor(store.state.theme.palette.primaryAccent)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    Text(selectedCase.customDocumentationDescription)
                        .font(.system(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 2)
            }

            // Prompt Editor
            VStack(alignment: .leading, spacing: 4) {
                Text("Prompt (AutoSpeak)")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)

                TextField("Enter prompt...", text: $baselinePrompt)
                    .font(.system(size: 11, design: .monospaced))
                    .textFieldStyle(.plain)
                    .padding(8)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                    )
            }

            // Instruction Editor
            VStack(alignment: .leading, spacing: 4) {
                Text("Instruction (System)")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)

                TextEditor(text: $instructionText)
                    .font(.system(size: 11, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                    )
                    .frame(height: 60)
            }

            Divider()
                .background(store.state.theme.palette.primaryAccent.opacity(0.3))

            Toggle(isOn: $showDebugJSON) {
                HStack {
                    Image(systemName: "curlybraces")
                    Text("Show Transcript JSON")
                }
                .font(.demoCaption(size: 12))
                .foregroundColor(store.state.theme.palette.textPrimary)
            }
            .toggleStyle(.switch)
        }
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private func comparisonSection() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("COMPARISON")
                .font(.demoCaption(size: 10))
                .foregroundColor(store.state.theme.palette.textSecondary)

            // Run Both Button
            HStack {
                Button(action: runBothComparisons) {
                    HStack {
                        if isProcessingBaseline || isProcessingWithTranscript {
                            ProgressView().scaleEffect(0.6)
                        }
                        Text(isProcessingBaseline || isProcessingWithTranscript ? "Processing..." : "Run Comparison")
                            .font(.demoCaption(size: 12))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(store.state.theme.palette.primaryAccent)
                    .foregroundColor(.black)
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
                .disabled(isProcessingBaseline || isProcessingWithTranscript)

                Spacer()

                Text("Species: \(selectedSpecies.displayName)")
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)
            }

            ScrollView {
                HStack(alignment: .top, spacing: 16) {
                    // Baseline (No Transcript)
                    resultCard(
                        title: "BASELINE",
                        subtitle: "AutoSpeak without transcript context",
                        result: baselineResult,
                        isProcessing: isProcessingBaseline,
                        color: .green
                    )

                    // With Transcript
                    resultCard(
                        title: "WITH \(selectedCase.title.uppercased())",
                        subtitle: "AutoSpeak + \(selectedCase.title) entry",
                        result: showDebugJSON ? debugJSON : withTranscriptResult,
                        isProcessing: isProcessingWithTranscript,
                        color: store.state.theme.palette.primaryAccent
                    )
                }
            }
        }
    }

    @ViewBuilder
    private func resultCard(
        title: String,
        subtitle: String,
        result: String,
        isProcessing: Bool,
        color: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.demoBody())
                    .foregroundColor(store.state.theme.palette.textPrimary)

                Text(subtitle)
                    .font(.demoCaption(size: 10))
                    .foregroundColor(store.state.theme.palette.textSecondary)
            }

            if isProcessing {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Generating...")
                        .font(.demoCaption(size: 10))
                        .foregroundColor(store.state.theme.palette.textSecondary)
                }
                .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                ScrollView {
                    Text(result.isEmpty ? "(no output yet)" : result)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundColor(result.isEmpty ? store.state.theme.palette.textSecondary : store.state.theme.palette.textPrimary)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: 100, maxHeight: 200)
                .background(Color.black.opacity(0.3))
                .cornerRadius(4)
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(store.state.theme.palette.surfacePanel.opacity(0.5), lineWidth: 1)
                )
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .background(store.state.theme.palette.surfacePanel.opacity(0.3))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(color.opacity(0.5), lineWidth: 1)
        )
    }
}

// MARK: - Logic
extension AutoSpeakTranscriptDemoView {

    private func payloadBinding(for demoCase: AutoSpeakTranscriptCase) -> Binding<String> {
        Binding(
            get: { casePayloads[demoCase] ?? "" },
            set: { casePayloads[demoCase] = $0 }
        )
    }

    private func runBothComparisons() {
        runBaseline()
        runWithTranscript()
    }

    private func runBaseline() {
        isProcessingBaseline = true
        baselineResult = ""

        Task {
            do {
                let output = try await DemoFoundationModelRunner.runGreedy(
                    instruction: instructionText,
                    prompt: baselinePrompt,
                    transcript: nil,
                    useTranscriptInitWhenNoHistory: false
                )
                await MainActor.run {
                    baselineResult = output
                    isProcessingBaseline = false
                }
            } catch {
                await MainActor.run {
                    baselineResult = "[Error: \(error.localizedDescription)]"
                    isProcessingBaseline = false
                }
            }
        }
    }

    private func runWithTranscript() {
        isProcessingWithTranscript = true
        withTranscriptResult = ""
        debugJSON = "Generating JSON..."

        Task {
            do {
                #if canImport(FoundationModels)
                let entries = try buildEntries(for: selectedCase, instruction: instructionText)

                // Generate Debug JSON
                var fullEntries = entries
                let currentPromptEntry = Transcript.Entry.prompt(
                    promptEntry(segments: [textSegment(from: baselinePrompt)], responseFormat: nil)
                )
                fullEntries.append(currentPromptEntry)

                let transcript = Transcript(entries: fullEntries)
                let encoder = JSONEncoder()
                encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

                if let jsonData = try? encoder.encode(transcript),
                   let jsonString = String(data: jsonData, encoding: .utf8) {
                    await MainActor.run {
                        debugJSON = jsonString
                    }
                } else {
                    await MainActor.run {
                        debugJSON = "JSON Encoding Failed"
                    }
                }

                let output = try await DemoFoundationModelRunner.runGreedyWithTranscriptEntries(
                    prompt: baselinePrompt,
                    entries: entries
                )
                await MainActor.run {
                    withTranscriptResult = output
                    isProcessingWithTranscript = false
                }
                #else
                await MainActor.run {
                    withTranscriptResult = "[Error: FoundationModels framework not available]"
                    debugJSON = "Framework not available"
                    isProcessingWithTranscript = false
                }
                #endif
            } catch {
                await MainActor.run {
                    withTranscriptResult = "[Error: \(error.localizedDescription)]"
                    debugJSON = "Error: \(error.localizedDescription)"
                    isProcessingWithTranscript = false
                }
            }
        }
    }

    private func prepareData() {
        if baselinePrompt.isEmpty {
            baselinePrompt = buildPrompt(for: selectedSpecies)
        }
        if instructionText.isEmpty {
            instructionText = buildInstruction(for: selectedSpecies)
        }
    }

    private func resetBaselineCache() {
        baselineResult = ""
        baselinePrompt = ""
        instructionText = ""
        withTranscriptResult = ""
        debugJSON = ""
        isProcessingBaseline = false
        isProcessingWithTranscript = false
    }

    private func buildPrompt(for species: SpeciesLore) -> String {
        let theme = species.speechStyle.conversationThemes.randomElement()
            ?? "說說你對家鄉的想法吧"
        let creature = species.background.fauna.randomElement()
            ?? "你喜歡的動物"
        return ""
//        """
//        \(theme)
//        描述一下 \(species.background.dwellings) 的生活，提到像 \(creature) 這樣的生物
//        """
    }

    private func buildInstruction(for species: SpeciesLore) -> String {
        let background = species.background
        let style = species.speechStyle
        let traits = style.traits.joined(separator: "、")
        let faunaList = background.fauna.isEmpty ? "無" : background.fauna.joined(separator: "、")
        let factList = background.facts.isEmpty
            ? "無"
            : background.facts.map { "- \($0)" }.joined(separator: "\n")
        let themeList = style.conversationThemes.isEmpty
            ? "無"
            : style.conversationThemes.map { "- \($0)" }.joined(separator: "\n")
        let suffixRule = style.suffix.map { "句尾加上「\($0)」" } ?? "不需要固定語尾"
        let toneDescription = style.tone.chineseDescription

        return """
        你是一位 \(species.displayName) 角色，請使用繁體中文回覆。

        【背景資訊】
        - 棲地：\(background.habitat)
        - 科技水平：\(background.techLevel)
        - 住居：\(background.dwellings)
        - 常見生物：\(faunaList)
        - 族群概述：\(background.overview)

        【背景事實】
        \(factList)

        【說話方式】
        - 特質：\(traits)
        - 語氣：\(toneDescription)
        - 語尾規則：\(suffixRule)
        - 風格：\(style.voiceDescription)

        【任務】
        以角色口吻回答，內容自然口語，字數不超過 100。
        """
    }
}

// MARK: - Types
private enum AutoSpeakTranscriptCase: String, CaseIterable, Identifiable {
    case instructions
    case prompt
    case structuredSegment

    var id: String { rawValue }

    var title: String {
        switch self {
        case .instructions:
            return "Instructions"
        case .prompt:
            return "Prompt"
        case .structuredSegment:
            return "StructuredSegment"
        }
    }

    var officialDocumentationDescription: String {
        switch self {
        case .instructions:
            return "Directives provided to the model that define its behavior."
        case .prompt:
            return "The input or request from the user to the model."
        case .structuredSegment:
            return "A segment within a transcript entry that contains structured content."
        }
    }

    var customDocumentationDescription: String {
        switch self {
        case .instructions:
            return "這是最高優先級的設定。用途: 設定角色、邊界、輸出格式。"
        case .prompt:
            return "代表使用者的輸入。用途: 注入歷史對話上下文。"
        case .structuredSegment:
            return "結構化資料片段，用於提供 Metadata。(參考: Transcript.Segment.structure)"
        }
    }

    var subtitle: String {
        switch self {
        case .instructions:
            return "Add extra instructions to guide character behavior"
        case .prompt:
            return "Add a prior user prompt to the context"
        case .structuredSegment:
            return "Add structured metadata to the context"
        }
    }

    static var defaultPayloads: [AutoSpeakTranscriptCase: String] {
        [
            .instructions: """
            請用更活潑可愛的語氣說話，加入一些語氣詞如「YA」「YO」「呢」「喔」「啦」。
            """,
            .prompt: """
            用戶對你說：「今天過得好嗎？」
            """,
            .structuredSegment: """
            {"mood":"cheerful","topic":"daily_life","energy":"low"}
            """
        ]
    }
}

#if canImport(FoundationModels)
extension AutoSpeakTranscriptDemoView {
    private func buildEntries(
        for demoCase: AutoSpeakTranscriptCase,
        instruction: String
    ) throws -> [Transcript.Entry] {
        let payload = casePayloads[demoCase] ?? ""
        var entries: [Transcript.Entry] = []

        // Always include base instructions for the session
        let baseInstructions = Transcript.Instructions(
            segments: [textSegment(from: instruction)],
            toolDefinitions: []
        )
        entries.append(.instructions(baseInstructions))

        switch demoCase {
        case .instructions:
            let extraInstructions = Transcript.Instructions(
                segments: [textSegment(from: payload)],
                toolDefinitions: []
            )
            entries.append(.instructions(extraInstructions))
        case .prompt:
            entries.append(.prompt(promptEntry(segments: [textSegment(from: payload)], responseFormat: nil)))
        case .structuredSegment:
            let instructionSegment = textSegment(from: "以下是關於對話情境的 Metadata：")
            let dataSegment = structuredSegment(from: payload)
            entries.append(.prompt(promptEntry(segments: [instructionSegment, dataSegment], responseFormat: nil)))
        }

        return entries
    }

    private func textSegment(from content: String) -> Transcript.Segment {
        let segment = Transcript.TextSegment(
            id: UUID().uuidString,
            content: content
        )
        return .text(segment)
    }

    private func structuredSegment(from content: String) -> Transcript.Segment {
        let generated = (try? GeneratedContent(json: content)) ?? GeneratedContent(content)
        let segment = Transcript.StructuredSegment(
            id: UUID().uuidString,
            source: "demo",
            content: generated
        )
        return .structure(segment)
    }

    private func promptEntry(
        segments: [Transcript.Segment],
        responseFormat: Transcript.ResponseFormat?
    ) -> Transcript.Prompt {
        Transcript.Prompt(
            id: UUID().uuidString,
            segments: segments,
            options: GenerationOptions(sampling: .greedy),
            responseFormat: responseFormat
        )
    }
}
#endif

#Preview {
    AutoSpeakTranscriptDemoView()
        .frame(width: 800, height: 700)
        .environmentObject(DemoStore())
}
