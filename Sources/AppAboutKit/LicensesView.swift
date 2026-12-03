import SwiftUI

/// ライセンス情報の一覧。macOSはシートで、iOSはナビゲーションの先で開く。
struct LicensesView: View {
    let licenses: [License]

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        #if os(macOS)
            VStack(spacing: 0) {
                HStack {
                    Text(verbatim: AboutText.acknowledgements.localized())
                        .font(.headline)
                    Spacer()
                    // Returnで閉じる（Escは下のonExitCommand）
                    Button(AboutText.done.localized()) { dismiss() }
                        .buttonStyle(.borderless)
                        .keyboardShortcut(.defaultAction)
                }
                .padding()

                Divider()

                ScrollView {
                    entries.padding(20)
                }
            }
            .frame(width: 480, height: 480)
            .onExitCommand { dismiss() }
        #else
            ScrollView {
                entries.padding(20)
            }
            .navigationTitle(AboutText.acknowledgements.localized())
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

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: license.name)
                .font(.headline)
            Text(verbatim: license.kind)
                .font(.caption)
                .foregroundStyle(.secondary)
            if !license.text.isEmpty {
                Text(verbatim: license.text)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            if let link = license.link {
                Button {
                    openURL(link)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.text")
                            .frame(width: 20)
                        Text(
                            verbatim: link.isFileURL
                                ? AboutText.viewFullLicense.localized() : AboutText.visitWebsite.localized()
                        )
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
