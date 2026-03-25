//
//  ApplicationData.swift
//  OpenAIExample
//
//  Created by Quanpeng Yang on 3/24/26.
//

import SwiftUI
import Observation

@MainActor
@Observable
class ApplicationData {
    var transcribedText: String = ""
    var errorMessage: String = ""
    var isTranscribing: Bool = false

    static let shared = ApplicationData()

    private init() {}

    // MARK: - Bundled Audio File
    // To use this mode: drag an audio file (e.g. sample.m4a) into the
    // Xcode project navigator — NOT into xcassets — so it is bundled
    // in the app. Then call transcribeBundledFile(named:withExtension:).

    func transcribeBundledFile(named name: String, withExtension ext: String) async {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else {
            errorMessage = "'\(name).\(ext)' not found in the app bundle."
            return
        }
        guard let audioData = try? Data(contentsOf: url) else {
            errorMessage = "Could not read '\(name).\(ext)'."
            return
        }
        await transcribe(audioData: audioData, filename: "\(name).\(ext)")
    }

    // MARK: - Whisper API

    private func transcribe(audioData: Data, filename: String) async {
        isTranscribing = true
        transcribedText = ""
        errorMessage = ""

        let apiKey = "Your_API_KEY" // Replace with your OpenAI API Key
        guard let endpointURL = URL(string: "https://api.openai.com/v1/audio/transcriptions") else {
            isTranscribing = false
            return
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: endpointURL)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        // Build multipart/form-data body
        var body = Data()
        body.appendString("--\(boundary)\r\n")
        body.appendString("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        body.appendString("whisper-1\r\n")
        body.appendString("--\(boundary)\r\n")
        body.appendString("Content-Disposition: form-data; name=\"file\"; filename=\"\(filename)\"\r\n")
        body.appendString("Content-Type: audio/m4a\r\n\r\n")
        body.append(audioData)
        body.appendString("\r\n--\(boundary)--\r\n")
        request.httpBody = body

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                let result = try JSONDecoder().decode(TranscriptionResponse.self, from: data)
                transcribedText = result.text
            } else {
                errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error."
            }
        } catch {
            errorMessage = "Transcription failed: \(error.localizedDescription)"
        }

        isTranscribing = false
    }
}

// MARK: - Helpers

private extension Data {
    mutating func appendString(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
