# Voice2Video / 配音转视频

**把 AI 配音 / 音频文件变成纯色 MP4，方便导入剪映 / Jianying / CapCut 继续剪辑或分离音频。**

Voice2Video 是一个原生 macOS 小工具，专门解决短视频创作者的一个真实痛点：AI 配音、TTS、旁白工具通常导出的是音频文件，但剪映 / Jianying / CapCut 的一些创作流程更适合先导入视频素材。这个 App 会把音频封装成纯色背景 MP4，你可以把它导入剪映继续剪辑，或者在剪映里分离音频，把配音放到音乐/音频轨道上。

它适合做抖音、视频号、小红书、B 站短视频的创作者，也适合 AI 配音、课程口播、播客切片、小说推文、带货素材等需要快速把音频送进视频剪辑流程的人。

![配音转视频界面](./docs/assets/app-window-orange.png)

## 下载

普通用户请到 [Release 页面](https://github.com/2019631968-afk/Voice2Video/releases/tag/v1.0.0) 下载 **`Voice2Video-v1.0.0-macOS.zip`**。

不要下载 GitHub 自动生成的 **Source code** zip/tar 文件；那是源码包，不是安装包。

如果 macOS 第一次提示无法验证开发者，请右键点击 `配音转视频.app`，选择 **打开**。

如果你使用 Codex、Claude Code、Cursor Agent，也可以让 Agent 按照本教程帮你完成下载、安装和验证。

## 一句话

**把配音音频变成视频素材，让剪映 / Jianying / CapCut 工作流更顺。**

## 适合谁

- 做抖音、视频号、小红书、B 站短视频的创作者。
- 使用 AI 配音、TTS、旁白生成工具的人。
- 想把配音快速导入剪映 / Jianying / CapCut 的人。
- 做课程、口播、播客切片、小说推文、带货素材的人。
- 不需要画面，只需要把音频顺利送进视频剪辑流程的人。

## 核心功能

- 拖拽导入音频。
- 生成纯色背景 MP4。
- 支持竖屏、横屏、方形等主流比例。
- 可选择保存路径。
- 可选择背景颜色，包括黑底、白底和彩色背景。
- 颜色选择器支持实时预览、Dock 式放大和轻音效反馈。
- 本地运行，不上传你的音频。

## 使用方式

1. 下载 `Voice2Video-v1.0.0-macOS.zip`，不要下载 Source code。
2. 解压并打开 `配音转视频.app`。
3. 拖入配音音频，或点击选择文件。
4. 选择比例、保存位置和背景颜色。
5. 点击 **生成视频**。
6. 把生成的 MP4 导入剪映 / Jianying / CapCut。
7. 继续剪辑，或在剪映里分离音频，把音频放到你需要的轨道上。

支持格式：

- MP3
- WAV
- M4A
- AAC
- FLAC
- AIFF

## 截图

![桌面效果](./docs/assets/app-window-desktop.png)

![颜色选择器](./docs/assets/color-palette.png)

![图标](./docs/assets/app-icon.png)

## 为什么开源

这是一个小工具，但它解决的是创作者每天都会遇到的摩擦点。开源之后，更多人可以：

- 直接使用。
- 学习 SwiftUI macOS 小工具开发。
- 改成自己的工作流工具。
- 一起完善批量转换、波形视频、模板等功能。

## 本地构建

需要：

- macOS 13 或以上
- Xcode Command Line Tools
- Python 3
- Pillow

构建：

```bash
./App/Scripts/build_app.sh
```

输出位置：

```text
dist/配音转视频.app
```

## 后续计划

- 批量转换多个音频。
- 增加波形视频模板。
- 增加更多视觉背景。
- 增加快捷键。
- 增加导出历史。

## 开源协议

MIT License。

## 说明

CapCut、剪映及相关名称归其各自所有者所有。本项目是独立开源工具，不隶属于 CapCut、剪映或字节跳动。
