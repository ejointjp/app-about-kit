# AppAboutKit

YUIAMI Creativeのアプリで、設定画面の「アプリ情報」を揃えるためのSwift Package。
macOS 14以降・iOS 17以降。

- `AboutPage`: 複数ページの設定の「情報」ページ（macOS）。アイコン・アプリ名・バージョンの見出し、
  フィードバック、App Storeのレビュー、プライバシーポリシー、ライセンス情報、著作権
- `AboutSection`: 1ページの設定とiOSの`Form`に入れる「アプリ情報」セクション
- `AboutMenuButton`: アプリメニューやメニューバーのメニューに置く「◯◯について」（macOS）

## 使い方

`project.yml`（XcodeGen）:

```yaml
packages:
  AppAboutKit:
    url: https://github.com/ejointjp/app-about-kit
    exactVersion: 1.2.1

targets:
  MyApp:
    dependencies:
      - package: AppAboutKit
        product: AppAboutKit
```

```swift
import AppAboutKit

extension AboutConfig {
    static let myApp = AboutConfig(appStoreID: "1234567890", privacyPolicySlug: "myapp")
}

// 複数ページ（macOS）
AboutPage(config: .myApp)

// 「◯◯について」（macOS）。押したら設定を開いて情報ページを選ぶ
CommandGroup(replacing: .appInfo) {
    AboutMenuButton { /* 設定を開いて情報ページを選ぶ */ }
}

// 1ページ・iOS
Form {
    // アプリの設定
    AboutSection(config: .myApp)
}
```

情報ページの見出しのアイコンを、ウインドウのライト・ダークに合わせたいときは、Icon Composerから
ライト用とダーク用を書き出してアピアランス別のimage setにし、`AboutConfig(..., appIcon: .aboutIcon)`で渡す。
渡さなければ`NSApp.applicationIconImage`（システムのアイコンのスタイルに従う）を出す。

```sh
ictool=/Applications/Xcode.app/Contents/Applications/Icon\ Composer.app/Contents/Executables/ictool
"$ictool" AppIcon.icon --export-image --output-file light.png --platform macOS --rendition Default --width 128 --height 128 --scale 2
"$ictool" AppIcon.icon --export-image --output-file dark.png --platform macOS --rendition Dark --width 128 --height 128 --scale 2
```

バージョンと著作権は`Bundle.main`から読む。`project.yml`の`MARKETING_VERSION`・
`CURRENT_PROJECT_VERSION`・`NSHumanReadableCopyright`を設定しておくこと。

設計: `docs/specs/2026-12-03-settings-unification-design.md`
