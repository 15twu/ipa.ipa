import SwiftUI
import WebKit
import UIKit

// MARK: - App 識別
enum MacApp: String, CaseIterable, Identifiable {
    case finder = "Finder"
    case safari = "Safari"
    case terminal = "終端機"
    case notes = "備忘錄"
    case calculator = "計算機"
    case settings = "設定"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .finder: return "face.smiling.inverse"
        case .safari: return "safari.fill"
        case .terminal: return "terminal.fill"
        case .notes: return "note.text"
        case .calculator: return "plus.forwardslash.minus"
        case .settings: return "gearshape.fill"
        }
    }
    
    var tintColor: Color {
        switch self {
        case .finder: return .blue
        case .safari: return .cyan
        case .terminal: return .green
        case .notes: return .yellow
        case .calculator: return .orange
        case .settings: return .gray
        }
    }
}

// MARK: - 桌面主題
enum WallpaperTheme: String, CaseIterable, Identifiable {
    case sonomaPurple = "粉紫漸層"
    case oceanBlue = "深海藍"
    case midnightDark = "極簡深灰"
    
    var id: String { rawValue }
    
    var gradient: LinearGradient {
        switch self {
        case .sonomaPurple:
            return LinearGradient(colors: [Color(red: 0.42, green: 0.35, blue: 0.85), Color(red: 0.85, green: 0.45, blue: 0.72), Color(red: 0.30, green: 0.22, blue: 0.55)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .oceanBlue:
            return LinearGradient(colors: [Color(red: 0.05, green: 0.25, blue: 0.55), Color(red: 0.12, green: 0.55, blue: 0.75)], startPoint: .top, endPoint: .bottom)
        case .midnightDark:
            return LinearGradient(colors: [Color(white: 0.12), Color(white: 0.22)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

// MARK: - 主畫面 (ContentView)
struct ContentView: View {
    @State private var activeApp: MacApp? = .terminal
    @State private var isWindowMaximized = false
    @State private var wallpaper: WallpaperTheme = .sonomaPurple
    @State private var currentTime = Date()
    
    let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 1. 桌面背景
            wallpaper.gradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // 2. 頂部 macOS 選單列
                HStack(spacing: 14) {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 14, weight: .semibold))
                    Text(activeApp?.rawValue ?? "Finder")
                        .font(.system(size: 13, weight: .bold))
                    Text("檔案").font(.system(size: 13))
                    Text("編輯").font(.system(size: 13))
                    Text("顯示方式").font(.system(size: 13))
                    Text("視窗").font(.system(size: 13))
                    
                    Spacer()
                    
                    Image(systemName: "wifi")
                        .font(.system(size: 12))
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 12))
                    Text(timeString)
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .onReceive(timer) { input in
                    currentTime = input
                }
                
                // 3. 視窗區域
                Spacer(minLength: 8)
                
                if let app = activeApp {
                    MacWindowView(
                        app: app,
                        wallpaper: $wallpaper,
                        isMaximized: $isWindowMaximized,
                        onClose: { activeApp = nil }
                    )
                    .padding(.horizontal, isWindowMaximized ? 4 : 20)
                    .padding(.bottom, 8)
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
                }
                
                Spacer(minLength: 4)
                
                // 4. 底部 macOS Dock
                HStack(spacing: 12) {
                    ForEach(MacApp.allCases) { app in
                        Button(action: {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                                activeApp = app
                            }
                        }) {
                            VStack(spacing: 3) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(app.tintColor.gradient)
                                        .frame(width: 44, height: 44)
                                        .shadow(color: .black.opacity(0.25), radius: 3, x: 0, y: 2)
                                    Image(systemName: app.iconName)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                Circle()
                                    .fill(activeApp == app ? Color.white : Color.clear)
                                    .frame(width: 4, height: 4)
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white.opacity(0.25), lineWidth: 1)
                )
                .padding(.bottom, 10)
            }
        }
        .preferredColorScheme(.light)
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: currentTime)
    }
}

