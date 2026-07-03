import Combine
import Foundation

enum AIServiceState: Equatable {
    case stopped
    case starting
    case ready
    case failed(String)
}

enum AIServiceManagerError: LocalizedError {
    case runtimeNotFound
    case launchFailed(String)
    case startupTimedOut

    var errorDescription: String? {
        switch self {
        case .runtimeNotFound:
            return "没有找到本地 AI 配音运行环境。"
        case let .launchFailed(message):
            return "本地 AI 配音服务启动失败：\(message)"
        case .startupTimedOut:
            return "本地 AI 配音服务启动超时。"
        }
    }
}

@MainActor
final class AIServiceManager: ObservableObject {
    @Published private(set) var state: AIServiceState = .stopped

    let client: AIServiceClient

    private var process: Process?
    private var logHandle: FileHandle?
    private let fileManager = FileManager.default

    init(client: AIServiceClient = AIServiceClient()) {
        self.client = client
    }

    func start() async {
        if await isHealthy() {
            state = .ready
            return
        }

        state = .starting
        do {
            let runtime = try locateRuntime()
            let logURL = try serviceLogURL()
            fileManager.createFile(atPath: logURL.path, contents: nil)
            let handle = try FileHandle(forWritingTo: logURL)

            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/zsh")
            process.arguments = [runtime.appendingPathComponent("scripts/start.sh").path]
            process.currentDirectoryURL = runtime
            process.standardOutput = handle
            process.standardError = handle
            try process.run()

            self.process = process
            logHandle = handle

            for _ in 0..<120 {
                if await isHealthy() {
                    state = .ready
                    return
                }
                if !process.isRunning {
                    throw AIServiceManagerError.launchFailed(
                        "进程已退出，日志位于 \(logURL.path)"
                    )
                }
                try await Task.sleep(nanoseconds: 500_000_000)
            }
            throw AIServiceManagerError.startupTimedOut
        } catch {
            stop()
            state = .failed(error.localizedDescription)
        }
    }

    func stop() {
        if let process, process.isRunning {
            process.terminate()
        }
        process = nil
        try? logHandle?.close()
        logHandle = nil
        if state != .failed("") {
            state = .stopped
        }
    }

    private func isHealthy() async -> Bool {
        do {
            let health = try await client.health()
            return health.status == "ok"
        } catch {
            return false
        }
    }

    private func locateRuntime() throws -> URL {
        let environment = ProcessInfo.processInfo.environment
        var candidates: [URL] = []

        if let configured = environment["VOICE2VIDEO_AI_SERVICE_ROOT"],
           !configured.isEmpty {
            candidates.append(URL(fileURLWithPath: configured))
        }
        if let bundled = Bundle.main.resourceURL?
            .appendingPathComponent("AIService") {
            candidates.append(bundled)
        }
        candidates.append(
            fileManager.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Application Support/Voice2VideoAI/runtime")
        )

        guard let runtime = candidates.first(where: {
            fileManager.isExecutableFile(
                atPath: $0.appendingPathComponent("scripts/start.sh").path
            )
        }) else {
            throw AIServiceManagerError.runtimeNotFound
        }
        return runtime
    }

    private func serviceLogURL() throws -> URL {
        let directory = fileManager.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/Voice2VideoAI")
        try fileManager.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )
        return directory.appendingPathComponent("service.log")
    }
}
