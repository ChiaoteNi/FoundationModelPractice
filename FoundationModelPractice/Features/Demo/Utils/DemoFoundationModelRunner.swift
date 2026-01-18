import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

enum DemoFoundationModelError: LocalizedError {
    case osVersionUnsupported
    case modelUnavailable(String)
    case foundationModelsNotAvailable

    var errorDescription: String? {
        switch self {
        case .osVersionUnsupported:
            return "Foundation Models requires iOS 26.0+ or macOS 26.0+"
        case .modelUnavailable(let status):
            return "Model not available: \(status)"
        case .foundationModelsNotAvailable:
            return "FoundationModels framework not available"
        }
    }
}

struct DemoFoundationModelRunner {
    enum TranscriptEntryKind {
        case instructions
        case prompt
        case response
    }

    static func runGreedy(
        instruction: String,
        prompt: String,
        transcript: String? = nil,
        transcriptEntryKind: TranscriptEntryKind = .prompt,
        useTranscriptInitWhenNoHistory: Bool = false
    ) async throws -> String {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }
        return try await run(
            instruction: instruction,
            prompt: prompt,
            samplingMode: .greedy,
            temperature: nil,
            transcript: transcript,
            transcriptEntryKind: transcriptEntryKind,
            useTranscriptInitWhenNoHistory: useTranscriptInitWhenNoHistory
        )
        #else
        throw DemoFoundationModelError.foundationModelsNotAvailable
        #endif
    }

    #if canImport(FoundationModels)
    static func runGreedyWithSessionTranscript(
        prompt: String,
        entries: [Transcript.Entry]
    ) async throws -> (output: String, transcript: Transcript) {
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }
        let (output, transcript) = try await runWithTranscriptEntriesAndSession(
            prompt: prompt,
            entries: entries
        )
        return (output, transcript)
    }
    #endif

    static func runRandom(
        instruction: String,
        prompt: String,
        temperature: Double,
        topK: Int,
        topP: Double
    ) async throws -> String {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }
        let samplingMode: GenerationOptions.SamplingMode
        if topP < 1.0 {
            samplingMode = .random(probabilityThreshold: topP)
        } else {
            samplingMode = .random(top: topK)
        }

        return try await run(
            instruction: instruction,
            prompt: prompt,
            samplingMode: samplingMode,
            temperature: temperature,
            transcript: nil,
            transcriptEntryKind: .prompt,
            useTranscriptInitWhenNoHistory: false
        )
        #else
        throw DemoFoundationModelError.foundationModelsNotAvailable
        #endif
    }

    static func runGreedyWithTranscriptEntries(
        prompt: String,
        entries: [Transcript.Entry]
    ) async throws -> String {
        #if canImport(FoundationModels)
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }
        return try await runWithTranscriptEntries(
            prompt: prompt,
            entries: entries
        )
        #else
        throw DemoFoundationModelError.foundationModelsNotAvailable
        #endif
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, macOS 26.0, *)
    private static func run(
        instruction: String,
        prompt: String,
        samplingMode: GenerationOptions.SamplingMode,
        temperature: Double?,
        transcript: String?,
        transcriptEntryKind: TranscriptEntryKind,
        useTranscriptInitWhenNoHistory: Bool
    ) async throws -> String {
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }

        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            break
        default:
            throw DemoFoundationModelError.modelUnavailable(String(describing: model.availability))
        }

        let session = makeSession(
            model: model,
            instruction: instruction,
            transcript: transcript,
            transcriptEntryKind: transcriptEntryKind,
            useTranscriptInitWhenNoHistory: useTranscriptInitWhenNoHistory
        )

        let options: GenerationOptions
        if let temperature {
            options = GenerationOptions(
                sampling: samplingMode,
                temperature: temperature,
                maximumResponseTokens: nil
            )
        } else {
            options = GenerationOptions(sampling: samplingMode)
        }

        let response = try await session.respond(to: prompt, options: options)
        return String(response.content).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @available(iOS 26.0, macOS 26.0, *)
    private static func runWithTranscriptEntriesAndSession(
        prompt: String,
        entries: [Transcript.Entry]
    ) async throws -> (output: String, transcript: Transcript) {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            break
        default:
            throw DemoFoundationModelError.modelUnavailable(String(describing: model.availability))
        }

        let transcript = Transcript(entries: entries)
        let session = LanguageModelSession(model: model, transcript: transcript)
        let options = GenerationOptions(sampling: .greedy)
        let response = try await session.respond(to: prompt, options: options)
        let output = String(response.content).trimmingCharacters(in: .whitespacesAndNewlines)
        return (output, session.transcript)
    }

    @available(iOS 26.0, macOS 26.0, *)
    private static func runWithTranscriptEntries(
        prompt: String,
        entries: [Transcript.Entry]
    ) async throws -> String {
        guard #available(iOS 26.0, macOS 26.0, *) else {
            throw DemoFoundationModelError.osVersionUnsupported
        }

        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            break
        default:
            throw DemoFoundationModelError.modelUnavailable(String(describing: model.availability))
        }

        let transcript = Transcript(entries: entries)
        let session = LanguageModelSession(model: model, transcript: transcript)
        let options = GenerationOptions(sampling: .greedy)
        let response = try await session.respond(to: prompt, options: options)
        return String(response.content).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @available(iOS 26.0, macOS 26.0, *)
    private static func makeSession(
        model: SystemLanguageModel,
        instruction: String,
        transcript: String?,
        transcriptEntryKind: TranscriptEntryKind,
        useTranscriptInitWhenNoHistory: Bool
    ) -> LanguageModelSession {
        let baseInstructionSegment = Transcript.Segment.text(.init(content: instruction))
        let baseInstructions = Transcript.Instructions(
            segments: [baseInstructionSegment],
            toolDefinitions: []
        )

        if let transcript = transcript?.trimmingCharacters(in: .whitespacesAndNewlines),
           !transcript.isEmpty {
            let transcriptEntry: Transcript.Entry
            switch transcriptEntryKind {
            case .instructions:
                let instructionSegment = Transcript.Segment.text(.init(content: transcript))
                let transcriptInstructions = Transcript.Instructions(
                    segments: [instructionSegment],
                    toolDefinitions: []
                )
                transcriptEntry = .instructions(transcriptInstructions)
            case .prompt:
                let promptSegment = Transcript.Segment.text(.init(content: transcript))
                let promptEntry = Transcript.Prompt(
                    id: UUID().uuidString,
                    segments: [promptSegment],
                    options: GenerationOptions(sampling: .greedy),
                    responseFormat: nil
                )
                transcriptEntry = .prompt(promptEntry)
            case .response:
                let responseSegment = Transcript.Segment.text(.init(content: transcript))
                let transcriptResponse = Transcript.Response(
                    assetIDs: [],
                    segments: [responseSegment]
                )
                transcriptEntry = .response(transcriptResponse)
            }
            let transcriptHistory = Transcript(entries: [
                .instructions(baseInstructions),
                transcriptEntry
            ])
            return LanguageModelSession(model: model, transcript: transcriptHistory)
        }

        if useTranscriptInitWhenNoHistory {
            let transcriptHistory = Transcript(entries: [
                .instructions(baseInstructions)
            ])
            return LanguageModelSession(model: model, transcript: transcriptHistory)
        }

        return LanguageModelSession(model: model) {
            instruction
        }
    }
    #endif
}
