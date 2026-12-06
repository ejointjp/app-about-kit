import Foundation

/// パッケージの文言を、アプリが実際に使っている言語で引く。
///
/// `Bundle.module`の文言は、何もしないと端末の言語で選ばれる。日本語だけのアプリを英語環境で
/// 開くと、アプリ本体は日本語、情報欄だけ英語、と混ざる。そこでアプリ（`Bundle.main`）が選んだ
/// 言語の`.lproj`から引き、`.lproj`や訳が見つからなければキー（英語の原文）をそのまま返す。
/// 英語の`en.lproj`もビルドでできる（Xcodeと`swift build`で確かめた）が、原文はキーと同じなので、
/// `en.lproj`がなくても英語で出る。
enum AboutL10n {

    /// アプリの言語とパッケージが持つ言語から、引く言語を1つ選ぶ。nilなら原文（英語）を使う。
    ///
    /// `ja-JP`のように地域が付いていれば、後ろから削って`ja`まで探す。
    static func resolve(appLanguage: String?, available: [String]) -> String? {
        guard let appLanguage, appLanguage != "Base" else {
            return nil
        }
        var parts = appLanguage.split(separator: "-").map(String.init)
        while !parts.isEmpty {
            let candidate = parts.joined(separator: "-")
            if available.contains(candidate) {
                return candidate
            }
            parts.removeLast()
        }
        return nil
    }

    /// 今のアプリで使う言語。アプリの言語は起動中に変わらないので、最初に1回だけ決める。
    static let language: String? = resolve(
        appLanguage: Bundle.main.preferredLocalizations.first,
        available: Bundle.module.localizations
    )

    /// `key`の訳を`language`の言語で引く。訳がなければ`key`（英語の原文）を返す。
    static func string(_ key: String, language: String?) -> String {
        guard let language,
            let path = Bundle.module.path(forResource: language, ofType: "lproj"),
            let bundle = Bundle(path: path)
        else {
            return key
        }
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }
}

/// パッケージが画面とメールに出す文言。値は英語の原文で、`Localizable.xcstrings`のキーと同じ。
enum AboutText: String, CaseIterable, Sendable {
    case appInfo = "App Info"
    case aboutFormat = "About %@"
    case sendFeedback = "Send Feedback"
    case rateOnAppStore = "Rate on App Store"
    case privacyPolicy = "Privacy Policy"
    case acknowledgements = "Acknowledgements"
    case version = "Version"
    case versionFormat = "Version %@"
    case copyVersion = "Copy Version"
    case done = "Done"
    case viewFullLicense = "View Full License"
    case visitWebsite = "Visit Website"
    case feedbackSubjectFormat = "[%@] Feedback"
    case feedbackPlaceholder = "(Write your feedback here)"
    case mailApp = "App"
    case mailDevice = "Device"
    case mailLanguage = "Language"

    /// `language`の言語の文言。省略するとアプリの言語を使う。
    func localized(_ language: String? = AboutL10n.language) -> String {
        AboutL10n.string(rawValue, language: language)
    }
}
