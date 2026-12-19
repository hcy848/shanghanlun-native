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

private struct DockItem {
    let title: String
    let symbol: String
    let js: String
    let solid: Bool
    let active: Bool
}

@available(iOS 26.0, *)
private final class NativeGlassDock: UIView {
    private let effectView: UIVisualEffectView
    private let stack = UIStackView()
    private let onTap: (String) -> Void
    private var items: [DockItem] = []
    private var dark = false

    init(onTap: @escaping (String) -> Void) {
        self.onTap = onTap
        let glass = UIGlassEffect(style: .regular)
        glass.isInteractive = true
        glass.tintColor = UIColor(red: 0.96, green: 0.94, blue: 0.88, alpha: 0.55)
        self.effectView = UIVisualEffectView(effect: glass)
        super.init(frame: .zero)

        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 26
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.16
        layer.shadowRadius = 18
        layer.shadowOffset = CGSize(width: 0, height: 6)

        effectView.translatesAutoresizingMaskIntoConstraints = false
        effectView.layer.cornerRadius = 26
        effectView.layer.masksToBounds = true
        effectView.layer.borderWidth = 0.5
        effectView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        addSubview(effectView)
        NSLayoutConstraint.activate([
            effectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            effectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            effectView.topAnchor.constraint(equalTo: topAnchor),
            effectView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .center
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        effectView.contentView.addSubview(stack)
        let pad: CGFloat = 8
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: effectView.contentView.leadingAnchor, constant: pad),
            stack.trailingAnchor.constraint(equalTo: effectView.contentView.trailingAnchor, constant: -pad),
            stack.topAnchor.constraint(equalTo: effectView.contentView.topAnchor, constant: pad),
            stack.bottomAnchor.constraint(equalTo: effectView.contentView.bottomAnchor, constant: -pad)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setDark(_ dark: Bool) {
        self.dark = dark
        overrideUserInterfaceStyle = dark ? .dark : .light
        render()
    }

    func setPage(_ page: String) {
        let resolved: [DockItem]
        switch page {
        case "practice":
            resolved = [
                DockItem(title: "首页", symbol: "house", js: "document.querySelector('#dock-home-button')?.click()", solid: false, active: false),
                DockItem(title: "上一题", symbol: "chevron.left", js: "document.querySelector('#previous')?.click()", solid: false, active: false),
                DockItem(title: "下一题", symbol: "chevron.right", js: "document.querySelector('#next')?.click()", solid: true, active: false)
            ]
        case "memory":
            resolved = [
                DockItem(title: "首页", symbol: "house", js: "document.querySelector('#dock-memory button[data-page=\"home\"]')?.click()", solid: false, active: false),
                DockItem(title: "上一张", symbol: "chevron.left", js: "document.querySelector('#memory-prev')?.click()", solid: false, active: false),
                DockItem(title: "下一张", symbol: "chevron.right", js: "document.querySelector('#memory-next')?.click()", solid: true, active: false)
            ]
        case "exam-paper":
            resolved = [
                DockItem(title: "组卷", symbol: "doc.badge.plus", js: "document.querySelector('#dock-exam button[data-page=\"exam-setup\"]')?.click()", solid: false, active: false),
                DockItem(title: "上一题", symbol: "chevron.left", js: "document.querySelector('#exam-prev')?.click()", solid: false, active: false),
                DockItem(title: "下一题", symbol: "chevron.right", js: "document.querySelector('#exam-next')?.click()", solid: false, active: false),
                DockItem(title: "交卷", symbol: "checkmark.circle", js: "document.querySelector('#exam-submit')?.click()", solid: true, active: false)
            ]
        default:
            let activeTab: String
            switch page {
            case "wrongbook": activeTab = "wrongbook"
            case "stats-page": activeTab = "stats-page"
            case "exam-setup": activeTab = "exam-setup"
            default: activeTab = "home"
            }
            resolved = [
                DockItem(title: "刷题", symbol: "bolt.circle", js: "document.querySelector('#dock-tabs button[data-tab=\"practice\"]')?.click()", solid: false, active: activeTab == "home"),
                DockItem(title: "背诵", symbol: "rectangle.stack", js: "document.querySelector('#dock-tabs button[data-page=\"memory\"]')?.click()", solid: false, active: activeTab == "memory"),
                DockItem(title: "组卷", symbol: "doc.badge.plus", js: "document.querySelector('#dock-tabs button[data-page=\"exam-setup\"]')?.click()", solid: false, active: activeTab == "exam-setup"),
                DockItem(title: "错题", symbol: "bookmark", js: "document.querySelector('#dock-tabs button[data-page=\"wrongbook\"]')?.click()", solid: false, active: activeTab == "wrongbook"),
                DockItem(title: "统计", symbol: "chart.bar", js: "document.querySelector('#dock-tabs button[data-page=\"stats-page\"]')?.click()", solid: false, active: activeTab == "stats-page")
            ]
        }
        self.items = resolved
        render()
    }

    private func render() {
        for sub in stack.arrangedSubviews {
            stack.removeArrangedSubview(sub)
            sub.removeFromSuperview()
        }
        for (index, item) in items.enumerated() {
            let button = UIButton(type: .system)
            button.tag = index
            var config = UIButton.Configuration.plain()
            config.image = UIImage(systemName: item.symbol)
            config.title = item.title
            config.imagePadding = 5
            config.imagePlacement = .top
            config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 2, bottom: 6, trailing: 2)
            config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var out = incoming
                out.font = .systemFont(ofSize: 11, weight: .semibold)
                return out
            }
            if item.solid {
                config.background.backgroundColor = UIColor(red: 0.647, green: 0.298, blue: 0.231, alpha: 1.0)
                config.baseForegroundColor = .white
            } else if item.active {
                config.background.backgroundColor = UIColor.white.withAlphaComponent(dark ? 0.16 : 0.55)
                config.baseForegroundColor = dark ? .white : UIColor(red: 0.15, green: 0.20, blue: 0.18, alpha: 1)
            } else {
                config.background.backgroundColor = .clear
                config.baseForegroundColor = dark ? UIColor.white.withAlphaComponent(0.85) : UIColor(red: 0.15, green: 0.20, blue: 0.18, alpha: 1)
            }
            config.background.cornerRadius = 12
            button.configuration = config
            button.addTarget(self, action: #selector(tapped(_:)), for: .touchUpInside)
            stack.addArrangedSubview(button)
        }
    }

    @objc private func tapped(_ sender: UIButton) {
        guard sender.tag < items.count else { return }
        onTap(items[sender.tag].js)
    }
}

private final class StudyController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private let storageKey = "ShanghanlunRound3StudyStateV1"
    private let maxBackupBytes = 10_000_000
    private lazy var defaults = UserDefaults.standard
    private var nightMode = false
    // 存为 UIView? 避免存储属性被 @available 标记（Swift 禁止 potentially-unavailable 存储属性）
    private var glassDock: UIView?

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
        content.add(self, name: "dockState")

