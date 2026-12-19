import UIKit
import WebKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = StudyController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

private final class StudyController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private let storageKey = "ShanghanlunRound3StudyStateV1"
    private let maxBackupBytes = 10_000_000
    private lazy var defaults = UserDefaults.standard
    private var nightMode = false

    override var preferredStatusBarStyle: UIStatusBarStyle {
        nightMode ? .lightContent : .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let html = Bundle.main.url(forResource: "shanghanlun", withExtension: "html") else {
            showError("题册文件缺失，请重新安装应用。")
            return
        }

        let content = WKUserContentController()
        content.add(self, name: "studyStorage")
        content.add(self, name: "shareBackup")
        content.add(self, name: "studyTheme")

        // iOS 26+ (含 iOS 27) 启用液态玻璃；18 及以下不注入，保持原样
        let major = Int(UIDevice.current.systemVersion.split(separator: ".").first ?? "") ?? 0
        if major >= 26 {
            content.addUserScript(WKUserScript(
                source: "(function(){var d=document.documentElement;if(d)d.classList.add('liquid-glass');})();",
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            ))
        }

        if let saved = defaults.string(forKey: storageKey),
           let literal = try? JSONEncoder().encode(saved),
           let string = String(data: literal, encoding: .utf8) {
            let escaped = string.replacingOccurrences(of: "\u{2028}", with: "\\u2028")
                .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
            content.addUserScript(WKUserScript(
                source: "window.__studyBackup = \(escaped);",
                injectionTime: .atDocumentStart,
                forMainFrameOnly: true
            ))
        }
        let configuration = WKWebViewConfiguration()
        configuration.userContentController = content
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        let web = WKWebView(frame: .zero, configuration: configuration)
        web.navigationDelegate = self
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.isOpaque = false
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)
        NSLayoutConstraint.activate([
            web.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            web.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            web.topAnchor.constraint(equalTo: view.topAnchor),
            web.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        applyTheme(dark: false)
        web.loadFileURL(html, allowingReadAccessTo: html)
    }

    private func applyTheme(dark: Bool) {
        nightMode = dark
        view.backgroundColor = dark
            ? UIColor(red: 28 / 255, green: 37 / 255, blue: 34 / 255, alpha: 1)
            : UIColor(red: 247 / 255, green: 244 / 255, blue: 235 / 255, alpha: 1)
        setNeedsStatusBarAppearanceUpdate()
    }

    private func showError(_ message: String) {
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        let url = navigationAction.request.url
        let allowed = url?.isFileURL == true && url?.lastPathComponent == "shanghanlun.html"
        decisionHandler(allowed ? .allow : .cancel)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.frameInfo.isMainFrame,
              message.frameInfo.request.url?.isFileURL == true,
              let body = message.body as? String,
              body.utf8.count <= maxBackupBytes else { return }

        switch message.name {
        case "studyTheme":
            applyTheme(dark: body == "dark")
        case "studyStorage":
            defaults.set(body, forKey: storageKey)
        case "shareBackup":
            shareBackup(body)
        default:
            break
        }
    }

    private func shareBackup(_ body: String) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let file = directory.appendingPathComponent("shanghanlun-backup.json")
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
            try body.write(to: file, atomically: true, encoding: .utf8)
            let shareSheet = UIActivityViewController(activityItems: [file], applicationActivities: nil)
            shareSheet.popoverPresentationController?.sourceView = view
            shareSheet.completionWithItemsHandler = { _, _, _, _ in
                try? FileManager.default.removeItem(at: directory)
            }
            present(shareSheet, animated: true)
        } catch {
            let alert = UIAlertController(title: "备份导出失败", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "确定", style: .default))
            present(alert, animated: true)
        }
    }
}
