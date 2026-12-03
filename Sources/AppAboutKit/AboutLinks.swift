import Foundation

/// 情報欄のリンク先を組み立てる。どれも純粋関数。
public enum AboutLinks {

    /// App Storeのレビューを書く画面。IDが半角数字だけでなければnil。
    public static func reviewURL(appStoreID: String) -> URL? {
        guard !appStoreID.isEmpty, appStoreID.allSatisfy({ $0.isASCII && $0.isNumber }) else {
            return nil
        }
        return URL(string: "https://apps.apple.com/app/id\(appStoreID)?action=write-review")
    }

    /// yuiami.jpに置いたアプリごとのプライバシーポリシー。slugが英小文字・数字・ハイフン以外を含めばnil。
    public static func privacyPolicyURL(slug: String) -> URL? {
        guard !slug.isEmpty, slug.allSatisfy(allowedSlugCharacters.contains) else {
            return nil
        }
        return URL(string: "https://yuiami.jp/\(slug)/privacy-policy/")
    }

    private static let allowedSlugCharacters = Set("abcdefghijklmnopqrstuvwxyz0123456789-")
}
