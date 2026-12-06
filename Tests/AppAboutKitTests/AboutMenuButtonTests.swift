#if os(macOS)
    import Testing

    @testable import AppAboutKit

    /// 「◯◯について」の文言が、アプリの言語に合わせて組み立てられるか。
    @Suite("AboutMenuButton")
    struct AboutMenuButtonTests {

        @Test("日本語では「◯◯について」")
        func japanese() {
            #expect(AboutMenuButton.title(appName: "Fitto", language: "ja") == "Fittoについて")
        }

        @Test("英語（言語なし）では「About ◯◯」")
        func english() {
            #expect(AboutMenuButton.title(appName: "Fitto", language: nil) == "About Fitto")
        }
    }
#endif
