import SwiftUI
import WebKit

// MARK: - 主程式入口
struct ContentView: View {
    @State private var showMacOS = false
    
    var body: some View {
        ZStack {
            if showMacOS {
                MacOSDesktopView()
                    .transition(.opacity)
            } else {
                AppleBootView()
            }
        }
        .statusBar(hidden: true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                withAnimation(.easeIn(duration: 0.3)) {
                    showMacOS = true
                }
            }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }
}

// MARK: - 10秒白蘋果開機畫面
struct AppleBootView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Image(systemName: "apple.logo")
                .resizable()
                .scaledToFit()
                .frame(width: 95, height: 95)
                .foregroundColor(.white)
                .shadow(color: .white.opacity(0.6), radius: 18)
        }
    }
}

// MARK: - macOS 應用程式類型定義
enum MacAppType: String, CaseIterable, Identifiable {
    case finder = "Finder"
    case safari = "Safari"
    case terminal = "終端機"
    case notes = "備忘錄"
    case calculator = "計算機"
    case settings = "系統設定"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .finder: return "face.smiling.inverse"
        case .safari: return "safari.fill"
        case .terminal: return "apple.terminal.fill"
        case .notes: return "note.text"
        case .calculator: return "plus.forwardslash.minus"
        case .settings: return "gearshape.fill"
        }
    }
    
    var bgColor: Color {
        switch self {
        case .finder: return .blue
        case .safari: return .cyan
        case .terminal: return Color(white: 0.18)
        case .notes: return .yellow
        case .calculator: return .orange
        case .settings: return .gray
        }
    }
}

// MARK: - macOS 互動桌面
struct MacOSDesktopView: View {
    @State private var openApps: [MacAppType] = []
    @State private var activeApp: MacAppType? = nil
    @State private var showAppleMenu = false
    @State private var currentTime = Date()
    @State private var screenBrightness: Double = 1.0
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        ZStack {
            // 1. macOS 經典漸層桌布
            LinearGradient(
                colors: [
                    Color(red: 0.96, green: 0.45, blue: 0.35),
                    Color(red: 0.55, green: 0.25, blue: 0.75),
                    Color(red: 0.12, green: 0.22, blue: 0.55)
                ],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )
            .ignoresSafeArea()
            .onTapGesture {
                showAppleMenu = false
            }
            
            // 桌面右上角捷徑
            VStack(alignment: .trailing, spacing: 18) {
                Button {
                    launchApp(.finder)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "internaldrive.fill")
                            .font(.system(size: 30))
                            .foregroundColor(.white.opacity(0.9))
                            .shadow(radius: 3)
                        Text("Macintosh HD")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(radius: 3)
                    }
                }
                
