import SwiftUI

#if os(macOS)
    import AppKit
#endif

/// ライセンス情報の一覧。macOSはシートで、iOSはナビゲーションの先で開く。
struct LicensesView: View {
    let licenses: [License]
    /// macOSのシートの大きさ。開くときのウインドウに合わせる（`LicensesSheetSize`）。iOSでは使わない。
    var sheetSize = LicensesSheetSize.maximum

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        #if os(macOS)
            VStack(spacing: 0) {
                HStack {
                    Text(verbatim: AboutText.acknowledgements.localized())
                        .font(.headline)
                    Spacer()
                    // Returnで閉じる（Escは下のonExitCommand）
                    Button {
                        dismiss()
                    } label: {
                        Text(verbatim: AboutText.done.localized())
                    }
                    .buttonStyle(.borderless)
                    .keyboardShortcut(.defaultAction)
                }
                .padding()

                Divider()

                ScrollView {
                    entries.padding(20)
                }
            }
            .frame(width: sheetSize.width, height: sheetSize.height)
            .onExitCommand { dismiss() }
        #else
            ScrollView {
                entries.padding(20)
            }
            .navigationTitle(Text(verbatim: AboutText.acknowledgements.localized()))
            .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var entries: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(licenses) { license in
                LicenseEntry(license: license)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// ライセンス情報の1項目。名前、種類、本文、参照先のボタン。
private struct LicenseEntry: View {
    let license: License
    /// 参照先の見せ方。参照先がないか、読めない同梱ファイルならnilで、ボタンを出さない。
    private let linkAction: LicenseLinkAction?

    @Environment(\.openURL) private var openURL

    init(license: License) {
        self.license = license
        linkAction = license.link.flatMap { LicenseLinkAction.make(link: $0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: license.name)
                .font(.headline)
            if !license.kind.isEmpty {
                Text(verbatim: license.kind)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if !license.text.isEmpty {
                Text(verbatim: license.text)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            if let linkAction {
                linkButton(linkAction)
            }
        }
    }

    @ViewBuilder private func linkButton(_ action: LicenseLinkAction) -> some View {
        switch action {
        case .open(let url):
            Button {
                openURL.openLoggingRejection(
                    url, description: "ライセンス「\(license.name)」の参照先 \(url.absoluteString)"
                )
            } label: {
                LicenseLinkLabel(title: AboutText.visitWebsite.localized(), accessory: "arrow.up.right")
            }
            .buttonStyle(.plain)
        case .openFile(let url):
            Button {
                openFile(url)
            } label: {
                LicenseLinkLabel(title: AboutText.viewFullLicense.localized(), accessory: "arrow.up.right")
            }
            .buttonStyle(.plain)
        case .showText(let text):
            NavigationLink {
                LicenseTextView(name: license.name, text: text)
            } label: {
                LicenseLinkLabel(title: AboutText.viewFullLicense.localized(), accessory: "chevron.right")
            }
            .buttonStyle(.plain)
        }
    }

    /// 同梱ファイルを既定のアプリで開く。開けなければログに残す。
    private func openFile(_ url: URL) {
        #if os(macOS)
            // SwiftUIの`openURL`では、サンドボックスのアプリからfile URLを渡しても何も起きないので、
            // `NSWorkspace`を直接呼ぶ（`LicenseLinkAction.openFile`）
            if !NSWorkspace.shared.open(url) {
                AboutLog.logger.error(
                    "ライセンスの同梱ファイルを開けなかった: \(license.name, privacy: .public) \(url.lastPathComponent, privacy: .public)"
                )
            }
        #else
            // iOSは中身を読んで見せる（`showText`）ので、ここには来ない
            openURL.openLoggingRejection(url, description: "ライセンス「\(license.name)」の同梱ファイル")
        #endif
    }
}

/// 参照先のボタンの見た目。左に`doc.text`、右に開き方を表す飾りのアイコン。
private struct LicenseLinkLabel: View {
    let title: String
    /// 右端のアイコン。外へ開くなら`arrow.up.right`、アプリの中で開くなら`chevron.right`。
    let accessory: String

    var body: some View {
        HStack(spacing: 4) {
            // アイコンは飾り。VoiceOverにはボタンの名前だけを読ませる
            Image(systemName: "doc.text")
                .frame(width: 20)
                .accessibilityHidden(true)
            Text(verbatim: title)
            Spacer()
            Image(systemName: accessory)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        // Spacerの部分も押せるようにする
        .contentShape(Rectangle())
    }
}

/// 同梱ファイルの全文。iOSで、ライセンス情報の一覧からナビゲーションで開く。
private struct LicenseTextView: View {
    let name: String
    let text: String

    var body: some View {
        ScrollView {
            Text(verbatim: text)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
        }
        .navigationTitle(Text(verbatim: name))
        #if !os(macOS)
            .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}
