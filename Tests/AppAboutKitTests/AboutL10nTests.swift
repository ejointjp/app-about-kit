import Testing

@testable import AppAboutKit

/// パッケージの文言を、アプリの言語に合わせて引けるか。
@Suite("AboutL10n")
struct AboutL10nTests {

    @Test("アプリの言語がそのままあれば、その言語を使う")
    func exactMatch() {
        #expect(AboutL10n.resolve(appLanguage: "ja", available: ["ja", "en"]) == "ja")
        #expect(AboutL10n.resolve(appLanguage: "en", available: ["ja", "en"]) == "en")
    }

    @Test("地域付きの言語は、後ろから削って探す")
    func stripsRegion() {
        #expect(AboutL10n.resolve(appLanguage: "ja-JP", available: ["ja", "en"]) == "ja")
        #expect(AboutL10n.resolve(appLanguage: "zh-Hant-TW", available: ["zh-Hant", "en"]) == "zh-Hant")
    }

    @Test("パッケージにない言語、Base、言語なしなら原文（nil）")
    func fallsBackToSource() {
        #expect(AboutL10n.resolve(appLanguage: "fr", available: ["ja", "en"]) == nil)
        #expect(AboutL10n.resolve(appLanguage: "Base", available: ["ja", "en"]) == nil)
        #expect(AboutL10n.resolve(appLanguage: nil, available: ["ja", "en"]) == nil)
    }

    @Test("日本語を指定すると訳を引く")
    func japanese() {
        #expect(AboutText.sendFeedback.localized("ja") == "フィードバックを送る")
        #expect(AboutText.versionFormat.localized("ja") == "バージョン%@")
        #expect(AboutText.copyVersion.localized("ja") == "バージョンをコピー")
    }

    @Test("英語か言語なしなら原文を返す")
    func source() {
        #expect(AboutText.sendFeedback.localized("en") == "Send Feedback")
        #expect(AboutText.sendFeedback.localized(nil) == "Send Feedback")
    }

    @Test("すべての文言に日本語訳がある", arguments: AboutText.allCases)
    func everyTextHasJapanese(text: AboutText) {
        #expect(text.localized("ja") != text.rawValue)
    }
}
