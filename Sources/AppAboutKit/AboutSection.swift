import SwiftUI

/// 1ページ型の設定とiOSの`Form`に入れる「アプリ情報」セクション。`Form`の一番下に置く。
///
/// iOSではライセンス情報を`NavigationLink`で開くので、`NavigationStack`の中で使うこと。
public struct AboutSection: View {
    private let config: AboutConfig

    #if os(macOS)
        @State private var showsLicenses = false
    #endif

    public init(config: AboutConfig) {
        self.config = config
    }

    public var body: some View {
        Section {
            ForEach(AboutLinkItem.items(config: config)) { item in
                AboutLinkRow(item: item)
            }
            if !config.licenses.isEmpty {
                licensesRow
            }
            LabeledContent {
                // 問い合わせのときにコピーできるよう選択可能にする
                Text(verbatim: AppInfo.version())
                    .textSelection(.enabled)
            } label: {
                Text(verbatim: AboutText.version.localized())
            }
        } header: {
            Text(verbatim: AboutText.appInfo.localized())
        } footer: {
            copyrightFooter
        }
    }

    @ViewBuilder private var licensesRow: some View {
        #if os(macOS)
            Button {
                showsLicenses = true
            } label: {
                AboutRowLabel(
                    systemImage: "doc.text", title: AboutText.acknowledgements.localized(), accessory: "chevron.right"
                )
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showsLicenses) {
                LicensesView(licenses: config.licenses)
            }
        #else
            NavigationLink {
                LicensesView(licenses: config.licenses)
            } label: {
                AboutRowLabel(systemImage: "doc.text", title: AboutText.acknowledgements.localized())
            }
        #endif
    }

    @ViewBuilder private var copyrightFooter: some View {
        let text = AppInfo.copyright()
        if !text.isEmpty {
            // 著作権は翻訳しない
            Text(verbatim: text)
        }
    }
}

#if DEBUG
    #Preview {
        Form {
            AboutSection(config: AboutConfig(appStoreID: "6761486930", privacyPolicySlug: "froshiki"))
        }
        .formStyle(.grouped)
    }
#endif
