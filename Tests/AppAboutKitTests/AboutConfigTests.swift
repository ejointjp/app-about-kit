import Testing

@testable import AppAboutKit

/// アプリごとの設定から、出す行のURLが決まるか。
@Suite("AboutConfig")
struct AboutConfigTests {

    @Test("IDとslugからURLを作り、宛先は共通の窓口になる")
    func buildsURLs() {
        let config = AboutConfig(appStoreID: "6761486930", privacyPolicySlug: "froshiki")
        #expect(config.reviewURL?.absoluteString == "https://apps.apple.com/app/id6761486930?action=write-review")
        #expect(config.privacyPolicyURL?.absoluteString == "https://yuiami.jp/froshiki/privacy-policy/")
        #expect(config.feedbackAddress == "support@yuiami.jp")
        #expect(config.licenses.isEmpty)
    }

    @Test("IDやslugがなければnil（行を出さない）")
    func omitsMissing() {
        let config = AboutConfig(appStoreID: nil, privacyPolicySlug: nil)
        #expect(config.reviewURL == nil)
        #expect(config.privacyPolicyURL == nil)
    }

    @Test("不正なIDやslugもnil（行を出さない）")
    func omitsInvalid() {
        let config = AboutConfig(appStoreID: "abc", privacyPolicySlug: "Bad Slug")
        #expect(config.reviewURL == nil)
        #expect(config.privacyPolicyURL == nil)
    }
}

/// 見出しのアイコンを指定しなければ、アプリのアイコンを使う（nil）。
@Suite("AboutConfig.appIcon")
struct AboutConfigAppIconTests {

    @Test("既定ではアイコンを指定しない")
    func defaultsToNil() {
        #expect(AboutConfig(appStoreID: nil, privacyPolicySlug: nil).appIcon == nil)
    }
}
