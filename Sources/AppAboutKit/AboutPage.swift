#if os(macOS)
    import AppKit
    import SwiftUI

    /// 複数ページ型の設定の「情報」ページ。アイコン・アプリ名・バージョンの見出し、リンク、
    /// ライセンス情報、著作権の順に並べる。
    ///
    /// ほかのページと見た目を揃えるため、`Form`の`.grouped`で出す。見出しはセクションのヘッダー、
    /// 著作権はフッターにする。
    public struct AboutPage: View {
        private let config: AboutConfig

        @State private var licensesSheet: LicensesSheet?
        @State private var hostWindow = HostWindow()

        public init(config: AboutConfig) {
            self.config = config
        }

        public var body: some View {
            Form {
                Section {
                    ForEach(AboutLinkItem.items(config: config)) { item in
                        AboutLinkRow(item: item)
                    }
                    if !config.licenses.isEmpty {
                        Button {
                            // シートが設定ウインドウからはみ出さないよう、開くときのウインドウに合わせる
                            licensesSheet = LicensesSheet(size: LicensesSheetSize.fitting(window: hostWindow.window))
                        } label: {
                            AboutRowLabel(
                                systemImage: "doc.text",
                                title: AboutText.acknowledgements.localized(),
                                accessory: "chevron.right"
                            )
                        }
                        .buttonStyle(.plain)
                        .background(HostWindowReader(host: hostWindow))
                    }
                } header: {
                    header
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                } footer: {
                    copyright
                        .frame(maxWidth: .infinity)
                }
            }
            .formStyle(.grouped)
            .sheet(item: $licensesSheet) { sheet in
                LicensesView(licenses: config.licenses, sheetSize: sheet.size)
            }
        }

        private var header: some View {
            VStack(spacing: 10) {
                appIcon
                    .frame(width: 80, height: 80)
                Text(verbatim: AppInfo.appName())
                    .font(.title2.bold())
                // 問い合わせのときにコピーできるよう、右クリックに「バージョンをコピー」を出す。
                // `.textSelection(.enabled)`は使わない。閉じた設定ウインドウの中で情報タブが描かれると
                // （アプリメニューの「◯◯について」で、タブを書き換えてから設定を開いたとき）、
                // 文字が上下反転して描かれた（Froshiki、macOS 27.0.1）
                Text(verbatim: String(format: AboutText.versionFormat.localized(), AppInfo.version()))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .contextMenu {
                        Button {
                            Self.copyVersion()
                        } label: {
                            Text(verbatim: AboutText.copyVersion.localized())
                        }
                    }
            }
        }

        /// 見出しのアイコン。`NSApp.applicationIconImage`はシステムのアイコンのスタイル（ダークなど）に従い、
        /// ウインドウのライト・ダークには追従しない。アイコンを描くときのアピアランスを指定する公開APIもない。
        /// そこで、ライト用とダーク用を持つ画像をアプリから受け取れるようにしている。
        @ViewBuilder private var appIcon: some View {
            if let resource = config.appIcon {
                Image(resource)
                    .resizable()
            } else if let icon = NSApp.applicationIconImage {
                Image(nsImage: icon)
                    .resizable()
            }
        }

        /// バージョン（`1.7.0 (26)`の形）をクリップボードに書く。書けなければログに残す。
        private static func copyVersion() {
            let pasteboard = NSPasteboard.general
            pasteboard.clearContents()
            if !pasteboard.setString(AppInfo.version(), forType: .string) {
                AboutLog.logger.error("バージョンをクリップボードに書けなかった")
            }
        }

        @ViewBuilder private var copyright: some View {
            let text = AppInfo.copyright()
            if !text.isEmpty {
                // 著作権は翻訳しない
                Text(verbatim: text)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
    }

    #if DEBUG
        #Preview {
            AboutPage(config: AboutConfig(appStoreID: "6761486930", privacyPolicySlug: "froshiki"))
                .frame(width: 480, height: 560)
        }
    #endif
#endif
