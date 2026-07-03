import SwiftUI
import AppKit
import UniformTypeIdentifiers
import AVFoundation

#if !TESTING
@main
struct AudioSeparatorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 780, minHeight: 560)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
#endif

final class AppDelegate: NSObject, NSApplicationDelegate {
    static var pendingAudioURL: URL?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func application(_ sender: NSApplication, openFile filename: String) -> Bool {
        let url = URL(fileURLWithPath: filename)
        Self.pendingAudioURL = url
        NotificationCenter.default.post(name: .audioFileOpened, object: url)
        return true
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        guard let filename = filenames.first else { return }
        _ = application(sender, openFile: filename)
        sender.reply(toOpenOrPrint: .success)
    }
}

extension Notification.Name {
    static let audioFileOpened = Notification.Name("AudioFileOpened")
}

enum JobState: Equatable {
    case idle
    case ready
    case processing
    case success(URL)
    case failed(String)

    var label: String {
        switch self {
        case .idle: return "等待音频"
        case .ready: return "已就绪"
        case .processing: return "生成中"
        case .success: return "生成完成"
        case .failed: return "生成失败"
        }
    }
}

enum VideoSizeOption: String, CaseIterable, Identifiable {
    case ratio9x16
    case ratio16x9
    case ratio1x1
    case ratio4x5
    case ratio5x4
    case ratio3x4
    case ratio4x3
    case ratio2x3
    case ratio3x2
    case ratio21x9

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ratio9x16: return "9:16"
        case .ratio16x9: return "16:9"
        case .ratio1x1: return "1:1"
        case .ratio4x5: return "4:5"
        case .ratio5x4: return "5:4"
        case .ratio3x4: return "3:4"
        case .ratio4x3: return "4:3"
        case .ratio2x3: return "2:3"
        case .ratio3x2: return "3:2"
        case .ratio21x9: return "21:9"
        }
    }

    var subtitle: String {
        switch self {
        case .ratio9x16: return "竖屏"
        case .ratio16x9: return "横屏"
        case .ratio1x1: return "方形"
        case .ratio4x5: return "小红书"
        case .ratio5x4: return "横向卡片"
        case .ratio3x4: return "竖向照片"
        case .ratio4x3: return "经典横屏"
        case .ratio2x3: return "海报竖版"
        case .ratio3x2: return "照片横版"
        case .ratio21x9: return "电影宽屏"
        }
    }

    var width: Int {
        switch self {
        case .ratio9x16: return 1080
        case .ratio16x9: return 1920
        case .ratio1x1: return 1080
        case .ratio4x5: return 1080
        case .ratio5x4: return 1350
        case .ratio3x4: return 1080
        case .ratio4x3: return 1440
        case .ratio2x3: return 1080
        case .ratio3x2: return 1620
        case .ratio21x9: return 1920
        }
    }

    var height: Int {
        switch self {
        case .ratio9x16: return 1920
        case .ratio16x9: return 1080
        case .ratio1x1: return 1080
        case .ratio4x5: return 1350
        case .ratio5x4: return 1080
        case .ratio3x4: return 1440
        case .ratio4x3: return 1080
        case .ratio2x3: return 1620
        case .ratio3x2: return 1080
        case .ratio21x9: return 824
        }
    }

    var icon: String {
        switch self {
        case .ratio9x16, .ratio3x4, .ratio2x3: return "rectangle.portrait"
        case .ratio1x1: return "square"
        default: return "rectangle"
        }
    }
}

enum VideoBackgroundOption: String, CaseIterable, Identifiable {
    case obsidian
    case coolBlue
    case digitalBlue
    case jade
    case wasabi
    case banana
    case persimmon
    case tangerine
    case blush
    case lavender
    case plumNoir
    case cloud

    var id: String { rawValue }

    var title: String {
        switch self {
        case .obsidian: return "黑曜"
        case .coolBlue: return "清凉蓝"
        case .digitalBlue: return "数码蓝"
        case .jade: return "玉绿"
        case .wasabi: return "山葵绿"
        case .banana: return "香蕉黄"
        case .persimmon: return "柿子橙"
        case .tangerine: return "橘橙"
        case .blush: return "柔粉"
        case .lavender: return "薰衣草"
        case .plumNoir: return "梅紫"
        case .cloud: return "云白"
        }
    }

    var subtitle: String {
        switch self {
        case .obsidian: return "纯黑高级感"
        case .coolBlue: return "冷静明亮"
        case .digitalBlue: return "现代醒目"
        case .jade: return "清爽平衡"
        case .wasabi: return "活力绿色"
        case .banana: return "阳光明快"
        case .persimmon: return "积极橙红"
        case .tangerine: return "温暖有劲"
        case .blush: return "轻甜柔和"
        case .lavender: return "轻快浪漫"
        case .plumNoir: return "深色质感"
        case .cloud: return "干净浅色"
        }
    }

