# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-10

First public beta.

### Added
- Native macOS app built with SwiftUI
- Fully offline inference with Qwen2.5-7B-Instruct-4bit via MLX
- Character cards with custom name, persona and temperature
- 14 interface languages, with English as the default
- Model replies follow the selected interface language
- Guided first launch: language, terms, local model setup, then characters
- Chat history and character data stored locally

### Known issues
- Model weights are not bundled and must be supplied separately
- Apple Silicon only; Intel Macs are not supported
- The app is ad-hoc signed, so the first launch requires right-click → Open
- First launch spends several minutes extracting the local runtime
- Requires macOS 26 or later
