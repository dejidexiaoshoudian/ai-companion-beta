# AI Companion 本地版

从 `AICompanion-build-src` 复制出来的精简版，**只做 Mac**，只保留两样东西：

1. **本地大模型对话** —— 本机 Qwen2.5-7B（MLX，`127.0.0.1:18943`），没有任何云端模型入口
2. **隐藏智能体** —— 工具栏眼睛图标，把角色藏起来 / 从「已隐藏的智能体」里恢复

**没有账号系统**：不用登录、不用注册、不用填 API Key，全部数据只存在本机。

## 启动流程（四道门）

```
第一次启动 → 选语言（14 种）→ 使用条款（滑到底才能点同意）→ 安装本地模型 → 角色列表
```

- 语言、条款同意状态存在 `UserDefaults`（bundle id `com.yueheng.AICompanionLite`），键名：
  `app.language`、`app.language.chosen`、`app.terms.acceptedVersion`、`app.setup.done`
- 语言随时能在「设置 → 语言」改，改完立刻生效
- 阿拉伯语已按需求去掉（中东那边在打仗，用户不会专门来 GitHub 下载），现在没有从右往左的语言
- 条款同意是按**版本号**记的（`TermsDocument.version`），换了正文把版本号也改一下，老用户会被要求重新同意
- 设置页底部有「重新查看使用条款」，是个只读弹窗

## 安装本地模型（第四道门）

`SetupView` + `ModelInstaller`，读完条款后弹出来。界面上写的是「安装 / 下载」，**实际不联网**，
只是把 App 自带的两个压缩包解压到本机：

| 压缩包 | 解到哪里 | 判定是否已装 |
| --- | --- | --- |
| `model.zip`（约 3.6 GB） | `~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit/` | `model.safetensors` 在不在 |
| `llm.zip`（约 171 MB，解压后约 543 MB） | `~/Library/Application Support/AICompanionLite/Runtime/venv/` | `venv/bin/python` 在不在 |

- 解压用系统的 `/usr/bin/ditto -x -k`，边解边按目标目录体积算进度，解完再核对关键文件
- 压缩包**先从 App 包里找**：`Contents/Resources/LocalModel/model.zip`、`llm.zip`
- 找不到就退回到开发目录：`~/AICompanion All/Models/_pkg/`
- 已经装好的那一项会直接打勾跳过；两项都齐了按钮变成「继续」，点了才写 `app.setup.done`
- 想重看这个窗口：`defaults delete com.yueheng.AICompanionLite app.setup.done`

### 打包发行版

模型不能进 git 仓库（GitHub 单文件上限 100 MB），发行时把压缩包塞进 App：

```bash
# 1. 生成两个压缩包（只需一次）
cd "/Users/baise/AICompanion All/Models"
mkdir -p _pkg
ditto -c -k --keepParent "Qwen2.5-7B-Instruct-4bit" "_pkg/model.zip"
cd "$HOME/AICompanion All/Models/_pkg/rt" && zip -qry ../llm.zip python venv

# 2. 把压缩包塞进 App 并重新 ad-hoc 签名
cd "/Users/baise/AICompanion All/AICompanion-lite"
./tools/embed_archives.sh "/Applications/AI Companion 本地版.app"
```

## 数据存哪儿

```
~/Library/Application Support/AICompanionLite/
├── agents.json               所有角色（名字、设定、头像 base64、温度）
├── messages/<agentID>.json   该角色的聊天记录
└── memory/<agentID>.json     该角色的长期记忆 + 回退快照
```

代码入口是 `Sources/Services/LocalStore.swift`（actor，函数名/返回字典跟原来的云端服务一致）。
设置页里有「在访达中打开」按钮，能直接跳到这个目录。
想备份或者换机，把这个文件夹拷走就行。

## 多语言怎么改

