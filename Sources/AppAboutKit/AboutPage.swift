#if os(macOS)
    import AppKit
    import SwiftUI

    /// 複数ページ型の設定の「情報」ページ。アイコン・アプリ名・バージョンの見出し、リンク、
    /// ライセンス情報、著作権の順に並べる。
    public struct AboutPage: View {
        private let config: AboutConfig

        @State private var showsLicenses = false

        public init(config: AboutConfig) {
            self.config = config
        }

        private static let rowPadding = EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16)

        public var body: some View {
            let links = AboutLinkItem.items(config: config)
            VStack(spacing: 0) {
                header
                    .padding(.vertical, 28)

                Divider()

                VStack(spacing: 4) {
                    ForEach(links) { item in
                        if item.id != links.first?.id {
                            Divider().padding(.leading, 36)
                        }
                        AboutLinkRow(item: item, padding: Self.rowPadding)
                    }
                }
                .padding(.vertical, 8)

                Divider()

                if !config.licenses.isEmpty {
                    Button {
                        showsLicenses = true
                    } label: {
                        AboutRowLabel(
                            systemImage: "doc.text",
                            title: AboutText.acknowledgements.localized(),
                            accessory: "chevron.right",
                            padding: Self.rowPadding
                        )
                    }
                    .buttonStyle(.plain)

                    Divider()
                }

                Spacer()

                copyright
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .sheet(isPresented: $showsLicenses) {
                LicensesView(licenses: config.licenses)
            }
        }

        private var header: some View {
            VStack(spacing: 10) {
                if let icon = NSApp.applicationIconImage {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 80, height: 80)
                }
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
                    .padding(.bottom, 16)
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
