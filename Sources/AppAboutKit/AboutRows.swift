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
            Image(systemName: systemImage)
                .frame(width: 20)
                .foregroundStyle(.secondary)
            Text(verbatim: title)
                .foregroundStyle(.primary)
            Spacer()
            if let accessory {
                Image(systemName: accessory)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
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
            openURL(item.url)
        } label: {
            AboutRowLabel(
                systemImage: item.systemImage, title: item.title, accessory: "arrow.up.right", padding: padding
            )
        }
        .aboutRowButtonStyle()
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