// MARK: - 通用 macOS 視窗框架
struct MacWindowView: View {
    let app: MacApp
    @Binding var wallpaper: WallpaperTheme
    @Binding var isMaximized: Bool
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // 標題列（紅黃綠燈）
            HStack(spacing: 8) {
                Button(action: onClose) {
                    Circle().fill(Color.red).frame(width: 12, height: 12)
                }
                Button(action: { withAnimation { isMaximized = false } }) {
                    Circle().fill(Color.yellow).frame(width: 12, height: 12)
                }
                Button(action: { withAnimation { isMaximized.toggle() } }) {
                    Circle().fill(Color.green).frame(width: 12, height: 12)
                }
                
                Spacer()
                
                HStack(spacing: 6) {
                    Image(systemName: app.iconName)
                        .font(.system(size: 12))
                        .foregroundColor(app.tintColor)
                    Text(app == .terminal ? "Linux Shell — 免登入真終端機" : app.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                Color.clear.frame(width: 48, height: 12)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(Color(white: 0.94))
            
            // 內容視圖
            Group {
                switch app {
                case .finder:
                    FinderView()
                case .safari:
                    SafariBrowserView()
                case .terminal:
                    CloudShellTerminalView()
                case .notes:
                    NotesAppView()
                case .calculator:
                    CalculatorAppView()
                case .settings:
                    SettingsAppView(wallpaper: $wallpaper)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.32), radius: 14, x: 0, y: 6)
    }
}

// MARK: - 1. Finder (支援原生 AirDrop 分享)
struct FinderView: View {
    struct MockFile: Identifiable {
        let id = UUID()
        var name: String
        var content: String
        var isFolder: Bool
    }
    
    @State private var files: [MockFile] = [
        MockFile(name: "文件", content: "", isFolder: true),
        MockFile(name: "下載項目", content: "", isFolder: true),
        MockFile(name: "README.txt", content: "歡迎使用 MacOSMod for iPad！\n你可以撳「分享」用 AirDrop 傳送呢個檔案。", isFolder: false),
        MockFile(name: "筆記.txt", content: "記得用 vfsync 同步 Linux 檔案。", isFolder: false)
    ]
    @State private var selectedFile: MockFile? = nil
    @State private var showShareSheet = false
    @State private var shareURL: URL? = nil
    
    var body: some View {
        HStack(spacing: 0) {
            // 左側欄
            VStack(alignment: .leading, spacing: 10) {
                Text("喜好項目").font(.caption).foregroundColor(.secondary)
                Label("桌面", systemImage: "menubar.dock.rectangle").font(.subheadline)
                Label("文件", systemImage: "doc.fill").font(.subheadline)
                Label("下載", systemImage: "arrow.down.circle.fill").font(.subheadline)
                Spacer()
            }
            .padding(14)
            .frame(width: 150)
            .background(Color(white: 0.96))
            
            Divider()
            
            // 檔案清單
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("所有檔案").font(.headline)
                    Spacer()
                    Button(action: {
                        files.append(MockFile(name: "新檔案_\(files.count + 1).txt", content: "由 MacOSMod Finder 建立", isFolder: false))
                    }) {
                        Label("新增文字檔", systemImage: "plus")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(6)
                    }
                }
                .padding()
                
                List(files) { file in
                    HStack {
                        Image(systemName: file.isFolder ? "folder.fill" : "doc.text.fill")
                            .foregroundColor(file.isFolder ? .blue : .gray)
                            .font(.title3)
                        Text(file.name).font(.body)
                        Spacer()
                        if !file.isFolder {
                            Button("AirDrop 分享") {
                                shareFile(file)
                            }
                            .font(.caption)
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.plain)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = shareURL {
                ShareSheet(items: [url])
            }
        }
    }
    
    private func shareFile(_ file: MockFile) {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(file.name)
        try? file.content.write(to: tempURL, atomically: true, encoding: .utf8)
        shareURL = tempURL
        showShareSheet = true
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - 2. Safari 瀏覽器
struct SafariBrowserView: View {
    @State private var urlInput = "https://www.google.com"
    @State private var activeURL = URL(string: "https://www.google.com")!
    @State private var reloadID = UUID()
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                TextField("輸入網址...", text: $urlInput, onCommit: go)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                
                Button("前往", action: go)
                    .buttonStyle(.borderedProminent)
                
                Button(action: { reloadID = UUID() }) {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
            }
            .padding(8)
            .background(Color(white: 0.95))
            
            HStack(spacing: 12) {
                Button("Google") { load("https://www.google.com") }
                Button("GitHub") { load("https://github.com") }
                Button("VFsync") { load("https://vfsync.org") }
                Spacer()
            }
            .font(.caption)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color(white: 0.98))
            
            SimpleWebView(url: activeURL)
                .id(reloadID)
        }
    }
    
    private func go() {
        var str = urlInput.trimmingCharacters(in: .whitespacesAndNewlines)
        if !str.hasPrefix("http://") && !str.hasPrefix("https://") {
            str = "https://" + str
        }
        if let u = URL(string: str) {
            activeURL = u
            reloadID = UUID()
        }
    }
    
    private func load(_ str: String) {
        urlInput = str
        go()
    }
}

struct SimpleWebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        wv.load(URLRequest(url: url))
        return wv
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

// MARK: - 3. 終端機 (JSLinux / WebVM + iSH 鍵盤工具列)
struct CloudShellTerminalView: View {
    enum TerminalEngine: String, CaseIterable {
        case jslinux = "JSLinux (秒開)"
        case webvm = "WebVM (Debian)"
        
        var urlString: String {
            switch self {
            case .jslinux:
                return "https://vfsync.org/u/jslinux/vm.html?url=alpine-x86.cfg&mem=192"
            case .webvm:
                return "https://webvm.io/"
            }
        }
    }
    
    @State private var selectedEngine: TerminalEngine = .jslinux
    @State private var webViewRef: WKWebView? = nil
    @State private var reloadTrigger = UUID()
    @State private var isCtrlActive = false
    @State private var showArrowPad = false
    
    var body: some View {
        VStack(spacing: 0) {
            // 頂部切換欄
            HStack(spacing: 12) {
                Picker("Engine", selection: $selectedEngine) {
                    ForEach(TerminalEngine.allCases, id: \.self) { engine in
                        Text(engine.rawValue).tag(engine)
                    }
                }
                .pickerStyle(.segmented)
                
                Button(action: { reloadTrigger = UUID() }) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.gray.opacity(0.35))
                        .cornerRadius(6)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(white: 0.12))
            
            // 終端機 WebView (全黑底)
            if let url = URL(string: selectedEngine.urlString) {
                TerminalWebView(url: url, webViewRef: $webViewRef, isCtrlActive: $isCtrlActive)
                    .id("\(selectedEngine.rawValue)-\(reloadTrigger)")
                    .background(Color.black)
            }
            
            // 展開式方向鍵十字盤
            if showArrowPad {
                HStack(spacing: 14) {
                    Spacer()
                    ISHIconButton(systemName: "arrow.left") { sendKey(key: "ArrowLeft", code: "ArrowLeft", keyCode: 37) }
                    ISHIconButton(systemName: "arrow.down") { sendKey(key: "ArrowDown", code: "ArrowDown", keyCode: 40) }
                    ISHIconButton(systemName: "arrow.up") { sendKey(key: "ArrowUp", code: "ArrowUp", keyCode: 38) }
                    ISHIconButton(systemName: "arrow.right") { sendKey(key: "ArrowRight", code: "ArrowRight", keyCode: 39) }
                    Spacer()
                }
                .padding(.vertical, 6)
                .background(Color(red: 0.90, green: 0.91, blue: 0.93))
            }
            
            // iSH 風格底部工具列
            HStack(spacing: 8) {
                ISHIconButton(systemName: "arrow.right.to.line") {
                    sendKey(key: "Tab", code: "Tab", keyCode: 9)
                }
                
                Button(action: { isCtrlActive.toggle() }) {
                    Image(systemName: "control")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isCtrlActive ? .white : .primary)
                        .frame(width: 44, height: 34)
                        .background(isCtrlActive ? Color.blue : Color.white)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
                }
                
                ISHIconButton(systemName: "escape") {
                    sendKey(key: "Escape", code: "Escape", keyCode: 27)
                }
                
                Button(action: { withAnimation(.easeInOut(duration: 0.15)) { showArrowPad.toggle() } }) {
                    Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(showArrowPad ? .white : .primary)
                        .frame(width: 44, height: 34)
                        .background(showArrowPad ? Color.blue : Color.white)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
                }
                
                Button(action: {
                    sendKey(key: "c", code: "KeyC", keyCode: 67, ctrlKey: true)
                    isCtrlActive = false
                }) {
                    Text("^C")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.red)
                        .frame(width: 44, height: 34)
                        .background(Color.white)
                        .cornerRadius(6)
                        .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
                }
                
                Spacer()
                
                ISHIconButton(systemName: "doc.on.clipboard") {
                    if let text = UIPasteboard.general.string {
                        pasteText(text)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(red: 0.82, green: 0.84, blue: 0.86))
        }
        .background(Color.black)
    }
    
    private func sendKey(key: String, code: String, keyCode: Int, ctrlKey: Bool = false) {
        let useCtrl = ctrlKey || isCtrlActive
        let js = """
        (function() {
            var el = document.activeElement || document.body;
            var down = new KeyboardEvent('keydown', { key: '\(key)', code: '\(code)', keyCode: \(keyCode), which: \(keyCode), ctrlKey: \(useCtrl), bubbles: true, cancelable: true });
            var up = new KeyboardEvent('keyup', { key: '\(key)', code: '\(code)', keyCode: \(keyCode), which: \(keyCode), ctrlKey: \(useCtrl), bubbles: true, cancelable: true });
            el.dispatchEvent(down);
            el.dispatchEvent(up);
        })();
        """
        webViewRef?.evaluateJavaScript(js, completionHandler: nil)
        if isCtrlActive { isCtrlActive = false }
    }
    
    private func pasteText(_ text: String) {
        let escaped = text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "'", with: "\\'")
            .replacingOccurrences(of: "\n", with: "\\n")
        let js = """
        (function() {
            var el = document.activeElement || document.body;
            var dt = new DataTransfer();
            dt.setData('text/plain', '\(escaped)');
            el.dispatchEvent(new ClipboardEvent('paste', { clipboardData: dt, bubbles: true, cancelable: true }));
        })();
        """
        webViewRef?.evaluateJavaScript(js, completionHandler: nil)
    }
}

