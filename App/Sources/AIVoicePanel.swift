import AppKit
import AVFoundation
import SwiftUI
import UniformTypeIdentifiers

enum AppMode: String, CaseIterable, Identifiable {
    case voice
    case video

    var id: String { rawValue }

    var title: String {
        switch self {
        case .voice: return "AI 配音"
        case .video: return "转视频"
        }
    }
}

enum AIWorkspaceStatus: Equatable {
    case idle
    case generating
    case ready
    case failed

    var label: String {
        switch self {
        case .idle: return "等待文案"
        case .generating: return "正在配音"
        case .ready: return "配音完成"
        case .failed: return "生成失败"
        }
    }

    var color: Color {
        switch self {
        case .idle: return .white.opacity(0.66)
        case .generating: return Color(red: 0.62, green: 0.78, blue: 1.00)
        case .ready: return Color(red: 0.38, green: 0.86, blue: 0.54)
        case .failed: return Color(red: 1.00, green: 0.63, blue: 0.34)
        }
    }
}

@MainActor
final class AudioPreviewController: ObservableObject {
    @Published private(set) var isPlaying = false
    @Published private(set) var duration: TimeInterval = 0
    @Published var currentTime: TimeInterval = 0 {
        didSet {
            guard isSeeking, let player else { return }
            player.currentTime = currentTime
        }
    }

    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var isSeeking = false

    func load(url: URL) throws {
        stop()
        let player = try AVAudioPlayer(contentsOf: url)
        player.prepareToPlay()
        self.player = player
        duration = player.duration
        currentTime = 0
    }

