import Foundation
import Testing

@testable import AppAboutKit

/// 情報欄に並べるリンクの順番と、URLがないときの省略。
@Suite("AboutLinkItem")
struct AboutLinkItemTests {

    @Test("フィードバック → レビュー → プライバシーポリシーの順に並べる")
    func order() throws {
        let feedbackURL = try #require(URL(string: "mailto:support@yuiami.jp"))
        let config = AboutConfig(appStoreID: "6761486930", privacyPolicySlug: "froshiki")
        let kinds = AboutLinkItem.items(config: config, feedbackURL: feedbackURL).map(\.kind)
        #expect(kinds == [.feedback, .review, .privacyPolicy])
    }

    @Test("URLがないものは出さない")
    func omits() throws {
        let feedbackURL = try #require(URL(string: "mailto:support@yuiami.jp"))
        let config = AboutConfig(appStoreID: nil, privacyPolicySlug: nil)
        #expect(AboutLinkItem.items(config: config, feedbackURL: feedbackURL).map(\.kind) == [.feedback])
        #expect(AboutLinkItem.items(config: config, feedbackURL: nil).isEmpty)
    }
}
