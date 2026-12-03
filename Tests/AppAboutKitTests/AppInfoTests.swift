import Testing

@testable import AppAboutKit

/// バージョン文字列とアプリ名の組み立て。Bundleに触らない純粋関数だけを対象にする。
@Suite("AppInfo")
struct AppInfoTests {

    @Test("バージョンとビルド番号を併記する")
    func versionAndBuild() {
        #expect(AppInfo.versionString(marketing: "1.7.0", build: "26") == "1.7.0 (26)")
    }

    @Test("ビルド番号が読めなければバージョンだけ返す")
    func versionOnly() {
        #expect(AppInfo.versionString(marketing: "1.7.0", build: nil) == "1.7.0")
    }

    @Test("バージョンが読めなければダッシュを返す")
    func unavailable() {
        #expect(AppInfo.versionString(marketing: nil, build: nil) == "—")
        #expect(AppInfo.versionString(marketing: nil, build: "26") == "—")
    }

    @Test("空のバージョンとビルド番号は、読めなかったのと同じに扱う")
    func empty() {
        #expect(AppInfo.versionString(marketing: "", build: "26") == "—")
        #expect(AppInfo.versionString(marketing: "", build: nil) == "—")
        #expect(AppInfo.versionString(marketing: "1.7.0", build: "") == "1.7.0")
    }

    @Test("表示名があれば表示名、なければバンドル名を使う")
    func appName() {
        #expect(AppInfo.appNameString(displayName: "レジであわてない", bundleName: "RegiAwa") == "レジであわてない")
        #expect(AppInfo.appNameString(displayName: nil, bundleName: "Froshiki") == "Froshiki")
        #expect(AppInfo.appNameString(displayName: "", bundleName: "Froshiki") == "Froshiki")
        #expect(AppInfo.appNameString(displayName: nil, bundleName: nil) == "")
    }
}
