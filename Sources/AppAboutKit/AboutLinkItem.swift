import Foundation

/// 情報欄に並べる外部リンクの1行。
struct AboutLinkItem: Identifiable, Equatable {
    enum Kind: String {
        case feedback
        case review
        case privacyPolicy
    }

    let kind: Kind
    let url: URL

    var id: Kind { kind }

    var systemImage: String {
        switch kind {
        case .feedback: "envelope"
        case .review: "star"
        case .privacyPolicy: "hand.raised"
        }
    }

    var title: String {
        switch kind {
        case .feedback: AboutText.sendFeedback.localized()
        case .review: AboutText.rateOnAppStore.localized()
        case .privacyPolicy: AboutText.privacyPolicy.localized()
        }
    }

    /// 設定から行を並べる。順番はフィードバック → レビュー → プライバシーポリシーで、URLがないものは出さない。
    static func items(config: AboutConfig, feedbackURL: URL?) -> [AboutLinkItem] {
        if feedbackURL == nil {
            AboutLog.logger.error("フィードバックのURLが作れないので、行を出さない")
        }
        return [
            feedbackURL.map { AboutLinkItem(kind: .feedback, url: $0) },
            config.reviewURL.map { AboutLinkItem(kind: .review, url: $0) },
            config.privacyPolicyURL.map { AboutLinkItem(kind: .privacyPolicy, url: $0) },
        ].compactMap { $0 }
    }

    /// 実行中のアプリの情報でフィードバックのURLを作って並べる。
    static func items(config: AboutConfig) -> [AboutLinkItem] {
        items(config: config, feedbackURL: FeedbackMail.url(address: config.feedbackAddress))
    }
}
