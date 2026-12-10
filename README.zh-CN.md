# AI Companion Beta

**语言：** [English](README.md) · **简体中文**

<p align="center">
  <a href="https://github.com/dejidexiaoshoudian/ai-companion-beta/releases/latest/download/AI.Companion.Beta.zip">
    <img src="https://img.shields.io/github/v/release/dejidexiaoshoudian/ai-companion-beta?style=for-the-badge&label=Download%20for%20macOS&color=2ea44f&logo=apple&logoColor=white" width="420" alt="Download for macOS">
  </a>
</p>

面向 macOS 的本地优先 AI 角色扮演伴侣。模型、角色、聊天记录全部留在你自己的机器上。无需账号、无需云端、无需 API Key。

> **状态：beta。** 这是用于测试和反馈的早期版本，不是成品。请预期崩溃和粗糙之处。

## 下载

**[下载最新 beta 版本](../../releases/latest)**

解压压缩包，把 `AI Companion Beta.app` 拖进「应用程序」文件夹。

macOS 会拦截 ad-hoc 签名的应用。首次打开请右键点一下 App，选择 **打开**，再确认一次。这个操作只需要做一次。

## 运行要求

- macOS 26 或更高版本
- Apple Silicon（M 系列）。不支持 Intel Mac
- 约 5 GB 可用磁盘空间

## 模型权重

4 GB 的模型不包含在本仓库中。下载 **Qwen2.5-7B-Instruct-4bit**（MLX 格式），把文件夹放到这里：~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit

应用会在该目录下查找 `model.safetensors`。

## 功能

- 14 种界面语言：English、简体中文、日本語、한국어、Español、Français、Deutsch、Русский、Português、Italiano、हिन्दी、ไทย、Tiếng Việt、Türkçe
- 模型按界面语言回复
- 角色卡支持自定义名字、人设和温度
- 基于 MLX 的完全离线推理（Apple Silicon）

## 从源码构建

1. 克隆本仓库
2. 用 Xcode 打开 `code/AICompanionLite.xcodeproj`
3. 选择 `AICompanionLite` scheme，按运行

仅提供源码，不含模型权重和推理运行时。想要能直接用的版本，请下载上面的 Release。

## 关于这个项目的构建方式

这个应用是 AI 生成的软件。代码、界面和文档由 AI 编程助手生成并迭代，之后由作者在真机上审阅、编译和测试。它既是一个角色扮演应用，也是关于 AI 写软件的一次实验——请预期相应的粗糙之处。

## 反馈

问题、bug、任何想法：开 issue，或发邮件到 [hrtt494908082026@outlook.com](mailto:hrtt494908082026@outlook.com)。

## 许可

MIT


