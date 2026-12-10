# AI Companion Beta
> 中文：如果您看不懂下面的语言，请使用您的浏览器翻译。
> 日本語：下の言語が読めない場合は、ブラウザの翻訳機能をご利用ください。
> 한국어：아래 언어를 읽을 수 없다면 브라우저의 번역 기능을 사용해 주세요.
> Español：Si no entiendes el idioma de abajo, utiliza el traductor de tu navegador.
> Français：Si vous ne comprenez pas la langue ci-dessous, utilisez le traducteur de votre navigateur.
> Deutsch：Wenn Sie die unten stehende Sprache nicht verstehen, verwenden Sie bitte den Übersetzer Ihres Browsers.
> Русский：Если вы не понимаете язык ниже, воспользуйтесь переводчиком в браузере.
> Português：Se você não entende o idioma abaixo, use o tradutor do seu navegador.
> Italiano：Se non capisci la lingua qui sotto, usa il traduttore del tuo browser.
> हिन्दी：अगर आप नीचे दी गई भाषा नहीं समझते हैं, तो कृपया अपने ब्राउज़र के अनुवादक का उपयोग करें।
> ไทย：หากคุณไม่เข้าใจภาษาด้านล่าง โปรดใช้ตัวแปลภาษาของเบราว์เซอร์
> Tiếng Việt：Nếu bạn không hiểu ngôn ngữ bên dưới, hãy dùng trình dịch của trình duyệt.
> Türkçe：Aşağıdaki dili anlamıyorsanız lütfen tarayıcınızın çeviri özelliğini kullanın.

<p align="center">
  <a href="https://github.com/dejidexiaoshoudian/ai-companion-beta/releases/latest/download/AI.Companion.Beta.zip">
    <img src="https://img.shields.io/github/v/release/dejidexiaoshoudian/ai-companion-beta?style=for-the-badge&label=Download%20for%20macOS&color=2ea44f&logo=apple&logoColor=white" width="420" alt="Download for macOS">
  </a>
</p>



A local-first AI roleplay companion for macOS. Everything — the model, your characters, your chats — stays on your own machine. No account, no cloud, no API keys.

> **Status: beta.** This is an early build meant for testing and feedback, not a finished product. Expect crashes and rough edges.

## Download

**[Download the latest beta](https://github.com/dejidexiaoshoudian/ai-companion-beta/releases/latest)**

Unzip the archive, then drag `AI Companion Beta.app` into your Applications folder.

macOS blocks ad-hoc signed apps on first launch. Right-click the app, choose **Open**, and confirm. This only needs to be done once.

## Requirements

- macOS 26 or later
- Apple Silicon (M-series). Intel Macs are not supported
- About 5 GB of free disk space

## Model weights

The 4 GB model is not bundled with this repository. Download **Qwen2.5-7B-Instruct-4bit** (MLX format) and place the folder here:~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit

The app looks for `model.safetensors` inside that folder.

## Features

- 14 interface languages: English, 简体中文, 日本語, 한국어, Español, Français, Deutsch, Русский, Português, Italiano, हिन्दी, ไทย, Tiếng Việt, Türkçe
- The model replies in whatever language the interface is set to
- Character cards with your own name, persona and temperature
- Fully offline inference through MLX on Apple Silicon

## Build from source

1. Clone this repository
2. Open `AICompanionLite.xcodeproj` in Xcode
3. Select the `AICompanionLite` scheme and press Run
4. Source code only. No model weights included — grab the release above if you want a working app.


The Python runtime needed for local inference is embedded in the app bundle.

## How this was built

This app is AI-generated software. The code, UI and documentation were produced and iterated with AI coding assistants, then reviewed, built and tested on real hardware by the author. It is as much an experiment in AI-built software as it is a roleplay app — expect the rough edges that implies.

## Feedback

Questions, bugs, anything at all: open an issue, or email [hrtt494908082026@outlook.com](mailto:hrtt494908082026@outlook.com).

## License

MIT



