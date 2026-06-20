# Voice2Video

**Turn AI voiceovers into import-ready video assets for CapCut and Jianying workflows.**

[中文说明](./README.zh-CN.md)

Voice2Video is a tiny native macOS app for creators who work with voiceovers, AI narration, short videos, and editing apps that are easier to feed with video files than raw audio files.

Drop in an audio file. Pick a canvas. Export an MP4. Import it into your editor, detach the audio, and keep creating.

![Voice2Video app window](./docs/assets/app-window-orange.png)

## Why It Exists

Modern creators often generate narration with AI voice tools, podcast tools, or text-to-speech services. The output is usually an audio file. In some CapCut/Jianying workflows, getting that audio into the right track can be more annoying than it should be.

Voice2Video turns that audio into a clean solid-color video asset, so you can import it as video and then detach the audio inside your editor.

It is a small bridge for a very real creator workflow.

## Highlights

- **Audio to MP4**: Convert voiceover audio into a solid-color video.
- **Made for creators**: Useful for AI voiceovers, narration, podcast clips, course audio, and short-video production.
- **Drag and drop**: Drop audio directly into the app.
- **Creator ratios**: Export vertical, horizontal, square, and common social-video formats.
- **Color canvas**: Choose black, white, bright, or soft background colors.
- **Live color preview**: Hover over colors to preview the whole interface.
- **Dock-style palette**: Smooth magnifying color picker with lightweight sound feedback.
- **Local-first**: Runs on your Mac. No server upload.
- **Native SwiftUI**: Built as a small macOS app.

## Screenshots

![Desktop window](./docs/assets/app-window-desktop.png)

![Color palette](./docs/assets/color-palette.png)

![App icon](./docs/assets/app-icon.png)

## Common Use Cases

- Convert AI voiceover files into video assets before editing.
- Prepare narration for CapCut/Jianying projects.
- Create placeholder videos for podcast clips or spoken-word content.
- Move audio into video-first editing pipelines.
- Build short-video assets when the visual track is not important.
- Quickly generate black-background material for audio separation workflows.

## Quick Start

1. Download the latest release.
2. Open `配音转视频.app`.
3. Drag in an audio file, or click the drop area to choose one.
4. Choose a ratio, output folder, and background color.
5. Click **生成视频**.
6. Import the exported MP4 into your editor and detach/separate the audio.

Supported input formats:

- MP3
- WAV
- M4A
- AAC
- FLAC
- AIFF

## Build From Source

Requirements:

- macOS 13 or later
- Xcode Command Line Tools
- Python 3
- Pillow for icon generation

Build:

```bash
./App/Scripts/build_app.sh
```

The built app will be created in:

```text
dist/配音转视频.app
```

## Roadmap

- Batch conversion.
- More visual templates.
- Optional waveform video.
- Keyboard shortcuts.
- Export history.
- Universal app packaging.

## Name

The GitHub project is called **Voice2Video** for international discoverability.
The macOS app is called **配音转视频** for Chinese creator workflows.

## License

MIT License.

## Disclaimer

CapCut and Jianying are trademarks of their respective owners. This project is an independent open-source utility and is not affiliated with CapCut, Jianying, or ByteDance.