        // iOS 26+ 由原生 UIGlassEffect 浮层接管 Dock；18 及以下不注入，保持原样
        let major = Int(UIDevice.current.systemVersion.split(separator: ".").first ?? "") ?? 0
        if major >= 26 {
            // 用 atDocumentEnd，此时 <html> 一定存在；并做多重兜底确保 class 命中
            let inject = "(function(){function apply(){var d=document.documentElement;if(d){d.classList.add('native-dock');d.classList.add('liquid-glass');return true;}return false;}if(!apply()){document.addEventListener('DOMContentLoaded',apply);}setTimeout(apply,0);setTimeout(apply,120);setTimeout(apply,600);})();"
            content.addUserScript(WKUserScript(
                source: inject,
                injectionTime: .atDocumentEnd,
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

        if major >= 26 {
            if #available(iOS 26.0, *) {
                setupGlassDock(web: web)
            }
        }
    }

    @available(iOS 26.0, *)
    private func setupGlassDock(web: WKWebView) {
        let dock = NativeGlassDock { [weak web] js in
            guard let web = web else { return }
            web.evaluateJavaScript(js)
        }
        view.addSubview(dock)
        let width = dock.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -24)
        width.priority = .defaultHigh
        NSLayoutConstraint.activate([
            width,
            dock.widthAnchor.constraint(lessThanOrEqualToConstant: 560),
            dock.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dock.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            dock.heightAnchor.constraint(equalToConstant: 64)
        ])
        dock.setPage("home")
        dock.setDark(nightMode)
        glassDock = dock
        showNativeGlassBadge(above: dock)
    }

    /// 自证：原生玻璃浮层成功创建后，短暂显示提示，便于确认原生层已生效
    @available(iOS 26.0, *)
    private func showNativeGlassBadge(above dock: UIView) {
        let badge = UILabel()
        badge.text = "✓ 原生液态玻璃已启用"
        badge.font = .systemFont(ofSize: 12, weight: .semibold)
        badge.textColor = .white
        badge.textAlignment = .center
        badge.backgroundColor = UIColor(red: 0.647, green: 0.298, blue: 0.231, alpha: 0.92)
        badge.layer.cornerRadius = 14
        badge.layer.masksToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false
        badge.alpha = 0
        view.addSubview(badge)
        NSLayoutConstraint.activate([
            badge.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            badge.bottomAnchor.constraint(equalTo: dock.topAnchor, constant: -8),
            badge.widthAnchor.constraint(equalToConstant: 190),
            badge.heightAnchor.constraint(equalToConstant: 30)
        ])
        UIView.animate(withDuration: 0.25, animations: { badge.alpha = 1 }) { _ in
            UIView.animate(withDuration: 0.5, delay: 2.5, animations: { badge.alpha = 0 }) { _ in
                badge.removeFromSuperview()
            }
        }
    }

    private func applyTheme(dark: Bool) {
        nightMode = dark
        view.backgroundColor = dark
            ? UIColor(red: 28 / 255, green: 37 / 255, blue: 34 / 255, alpha: 1)
            : UIColor(red: 247 / 255, green: 244 / 255, blue: 235 / 255, alpha: 1)
        if #available(iOS 26.0, *) {
            (glassDock as? NativeGlassDock)?.setDark(dark)
        }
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
        case "dockState":
            if #available(iOS 26.0, *) {
                (glassDock as? NativeGlassDock)?.setPage(body)
            }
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