                Button {
                    launchApp(.terminal)
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "apple.terminal.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.green)
                            .shadow(radius: 3)
                        Text("CloudShell")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .shadow(radius: 3)
                    }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.top, 64)
            .padding(.trailing, 20)
            
            // 2. 已開啟視窗層
            ForEach(openApps) { app in
                MacWindowContainer(
                    app: app,
                    isActive: activeApp == app,
                    brightness: $screenBrightness,
                    onFocus: { activeApp = app },
                    onClose: { closeApp(app) }
                )
                .padding(.top, 56)
                .padding(.bottom, 76)
                .padding(.horizontal, 18)
                .zIndex(activeApp == app ? 10 : 1)
            }
            
            // 3. 頂部選單列 (Menu Bar) 與 底部程式塢 (Dock)
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Button {
                        showAppleMenu.toggle()
                    } label: {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 13, weight: .bold))
                    }
                    
                    Text(activeApp?.rawValue ?? "Finder")
                        .font(.system(size: 12, weight: .bold))
                    
                    Group {
                        Text("檔案")
                        Text("編輯")
                        Text("顯示方式")
                        Text("視窗")
                    }
                    .font(.system(size: 12))
                    .opacity(0.85)
                    
                    Spacer()
                    
                    HStack(spacing: 10) {
                        Image(systemName: "battery.100")
                        Image(systemName: "wifi")
                        Button {
                            launchApp(.safari)
                        } label: {
                            Image(systemName: "magnifyingglass")
                        }
                        Text(currentTime, style: .time)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .font(.system(size: 12))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.top, 22)
                .padding(.bottom, 6)
                .background(.ultraThinMaterial.opacity(0.85))
                
                // 左上角蘋果下拉選單
                if showAppleMenu {
                    HStack {
                        VStack(alignment: .leading, spacing: 10) {
                            Button("關於這部 Mac") {
                                showAppleMenu = false
                                launchApp(.settings)
                            }
                            Divider()
                            Button("系統設定...") {
                                showAppleMenu = false
                                launchApp(.settings)
                            }
                            Button("打開真實 Google CloudShell") {
                                showAppleMenu = false
                                launchApp(.terminal)
                            }
                            Button("關閉所有視窗") {
                                showAppleMenu = false
                                openApps.removeAll()
                                activeApp = nil
                            }
                        }
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                        .padding(12)
                        .frame(width: 205, alignment: .leading)
                        .background(.regularMaterial)
                        .cornerRadius(10)
                        .shadow(radius: 10)
                        .padding(.leading, 10)
                        .padding(.top, 4)
                        
                        Spacer()
                    }
                }
                
                Spacer()
                
                // 底部 macOS Dock 程式塢
                HStack(spacing: 12) {
                    ForEach(MacAppType.allCases) { app in
                        Button {
                            launchApp(app)
                        } label: {
                            VStack(spacing: 4) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(app.bgColor.gradient)
                                        .frame(width: 42, height: 42)
                                        .shadow(color: .black.opacity(0.25), radius: 4, y: 2)
                                    
                                    Image(systemName: app.icon)
                                        .font(.system(size: 20))
                                        .foregroundColor(app == .terminal ? .green : .white)
                                }
                                .scaleEffect(activeApp == app ? 1.12 : 1.0)
                                
                                Circle()
                                    .fill(openApps.contains(app) ? Color.white : Color.clear)
                                    .frame(width: 4, height: 4)
                            }
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 8)
                .padding(.bottom, 4)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 0.8)
                )
                .shadow(color: .black.opacity(0.3), radius: 12)
                .padding(.bottom, 8)
            }
            .zIndex(30)
            
            // 螢幕亮度調整遮罩
            Color.black
                .opacity(1.0 - screenBrightness)
                .ignoresSafeArea()
                .allowsHitTesting(false)
                .zIndex(99)
        }
        .onReceive(timer) { input in
            currentTime = input
        }
    }
    
    private func launchApp(_ app: MacAppType) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
            showAppleMenu = false
            if !openApps.contains(app) {
                openApps.append(app)
            }
            activeApp = app
        }
    }
    
    private func closeApp(_ app: MacAppType) {
        withAnimation(.easeOut(duration: 0.15)) {
            openApps.removeAll { $0 == app }
            if activeApp == app {
                activeApp = openApps.last
            }
        }
    }
}

// MARK: - macOS 視窗外框
struct MacWindowContainer: View {
    let app: MacAppType
    let isActive: Bool
    @Binding var brightness: Double
    let onFocus: () -> Void
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 7) {
                    Button(action: onClose) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 14, height: 14)
                            .overlay(
                                Image(systemName: "xmark")
                                    .font(.system(size: 7, weight: .bold))
                                    .foregroundColor(.black.opacity(0.6))
                            )
                    }
                    Circle().fill(Color.yellow).frame(width: 14, height: 14)
                    Circle().fill(Color.green).frame(width: 14, height: 14)
                }
                
                Button(action: onFocus) {
                    HStack(spacing: 6) {
                        Spacer()
                        Image(systemName: app.icon)
                            .foregroundColor(app == .terminal ? .green : app.bgColor)
                            .font(.system(size: 12))
                        Text(app == .terminal ? "Google Cloud Shell — Linux VM" : app.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.primary)
                        Spacer()
                    }
                }
                .buttonStyle(.plain)
                
                Color.clear.frame(width: 50, height: 14)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color(UIColor.secondarySystemBackground))
            
            Divider()
            
            Group {
                switch app {
                case .safari:
                    SafariBrowserView()
                case .terminal:
                    CloudShellTerminalView()
                case .notes:
                    NotesAppView()
                case .calculator:
                    MacCalculatorView()
                case .finder:
                    FinderAppView()
                case .settings:
                    MacSettingsView(brightness: $brightness)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(app == .terminal ? Color.black : Color(UIColor.systemBackground))
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(isActive ? 0.5 : 0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 16, y: 8)
    }
}