struct ISHIconButton: View {
    let systemName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.primary)
                .frame(width: 44, height: 34)
                .background(Color.white)
                .cornerRadius(6)
                .shadow(color: .black.opacity(0.15), radius: 1, x: 0, y: 1)
        }
    }
}

struct TerminalWebView: UIViewRepresentable {
    let url: URL
    @Binding var webViewRef: WKWebView?
    @Binding var isCtrlActive: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(isCtrlActive: $isCtrlActive)
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        
        DispatchQueue.main.async { self.webViewRef = webView }
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let js = "window.__ishCtrlActive = \(isCtrlActive ? "true" : "false");"
        uiView.evaluateJavaScript(js, completionHandler: nil)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var isCtrlActive: Bool
        init(isCtrlActive: Binding<Bool>) { _isCtrlActive = isCtrlActive }
        
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            let cssJS = """
            var style = document.createElement('style');
            style.innerHTML = 'html, body { background-color: #000000 !important; margin: 0 !important; padding: 0 !important; }';
            document.head.appendChild(style);
            """
            webView.evaluateJavaScript(cssJS, completionHandler: nil)
        }
    }
}

// MARK: - 4. 備忘錄
struct NotesAppView: View {
    @State private var notes: [String] = ["歡迎使用備忘錄！\n你可以在呢度寫低任何嘢。", "Linux 常用指令：\nls - 列出檔案\nvfsync - 立即同步"]
    @State private var selectedIndex: Int = 0
    
