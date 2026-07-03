import Foundation

struct AIServiceHealth: Decodable {
    let status: String
    let service: String
    let version: String
}

struct AIVoiceProfile: Decodable, Identifiable {
    let id: String
    let name: String
    let language: String
    let authorizationConfirmed: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case language
        case authorizationConfirmed = "authorization_confirmed"
    }
}

enum AIModelState: String, Decodable {
    case missing
    case downloading
    case ready
    case failed
}

struct AIModelStatus: Decodable {
    let status: AIModelState
    let modelID: String
    let message: String

    enum CodingKeys: String, CodingKey {
        case status
        case modelID = "model_id"
        case message
    }
}

enum AIJobStatus: String, Decodable {
    case queued
    case running
    case succeeded
    case failed
}

struct AISynthesisJob: Decodable, Identifiable {
    let id: String
    let status: AIJobStatus
    let textLength: Int
    let segmentCount: Int
    let progress: Double
    let outputPath: String?
    let audioURL: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case id
        case status
        case textLength = "text_length"
        case segmentCount = "segment_count"
        case progress
        case outputPath = "output_path"
        case audioURL = "audio_url"
        case error
    }
}

enum AIServiceClientError: LocalizedError {
    case invalidResponse
    case server(statusCode: Int, message: String)
    case jobFailed(String)
    case audioUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "本地配音服务返回了无法识别的数据。"
        case let .server(statusCode, message):
            return "本地配音服务错误（\(statusCode)）：\(message)"
        case let .jobFailed(message):
            return "配音生成失败：\(message)"
        case .audioUnavailable:
            return "配音文件尚未生成。"
        }
    }
}

actor AIServiceClient {
    private struct SynthesisPayload: Encodable {
        let text: String
    }

    private let baseURL: URL
    private let session: URLSession
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(
        baseURL: URL = URL(string: "http://127.0.0.1:8765")!,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    func health() async throws -> AIServiceHealth {
        try await get(path: "/health")
    }

    func voices() async throws -> [AIVoiceProfile] {
        try await get(path: "/voices")
    }

    func modelStatus() async throws -> AIModelStatus {
        try await get(path: "/model")
    }

    func prepareModel() async throws -> AIModelStatus {
        var request = URLRequest(url: url(path: "/model/prepare"))
        request.httpMethod = "POST"
        return try await send(request)
    }

    func synthesize(text: String) async throws -> AISynthesisJob {
        var request = URLRequest(url: url(path: "/synthesize"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(SynthesisPayload(text: text))
        return try await send(request)
    }

    func job(id: String) async throws -> AISynthesisJob {
        try await get(path: "/jobs/\(id)")
    }

    func waitForJob(
        id: String,
        pollNanoseconds: UInt64 = 700_000_000
    ) async throws -> AISynthesisJob {
        while true {
            try Task.checkCancellation()
            let current = try await job(id: id)
            switch current.status {
            case .succeeded:
                return current
            case .failed:
                throw AIServiceClientError.jobFailed(
                    current.error ?? "未知错误"
                )
            case .queued, .running:
                try await Task.sleep(nanoseconds: pollNanoseconds)
            }
        }
    }

    func downloadAudio(jobID: String) async throws -> URL {
        let request = URLRequest(url: url(path: "/jobs/\(jobID)/audio"))
        let (temporaryURL, response) = try await session.download(for: request)
        try validate(response: response, data: nil)

        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("Voice2Video-\(jobID).wav")
        try? FileManager.default.removeItem(at: destination)
        try FileManager.default.moveItem(at: temporaryURL, to: destination)
        guard FileManager.default.fileExists(atPath: destination.path) else {
            throw AIServiceClientError.audioUnavailable
        }
        return destination
    }

    private func get<Response: Decodable>(path: String) async throws -> Response {
        try await send(URLRequest(url: url(path: path)))
    }

    private func send<Response: Decodable>(
        _ request: URLRequest
    ) async throws -> Response {
        let (data, response) = try await session.data(for: request)
        try validate(response: response, data: data)
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw AIServiceClientError.invalidResponse
        }
    }

    private func validate(response: URLResponse, data: Data?) throws {
        guard let http = response as? HTTPURLResponse else {
            throw AIServiceClientError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            let message = data
                .flatMap { String(data: $0, encoding: .utf8) }
                ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode)
            throw AIServiceClientError.server(
                statusCode: http.statusCode,
                message: message
            )
        }
    }

    private func url(path: String) -> URL {
        baseURL.appendingPathComponent(path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))
    }
}