```
Sources/Localization/
├── AppLanguage.swift    14 个语言、LanguageStore（当前语言/是否选过）、T("key") 查表
├── Pack1.swift          zh-Hans / en / ja / ko / es
├── Pack2.swift          fr / de / ru / pt / it
├── Pack3.swift          hi / th / vi / tr
├── Pack4.swift          零散补充词条（隐藏、加载中、错误前缀等）
├── Pack5.swift          安装本地模型窗口的词条
├── TermsText.swift      条款正文 v1.0（14 种语言 × 11 条，`byLanguage` 字典）
└── TermsDocument.swift  取文（版本号/顶部版本行/段落）+ TermsStore（同意状态）
```

- 界面上所有文案都走 `T("分组.key")`，没有语言包里的条目就按 `该语言 → en → zh-Hans → key 本身` 回退
- 要改文案直接改 `Pack*.swift`；要加词条在 Pack4 里加一行，14 个语言一起补齐
- **条款正文在 `TermsText.swift`**（当前 v1.0，生效日期 2026-12-10，14 种语言 × 11 条），换条款时：
  1. 改 `TermsText.byLanguage` 里各语言的段落数组（缺语言会回退 en → zh-Hans）
  2. 把 `TermsText.version` 改掉（例如 `1.1`），生效日期一起改；已同意的用户会自动被要求重新同意
  3. 顶部那行 `notice(_:)` 是从 `version` / `effectiveDate` 拼出来的，不用手动改

## 已删掉的东西

| 模块 | 原文件 |
| --- | --- |
| 账号系统（注册 / 登录 / 密码 / 退出登录） | `Views/LoginView.swift`、`Services/GiteeService.swift`、RootView 的登录态检查 |
| 云端存储（角色、聊天、记忆同步 Gitee） | 由 `Services/LocalStore.swift` 本地落盘替代 |
| 语音输入（按住说话、Speech 识别） | `Special/Linxi/Voice/*`、ChatView 里的麦克风与录音段 |
| 特殊智能体（林溪） | `Special/SpecialAgentListView.swift`、`Special/Linxi/*` |
| 增强 / 高感官智能体（200 通道感官） | `Senses/SensoryEngine.swift`、`SpecialModels.swift` 里的感知参数 |
| 群聊 | `Views/GroupChatListView.swift`、`GroupChatView.swift`、`Models/GroupModels.swift` |
| iPhone 局域网网关 + 连接码 | `Services/LocalModelGateway.swift`、`LocalMacEndpoint.swift` |
| 云端模型开关 / API 配置 / API Key 首次设置页 | ChatView 的「云端」开关、`Views/APIKeySetupView.swift` |
| 惩罚模式（/die 实验命令） | LLMService 里的注入函数、ChatView 的命令路由 |
| Supabase 残留 | `Services/SupabaseService.swift` |

## 构建

```bash
cd "/Users/baise/AICompanion All/AICompanion-lite"
/Users/baise/bin/xcodegen/bin/xcodegen generate

xcodebuild -project AICompanionLite.xcodeproj -scheme AICompanionLite \
  -configuration Release -destination 'platform=macOS' \
  CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="-" DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" build
```

用的是 ad-hoc 签名（本机自用，不需要开发者证书）。产物：

- 源码侧：`build/AI Companion 本地版.app`
- 已安装：`/Applications/AI Companion 本地版.app`

## 注意

- bundle id：`com.yueheng.AICompanionLite`，与原版 `com.yueheng.AICompanion-macOS` 完全分开，两套数据互不相干
- 原来的云端账号里的角色和聊天记录 **不会** 自动搬过来（这是个纯本地的新 App）
- 模型路径由 `localModelPath` 统一给出（`Sources/Services/LLMService.swift`）：
  `~/AICompanion All/Models/Qwen2.5-7B-Instruct-4bit`，跟着用户名走，不再写死 `/Users/baise`
- LLM 运行环境同理：`~/Library/Application Support/AICompanionLite/Runtime/venv/bin/python`（`localPythonPath`）
- 原工程 `AICompanion-build-src` 未做任何修改
