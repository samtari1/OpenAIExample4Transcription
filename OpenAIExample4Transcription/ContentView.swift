//
//  ContentView.swift
//  OpenAIExample
//
//  Created by Quanpeng Yang on 3/24/26.
//

import SwiftUI

struct ContentView: View {
    @State private var appData = ApplicationData.shared

    var body: some View {
        VStack(spacing: 16) {

            // Transcription result area
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.15))

                if appData.isTranscribing {
                    ProgressView("Transcribing…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if appData.transcribedText.isEmpty {
                    Text("Transcription will appear here.")
                        .foregroundStyle(.secondary)
                        .padding(12)
                } else {
                    ScrollView {
                        Text(appData.transcribedText)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 220)

            // Error message
            if !appData.errorMessage.isEmpty {
                Text(appData.errorMessage)
                    .foregroundStyle(.red)
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Change "speech" and "mp3" to match the audio file you added to the project.
            Button("Transcribe Audio File") {
                Task { await appData.transcribeBundledFile(named: "speech", withExtension: "mp3") }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .buttonStyle(.borderedProminent)
            .disabled(appData.isTranscribing)

            Text("Drag your audio file into the Xcode project navigator (not xcassets), then update the filename in the button action above.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
