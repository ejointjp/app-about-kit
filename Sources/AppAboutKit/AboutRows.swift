import SwiftUI

/// 情報欄の1行の見た目。左にSF Symbol、右に飾りのアイコン（外へ開くなら`arrow.up.right`）。
/// `AboutPage`と`AboutSection`で共通に使う。
struct AboutRowLabel: View {
    let systemImage: String
    let title: String
    /// 右端のアイコン。nilなら出さない（iOSの`NavigationLink`は自前の矢印を出すため）。
    var accessory: String?
    /// 行の内側の余白。`AboutPage`は自前で余白を取り、`Form`の中では0にする。
    var padding = EdgeInsets()

    var body: some View {
        HStack {
            // アイコンは飾り。VoiceOverには行の名前だけを読ませる
            Image(systemName: systemImage)
                .frame(width: 20)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(verbatim: title)
                .foregroundStyle(.primary)
            Spacer()
            if let accessory {
                Image(systemName: accessory)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .padding(padding)
        .contentShape(Rectangle())
    }
}

/// 外へ開くリンクの行。
struct AboutLinkRow: View {
    let item: AboutLinkItem
    var padding = EdgeInsets()

    @Environment(\.openURL) private var openURL

    var body: some View {
        Button {
            // mailtoは本文に端末の情報を含んで長いので、URLではなく行の種類をログに書く
            openURL.openLoggingRejection(item.url, description: item.kind.rawValue)
        } label: {
            AboutRowLabel(
                systemImage: item.systemImage, title: item.title, accessory: "arrow.up.right", padding: padding
            )
        }
        .aboutRowButtonStyle()
    }
}

extension OpenURLAction {
    /// `url`を開く。断られたら（受け取るアプリがないなど）黙って捨てず、ログに残す。
    /// - Parameter description: ログに書く、何を開こうとしたかの説明。
    func openLoggingRejection(_ url: URL, description: String) {
        self(url) { accepted in
            if !accepted {
                AboutLog.logger.error("URLを開けなかった: \(description, privacy: .public)")
            }
        }
    }
}

extension View {
    /// macOSでは素の`Button`が押しボタンの見た目になるので、行として見せるために外す。
    /// iOSの`Form`では既定のままにして、タップしたときの行のハイライトを残す。
    func aboutRowButtonStyle() -> some View {
        #if os(macOS)
            buttonStyle(.plain)
        #else
            self
        #endif
    }
}