// MARK: - 終端機視窗：支援真實 Google Cloud Shell 與本機模擬一鍵切換
struct CloudShellTerminalView: View {
    @State private var useRealCloudShell = true
    @State private var reloadTrigger = UUID()
    
    // 離線模擬模式狀態
    @State private var commandInput = ""
    @State private var showKeyboard = false
    @State private var logs: [String] = [
        "Offline Local Simulator — macOS zsh v2.4",
        "切換上方「真實 Google Cloud Shell」即可登入真正雲端 Linux VM。",
        "----------------------------------------"
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            // 頂部模式切換工具列
            HStack(spacing: 10) {
                Picker("模式", selection: $useRealCloudShell) {
                    Text("☁️ 真實 Google Cloud Shell").tag(true)
                    Text("💻 離線模擬終端機").tag(false)
                }
                .pickerStyle(.segmented)
                
                if useRealCloudShell {
                    Button {
                        reloadTrigger = UUID()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(6)
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color(white: 0.14))
            
            if useRealCloudShell {
                // 真實 Google Cloud Shell 網頁容器（偽裝 Desktop Safari 確保完整載入並支援 Google 登入）
                RealCloudShellWebView(url: URL(string: "https://shell.cloud.google.com")!)
                    .id(reloadTrigger)
            } else {
                // 本機離線模擬終端機
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(Array(logs.enumerated()), id: \.offset) { index, line in
                                Text(line)
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundColor(line.hasPrefix("student@macbook") ? .cyan : .green)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .id(index)
                            }
                            
                            HStack(spacing: 4) {
                                Text("student@macbook:~$")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundColor(.cyan)
                                Text(commandInput + "▋")
                                    .font(.system(size: 13, design: .monospaced))
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .id("prompt")
                        }
                        .padding(12)
                    }
                    .onChange(of: logs.count) { _, _ in
                        proxy.scrollTo("prompt", anchor: .bottom)
                    }
                }
                .onTapGesture {
                    withAnimation { showKeyboard.toggle() }
                }
                
                HStack(spacing: 8) {
                    ForEach(["help", "ls", "neofetch", "whoami", "clear"], id: \.self) { cmd in
                        Button {
                            runLocalCommand(cmd)
                        } label: {
                            Text(cmd)
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.green.opacity(0.2))
                                .foregroundColor(.green)
                                .cornerRadius(6)
                        }
                    }
                    Spacer()
                    Button(showKeyboard ? "收起鍵盤" : "鍵盤") {
                        withAnimation { showKeyboard.toggle() }
                    }
                    .font(.caption.bold())
                    .foregroundColor(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(white: 0.12))
                
                if showKeyboard {
                    BuiltInKeyboardView(text: $commandInput) {
                        let cmd = commandInput
                        commandInput = ""
                        runLocalCommand(cmd)
                    }
                }
            }
        }
        .background(Color.black)
    }
    
    private func runLocalCommand(_ raw: String) {
        let cmd = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cmd.isEmpty else { return }
        logs.append("student@macbook:~$ \(cmd)")
        
        switch cmd.lowercased() {
        case "help":
            logs.append("可用指令: help, ls, pwd, whoami, uname -a, date, neofetch, clear")
        case "ls":
            logs.append("Desktop/   Documents/   Downloads/   MacOSMod.ipa")
        case "pwd":
            logs.append("/Users/student")
        case "whoami":
            logs.append("student")
        case "uname -a":
            logs.append("Darwin MacBook-Pro.local 24.2.0 arm64 M4-Max")
        case "date":
            logs.append(Date().formatted(date: .complete, time: .standard))
        case "neofetch":
            logs.append("""
               _.-'       '-._      student@macbook
             .'   _.-'''-._   '.    ------------------
            /   .'         '.   \\   OS: macOS Sequoia 15.2
            |  |   macOSMod   |  |  Kernel: Darwin 24.2.0 arm64
            \\   '.         .'   /   Shell: zsh 5.9
             '.   '-.....-'   .'    CPU: Apple M4 Max
               '-.._______..-'      Memory: 36864MiB
            """)
        case "clear":
            logs.removeAll()
        default:
            logs.append("zsh: command not found: \(cmd)")
        }
    }
}

