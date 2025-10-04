//
//  TranscriptionService.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import Foundation

struct TranscriptionResponse: Codable {
    let ok: Bool
    let language: String?
    let duration_sec: Double?
    let user_input: String?
    let AI_response: String?
}

enum TranscriptionError: Error {
    case invalidURL
    case noData
    case serverError(String)
    case decodingError
}

class TranscriptionService {
    
    static let shared = TranscriptionService()
    
    private let apiBase = "https://clubs-methodology-campaign-organised.trycloudflare.com/transcribe"
    private let token = "Plw-yvVEnpT9FcqAhn8JsEExjAnF9kQzZoJz-8MPb-8"
    
    private init() {}
    
    func transcribe(audioURL: URL, language: String = "") async throws -> TranscriptionResponse {
        
        guard let url = URL(string: apiBase) else {
            throw TranscriptionError.invalidURL
        }
        
        // Create multipart form data
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        // Read audio file data
        guard let audioData = try? Data(contentsOf: audioURL) else {
            throw TranscriptionError.noData
        }
        
        // Build multipart body
        var body = Data()
        
        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(audioURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add language parameter if provided
        if !language.isEmpty {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"language\"\r\n\r\n".data(using: .utf8)!)
            body.append(language.data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        // Close boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        print("📤 Sending audio to API...")
        print("   URL: \(apiBase)")
        print("   File: \(audioURL.lastPathComponent)")
        print("   Size: \(audioData.count) bytes")
        
        // Send request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw TranscriptionError.serverError("Invalid response")
        }
        
        print("📥 Response received: HTTP \(httpResponse.statusCode)")
        
        // Try to decode response
        do {
            let transcriptionResponse = try JSONDecoder().decode(TranscriptionResponse.self, from: data)
            
            print("✅ Transcription complete!")
            print("   OK: \(transcriptionResponse.ok)")
            print("   Language: \(transcriptionResponse.language ?? "?")")
            print("   Duration: \(transcriptionResponse.duration_sec ?? 0) seconds")
            print("   User Input: \(transcriptionResponse.user_input ?? "")")
            print("   AI Response: \(transcriptionResponse.AI_response ?? "")")
            
            return transcriptionResponse
            
        } catch {
            // If decoding fails, try to get error message from server
            if let errorString = String(data: data, encoding: .utf8) {
                print("❌ Server response:\n\(errorString)")
                throw TranscriptionError.serverError(errorString)
            }
            throw TranscriptionError.decodingError
        }
    }
}
