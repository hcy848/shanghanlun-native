# 伤寒论随身题册 · iPhone 工程

工程内置从项目原版第三轮 HTML 更新的题册。应用安装后可离线使用，支持 iOS 16.0 及以上版本的 iPhone。

## 在 Xcode 导出 IPA

1. 在 Mac 上解压，打开 `Shanghanlun.xcodeproj`。在 **Xcode → Settings → Accounts** 登录属于 Apple Developer Program 团队的账号。
2. 选中 **Shanghanlun** 目标，在 **Signing & Capabilities** 启用 **Automatically manage signing** 并选择团队。若默认 Bundle Identifier 已被占用，可在 `App.xcconfig` 改成团队可用的 ID。请先把要安装的 iPhone 注册到团队。
3. 运行目标选 **Any iOS Device**，执行 **Product → Archive**。在 Organizer 选中归档，点 **Distribute App → Debugging → Export**，将导出目录中的 `.ipa` 装到已注册的 iPhone。分发给已登记测试用户时，也可按用途选择 **Release Testing**。
4. 可通过设备管理或 Apple Configurator 安装。若设备提示开启开发者模式，请按 iPhone 的设置提示操作。

## 从命令行导出 IPA

安装当前完整版 Xcode 并完成上面的账号登录和设备注册后，在解压目录运行以下命令。将示例里的 Team ID 与 Bundle ID 换成你的值。

```bash
bash export-ipa.sh ABCDE12345 com.example.shanghanlun
```

脚本会归档真机版并调用 Xcode 签名，完成后打印 `.ipa` 的绝对路径。输出在 `IPA-Export-*/IPA/`。使用你控制的云 Mac 时，也可在完成同样的签名配置后运行此脚本。

## 用免费账号安装到自己的 iPhone

连接 iPhone，在 Xcode 选择 **Personal Team** 和该设备，点 **Run**。这是 Apple 提供的真机调试方式。免费配置文件有效期为 7 天，届时可重新部署。

## 从第三轮迁移学习记录

在原版的「进度统计」导出 JSON，再到新版网页或 iPhone 应用的「进度统计」导入。题目 ID 和原版备份格式保持一致。浏览器与 iPhone 应用各自保存本地进度。

原生工程文件和脚本已静态检查，原生编译、签名和真机安装需要 macOS 环境验证。

- [Apple 文档：导出 IPA 和安装到注册设备](https://developer.apple.com/documentation/xcode/distributing-apps-to-your-development-devices)
- [Apple 文档：用 Apple Account 建立 Personal Team](https://developer.apple.com/help/account/basics/about-your-developer-account/)