    func toggle() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
        } else {
            if player.currentTime >= player.duration {
                player.currentTime = 0
            }
            player.play()
            isPlaying = true
            startTimer()
        }
    }

    func beginSeeking() {
        isSeeking = true
    }

    func endSeeking() {
        player?.currentTime = currentTime
        isSeeking = false
    }

    func stop() {
        player?.stop()
        player = nil
        isPlaying = false
        duration = 0
        currentTime = 0
        stopTimer()
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) {
            [weak self] _ in
            Task { @MainActor in
                guard let self, let player = self.player else { return }
                if player.isPlaying {
                    if !self.isSeeking {
                        self.currentTime = player.currentTime
                    }
                } else {
                    self.isPlaying = false
                    self.currentTime = player.duration
                    self.stopTimer()
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

struct AIVoicePanel: View {
    @ObservedObject var serviceManager: AIServiceManager
    @Binding var workspaceStatus: AIWorkspaceStatus

    let cardFillColor: Color
    let cardStrokeColor: Color
    let primaryTextColor: Color
    let secondaryTextColor: Color
    let onUseForVideo: (URL) -> Void

    @StateObject private var preview = AudioPreviewController()
    @State private var text = ""
    @State private var generatedAudioURL: URL?
    @State private var progress = 0.0
    @State private var message = "输入文案后生成本地 AI 配音"
    @State private var generationTask: Task<Void, Never>?
    @State private var isPreparingModel = false

    private let characterLimit = 5000

    var body: some View {
        VStack(spacing: 18) {
            editorPanel
                .frame(maxWidth: .infinity)
                .frame(height: 410)

            actionBar
        }
        .onDisappear {
            generationTask?.cancel()
            preview.stop()
        }
    }

    private var editorPanel: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "waveform")
                    .font(.system(size: 14, weight: .semibold))
                Text("授权配音")
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text("\(text.count) / \(characterLimit)")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(secondaryTextColor)
            }
            .foregroundStyle(primaryTextColor.opacity(0.72))
            .padding(.bottom, 18)

            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text("在这里输入需要配音的文案…")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(secondaryTextColor.opacity(0.72))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                        .allowsHitTesting(false)
                }

                TextEditor(text: limitedText)
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(primaryTextColor)
                    .scrollContentBackground(.hidden)
                    .background(.clear)
                    .disabled(isGenerating)
            }

            if isGenerating {
                VStack(spacing: 9) {
                    if isPreparingModel {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .tint(primaryTextColor.opacity(0.82))
                    }
                    HStack {
                        Text(message)
                        Spacer()
                        if !isPreparingModel {
                            Text("\(Int(progress * 100))%")
                                .monospacedDigit()
                        }
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(secondaryTextColor)
                }
                .padding(.top, 16)
            } else if generatedAudioURL != nil {
                Divider()
                    .overlay(primaryTextColor.opacity(0.10))
                    .padding(.vertical, 15)
                playerBar
            } else {
                Text(message)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(
                        workspaceStatus == .failed
                            ? Color(red: 1.00, green: 0.63, blue: 0.34)
                            : secondaryTextColor
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
            }
        }
        .padding(28)
        .background(
            cardFillColor,
            in: RoundedRectangle(cornerRadius: 30, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(cardStrokeColor, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: .black.opacity(0.30), radius: 28, x: 42, y: 32)
        .shadow(color: .black.opacity(0.18), radius: 10, x: 14, y: 12)
    }

    private var playerBar: some View {
        HStack(spacing: 14) {
            Button {
                preview.toggle()
            } label: {
                Image(systemName: preview.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(PlainButtonStyle())

            Slider(
                value: $preview.currentTime,
                in: 0...max(preview.duration, 0.01),
                onEditingChanged: { editing in
                    editing ? preview.beginSeeking() : preview.endSeeking()
                }
            )
            .controlSize(.small)

            Text("\(time(preview.currentTime)) / \(time(preview.duration))")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .foregroundStyle(secondaryTextColor)
                .frame(width: 88, alignment: .trailing)
        }
        .foregroundStyle(primaryTextColor)
    }

    private var actionBar: some View {
        HStack(spacing: 26) {
            Button {
                saveAudio()
            } label: {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 19, weight: .semibold))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(IconButtonStyle())
            .disabled(generatedAudioURL == nil || isGenerating)
            .help("保存配音")

            Button {
                if let generatedAudioURL {
                    preview.stop()
                    onUseForVideo(generatedAudioURL)
                } else {
                    generate()
                }
            } label: {
                HStack(spacing: 9) {
                    if isGenerating {
                        ProgressView()
                            .controlSize(.small)
                            .scaleEffect(0.75)
                    } else {
                        Image(systemName: generatedAudioURL == nil ? "waveform" : "film")
                    }
                    Text(primaryButtonTitle)
                }
                .frame(width: 238)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(
                text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    || isGenerating
                    || serviceManager.state != .ready
            )
            .keyboardShortcut(.defaultAction)

            Button {
                generate()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 19, weight: .semibold))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(IconButtonStyle())
            .disabled(generatedAudioURL == nil || isGenerating)
            .help("重新生成")
        }
        .frame(height: 94)
    }

    private var limitedText: Binding<String> {
        Binding(
            get: { text },
            set: { text = String($0.prefix(characterLimit)) }
        )
    }

    private var isGenerating: Bool {
        workspaceStatus == .generating
    }

    private var primaryButtonTitle: String {
        if isGenerating { return "正在生成" }
        return generatedAudioURL == nil ? "生成配音" : "用于转视频"
    }

    private func generate() {
        let content = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }

        generationTask?.cancel()
        preview.stop()
        generatedAudioURL = nil
        workspaceStatus = .generating
        progress = 0
        isPreparingModel = false
        message = "正在检查本地模型"

        generationTask = Task {
            do {
                if serviceManager.state != .ready {
                    await serviceManager.start()
                }
                guard serviceManager.state == .ready else {
                    throw AIServiceManagerError.launchFailed("服务尚未就绪")
                }

                try await ensureModelReady()
                let submitted = try await serviceManager.client.synthesize(
                    text: content
                )
                isPreparingModel = false
                var job = submitted
                while !Task.isCancelled {
                    job = try await serviceManager.client.job(id: submitted.id)
                    progress = job.progress
                    if job.status == .queued {
                        message = "任务正在排队"
                    } else if job.progress <= 0.05 {
                        message = "正在加载本地模型"
                    } else {
                        let completed = min(
                            job.segmentCount,
                            max(
                                1,
                                Int(
                                    (
                                        (job.progress - 0.05)
                                            / 0.90
                                            * Double(job.segmentCount)
                                    ).rounded()
                                )
                            )
                        )
                        message = "正在生成第 \(completed) / \(job.segmentCount) 段"
                    }

                    if job.status == .succeeded {
                        let audio = try await serviceManager.client.downloadAudio(
                            jobID: job.id
                        )
                        try preview.load(url: audio)
                        generatedAudioURL = audio
                        workspaceStatus = .ready
                        progress = 1
                        message = "配音已生成，可以试听、保存或直接转视频"
                        return
                    }
                    if job.status == .failed {
                        throw AIServiceClientError.jobFailed(
                            job.error ?? "未知错误"
                        )
                    }
                    try await Task.sleep(nanoseconds: 700_000_000)
                }
            } catch is CancellationError {
                return
            } catch {
                isPreparingModel = false
                workspaceStatus = .failed
                message = error.localizedDescription
            }
        }
    }

    private func ensureModelReady() async throws {
        var status = try await serviceManager.client.modelStatus()
        if status.status == .missing || status.status == .failed {
            status = try await serviceManager.client.prepareModel()
        }

        while status.status != .ready {
            try Task.checkCancellation()
            if status.status == .failed {
                throw AIServiceClientError.jobFailed(status.message)
            }
            isPreparingModel = true
            message = status.message
            try await Task.sleep(nanoseconds: 800_000_000)
            status = try await serviceManager.client.modelStatus()
        }

        isPreparingModel = false
        message = "正在创建配音任务"
    }

    private func saveAudio() {
        guard let generatedAudioURL else { return }
        let panel = NSSavePanel()
        panel.title = "保存 AI 配音"
        panel.prompt = "保存"
        panel.allowedContentTypes = [.wav]
        panel.nameFieldStringValue = "AI配音-\(timestamp()).wav"
        if panel.runModal() == .OK, let destination = panel.url {
            do {
                try? FileManager.default.removeItem(at: destination)
                try FileManager.default.copyItem(
                    at: generatedAudioURL,
                    to: destination
                )
                message = "已保存到 \(destination.path)"
            } catch {
                workspaceStatus = .failed
                message = "保存失败：\(error.localizedDescription)"
            }
        }
    }

    private func time(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite else { return "0:00" }
        return String(format: "%d:%02d", Int(seconds) / 60, Int(seconds) % 60)
    }

    private func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: Date())
    }
}
