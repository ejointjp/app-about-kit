#if os(macOS)
    import SwiftUI

    /// アプリメニューやメニューバーのメニューに置く「◯◯について」の項目。
    ///
    /// 押したときの動き（設定を開いて情報ページを選ぶ）はアプリごとに違うので、`action`で受け取る。
    /// 文言はパッケージが持ち、アプリ名は`Bundle.main`から読む。
    ///
    /// ```swift
    /// CommandGroup(replacing: .appInfo) {
    ///     AboutMenuButton { /* 設定を開いて情報ページを選ぶ */ }
    /// }
    /// ```
    public struct AboutMenuButton: View {
        private let action: () -> Void

        public init(action: @escaping () -> Void) {
            self.action = action
        }

        public var body: some View {
            Button(action: action) {
                Text(verbatim: Self.title())
            }
        }

        /// 「About Fitto」「Fittoについて」の形の文言。
        static func title(appName: String = AppInfo.appName(), language: String? = AboutL10n.language) -> String {
            String(format: AboutText.aboutFormat.localized(language), appName)
        }
    }
#endif
