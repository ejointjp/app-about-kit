import Foundation

/// ライセンスの参照先（`License.link`）の見せ方。
enum LicenseLinkAction: Equatable {
    /// `openURL`で開く（Webのページ）。
    case open(URL)
    /// 同梱ファイルを既定のアプリで開く（macOS）。SwiftUIの`openURL`にfile URLを渡すと、サンドボックスの
    /// アプリでは何も起きない（Froshiki、macOS 27.0.1で確かめた）ので、`NSWorkspace`で開く。
    case openFile(URL)
    /// 同梱ファイルの中身を、アプリの中の画面で見せる（iOS）。iOSでは`openURL`にアプリ内のfile URLを渡しても
    /// 開けない（`accepted`が`false`になり、何も起きない）ため。
    case showText(String)

    /// 実行中のOSでの見せ方。読めない同梱ファイルならログに残してnil（ボタンを出さない）。
    static func make(link: URL) -> LicenseLinkAction? {
        #if os(macOS)
            make(link: link, readsFileInline: false)
        #else
            make(link: link, readsFileInline: true)
        #endif
    }

    /// file URLを、`readsFileInline`がtrueなら中身をUTF-8のテキストとして読み、falseなら既定のアプリで開く。
    /// 読むときに、ファイルがない、UTF-8として読めない、空、のどれかならログに残してnil。
    static func make(link: URL, readsFileInline: Bool) -> LicenseLinkAction? {
        guard link.isFileURL else {
            return .open(link)
        }
        guard readsFileInline else {
            return .openFile(link)
        }
        let text: String
        do {
            text = try String(contentsOf: link, encoding: .utf8)
        } catch {
            AboutLog.logger.error(
                "ライセンスの同梱ファイルが読めないので、ボタンを出さない: \(link.lastPathComponent, privacy: .public) \(String(describing: error), privacy: .public)"
            )
            return nil
        }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            AboutLog.logger.error(
                "ライセンスの同梱ファイルが空なので、ボタンを出さない: \(link.lastPathComponent, privacy: .public)"
            )
            return nil
        }
        return .showText(text)
    }
}
