//
//  FoundationModelPracticeApp.swift
//  FoundationModelPractice
//
//  Created by 倪僑德 on 2026/1/18.
//

import SwiftUI

@main
struct FoundationModelPracticeApp: App {
    @StateObject private var demoStore = DemoStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(demoStore)
        }

        WindowGroup(id: DemoWindowID.instructionComparison.rawValue) {
            InstructionComparisonDemoView()
                .environmentObject(demoStore)
        }

        WindowGroup(id: DemoWindowID.temperatureComparison.rawValue) {
            TemperatureComparisonDemoView()
                .environmentObject(demoStore)
        }

        WindowGroup(id: DemoWindowID.transcriptSessionInspector.rawValue) {
            TranscriptSessionInspectionDemoView()
                .environmentObject(demoStore)
        }

        WindowGroup(id: DemoWindowID.autoSpeakTranscript.rawValue) {
            AutoSpeakTranscriptDemoView()
                .environmentObject(demoStore)
        }
    }
}