    var body: some View {
        HStack(spacing: 0) {
            VStack {
                HStack {
                    Text("所有備忘錄").font(.headline)
                    Spacer()
                    Button(action: {
                        notes.append("新備忘錄")
                        selectedIndex = notes.count - 1
                    }) {
                        Image(systemName: "square.and.pencil")
                    }
                }
                .padding()
                
                List(notes.indices, id: \.self) { i in
                    Text(notes[i].components(separatedBy: "\n").first ?? "空白備忘錄")
                        .lineLimit(1)
                        .padding(.vertical, 4)
                        .foregroundColor(selectedIndex == i ? .orange : .primary)
                        .onTapGesture { selectedIndex = i }
                }
                .listStyle(.plain)
            }
            .frame(width: 220)
            .background(Color(white: 0.96))
            
            Divider()
            
            if notes.indices.contains(selectedIndex) {
                TextEditor(text: $notes[selectedIndex])
                    .padding(12)
                    .font(.body)
            }
        }
    }
}

// MARK: - 5. 計算機
struct CalculatorAppView: View {
    @State private var display = "0"
    @State private var firstNum: Double? = nil
    @State private var op: String? = nil
    @State private var resetDisplay = false
    
    let buttons: [[String]] = [
        ["C", "÷", "×", "⌫"],
        ["7", "8", "9", "-"],
        ["4", "5", "6", "+"],
        ["1", "2", "3", "="],
        ["0", "."]
    ]
    
    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 56, weight: .light, design: .monospaced))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
            }
            .padding(.horizontal, 24)
            
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { btn in
                        Button(action: { tap(btn) }) {
                            Text(btn)
                                .font(.title2.bold())
                                .frame(maxWidth: btn == "0" ? .infinity : 84, minHeight: 56)
                                .background(bgColor(for: btn))
                                .foregroundColor(.white)
                                .cornerRadius(14)
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
            Spacer()
        }
        .background(Color(white: 0.12))
    }
    
    private func bgColor(for btn: String) -> Color {
        if ["÷", "×", "-", "+", "="].contains(btn) { return .orange }
        if ["C", "⌫"].contains(btn) { return Color(white: 0.35) }
        return Color(white: 0.22)
    }
    
    private func tap(_ btn: String) {
        switch btn {
        case "C":
            display = "0"; firstNum = nil; op = nil; resetDisplay = false
        case "⌫":
            if display.count > 1 { display.removeLast() } else { display = "0" }
        case "+", "-", "×", "÷":
            firstNum = Double(display); op = btn; resetDisplay = true
        case "=":
            guard let a = firstNum, let b = Double(display), let currentOp = op else { return }
            let result: Double
            switch currentOp {
            case "+": result = a + b
            case "-": result = a - b
            case "×": result = a * b
            case "÷": result = b == 0 ? 0 : a / b
            default: result = b
            }
            display = result.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(result)) : String(format: "%.4f", result)
            firstNum = nil; op = nil; resetDisplay = true
        case ".":
            if resetDisplay { display = "0."; resetDisplay = false }
            else if !display.contains(".") { display += "." }
        default:
            if display == "0" || resetDisplay { display = btn; resetDisplay = false }
            else { display += btn }
        }
    }
}

// MARK: - 6. 設定
struct SettingsAppView: View {
    @Binding var wallpaper: WallpaperTheme
    
    var body: some View {
        Form {
            Section(header: Text("外觀與桌布")) {
                Picker("桌面主題", selection: $wallpaper) {
                    ForEach(WallpaperTheme.allCases) { theme in
                        Text(theme.rawValue).tag(theme)
                    }
                }
                .pickerStyle(.segmented)
            }
            Section(header: Text("關於 MacOSMod")) {
                HStack { Text("名稱"); Spacer(); Text("MacOSMod for iPad").foregroundColor(.secondary) }
                HStack { Text("終端機引擎"); Spacer(); Text("JSLinux / WebVM + iSH 工具列").foregroundColor(.secondary) }
            }
        }
    }
}
