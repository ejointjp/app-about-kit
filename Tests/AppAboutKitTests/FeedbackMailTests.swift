import Foundation
import Testing

@testable import AppAboutKit

/// フィードバックのmailto。件名と本文が符号化され、端末の情報が入るか。
@Suite("FeedbackMail")
struct FeedbackMailTests {

    private let device = DeviceInfo(osName: "macOS", osVersion: "27.0.1", model: "Mac16,1")

    /// mailtoのURLから宛先と問い合わせの項目を取り出す。
    private func parse(_ url: URL) throws -> (address: String, items: [String: String]) {
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        #expect(components.scheme == "mailto")
        let items = (components.queryItems ?? []).reduce(into: [String: String]()) { result, item in
            result[item.name] = item.value ?? ""
        }
        return (components.path, items)
    }

    @Test("日本語の件名と、端末の情報を入れた本文を作る")
    func japanese() throws {
        let url = try #require(
            FeedbackMail.url(
                address: "support@yuiami.jp", appName: "Froshiki", version: "1.7.0 (26)",
                device: device, language: "ja"
            )
        )
        let (address, items) = try parse(url)
        #expect(address == "support@yuiami.jp")
        #expect(items.count == 2)
        #expect(items["subject"] == "[Froshiki] フィードバック")
        let body = try #require(items["body"])
        #expect(body.hasPrefix("（ここにご意見をお書きください）"))
        #expect(body.contains("アプリ: Froshiki 1.7.0 (26)"))
        #expect(body.contains("OS: macOS 27.0.1"))
        #expect(body.contains("機種: Mac16,1"))
        #expect(body.contains("言語: ja"))
    }

    @Test("言語なしなら英語の原文で作り、言語はenと書く")
    func english() throws {
        let url = try #require(
            FeedbackMail.url(
                address: "support@yuiami.jp", appName: "Froshiki", version: "1.7.0 (26)",
                device: device, language: nil
            )
        )
        let (_, items) = try parse(url)
        #expect(items["subject"] == "[Froshiki] Feedback")
        let body = try #require(items["body"])
        #expect(body.contains("App: Froshiki 1.7.0 (26)"))
        #expect(body.contains("Device: Mac16,1"))
        #expect(body.contains("Language: en"))
    }

    @Test("アプリ名の&や=で問い合わせの項目が壊れない")
    func escapesReservedCharacters() throws {
        let url = try #require(
            FeedbackMail.url(
                address: "support@yuiami.jp", appName: "A&B=C", version: "1.0 (1)",
                device: device, language: nil
            )
        )
        let (_, items) = try parse(url)
        #expect(items.count == 2)
        #expect(items["subject"] == "[A&B=C] Feedback")
    }

    @Test("RFC 3986の非予約文字以外はすべて符号化する")
    func encodesEverythingButUnreserved() {
        #expect(FeedbackMail.encode("a-b_c.d~e") == "a-b_c.d~e")
        #expect(FeedbackMail.encode("a b&c=d+e") == "a%20b%26c%3Dd%2Be")
        #expect(FeedbackMail.encode("機種") == "%E6%A9%9F%E7%A8%AE")
    }

    @Test("OSのバージョンは、パッチが0なら省く")
    func osVersion() {
        #expect(DeviceInfo.osVersionString(major: 27, minor: 0, patch: 0) == "27.0")
        #expect(DeviceInfo.osVersionString(major: 27, minor: 0, patch: 1) == "27.0.1")
    }
}
