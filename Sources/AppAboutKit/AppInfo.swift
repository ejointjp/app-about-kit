import Foundation

/// アプリ自身のメタ情報。値はハードコードせず`Bundle`から読む。
///
/// 情報源は各アプリの`project.yml`（`MARKETING_VERSION` / `CURRENT_PROJECT_VERSION` /
/// `NSHumanReadableCopyright`）で、Info.plistを経由して`Bundle`に入る。
public enum AppInfo {

    /// 表示用のバージョン文字列を組み立てる（例: `1.7.0 (26)`）。
    ///
    /// `Bundle`に触らない純粋関数にしてあるのでテストできる。ビルド番号を併記しておくと
    /// TestFlightやデバッグのときに版を判別できる。空文字は読めなかった（nil）のと同じに扱う。
    public static func versionString(marketing: String?, build: String?) -> String {
        // 空文字を通すと「 (26)」や「1.7.0 ()」になる
        let marketing = marketing.flatMap { $0.isEmpty ? nil : $0 }
        let build = build.flatMap { $0.isEmpty ? nil : $0 }
        return switch (marketing, build) {
        case (let marketing?, let build?):
            "\(marketing) (\(build))"
        case (let marketing?, nil):
            marketing
        default:
            "—"
        }
    }

    /// バンドルから読んだバージョン文字列。
    public static func version(in bundle: Bundle = .main) -> String {
        versionString(
            marketing: bundle.infoDictionary?["CFBundleShortVersionString"] as? String,
            build: bundle.infoDictionary?["CFBundleVersion"] as? String
        )
    }

    /// バンドルから読んだ著作権表記。翻訳しないので、画面では`Text(verbatim:)`で出す。
    public static func copyright(in bundle: Bundle = .main) -> String {
        bundle.infoDictionary?["NSHumanReadableCopyright"] as? String ?? ""
    }

    /// バンドルから読んだアプリ名。訳された`CFBundleDisplayName`を優先し、なければ`CFBundleName`。
    public static func appName(in bundle: Bundle = .main) -> String {
        let displayKey = "CFBundleDisplayName"
        return appNameString(
            displayName: bundle.localizedInfoDictionary?[displayKey] as? String
                ?? bundle.infoDictionary?[displayKey] as? String,
            bundleName: bundle.infoDictionary?["CFBundleName"] as? String
        )
    }

    /// 表示名が空でなければ表示名、そうでなければバンドル名。
    static func appNameString(displayName: String?, bundleName: String?) -> String {
        if let displayName, !displayName.isEmpty {
            return displayName
        }
        return bundleName ?? ""
    }
}
