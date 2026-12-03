import Foundation
import Testing

@testable import AppAboutKit

/// ライセンスの参照先をどう見せるか。iOSは同梱ファイルを読んでアプリの中で見せ、読めなければボタンを出さない。
@Suite("LicenseLinkAction")
struct LicenseLinkActionTests {

    /// テストごとに作る一時ディレクトリに`contents`を書き、そのfile URLを返す。
    private func writeFile(_ contents: Data) throws -> URL {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appending(path: "LICENSE.txt")
        try contents.write(to: url)
        return url
    }

    @Test("WebのページはどちらのOSでも外へ開く", arguments: [false, true])
    func webPage(readsFileInline: Bool) throws {
        let url = try #require(URL(string: "https://example.com/license"))
        #expect(LicenseLinkAction.make(link: url, readsFileInline: readsFileInline) == .open(url))
    }

    @Test("macOSは同梱ファイルを既定のアプリで開く（openURLではなくNSWorkspace）")
    func fileOnMacOS() throws {
        let url = try writeFile(Data("MIT License".utf8))
        #expect(LicenseLinkAction.make(link: url, readsFileInline: false) == .openFile(url))
    }

    @Test("iOSは同梱ファイルの中身を読んで見せる")
    func fileOnIOS() throws {
        let text = "MIT License\n\nPermission is hereby granted（日本語も読める）\n"
        let url = try writeFile(Data(text.utf8))
        #expect(LicenseLinkAction.make(link: url, readsFileInline: true) == .showText(text))
    }

    @Test("iOSで同梱ファイルがなければnil（ボタンを出さない）")
    func missingFile() {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)/LICENSE.txt")
        #expect(LicenseLinkAction.make(link: url, readsFileInline: true) == nil)
    }

    @Test("iOSで同梱ファイルが空ならnil（ボタンを出さない）", arguments: ["", " \n\n"])
    func emptyFile(contents: String) throws {
        let url = try writeFile(Data(contents.utf8))
        #expect(LicenseLinkAction.make(link: url, readsFileInline: true) == nil)
    }

    @Test("iOSで同梱ファイルがUTF-8として読めなければnil（ボタンを出さない）")
    func notUTF8() throws {
        let url = try writeFile(Data([0xFF, 0xFE, 0xFD]))
        #expect(LicenseLinkAction.make(link: url, readsFileInline: true) == nil)
    }
}
