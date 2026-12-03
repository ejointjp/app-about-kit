import Testing

@testable import AppAboutKit

/// レビューとプライバシーポリシーのURLの組み立て。
@Suite("AboutLinks")
struct AboutLinksTests {

    @Test("レビューのURLを組み立てる")
    func reviewURL() {
        #expect(
            AboutLinks.reviewURL(appStoreID: "6761486930")?.absoluteString
                == "https://apps.apple.com/app/id6761486930?action=write-review"
        )
    }

    @Test("半角数字だけでないIDはnil", arguments: ["", "abc", "123 ", "１２３", "12/3"])
    func invalidAppStoreID(id: String) {
        #expect(AboutLinks.reviewURL(appStoreID: id) == nil)
    }

    @Test("プライバシーポリシーのURLを組み立てる")
    func privacyPolicyURL() {
        #expect(
            AboutLinks.privacyPolicyURL(slug: "froshiki")?.absoluteString
                == "https://yuiami.jp/froshiki/privacy-policy/"
        )
        #expect(
            AboutLinks.privacyPolicyURL(slug: "link-canary")?.absoluteString
                == "https://yuiami.jp/link-canary/privacy-policy/"
        )
    }

    @Test("英小文字・数字・ハイフン以外を含むslugはnil", arguments: ["", "Froshiki", "../x", "a b"])
    func invalidSlug(slug: String) {
        #expect(AboutLinks.privacyPolicyURL(slug: slug) == nil)
    }
}
