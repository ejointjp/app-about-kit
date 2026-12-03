import Foundation

/// フィードバックのメール（mailto）を組み立てる。
///
/// 本文の下に、アプリとOSのバージョン、機種、言語を入れておき、問い合わせの聞き返しを減らす。
public enum FeedbackMail {

    /// 実行中のアプリと端末の情報で、mailtoのURLを組み立てる。
    public static func url(address: String) -> URL? {
        url(
            address: address,
            appName: AppInfo.appName(),
            version: AppInfo.version(),
            device: .current,
            language: AboutL10n.language
        )
    }

    /// mailtoのURLを組み立てる。件名と本文の文言は`language`の言語で引く（nilなら英語の原文）。
    static func url(
        address: String,
        appName: String,
        version: String,
        device: DeviceInfo,
        language: String?
    ) -> URL? {
        let subject = String(format: AboutText.feedbackSubjectFormat.localized(language), appName)
        let body = """
            \(AboutText.feedbackPlaceholder.localized(language))



            ---
            \(AboutText.mailApp.localized(language)): \(appName) \(version)
            OS: \(device.osName) \(device.osVersion)
            \(AboutText.mailDevice.localized(language)): \(device.model)
            \(AboutText.mailLanguage.localized(language)): \(language ?? "en")
            """
        guard let encodedSubject = encode(subject), let encodedBody = encode(body) else {
            AboutLog.logger.error("フィードバックの件名か本文を符号化できない")
            return nil
        }
        return URL(string: "mailto:\(address)?subject=\(encodedSubject)&body=\(encodedBody)")
    }

    /// RFC 3986の非予約文字以外をすべて%エンコードする。
    ///
    /// `URLComponents`の`queryItems`は`&`と`=`を符号化しないので、アプリ名や本文にあると
    /// 問い合わせの項目が壊れる。だから使わない。
    static func encode(_ text: String) -> String? {
        text.addingPercentEncoding(withAllowedCharacters: unreserved)
    }

    private static let unreserved = CharacterSet(
        charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    )
}