// MARK: - 專用真實 CloudShell WebView（模擬 Mac 桌面 Safari 確保 Google 雲端終端機正常載入）
struct RealCloudShellWebView: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        
        let webView = WKWebView(frame: .zero, configuration: config)
        // 設定 Mac 桌面版 Safari User-Agent，讓 Google Cloud Shell 認為是電腦瀏覽器而非手機受限畫面
        webView.customUserAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15"
        webView.allowsBackForwardNavigationGestures = true
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.load(URLRequest(url: url))
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        // 處理 Google 登入時彈出的新視窗（直接在同一個視窗打開）
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }
    }
}

// MARK: - 1. Safari 瀏覽器（內建螢幕虛擬鍵盤）
struct SafariBrowserView: View {
    @AppStorage("mac_safari_last_url") private var urlInput = "https://www.apple.com/hk"
    @State private var currentURL = URL(string: "https://www.apple.com/hk")!
    @State private var showVirtualKeyboard = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        showVirtualKeyboard.toggle()
                    }
                } label: {
                    HStack {
                        Text(urlInput.isEmpty ? "搜尋或輸入網址..." : urlInput)
                            .font(.system(size: 14))
                            .foregroundColor(urlInput.isEmpty ? .secondary : .primary)
                            .lineLimit(1)
                        Spacer()
                        Image(systemName: showVirtualKeyboard ? "keyboard.chevron.compact.down" : "keyboard")
                            .foregroundColor(.blue)
                            .font(.system(size: 14))
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 34)
                    .background(Color(UIColor.systemBackground))
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(showVirtualKeyboard ? Color.blue : Color.gray.opacity(0.3), lineWidth: 1.2)
                    )
                }
                .buttonStyle(.plain)
                
                if !urlInput.isEmpty {
                    Button {
                        urlInput = ""
                        showVirtualKeyboard = true
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
                
                Button("前往") {
                    withAnimation { showVirtualKeyboard = false }
                    loadURL()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding(8)
            .background(Color(UIColor.systemGray6))
            
            MacWebView(url: currentURL)
            
            if showVirtualKeyboard {
                BuiltInKeyboardView(text: $urlInput) {
                    withAnimation { showVirtualKeyboard = false }
                    loadURL()
                }
                .transition(.move(edge: .bottom))
            }
        }
        .onAppear {
            loadURL()
        }
    }
    
    private func loadURL() {
        var text = urlInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        if !text.hasPrefix("http://") && !text.hasPrefix("https://") {
            if text.contains(".") && !text.contains(" ") {
                text = "https://" + text
            } else {
                let query = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                text = "https://www.google.com/search?q=\(query)"
            }
        }
        if let validURL = URL(string: text) {
            currentURL = validURL
        }
    }
}

// MARK: - 內建螢幕虛擬鍵盤組件
struct BuiltInKeyboardView: View {
    @Binding var text: String
    var onGo: () -> Void
    