    var rgb: (red: UInt8, green: UInt8, blue: UInt8) {
        switch self {
        case .obsidian: return (0, 0, 0)
        case .coolBlue: return (86, 156, 255)
        case .digitalBlue: return (0, 122, 255)
        case .jade: return (0, 168, 132)
        case .wasabi: return (178, 216, 75)
        case .banana: return (255, 220, 64)
        case .persimmon: return (255, 91, 62)
        case .tangerine: return (255, 149, 0)
        case .blush: return (255, 126, 182)
        case .lavender: return (190, 150, 255)
        case .plumNoir: return (75, 36, 88)
        case .cloud: return (242, 239, 232)
        }
    }

    var swatch: Color {
        let value = rgb
        return Color(
            red: Double(value.red) / 255,
            green: Double(value.green) / 255,
            blue: Double(value.blue) / 255
        )
    }
}

struct ContentView: View {
    @StateObject private var aiServiceManager = AIServiceManager()
    @State private var appMode: AppMode = .video
    @State private var aiWorkspaceStatus: AIWorkspaceStatus = .idle
    @State private var selectedAudioURL: URL?
    @State private var state: JobState = .idle
    @State private var isTargeted = false
    @State private var selectedSize: VideoSizeOption = AppSettings.loadSize()
    @State private var selectedBackground: VideoBackgroundOption = AppSettings.loadBackground()
    @State private var hoveredBackground: VideoBackgroundOption?
    @State private var paletteHoverPoint: CGPoint?
    @State private var lastHoverSoundBackground: VideoBackgroundOption?
    @State private var outputDirectoryURL: URL = AppSettings.loadOutputDirectory()
    @State private var isBackgroundPalettePresented = false
    @State private var isSizePalettePresented = false

    private let supportedExtensions = ["mp3", "wav", "m4a", "aac", "flac", "aiff"]
    private let paletteColumnCount = 5
    private let paletteCellSize: CGFloat = 42
    private let paletteDotSize: CGFloat = 30
    private let paletteCellSpacing: CGFloat = 14
    private let palettePadding: CGFloat = 18
    private let paletteInfluenceRadius: CGFloat = 78
    private let contentMaxWidth: CGFloat = 1080

