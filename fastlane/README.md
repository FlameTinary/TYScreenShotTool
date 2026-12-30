fastlane documentation
----

# Installation

Make sure you have the latest version of the Xcode command line tools installed:

```sh
xcode-select --install
```

For _fastlane_ installation instructions, see [Installing _fastlane_](https://docs.fastlane.tools/#installing-fastlane)

# Available Actions

## Mac

### mac tshot_dev

```sh
[bundle exec] fastlane mac tshot_dev
```

TShot 开发证书与描述文件（macOS）

### mac tshot_appstore

```sh
[bundle exec] fastlane mac tshot_appstore
```

TShot App Store 证书、安装包签名证书与描述文件（macOS）

### mac tshot_direct

```sh
[bundle exec] fastlane mac tshot_direct
```

TShot Developer ID 直接分发证书与描述文件（macOS 非 App Store 分发）

### mac tshot_sync_profiles

```sh
[bundle exec] fastlane mac tshot_sync_profiles
```

注册并同步 TShot 的 Development、AppStore 与 Mac Installer 证书/描述文件到 GitHub match 仓库

### mac version_info

```sh
[bundle exec] fastlane mac version_info
```

TShot: 查看并校验主 App 与测试目标版本号与构建号一致性

### mac bump_version

```sh
[bundle exec] fastlane mac bump_version
```

TShot: 统一更新主 App 与测试目标版本号与构建号（支持 version:/bump_type:/build_number:/bump_build:/reset_build:/dry_run:）

### mac test

```sh
[bundle exec] fastlane mac test
```

TShot: 运行 macOS 单元测试并输出 JUnit、日志与 xcresult

### mac asc_verify

```sh
[bundle exec] fastlane mac asc_verify
```

TShot: 验证 App Store Connect API 只读访问权限并确认可访问 com.sheldon.TShot

### mac next_build_number

```sh
[bundle exec] fastlane mac next_build_number
```

TShot: 读取下一可用构建号（不修改工程，支持 local_only:true）

### mac release_notes

```sh
[bundle exec] fastlane mac release_notes
```

TShot: 从提交历史生成中文发布说明

### mac release_prepare

```sh
[bundle exec] fastlane mac release_prepare
```

TShot: 准备发布；默认 dry-run，CONFIRM_RELEASE_PREPARE=true 才写入版本号、提交并创建 tag

### mac tshot_build_dev

```sh
[bundle exec] fastlane mac tshot_build_dev
```

TShot: 导出本地开发版 .app、archive 与 dSYM 到 fastlane/build_output/mac/tshot/dev

### mac tshot_archive_appstore

```sh
[bundle exec] fastlane mac tshot_archive_appstore
```

TShot: 导出 App Store .pkg、archive 与 dSYM 到 fastlane/build_output/mac/tshot/appstore（不上传，支持 version:/bump_type:/build_number:/auto_build:/write_project:）

### mac beta

```sh
[bundle exec] fastlane mac beta
```

TShot: 自动递增 macOS TestFlight 构建号并上传 PKG（仅上传，不分发）

### mac metadata_download

```sh
[bundle exec] fastlane mac metadata_download
```

TShot: 从 App Store Connect 下载现有元数据（传 screenshots:true 可同时下载截图）

### mac metadata_validate

```sh
[bundle exec] fastlane mac metadata_validate
```

TShot: 校验本地商店元数据、HTTPS 链接、分类与年龄分级

### mac metadata_upload

```sh
[bundle exec] fastlane mac metadata_upload
```

TShot: 仅上传商店元数据、分类与年龄分级到 App Store Connect（不上传二进制、不提交审核）

### mac metadata_and_screenshots_upload

```sh
[bundle exec] fastlane mac metadata_and_screenshots_upload
```

TShot: 上传商店元数据与截图到 App Store Connect（不上传 PKG、不提交审核）

### mac precheck

```sh
[bundle exec] fastlane mac precheck
```

TShot: 执行 App Store 元数据与审核配置预检查（不上传、不提交审核）

### mac release

```sh
[bundle exec] fastlane mac release
```

TShot: 执行发布 tag 校验、测试、归档并在 CONFIRM_RELEASE=true 时提交 App Store 审核

----

This README.md is auto-generated and will be re-generated every time [_fastlane_](https://fastlane.tools) is run.

More information about _fastlane_ can be found on [fastlane.tools](https://fastlane.tools).

The documentation of _fastlane_ can be found on [docs.fastlane.tools](https://docs.fastlane.tools).