    let row1 = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "/"]
    let row2 = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
    let row3 = ["a", "s", "d", "f", "g", "h", "j", "k", "l", "."]
    let row4 = ["z", "x", "c", "v", "b", "n", "m", "?", "="]
    
    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ForEach(["https://", "www.", ".com", ".hk", "google.com", "youtube.com"], id: \.self) { shortcut in
                    Button {
                        text += shortcut
                    } label: {
                        Text(shortcut)
                            .font(.system(size: 12, weight: .medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color(UIColor.systemBackground))
                            .foregroundColor(.primary)
                            .cornerRadius(6)
                    }
                }
                Spacer()
                Button("清空") {
                    text = ""
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.red)
                .padding(.horizontal, 8)
            }
            
            keyboardRow(row1)
            keyboardRow(row2)
            keyboardRow(row3)
            
            HStack(spacing: 5) {
                ForEach(row4, id: \.self) { key in
                    keyButton(key)
                }
                Button {
                    if !text.isEmpty { text.removeLast() }
                } label: {
                    Image(systemName: "delete.left.fill")
                        .font(.system(size: 15))
                        .frame(width: 48, height: 34)
                        .background(Color(UIColor.systemGray3))
                        .foregroundColor(.primary)
                        .cornerRadius(6)
                }
            }
            
            HStack(spacing: 8) {
                Button {
                    text += " "
                } label: {
                    Text("空白鍵")
                        .font(.system(size: 13))
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(Color(UIColor.systemBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(6)
                }
                
                Button(action: onGo) {
                    Text("執行 / 確認")
                        .font(.system(size: 14, weight: .bold))
                        .padding(.horizontal, 20)
                        .frame(height: 34)
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                }
            }
        }
        .padding(8)
        .background(Color(UIColor.systemGray5))
    }
    
    private func keyboardRow(_ keys: [String]) -> some View {
        HStack(spacing: 5) {
            ForEach(keys, id: \.self) { key in
                keyButton(key)
            }
        }
    }
    
    private func keyButton(_ key: String) -> some View {
        Button {
            text += key
        } label: {
            Text(key)
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(Color(UIColor.systemBackground))
                .foregroundColor(.primary)
                .cornerRadius(6)
                .shadow(color: .black.opacity(0.1), radius: 1, y: 1)
        }
    }
}

struct MacWebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.allowsBackForwardNavigationGestures = true
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {
        if uiView.url != url {
            uiView.load(URLRequest(url: url))
        }
    }
}

// MARK: - 2. 備忘錄 App
struct NotesAppView: View {
    @AppStorage("mac_notes_text") private var text = "macOS 備忘錄\n\n點擊右上角「打字編輯」即可輸入內容。"
    @State private var showKeyboard = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("所有 iCloud 備忘錄")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button(showKeyboard ? "收起鍵盤" : "打字編輯") {
                    withAnimation { showKeyboard.toggle() }
                }
                .font(.caption.bold())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(UIColor.systemGray6))
            
            ScrollView {
                Text(text)
                    .font(.system(size: 16))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .onTapGesture {
                withAnimation { showKeyboard = true }
            }
            
            if showKeyboard {
                BuiltInKeyboardView(text: $text) {
                    text += "\n"
                }
            }
        }
    }
}

// MARK: - 3. macOS 計算機
struct MacCalculatorView: View {
    @State private var display = "0"
    @State private var firstNumber: Double = 0
    @State private var operation: String? = nil
    @State private var shouldReset = false
    
