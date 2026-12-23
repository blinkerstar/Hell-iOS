# AGENTS — 3106 项目约定

本项目使用 **lrnev** 治理（`.lrnev/` 工作区在项目根目录），全局执行规范见 `~/.agents/AGENTS.md`。

## CHANGELOG 口径（3.2.7 起）

`CHANGELOG.md` **只描述变更本身**。

**写入正文**：
- 改了什么、为什么改、影响范围、验证方式
- 本项目自己的 issue 编号（`issue #2` / `#3` / `#70`）
- 机制名与文件扩展名（`worse_query` / `bad_query` / `.3106` / `.3106save` / `.3106cfg` / `.tendies`）
- 历史记录中的既有事实（版本沿革、`3105` 作为本仓库前身的重命名记录、已发布包的 SHA256）

**不写入正文**：
- 第三方项目名（`GestaltX` / `WQ Files` / `Erosion-CN` / `Regitela` / `YumEdit` / `WQManager` 等）
- 第三方的 issue 编号（`#138` / `#132` / `#102` 这类属于他人仓库的编号）
- "参考 X 的做法"、"同步 X 的发现"、"X release notes 的问题清单"这类归属表述
- 第三方 release 版本号（`GestaltX v1.1.1`）

来源与归属**统一归 `NOTICE.md`**。`NOTICE.md` 满足 GPL-3.0 的署名与来源要求，`LICENSE` 与 `NOTICE.md` 在任何二次分发中必须保留。

## 判定标准

遇到"这条要不要删项目名"时，看它记的是**事实**还是**归属**：

| 原文 | 性质 | 处理 |
| --- | --- | --- |
| `.3105save` 扩展名 | 事实（文件格式） | 保留 |
| 3106 基于 3105 2.0 修改 | 事实（本仓库沿革） | 保留 |
| 字段 plist 导入不再整根覆盖（GestaltX #138） | 归属 + 外部编号 | 删括号，留内容 |
| 出厂基线保护（同步 Erosion-CN v0.8.5 真机发现） | 归属 | 改为「（真机验证）」 |
| 应用通知音替换（GestaltX App Audio Library 思路，独立实现） | 归属 | 删括号 |

`ack.erosion_cn` 等致谢页本地化键**属 NOTICE 范畴**，不适用本条目 —— 那是 GPL 署名要求，必须保留。

## 每次会话开始

1. 调 `project_status` 接手当前进度（不确定进度时必做）。
2. 改代码前确认对应 task 已 `task_update(in_progress)`，完成后 `task_update(completed)`。
3. 纯只读/答问题不走治理流程。

## 验证

- 改动后必跑 `bash Tests/run_policy_tests.sh`（含键集对齐、格式符校验、策略测试）。
- 上传前必跑 Release 构建：
  ```bash
  xcodebuild -project ThreeOneOSSix.xcodeproj -scheme 3106 -configuration Release \
    -sdk iphoneos CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" -derivedDataPath /tmp/3106-dd build
  ```
- **`swiftc` 测试通过不等于 Xcode 构建通过。** 新增的 `.swift` 文件必须同时登记到 `project.pbxproj` 的四处（`PBXBuildFile`、`PBXFileReference`、所在 group 的 children、`PBXSourcesBuildPhase.files`），其中 `files` 列表要放 `PBXBuildFile` 的 ID，不是 `PBXFileReference` 的 ID。漏登记只会在 app 编译时暴露。

## 本地化

- 四语键集必须完全一致：`zh-Hans` / `en` / `vi` / `ko`，共 1579 键（3.2.8）。
- 带格式符的键（`%@` / `%lld` / `%d` / `%ld` / `%llX`）在四语中**序列必须一致** —— `String(format:)` 按出现顺序消费参数。
- 新增语言需改四处：`AppLanguage` 的 case 与 `displayName` switch、`project.pbxproj` 的 `knownRegions`、`PBXVariantGroup` 的 children（含 `PBXFileReference`）。
- `localizedBundle` 在找不到 lproj 时**静默回退 `.main`**，漏注册的后果是「选项能选中、界面全是英文」，不会报错。构建后用 `ls <app>/*.lproj` 核对。

## Music integration
- Keep the 3106 AppState, signing identity, access backends, schema-3 codec and native tools authoritative; Music is an additive module.
- Keep original package bytes intact in SourcePackages, outside both app targets; MenuPackages contains authenticated binary wrappers loaded by ROJ4MenuCatalog. Local wrappers deter casual copying but are not a secrecy boundary.
- Use MusicSettingsView for Music/pairing preferences and SettingsView for original 3106 tools; neither replaces the other.
- Keep overlapping bundled variants outside the general package library; its collision checks protect imported projects.

## SENSI source delivery
- Keep access validation in SensiAccessPolicy inside the existing MusicSession source so the Xcode target includes it without new source registrations.
- Store the license and normalized UDID together in the device-only Keychain, and require server approval for every activation; local bypasses defeat licensing.
- Keep the installed artwork in AppIcon only and use a generic in-app symbol so installed branding does not appear on internal screens.

## Silent app
- Remove playback code and bundled audio from the target, not only its controls, so no entry point can play app audio.
- Preserve license/session code in MusicSession.swift; its historical filename is not a music feature.

## Compact settings
- Keep pairing guidance paragraphs and the USB/app-settings shortcuts out of MusicSettingsView; preserve live pairing status, PIN, and credential operations.
- Version rows describe SupportPolicy, including wildcard patch ranges and build-gated beta support; presentation changes must not broaden execution support.

## SENSI ROJAS native interface
- Keep the four-section workspace in MusicWorkspaceView and the shared V1/V2/hologram controls in ROJ4PatchMenu; switches apply through the licensed controller and show receipt-backed state, never saved draft state.
- Keep native assets in Assets.xcassets and aim alternatives in the verified MenuPackages catalog; binary packaging must unwrap to the exact original bytes before integrity validation.
- License identity comes from the existing server response and Keychain session only; never use branding or a device name as the license owner's name.
- Apply and restore from the menu through AppleTVProductController in-app, never by launching Shortcuts; the controller's license check is the gate for every activation.

- Preserve legacy internal hologram codes and UUIDs when changing display artwork or titles, so saved settings and restoration receipts remain compatible.

## Spanish patch presentation
- Keep localized patch labels and SF Symbols in MusicWorkspaceView while leaving the authenticated catalog, codes and receipts unchanged, so presentation edits cannot break package integrity or restoration.
- Keep the Foundation-only license time formatter inside MusicSession.swift and test it with tests/run_license_time_tests.py, so both existing Xcode targets include it without new source registrations.
- Use the supplied samurai asset only for repeated V2 cards and preserve the central V1 character; the top menu remains the entry point to all three sections when category cards are hidden.

## CI project discovery
- Resolve a complete Xcode project to an absolute path before invoking xcodebuild; source deliveries may be nested folders or ZIPs, so a fixed relative project path is unreliable.
