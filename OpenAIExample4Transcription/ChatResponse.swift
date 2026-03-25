//
//  ChatResponse.swift
//  OpenAIExample
//
//  Created by Quanpeng Yang on 3/24/26.
//

import Foundation

// Response from OpenAI Whisper transcription endpoint
struct TranscriptionResponse: Codable {
    let text: String
}