    let buttons = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]
    
    var body: some View {
        VStack(spacing: 8) {
            Text(display)
                .font(.system(size: 38, weight: .light))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { item in
                        Button {
                            tapButton(item)
                        } label: {
                            Text(item)
                                .font(.title2.weight(.medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(buttonColor(item))
                                .cornerRadius(10)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(white: 0.15))
    }
    
    private func buttonColor(_ item: String) -> Color {
        if ["÷", "×", "-", "+", "="].contains(item) { return .orange }
        if ["C", "±", "%"].contains(item) { return Color(white: 0.35) }
        return Color(white: 0.25)
    }
    
    private func tapButton(_ item: String) {
        if let _ = Int(item) {
            if display == "0" || shouldReset {
                display = item
                shouldReset = false
            } else {
                display += item
            }
        } else if item == "." {
            if !display.contains(".") { display += "." }
        } else if item == "C" {
            display = "0"
            firstNumber = 0
            operation = nil
        } else if item == "±" {
            if let val = Double(display) {
                display = formatNum(-val)
            }
        } else if item == "%" {
            if let val = Double(display) {
                display = formatNum(val / 100)
            }
        } else if item == "=" {
            let second = Double(display) ?? 0
            var result: Double = second
            switch operation {
            case "+": result = firstNumber + second
            case "-": result = firstNumber - second
            case "×": result = firstNumber * second
            case "÷": result = second != 0 ? firstNumber / second : 0
            default: break
            }
            display = formatNum(result)
            operation = nil
            shouldReset = true
        } else {
            firstNumber = Double(display) ?? 0
            operation = item
            shouldReset = true
        }
    }
    
    private func formatNum(_ val: Double) -> String {
        val.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(val)) : String(val)
    }
}

// MARK: - 4. Finder 檔案總管（連接 iPad 原生 AirDrop 系統服務）
struct FinderAppView: View {
    @AppStorage("mac_notes_text") private var notesText = ""
    @AppStorage("mac_safari_last_url") private var lastURL = "https://www.apple.com/hk"
    @State private var showSystemAirDrop = false
    @State private var itemsToShare: [Any] = []
    
    let items = [
        ("AirDrop", "dot.radiowaves.left.and.right", "點擊開啟系統 AirDrop 傳送檔案與連結"),
        ("應用程式", "square.grid.2x2.fill", "6 個項目"),
        ("桌面", "macwindow", "2 個項目"),
        ("文件", "doc.fill", "備忘錄與文稿"),
        ("下載項目", "arrow.down.circle.fill", "6 個項目"),
        ("iCloud 雲碟", "icloud.fill", "已同步")
    ]
    
    var body: some View {
        List(items, id: \.0) { item in
            Button {
                if item.0 == "AirDrop" {
                    triggerSystemAirDrop()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: item.1)
                        .foregroundColor(item.0 == "AirDrop" ? .cyan : .blue)
                        .font(.title3)
                        .frame(width: 26)
                    VStack(alignment: .leading) {
                        Text(item.0)
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text(item.2)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    if item.0 == "AirDrop" {
                        Text("傳送")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.15))
                            .foregroundColor(.blue)
                            .cornerRadius(6)
                    }
                }
                .padding(.vertical, 3)
            }
        }
        .listStyle(.plain)
        .sheet(isPresented: $showSystemAirDrop) {
            SystemAirDropSheet(activityItems: itemsToShare)
        }
    }
    
    private func triggerSystemAirDrop() {
        var shareList: [Any] = []
        if let url = URL(string: lastURL) {
            shareList.append(url)
        }
        if !notesText.isEmpty {
            shareList.append(notesText)
        }
        if shareList.isEmpty {
            shareList.append("來自 macOS 模擬器的 AirDrop 分享")
        }
        itemsToShare = shareList
        showSystemAirDrop = true
    }
}

struct SystemAirDropSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - 5. 系統設定
struct MacSettingsView: View {
    @Binding var brightness: Double
    @State private var wifiOn = true
    
    var body: some View {
        Form {
            Section("關於這部 Mac") {
                LabeledContent("機型", value: "MacBook Pro (M4 Max)")
                LabeledContent("系統版本", value: "macOS Sequoia 15.2")
                LabeledContent("記憶體", value: "36 GB")
            }
            Section("顯示器與連線") {
                Toggle("Wi-Fi", isOn: $wifiOn)
                HStack {
                    Text("顯示器亮度")
                    Slider(value: $brightness, in: 0.2...1.0)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
