//
//  ContentView.swift
//  FoundationModelPractice
//
//  Created by 倪僑德 on 2026/1/18.
//

import SwiftUI

struct ContentView: View {
    @Environment(\.openWindow) private var openWindow

    private let demoEntries: [DemoEntry] = [
        DemoEntry(title: "Instruction Comparison", windowID: DemoWindowID.instructionComparison),
        DemoEntry(title: "Temperature Comparison", windowID: DemoWindowID.temperatureComparison),
        DemoEntry(title: "Transcript Session Inspector", windowID: DemoWindowID.transcriptSessionInspector),
        DemoEntry(title: "AutoSpeak × Transcript", windowID: DemoWindowID.autoSpeakTranscript)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Foundation Model Practice")
                .font(.title2.weight(.semibold))

            Text("Select a demo to open in a new window.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(demoEntries) { entry in
                    Button(action: { openWindow(id: entry.windowID.rawValue) }) {
                        HStack {
                            Text(entry.title)
                                .font(.body.weight(.medium))
                            Spacer()
                            Image(systemName: "arrow.up.right.square")
                                .imageScale(.small)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 10)
                        .padding(.horizontal, 12)
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(24)
        .frame(minWidth: 420, minHeight: 360)
    }
}

private struct DemoEntry: Identifiable {
    let id = UUID()
    let title: String
    let windowID: DemoWindowID
}

enum DemoWindowID: String {
    case instructionComparison = "demo.instructionComparison"
    case temperatureComparison = "demo.temperatureComparison"
    case transcriptSessionInspector = "demo.transcriptSessionInspector"
    case autoSpeakTranscript = "demo.autoSpeakTranscript"
}

#Preview {
    ContentView()
}
