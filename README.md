# AI Companion Beta
[简体中文](README.zh-CN.md)


<p align="center">
  <sub>Apple silicon</sub><br><br>
  <a href="https://github.com/dejidexiaoshoudian/ai-companion-beta/releases/latest/download/AI.Companion.Beta.macos.apple-silicon.dmg">
    <img src="https://img.shields.io/github/v/release/dejidexiaoshoudian/ai-companion-beta?style=for-the-badge&label=Download%20for%20macOS&color=2ea44f&logo=apple&logoColor=white" width="420" alt="Download for macOS apple silicon">
  </a>
</p>





A local-first AI roleplay companion for macOS. Everything — the model, your characters, your chats — stays on your own machine. No account, no cloud, no API keys.

> **Status: beta.** This is an early build meant for testing and feedback, not a finished product. Expect crashes and rough edges.

## Download

**[Download the latest beta](https://github.com/dejidexiaoshoudian/ai-companion-beta/releases/latest)**

Open the `.dmg` and drag `AI Companion Beta.app` into your Applications folder.

The app is signed with a development certificate, so macOS checks it once on first launch. Right-click the app, choose **Open**, and confirm.

## Requirements

- macOS 26 or later
- Apple Silicon (M-series). Intel Macs are not supported
- About 1.5 GB of free disk space

## Model

The app ships with **Qwen2.5-1.5B-Instruct-4bit** (MLX) inside the bundle. No download, no setup — install and launch.

If you want stronger character consistency, the larger 7B model is supported. Download **Qwen2.5-7B-Instruct-4bit** (MLX format) and place the folder at:

`~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit`

Lookup order: a custom path, then a 1.5B in your user folder, then the 7B, then the bundled 1.5B. Each folder must contain `model.safetensors`.

## Features

- 14 interface languages: English, 简体中文, 日本語, 한국어, Español, Français, Deutsch, Русский, Português, Italiano, हिन्दी, ไทย, Tiếng Việt, Türkçe
- The model replies in whatever language the interface is set to
- Character cards with your own name, persona and temperature
- Fully offline inference through MLX on Apple Silicon

## Build from source

1. Clone this repository
2. Open `AICompanionLite.xcodeproj` in Xcode
3. Select the `AICompanionLite` scheme and press Run
4. Source code only. Model weights are added to the bundle at packaging time — grab the release above for a working app.


The Python runtime needed for local inference is embedded in the app bundle.

## How this was built

This app is AI-generated software. The code, UI and documentation were produced and iterated with AI coding assistants, then reviewed, built and tested on real hardware by the author. It is as much an experiment in AI-built software as it is a roleplay app — expect the rough edges that implies.

## Feedback

Questions, bugs, anything at all: open an issue, or email [hrtt494908082026@outlook.com](mailto:hrtt494908082026@outlook.com).

## License

MIT