    var body: some View {
        ZStack {
            background
            .ignoresSafeArea()

            contentContainer
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if let url = AppDelegate.pendingAudioURL {
                setAudio(url)
                AppDelegate.pendingAudioURL = nil
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .audioFileOpened)) { notification in
            guard let url = notification.object as? URL else { return }
            setAudio(url)
        }
        .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
            appMode == .video ? handleDrop(providers) : false
        }
        .onChange(of: appMode) { mode in
            guard mode == .voice else { return }
            Task {
                await aiServiceManager.start()
            }
        }
        .onDisappear {
            aiServiceManager.stop()
        }
        .animation(.easeOut(duration: 0.08), value: activeBackground)
    }

    private var contentContainer: some View {
        GeometryReader { proxy in
            let horizontalPadding: CGFloat = proxy.size.width < 920 ? 38 : 56
            let titleSafetyInset: CGFloat = proxy.size.width < 920 ? 54 : 0
            let verticalSafety: CGFloat = proxy.size.width < 920 ? 34 : 24

            VStack {
                Spacer(minLength: verticalSafety)

                VStack(spacing: 22) {
                    header(titleSafetyInset: titleSafetyInset)
                    mainPanel
                }
                .frame(maxWidth: contentMaxWidth)
                .frame(maxWidth: .infinity)

                Spacer(minLength: verticalSafety)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, 28)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var background: some View {
        ZStack {
            activeBackground.swatch
            LinearGradient(
                colors: backgroundOverlayColors,
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var backgroundOverlayColors: [Color] {
        switch activeBackground {
        case .obsidian:
            return [.clear, .black.opacity(0.08)]
        case .cloud:
            return [.white.opacity(0.18), .black.opacity(0.10)]
        default:
            return [.white.opacity(0.08), .black.opacity(0.20)]
        }
    }

    private var activeBackground: VideoBackgroundOption {
        hoveredBackground ?? selectedBackground
    }

    private var isLightCanvas: Bool {
        activeBackground == .cloud || activeBackground == .banana || activeBackground == .wasabi
    }

    private var primaryTextColor: Color {
        isLightCanvas ? .black.opacity(0.82) : .white.opacity(0.94)
    }

    private var secondaryTextColor: Color {
        isLightCanvas ? .black.opacity(0.48) : .white.opacity(0.48)
    }

    private var cardFillColor: Color {
        switch activeBackground {
        case .obsidian:
            return .black.opacity(0.88)
        case .cloud:
            return .white.opacity(0.88)
        default:
            return activeBackground.swatch.opacity(0.74)
        }
    }

    private var cardStrokeColor: Color {
        isLightCanvas ? .black.opacity(isTargeted ? 0.22 : 0.10) : .white.opacity(isTargeted ? 0.38 : 0.15)
    }

    private func header(titleSafetyInset: CGFloat) -> some View {
        ZStack {
            HStack(alignment: .center) {
                HStack(spacing: 13) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 46, height: 46)
                        .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        .shadow(color: .black.opacity(0.28), radius: 14, x: 0, y: 8)

                    Text("配音转视频")
                        .font(.system(size: 26, weight: .semibold, design: .rounded))
                        .foregroundStyle(primaryTextColor)
                }
                .padding(.leading, titleSafetyInset)

                Spacer()

                HStack(spacing: 8) {
                    backgroundPaletteButton

                    HStack(spacing: 8) {
                        Circle()
                            .fill(headerStatusColor)
                            .frame(width: 8, height: 8)
                        Text(headerStatusLabel)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(primaryTextColor.opacity(0.78))
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background((isLightCanvas ? Color.black.opacity(0.055) : Color.white.opacity(0.075)), in: Capsule())
                    .overlay {
                        Capsule().strokeBorder((isLightCanvas ? Color.black.opacity(0.08) : Color.white.opacity(0.10)), lineWidth: 1)
                            .allowsHitTesting(false)
                    }
                }
            }

            modePicker
        }
        .frame(height: 46)
    }

    private var modePicker: some View {
        HStack(spacing: 3) {
            ForEach(AppMode.allCases) { mode in
                Button {
                    appMode = mode
                } label: {
                    Text(mode.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(
                            appMode == mode
                                ? primaryTextColor
                                : secondaryTextColor.opacity(0.88)
                        )
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background {
                            if appMode == mode {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(
                                        isLightCanvas
                                            ? Color.black.opacity(0.10)
                                            : Color.white.opacity(0.15)
                                    )
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .strokeBorder(
                                                isLightCanvas
                                                    ? Color.black.opacity(0.08)
                                                    : Color.white.opacity(0.13),
                                                lineWidth: 1
                                            )
                                    }
                                    .shadow(
                                        color: .black.opacity(0.10),
                                        radius: 5,
                                        x: 2,
                                        y: 3
                                    )
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .frame(width: 210, height: 36)
        .background(
            isLightCanvas
                ? Color.black.opacity(0.045)
                : Color.white.opacity(0.065),
            in: RoundedRectangle(cornerRadius: 11, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(
                    isLightCanvas
                        ? Color.black.opacity(0.07)
                        : Color.white.opacity(0.09),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
        }
        .disabled(state == .processing || aiWorkspaceStatus == .generating)
        .animation(
            .interactiveSpring(response: 0.22, dampingFraction: 0.86),
            value: appMode
        )
    }

    private var backgroundPaletteButton: some View {
        Button {
            isBackgroundPalettePresented.toggle()
        } label: {
            ZStack {
                Circle()
                    .fill(activeBackground.swatch)
                    .frame(width: 18, height: 18)
                    .overlay {
                        Circle().strokeBorder(.white.opacity(0.50), lineWidth: 1.2)
                    }

                Circle()
                    .trim(from: 0, to: 0.28)
                    .stroke(.white.opacity(0.78), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                    .frame(width: 27, height: 27)
                    .rotationEffect(.degrees(-28))
            }
            .frame(width: 44, height: 36)
            .background(.white.opacity(0.075), in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                    .allowsHitTesting(false)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(state == .processing)
        .popover(isPresented: $isBackgroundPalettePresented, arrowEdge: .top) {
            backgroundPalette
        }
    }

    private var backgroundPalette: some View {
        VStack(alignment: .leading, spacing: paletteCellSpacing) {
            ForEach(0..<paletteRowCount, id: \.self) { row in
                HStack(spacing: paletteCellSpacing) {
                    ForEach(0..<paletteColumnCount, id: \.self) { column in
                        let index = row * paletteColumnCount + column
                        if index < VideoBackgroundOption.allCases.count {
                            backgroundSwatchButton(VideoBackgroundOption.allCases[index])
                        } else {
                            Color.clear
                                .frame(width: paletteCellSize, height: paletteCellSize)
                        }
                    }
                }
            }
        }
        .padding(palettePadding)
        .background(.ultraThinMaterial)
        .coordinateSpace(name: "backgroundPaletteSpace")
        .onContinuousHover(coordinateSpace: .named("backgroundPaletteSpace")) { phase in
            switch phase {
            case .active(let location):
                updatePaletteHover(at: location)
            case .ended:
                paletteHoverPoint = nil
                hoveredBackground = nil
                lastHoverSoundBackground = nil
            }
        }
        .onDisappear {
            paletteHoverPoint = nil
            hoveredBackground = nil
            lastHoverSoundBackground = nil
        }
    }

    private func backgroundSwatchButton(_ option: VideoBackgroundOption) -> some View {
        let isSelected = selectedBackground == option
        let scale = paletteScale(for: option)
        let isInfluenced = scale > 1.02
        let lift = paletteLift(for: scale)

        return Button {
            selectedBackground = option
            paletteHoverPoint = nil
            hoveredBackground = nil
            lastHoverSoundBackground = nil
            AppSettings.saveBackground(option)
            playPaletteConfirmSound()
            isBackgroundPalettePresented = false
        } label: {
            Circle()
                .fill(option.swatch)
                .frame(width: paletteDotSize, height: paletteDotSize)
                .scaleEffect(scale, anchor: .bottom)
                .offset(y: -lift)
                .overlay {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    .white.opacity(isInfluenced ? 0.24 : 0.12),
                                    .clear,
                                    .black.opacity(isInfluenced ? 0.10 : 0.06)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .allowsHitTesting(false)
                }
                .overlay {
                    if isSelected {
                        Circle()
                            .fill(isLightOption(option) ? .black.opacity(0.62) : .white.opacity(0.76))
                            .frame(width: 6, height: 6)
                            .allowsHitTesting(false)
                    }
                }
                .frame(width: paletteCellSize, height: paletteCellSize)
                .shadow(color: option.swatch.opacity(isInfluenced ? 0.24 : 0.10), radius: isInfluenced ? 10 : 5, x: 4, y: 5)
                .shadow(color: .black.opacity(isInfluenced ? 0.28 : 0.16), radius: isInfluenced ? 12 : 7, x: isInfluenced ? 8 : 3, y: isInfluenced ? 10 : 4)
                .animation(.interactiveSpring(response: 0.16, dampingFraction: 0.74, blendDuration: 0.04), value: scale)
        }
        .buttonStyle(PlainButtonStyle())
        .zIndex(scale)
    }

    private var paletteRowCount: Int {
        Int(ceil(Double(VideoBackgroundOption.allCases.count) / Double(paletteColumnCount)))
    }

    private func updatePaletteHover(at location: CGPoint) {
        paletteHoverPoint = location
        guard let nearest = nearestBackground(to: location) else {
            hoveredBackground = nil
            return
        }

        if hoveredBackground != nearest {
            hoveredBackground = nearest
            playPaletteHoverSound(for: nearest)
        }
    }

    private func nearestBackground(to location: CGPoint) -> VideoBackgroundOption? {
        var nearestOption: VideoBackgroundOption?
        var nearestDistance = CGFloat.greatestFiniteMagnitude

        for option in VideoBackgroundOption.allCases {
            let center = paletteCenter(for: option)
            let distance = hypot(location.x - center.x, location.y - center.y)
            if distance < nearestDistance {
                nearestDistance = distance
                nearestOption = option
            }
        }

        return nearestOption
    }

    private func paletteScale(for option: VideoBackgroundOption) -> CGFloat {
        guard let point = paletteHoverPoint else { return 1 }

        let center = paletteCenter(for: option)
        let distance = hypot(point.x - center.x, point.y - center.y)
        let proximity = max(0, 1 - distance / paletteInfluenceRadius)
        let smooth = proximity * proximity * (3 - 2 * proximity)
        return 1 + 0.24 * smooth
    }

    private func paletteLift(for scale: CGFloat) -> CGFloat {
        (scale - 1) * 18
    }

    private func isLightOption(_ option: VideoBackgroundOption) -> Bool {
        option == .cloud || option == .banana || option == .wasabi
    }

    private func paletteCenter(for option: VideoBackgroundOption) -> CGPoint {
        guard let index = VideoBackgroundOption.allCases.firstIndex(of: option) else {
            return .zero
        }

        let row = index / paletteColumnCount
        let column = index % paletteColumnCount
        let step = paletteCellSize + paletteCellSpacing
        return CGPoint(
            x: palettePadding + CGFloat(column) * step + paletteCellSize / 2,
            y: palettePadding + CGFloat(row) * step + paletteCellSize / 2
        )
    }

    private var mainPanel: some View {
        Group {
            if appMode == .voice {
                AIVoicePanel(
                    serviceManager: aiServiceManager,
                    workspaceStatus: $aiWorkspaceStatus,
                    cardFillColor: cardFillColor,
                    cardStrokeColor: cardStrokeColor,
                    primaryTextColor: primaryTextColor,
                    secondaryTextColor: secondaryTextColor
                ) { audioURL in
                    setAudio(audioURL)
                    appMode = .video
                }
            } else {
                VStack(spacing: 18) {
                    dropZone
                        .frame(maxWidth: .infinity)
                        .frame(height: 410)

                    actionBar
                }
            }
        }
        .frame(maxWidth: contentMaxWidth)
        .frame(maxWidth: .infinity)
    }

    private var headerStatusLabel: String {
        appMode == .voice ? aiWorkspaceStatus.label : state.label
    }

    private var headerStatusColor: Color {
        appMode == .voice ? aiWorkspaceStatus.color : statusColor
    }

    private var actionBar: some View {
        HStack(spacing: 26) {
            outputFolderPicker

            Button {
                generateVideo()
            } label: {
                HStack(spacing: 9) {
                    if state == .processing {
                        ProgressView()
                            .controlSize(.small)
                            .scaleEffect(0.75)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text(state == .processing ? "正在生成" : "生成视频")
                }
                .frame(width: 238)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(selectedAudioURL == nil || state == .processing)
            .keyboardShortcut(.defaultAction)

            sizePicker
        }
        .frame(height: 94)
    }

    private var sizePicker: some View {
        Button {
            isSizePalettePresented.toggle()
        } label: {
            Image(systemName: selectedSize.icon)
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 32, height: 32)
        }
        .buttonStyle(IconButtonStyle())
        .disabled(state == .processing)
        .popover(isPresented: $isSizePalettePresented, arrowEdge: .trailing) {
            sizePalette
        }
    }

    private var sizePalette: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(VideoSizeOption.allCases) { option in
                Button {
                    selectedSize = option
                    AppSettings.saveSize(option)
                    isSizePalettePresented = false
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: option.icon)
                            .font(.system(size: 13, weight: .semibold))
                            .frame(width: 18)
                        Text(option.title)
                            .font(.system(size: 13, weight: .semibold))
                        Text(option.subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if selectedSize == option {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                        }
                    }
                    .frame(width: 178, height: 28)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(12)
        .background(.ultraThinMaterial)
    }

    private var outputFolderPicker: some View {
        Button {
            chooseOutputDirectory()
        } label: {
            Image(systemName: "folder")
                .font(.system(size: 19, weight: .semibold))
                .frame(width: 32, height: 32)
        }
        .buttonStyle(IconButtonStyle())
        .disabled(state == .processing)
    }

    private func settingMenuLabel(icon: String, title: String, value: String, swatch: Color? = nil) -> some View {
        HStack(spacing: 10) {
            ZStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.78))

                if let swatch {
                    Circle()
                        .fill(swatch)
                        .frame(width: 9, height: 9)
                        .overlay {
                            Circle().strokeBorder(.white.opacity(0.35), lineWidth: 0.8)
                        }
                        .offset(x: 10, y: 10)
                }
            }
            .frame(width: 28, height: 28)
            .background(.white.opacity(0.075), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.42))
                Text(value)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            Image(systemName: title == "保存到" ? "ellipsis" : "chevron.up.chevron.down")
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.white.opacity(0.38))
        }
        .padding(.horizontal, 11)
        .frame(height: 46)
        .frame(width: title == "尺寸" ? 154 : 198)
        .background(.black.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.075), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var dropZone: some View {
        Button {
            chooseAudio()
        } label: {
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(.black.opacity(0.20))
                        .frame(width: 96, height: 96)
                        .overlay {
                            Circle()
                                .strokeBorder(.white.opacity(0.10), lineWidth: 1)
                                .allowsHitTesting(false)
                        }

                    Image(systemName: selectedAudioURL == nil ? "plus" : "checkmark")
                        .font(.system(size: 34, weight: .medium))
                        .foregroundStyle(primaryTextColor.opacity(0.88))
                }

                VStack(spacing: 7) {
                    Text(selectedAudioURL == nil ? "拖入配音音频" : selectedAudioURL!.lastPathComponent)
                        .font(.system(size: 30, weight: .semibold, design: .rounded))
                        .foregroundStyle(primaryTextColor)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .frame(maxWidth: 560)

                    Text(selectedAudioURL == nil ? "或点击选择文件" : "已准备生成视频素材")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(secondaryTextColor)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(state == .processing)
        .keyboardShortcut("o", modifiers: [.command])
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(cardFillColor, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(isLightCanvas ? .black.opacity(isTargeted ? 0.030 : 0.010) : .white.opacity(isTargeted ? 0.080 : 0.030))
                .allowsHitTesting(false)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .strokeBorder(cardStrokeColor, lineWidth: 1)
                .allowsHitTesting(false)
        }
        .shadow(color: activeBackground == .obsidian ? .clear : activeBackground.swatch.opacity(0.10), radius: 16, x: 28, y: 22)
        .shadow(color: .black.opacity(isLightCanvas ? 0.18 : 0.34), radius: 28, x: 42, y: 32)
        .shadow(color: .black.opacity(isLightCanvas ? 0.12 : 0.20), radius: 10, x: 14, y: 12)
        .animation(.easeOut(duration: 0.18), value: isTargeted)
        .animation(.easeOut(duration: 0.20), value: selectedBackground)
        .onDrop(of: [.fileURL], isTargeted: $isTargeted) { providers in
            handleDrop(providers)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(statusColor)
                .frame(width: 28, height: 28)
                .background(.white.opacity(0.07), in: Circle())

            Text(statusText)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.58))
                .lineLimit(2)

            Spacer()

            Text("\(selectedSize.subtitle) · \(selectedBackground.title) · 保存到 \(outputDirectoryURL.lastPathComponent)")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(0.36))
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .background(.white.opacity(0.052), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var statusPanel: some View {
        HStack(spacing: 14) {
            Image(systemName: statusIcon)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(statusColor)
                .frame(width: 26)

            Text(statusText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.68))
                    .lineLimit(2)

            Spacer()
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var statusIcon: String {
        switch state {
        case .idle: return "plus.circle"
        case .ready: return "checkmark.circle"
        case .processing: return "clock.arrow.circlepath"
        case .success: return "checkmark.seal.fill"
        case .failed: return "exclamationmark.triangle.fill"
        }
    }

    private var statusColor: Color {
        switch state {
        case .success: return Color(red: 0.38, green: 0.86, blue: 0.54)
        case .failed: return Color(red: 1.00, green: 0.63, blue: 0.34)
        case .processing: return Color(red: 0.62, green: 0.78, blue: 1.00)
        default: return .white.opacity(0.66)
        }
    }

    private var statusText: String {
        switch state {
        case .idle:
            return "选择或拖入一段配音音频。生成后导入剪映，再分离音频。"
        case .ready:
            return "音频已载入，可以生成纯色背景 MP4。"
        case .processing:
            return "正在封装视频，较长音频可能需要等一会儿。"
        case .success(let url):
            return "已保存：\(url.path)"
        case .failed(let message):
            return message
        }
    }

    private func playPaletteHoverSound(for option: VideoBackgroundOption) {
        guard lastHoverSoundBackground != option else { return }
        lastHoverSoundBackground = option
        PaletteSoundPlayer.shared.playHover()
    }

    private func playPaletteConfirmSound() {
        PaletteSoundPlayer.shared.playConfirm()
    }

    private func chooseAudio() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = [.audio, .mpeg4Audio, .mp3, .wav]
        if panel.runModal() == .OK, let url = panel.url {
            setAudio(url)
        }
    }

    private func chooseOutputDirectory() {
        let panel = NSOpenPanel()
        panel.title = "选择保存位置"
        panel.prompt = "选择"
        panel.message = "生成的视频会保存到这个文件夹。"
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.directoryURL = outputDirectoryURL
        if panel.runModal() == .OK, let url = panel.url {
            outputDirectoryURL = url
            AppSettings.saveOutputDirectory(url)
        }
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard
                let data = item as? Data,
                let url = URL(dataRepresentation: data, relativeTo: nil)
            else { return }
            DispatchQueue.main.async {
                setAudio(url)
            }
        }
        return true
    }

    private func setAudio(_ url: URL) {
        guard supportedExtensions.contains(url.pathExtension.lowercased()) else {
            state = .failed("这个文件格式暂不支持，请选择 MP3、WAV、M4A、AAC、FLAC 或 AIFF。")
            return
        }
        selectedAudioURL = url
        state = .ready
    }

    private func generateVideo() {
        guard let audioURL = selectedAudioURL else { return }
        let size = selectedSize
        let background = selectedBackground
        let outputDirectory = outputDirectoryURL
        state = .processing

        Task.detached {
            do {
                let output = try VideoGenerator.generate(from: audioURL, size: size, background: background, outputDirectory: outputDirectory)
                await MainActor.run {
                    state = .success(output)
                }
            } catch {
                await MainActor.run {
                    state = .failed(error.localizedDescription)
                }
            }
        }
    }
}

enum AppSettings {
    private static let backgroundKey = "selectedBackground"
    private static let sizeKey = "selectedSize"
    private static let outputDirectoryKey = "outputDirectory"

    static func loadBackground() -> VideoBackgroundOption {
        guard
            let rawValue = UserDefaults.standard.string(forKey: backgroundKey),
            let option = VideoBackgroundOption(rawValue: rawValue)
        else {
            return .obsidian
        }
        return option
    }

    static func saveBackground(_ option: VideoBackgroundOption) {
        UserDefaults.standard.set(option.rawValue, forKey: backgroundKey)
    }

    static func loadSize() -> VideoSizeOption {
        guard let rawValue = UserDefaults.standard.string(forKey: sizeKey) else {
            return .ratio9x16
        }
        if let option = VideoSizeOption(rawValue: rawValue) {
            return option
        }
        switch rawValue {
        case "portrait": return .ratio9x16
        case "landscape": return .ratio16x9
        case "square": return .ratio1x1
        default: return .ratio9x16
        }
    }

    static func saveSize(_ option: VideoSizeOption) {
        UserDefaults.standard.set(option.rawValue, forKey: sizeKey)
    }

    static func loadOutputDirectory() -> URL {
        guard let path = UserDefaults.standard.string(forKey: outputDirectoryKey), !path.isEmpty else {
            return VideoGenerator.defaultOutputDirectory
        }
        return URL(fileURLWithPath: path, isDirectory: true)
    }

    static func saveOutputDirectory(_ url: URL) {
        UserDefaults.standard.set(url.path, forKey: outputDirectoryKey)
    }
}

struct WaveformMark: Shape {
    func path(in rect: CGRect) -> Path {
        let bars: [CGFloat] = [0.25, 0.56, 0.86, 0.48, 0.72, 0.38, 0.62]
        let gap = rect.width / CGFloat(bars.count * 2 - 1)
        var path = Path()

        for index in bars.indices {
            let centerX = rect.minX + CGFloat(index * 2) * gap + gap / 2
            let height = rect.height * bars[index]
            path.move(to: CGPoint(x: centerX, y: rect.midY - height / 2))
            path.addLine(to: CGPoint(x: centerX, y: rect.midY + height / 2))
        }

        return path
    }
}

final class PaletteSoundPlayer {
    static let shared = PaletteSoundPlayer()

    private let hoverSound = NSSound(named: NSSound.Name("Tink"))
    private let confirmSound = NSSound(named: NSSound.Name("Pop"))

    private init() {
        hoverSound?.volume = 0.42
        confirmSound?.volume = 0.46
    }

    func playHover() {
        play(hoverSound)
    }

    func playConfirm() {
        play(confirmSound)
    }

    private func play(_ sound: NSSound?) {
        guard let sound else {
            NSSound.beep()
            return
        }

        sound.stop()
        sound.currentTime = 0
        sound.play()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .padding(.vertical, 13)
            .background(
                LinearGradient(
                    colors: configuration.isPressed
                        ? [Color.white.opacity(0.74), Color.white.opacity(0.64)]
                        : [Color.white.opacity(0.96), Color.white.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
            )
            .foregroundStyle(.black.opacity(0.88))
            .shadow(color: .black.opacity(configuration.isPressed ? 0.12 : 0.25), radius: 18, x: 0, y: 10)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .padding(.vertical, 11)
            .background(.white.opacity(configuration.isPressed ? 0.125 : 0.075), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .foregroundStyle(.white.opacity(0.82))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct IconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white.opacity(configuration.isPressed ? 0.62 : 0.84))
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

enum VideoGenerator {
    static let defaultOutputDirectory: URL = {
        let movies = FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Movies")
        return movies.appendingPathComponent("音频分离", isDirectory: true)
    }()

    static func generate(from audioURL: URL, size: VideoSizeOption, background: VideoBackgroundOption, outputDirectory: URL) throws -> URL {
        try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
        let base = audioURL.deletingPathExtension().lastPathComponent
        let outputURL = uniqueOutputURL(in: outputDirectory, baseName: "\(base)_\(size.width)x\(size.height)_\(background.title)背景视频")
        let tempVideoURL = outputDirectory.appendingPathComponent(".black-\(UUID().uuidString).mov")
        let asset = AVURLAsset(url: audioURL)
        let duration = asset.duration

        guard duration.seconds.isFinite, duration.seconds > 0 else {
            throw AppError.conversionFailed("无法读取音频时长，请换一个音频文件试试。")
        }

        try createBackgroundVideo(at: tempVideoURL, duration: duration, width: size.width, height: size.height, background: background)
        try exportMuxedVideo(videoURL: tempVideoURL, audioURL: audioURL, outputURL: outputURL, duration: duration)
        try? FileManager.default.removeItem(at: tempVideoURL)
        return outputURL
    }

    private static func createBackgroundVideo(at url: URL, duration: CMTime, width: Int, height: Int, background: VideoBackgroundOption) throws {
        try? FileManager.default.removeItem(at: url)

        let fps: Int32 = 30
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 2_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
            ]
        ]

        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        input.expectsMediaDataInRealTime = false

        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attributes)

        guard writer.canAdd(input) else {
            throw AppError.conversionFailed("系统暂时无法创建视频轨道。")
        }
        writer.add(input)

        guard writer.startWriting() else {
            throw AppError.conversionFailed(writer.error?.localizedDescription ?? "视频写入启动失败。")
        }
        writer.startSession(atSourceTime: .zero)

        let frameCount = max(1, Int(ceil(duration.seconds * Double(fps))))
        guard let buffer = makePixelBuffer(width: width, height: height, background: background) else {
            throw AppError.conversionFailed("无法创建背景画面。")
        }

        for frame in 0..<frameCount {
            while !input.isReadyForMoreMediaData {
                usleep(1_000)
            }
            let time = CMTime(value: CMTimeValue(frame), timescale: fps)
            if !adaptor.append(buffer, withPresentationTime: time) {
                throw AppError.conversionFailed(writer.error?.localizedDescription ?? "背景画面写入失败。")
            }
        }

        input.markAsFinished()
        let semaphore = DispatchSemaphore(value: 0)
        writer.finishWriting {
            semaphore.signal()
        }
        semaphore.wait()

        if writer.status != .completed {
            throw AppError.conversionFailed(writer.error?.localizedDescription ?? "背景视频生成失败。")
        }
    }

    private static func makePixelBuffer(width: Int, height: Int, background: VideoBackgroundOption) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        let attributes: [String: Any] = [
            kCVPixelBufferCGImageCompatibilityKey as String: true,
            kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
        ]
        CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32BGRA, attributes as CFDictionary, &buffer)
        guard let buffer else { return nil }

        CVPixelBufferLockBaseAddress(buffer, [])
        if let base = CVPixelBufferGetBaseAddress(buffer) {
            let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
            let color = background.rgb
            let pointer = base.assumingMemoryBound(to: UInt8.self)
            for y in 0..<height {
                let row = pointer.advanced(by: y * bytesPerRow)
                for x in 0..<width {
                    let pixel = row.advanced(by: x * 4)
                    pixel[0] = color.blue
                    pixel[1] = color.green
                    pixel[2] = color.red
                    pixel[3] = 255
                }
            }
        }
        CVPixelBufferUnlockBaseAddress(buffer, [])
        return buffer
    }

    private static func exportMuxedVideo(videoURL: URL, audioURL: URL, outputURL: URL, duration: CMTime) throws {
        try? FileManager.default.removeItem(at: outputURL)

        let composition = AVMutableComposition()
        let videoAsset = AVURLAsset(url: videoURL)
        let audioAsset = AVURLAsset(url: audioURL)
        let timeRange = CMTimeRange(start: .zero, duration: duration)

        guard
            let sourceVideoTrack = videoAsset.tracks(withMediaType: .video).first,
            let compositionVideoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)
        else {
            throw AppError.conversionFailed("无法创建视频轨道。")
        }
        try compositionVideoTrack.insertTimeRange(timeRange, of: sourceVideoTrack, at: .zero)

        guard
            let sourceAudioTrack = audioAsset.tracks(withMediaType: .audio).first,
            let compositionAudioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)
        else {
            throw AppError.conversionFailed("无法读取音频轨道。")
        }
        try compositionAudioTrack.insertTimeRange(timeRange, of: sourceAudioTrack, at: .zero)

        guard let exporter = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            throw AppError.conversionFailed("系统暂时无法导出 MP4。")
        }
        exporter.outputURL = outputURL
        exporter.outputFileType = .mp4
        exporter.shouldOptimizeForNetworkUse = true

        let semaphore = DispatchSemaphore(value: 0)
        exporter.exportAsynchronously {
            semaphore.signal()
        }
        semaphore.wait()

        if exporter.status != .completed {
            throw AppError.conversionFailed(exporter.error?.localizedDescription ?? "MP4 导出失败。")
        }
    }

    private static func uniqueOutputURL(in directory: URL, baseName: String) -> URL {
        var candidate = directory.appendingPathComponent("\(baseName).mp4")
        var index = 2
        while FileManager.default.fileExists(atPath: candidate.path) {
            candidate = directory.appendingPathComponent("\(baseName)_\(index).mp4")
            index += 1
        }
        return candidate
    }

}

enum AppError: LocalizedError {
    case conversionFailed(String)

    var errorDescription: String? {
        switch self {
        case .conversionFailed(let message):
            return message
        }
    }
}
