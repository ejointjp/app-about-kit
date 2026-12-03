# AppAboutKit

自作のSwiftアプリの設定画面に出す「アプリ情報」を共通化するSwift Package。
設計の正本は`docs/specs/2026-12-03-settings-unification-design.md`。

@~/.claude/standards/swift.md を読むこと

## テスト

```bash
swift test
swift build --sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" --triple arm64-apple-ios17.0-simulator
```

`xcodebuild -scheme`はこのパッケージではiOSの宛先を解決できず実際にはビルドしないため、iOS向けのコンパイル確認は`swift build`に`--triple`を付けて行う。

SwiftUIを使うのでLinuxではビルドできない。CIはlintだけを回し、テストとビルドは手元でやる。

## lint / format

```bash
swift format --in-place --recursive --parallel Sources Tests && swift format lint --strict --recursive --parallel Sources Tests && swiftlint --fix && swiftlint lint --strict
```

## 文言

- 原文は英語。日本語訳は`Sources/AppAboutKit/Resources/Localizable.xcstrings`。文言を足したら`AboutText`にもケースを足す
  （`AboutL10nTests`がすべての文言の日本語訳を確かめる）
- 文言はアプリが実際に使っている言語で引く（`AboutL10n`）。`Text("…")`で出すとアプリ本体のカタログを
  引きにいくので、必ず`Text(verbatim:)`で出す

## 版

- semverのタグ（`1.0.0`の形。`v`は付けない）で切る。公開APIを壊す変更はメジャーを上げる
- 各アプリは`exactVersion`で参照している。直したら、各アプリの`project.yml`で版を上げて取り込む
