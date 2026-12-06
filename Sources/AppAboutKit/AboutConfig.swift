import DeveloperToolsSupport
import Foundation

/// アプリごとに違う情報欄の設定。
public struct AboutConfig: Sendable {
    /// フィードバックの既定の宛先（全アプリ共通）。
    public static let defaultFeedbackAddress = "support@yuiami.jp"

    /// App Storeのレビュー画面。nilなら行を出さない（未公開、またはIDが不正）。
    public let reviewURL: URL?
    /// プライバシーポリシー。nilなら行を出さない（ページがまだない、またはslugが不正）。
    public let privacyPolicyURL: URL?
    /// フィードバックの宛先。
    public let feedbackAddress: String
    /// ライセンス情報に並べる項目。空なら行を出さない。
    public let licenses: [License]
    /// 情報ページの見出しに出すアプリアイコン。ライト用とダーク用を持つアセットカタログの画像を渡す。
    /// nilなら`NSApp.applicationIconImage`を出す（システムのアイコンのスタイルに従い、ウインドウのモードには追従しない）。
    public let appIcon: ImageResource?

    /// - Parameters:
    ///   - appStoreID: App StoreのID（半角数字だけ）。未公開ならnil。
    ///   - privacyPolicySlug: `https://yuiami.jp/<slug>/privacy-policy/`の`<slug>`。ページがなければnil。
    ///   - feedbackAddress: フィードバックの宛先。
    ///   - licenses: ライセンス情報に並べる項目。
    ///   - appIcon: 情報ページの見出しに出すアイコン（ライト用とダーク用を持つ画像）。nilならアプリのアイコン。
    public init(
        appStoreID: String?,
        privacyPolicySlug: String?,
        feedbackAddress: String = AboutConfig.defaultFeedbackAddress,
        licenses: [License] = [],
        appIcon: ImageResource? = nil
    ) {
        reviewURL = appStoreID.flatMap { id in
            guard let url = AboutLinks.reviewURL(appStoreID: id) else {
                AboutLog.logger.error("App Store IDが不正なので、レビューの行を出さない: \(id, privacy: .public)")
                return nil
            }
            return url
        }
        privacyPolicyURL = privacyPolicySlug.flatMap { slug in
            guard let url = AboutLinks.privacyPolicyURL(slug: slug) else {
                AboutLog.logger.error("slugが不正なので、プライバシーポリシーの行を出さない: \(slug, privacy: .public)")
                return nil
            }
            return url
        }
        self.feedbackAddress = feedbackAddress
        self.licenses = licenses
        self.appIcon = appIcon
    }
}
