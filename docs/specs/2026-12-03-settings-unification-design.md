# 設定画面の統一とAppAboutKitの設計書

- 作成日: 2026-12-03
- 対象: 自作のSwiftアプリ（iOS・macOS）11本
- 決定事項はすべてユーザーと合意済み（2026-12-03の相談）

## 1. 目的

アプリごとにばらばらな設定画面の形と「アプリ情報」の中身を揃える。基準はFroshikiの情報タブ
（アイコン・アプリ名・バージョンの見出し、フィードバック、App Storeレビュー、ライセンス情報、著作権）。
情報欄の部品は共有Swift Package「AppAboutKit」にまとめ、直した内容が全アプリに届くようにする。

## 2. 対象アプリと現状

- 上部タブ: Froshiki・Koyori（macOS）・BookMarkDown（macOS）
- サイドバー: Fitto・Transnap
- `Form`1枚: Hankaku・Kami・Wabicha（macOS）
- iOSの`Form`: Ofulog・RegiAwa（タブの1つ）、tiny・Wabicha・BookMarkDown（シート）

情報欄の中身が揃っているのはFroshikiだけで、ほかはバージョンの行1つ。Wabicha（iOS）はバージョンもない。
著作権表記は4通りに分かれていて、画面には出ていない。問い合わせ先もメール・Gmailの+エイリアス・
Webフォームと分かれている。

対象外: hibiki（検証用のProbeアプリ）、watchOS（設定画面がない）、Koyori（iOS。設定画面がない）。

## 3. 画面の構成

### 3.1 器の選び方

- **1ページに収まる、またはiOS** → `Form`1枚。最下部に「アプリ情報」セクションを置く（4.3）
- **2〜6ページ（macOS）** → `Settings`シーンに`TabView`（上部タブ）。最後のタブを「情報」ページにする（4.2）
- **7ページ以上、またはページ内に長いリストや階層がある（macOS）** → `NavigationSplitView`（サイドバー）。
  「情報」はサイドバーの下端に固定する（Fittoの今の形）

タブはmacOS標準の形で実装が軽い。サイドバーは幅を取り、選択の復元やサイドバーを畳ませない処理が
追加で要るので、ページ数が多いときだけ使う。

### 3.2 ページの名前・アイコン・並び

- 一般: `gearshape`
- 外観: `paintbrush`
- プラン（Pro）: `star`
- 情報: `info.circle`
- 並びは「一般」を先頭に、「プラン」「情報」を末尾に置く。アプリ固有のページはその間に入れる

### 3.3 アプリメニューの「◯◯について」（macOS）

- 複数ページ型: 設定を開いて「情報」タブ（サイドバー型は「情報」ページ）を選ぶ。
  `CommandGroup(replacing: .appInfo)`で項目を差し替え、ページの選択はアプリ側が状態として持つ
- 1ページ型: 標準のAboutパネルのままにする。著作権は`NSHumanReadableCopyright`から出るので内容は揃う
- メニューバー常駐（`LSUIElement`）のアプリ: アプリメニューが画面に出ないので、メニューバーのアイコンの
  メニューに「◯◯について」を置き、設定の情報ページを開く（Fitto）
- 項目はAppAboutKitの`AboutMenuButton(action:)`で出す（1.2.0から）。文言「About ◯◯」「◯◯について」は
  パッケージが持ち、押したときにページを選ぶ処理だけをアプリが渡す

## 4. アプリ情報の中身

### 4.1 項目と順番

1. 見出し（複数ページ型のみ）: アプリアイコン・アプリ名・バージョン
2. フィードバックを送る（4.5）
3. App Storeでレビューを書く: `https://apps.apple.com/app/id<ID>?action=write-review`。App Store IDがない（未公開）ときは出さない
4. プライバシーポリシー: 既定は`https://yuiami.jp/<slug>/privacy-policy/`。URLがないときは出さない。
   App Store審査ガイドライン5.1.1(i)で、アプリ内からのリンクが求められている
5. ライセンス情報: 同梱のOSSや素材のクレジットがあるときだけ出す。Wabichaの効果音クレジットもここに入れる
6. 著作権: `NSHumanReadableCopyright`から読む

1ページ型・iOSには見出しがないので、バージョンは最後の行として出す（4.3）。

置かないもの:

- 購入の復元・利用規約 → プランのページ（サブスクリプションなら審査ガイドライン3.1.2で必要）
- 作者を応援（お茶代） → 別のセクション
- アプリ固有の依頼（tinyのサービスのリクエスト、RegiAwaのお店のリクエスト）とオンボーディングの再表示 → 別のセクション

### 4.2 複数ページ型（「情報」ページ）

ほかのページと同じく`Form`の`.formStyle(.grouped)`で出す（1.1.0から。1.0.xは全幅の区切り線で並べていて、
ほかのページの角丸のグループと見た目が揃わなかった）。セクションは1つにする。

- セクションのヘッダー: アイコン80pt、アプリ名（`.title2.bold()`）、バージョンのキャプションを中央に
- アイコンはウインドウのライト・ダークに合わせて切り替える（1.2.0から）。`NSApp.applicationIconImage`は
  システムのアイコンのスタイル（「ダーク」など）に従い、ライトモードでも暗いアイコンになる。描くときの
  アピアランスを指定してアイコンを取り出す公開APIはない（Fittoで確かめた。macOS 27）ので、各アプリが
  Icon Composerから書き出したライト用とダーク用の2枚を、アピアランス別のimage setとしてアセットカタログに持ち、
  `AboutConfig`の`appIcon`で渡す。渡さなければ`NSApp.applicationIconImage`を出す
- 行: フィードバック・レビュー・プライバシーポリシー（左にSF Symbol、右に`arrow.up.right`）、
  ライセンス情報（右に`chevron.right`。シートで開く）
- セクションのフッター: 著作権（`.caption`、`.tertiary`）を中央に

### 4.3 1ページ型・iOS（「アプリ情報」セクション）

- 見出し（アイコン）は置かない。Hankakuの冒頭にあるアイコン見出しは、移行のときに外す
- セクション見出しは「アプリ情報」
- 行の順: フィードバック → レビュー → プライバシーポリシー → ライセンス情報 → バージョン
- バージョンは`LabeledContent`の行
- 著作権はセクションのフッター
- iOSのライセンス情報は、シートではなく`NavigationLink`で開く（同梱ファイルの全文も同じ。4.6）

### 4.4 バージョンの出し方

見出しの有無で切り替える。

- 見出しあり（複数ページ型）: アプリ名の下にキャプションで「バージョン1.7.0 (26)」
- 見出しなし（1ページ型・iOS）: `LabeledContent`の行で、ラベル「バージョン」、値「1.7.0 (26)」
- どちらも表示バージョンとビルド番号を併記し、`Bundle.main.infoDictionary`から読む
- 問い合わせのときにコピーできるようにする
  - 見出しなし（1ページ型・iOS）: 値に`.textSelection(.enabled)`を付ける
  - 見出しあり（複数ページ型）: 右クリック（`.contextMenu`）に「バージョンをコピー」を出し、「1.7.0 (26)」を
    クリップボードに書く。`.textSelection(.enabled)`は使わない。閉じた設定ウインドウの中で情報タブが描かれると
    （3.3のアプリメニューの「◯◯について」で、タブを書き換えてから設定を開いたとき）、文字が上下反転して描かれた
    （Froshiki、macOS 27.0.1）

### 4.5 フィードバックのメール

- 宛先: `support@yuiami.jp`（全アプリ共通。設定で上書きできる）
- 件名: 「[アプリ名] フィードバック」（英語環境では「[App Name] Feedback」）
- 本文: 書き込み欄の下に、アプリ名とバージョン、OSとそのバージョン、機種の識別子、言語を入れる

```text
（ここにご意見をお書きください）

---
アプリ: Froshiki 1.7.0 (26)
OS: macOS 27.0.1
機種: Mac16,1
言語: ja
```

- 機種の識別子: macOSは`sysctl`の`hw.model`、iOSは`utsname`の`machine`（シミュレータでは模している機種の
  識別子）。読めない、または空のときは`unknown`と書き、ログに残す
- 言語: 端末の言語ではなく、アプリが実際に使っている言語（`Bundle.main.preferredLocalizations.first`）を、
  パッケージが持つ言語に合わせたもの（5.4で文言を引くのと同じ値）。件名と本文の文言もこの言語で出す。
  パッケージにない言語のアプリでは`en`になる

### 4.6 ライセンス情報の画面

- 項目ごとに、名前、種類（例: MIT License。空なら出さない）、本文（空なら出さない）、参照先のボタンを並べる
- 参照先がWebのページなら「Visit Website」。`openURL`で開き、右に`arrow.up.right`を出す
- 参照先が同梱ファイルなら「View Full License」
  - macOS: `NSWorkspace.shared.open`で既定のアプリ（テキストエディットなど）で開く。右に`arrow.up.right`。
    SwiftUIの`openURL`にfile URLを渡すと、サンドボックスのアプリでは何も起きなかった（Froshiki、macOS 27.0.1。
    同じ画面の`https`のリンクは開いた）。開けなければログに残す
  - iOS: `openURL`にアプリ内のfile URLを渡しても開けない（iOS 18.2のシミュレータで、completionの
    `accepted`が`false`になり、何も起きないことを確かめた）。そこでファイルをUTF-8のテキストとして読み、
    `NavigationLink`の先に全文を出す。右に`chevron.right`
  - iOSで読めない（ファイルがない、UTF-8でない、空）ときは、ボタンを出さずログに残す
- macOSのシートは最大480×480。開くときの設定ウインドウの中身より大きければ、幅は左右に20pt、高さは下に20ptの
  余白を残して縮める（最小320×240）。1.2.0までは480×480の固定で、設定ウインドウが小さいアプリ
  （Wabicha 420×450、Kami 460×520、Transnap 480×460）ではウインドウの外へはみ出していた
  - 設定ウインドウは、ボタンの背景に置いた`NSView`の`window`から読む。`NSApp.keyWindow`は、押したウインドウが
    キーになっているとは限らず、Wabicha（メニューバー常駐）では別のウインドウが返った
  - シートは`.sheet(item:)`で大きさごと渡す。`isPresented`と別の`@State`に大きさを持つと、シートの中身が
    古い大きさのまま作られた

## 5. AppAboutKit

### 5.1 配布

- GitHubの公開リポジトリ`ejointjp/app-about-kit`。プロダクト名は`AppAboutKit`
- 各アプリは`project.yml`の`packages:`から`exactVersion`で参照する（例: `exactVersion: 1.0.0`）。
  `.xcodeproj`を追跡しない構成では`Package.resolved`がgitに残らないので、`from:`のような範囲指定に
  すると、cloneのたびに解決される版が変わりうる（Froshikiの`project.yml`と`/swift-app-init`の方針）。
  パッケージを直したら、各アプリで版を1行上げて取り込む
- 開発中は手元のパス（`~/Dev/app-about-kit`）で上書きして確かめる
- 版はsemverのタグで切る。公開APIを壊す変更はメジャーを上げる

### 5.2 対応OS

- macOS 14 / iOS 17（対象アプリの下限に合わせる）

### 5.3 公開API

- `AppInfo`
  - `version`（「1.7.0 (26)」）、`copyright`、`appName`を`Bundle.main`から読む
  - 組み立ては`versionString(marketing:build:)`の純粋関数にしてテストする（各アプリにある今の実装を移す）
- `AboutConfig`
  - `appStoreID: String?`（nilならレビューの行を出さない）
  - `privacyPolicyURL: URL?`（既定は`slug`から組み立てる。nilなら行を出さない）
  - `feedbackAddress: String`（既定は`support@yuiami.jp`）
  - `licenses: [License]`（空ならライセンス情報の行を出さない）
  - `appIcon: ImageResource?`（情報ページの見出しのアイコン。ライト用とダーク用を持つ画像。nilならアプリのアイコン）
- `License`
  - 名前、種類（例: MIT License）、本文、任意の参照先（同梱ファイルのURLやWebのURL。見せ方は4.6）
- `FeedbackMail`
  - mailtoのURLを組み立てる。OSや機種の情報は引数で渡せるようにして、テストで固定値を入れる
- `AboutPage`: 複数ページ型の「情報」ページ（4.2）。macOS用
- `AboutSection`: `Form`に入れる「アプリ情報」セクション（4.3）。macOSとiOSの両方
- `AboutMenuButton`: アプリメニューやメニューバーのメニューに置く「◯◯について」（3.3）。macOS用

ライセンス情報の一覧（`LicensesView`）は公開APIではない（internal）。`AboutPage`と`AboutSection`の中から開く。

### 5.4 翻訳

- パッケージは英語を原文に、日本語訳を持つ（`Localizable.xcstrings`）
- **文言はアプリが実際に使っている言語に合わせて出す。** 何もしないと、パッケージの文言は端末の言語で選ばれる。
  日本語だけのアプリを英語環境で開くと、アプリ本体は日本語、情報欄だけ英語、と混ざる
- そこで`Bundle.main.preferredLocalizations.first`を言語として使い、`Bundle.module`の中の該当する`.lproj`から
  文言を引く。該当する言語がなければ英語に戻す
- 言語の解決は純粋関数（アプリの言語とパッケージが持つ言語を受け取って1つ返す）にしてテストする

### 5.5 エラーの扱い

- URLが組み立てられない、同梱ファイルが読めない、といった失敗はその行やボタンを出さず、
  `os.Logger`（category: `AppAboutKit`）にerrorで記録する。黙って捨てない
- 機種の識別子が読めないときは`unknown`と書き、同じくerrorで記録する
- `openURL`と`NSWorkspace.shared.open`の結果も見る。開けなかった（受け取るアプリがないなどで`accepted`や
  戻り値が`false`）ときはerrorで記録する
- ホストが渡すリソース（同梱のライセンスファイル）は、ホスト側でテストして守る。`Bundle.main.url(forResource:)`が
  nilのまま`License`に渡ると、パッケージには参照先がないのと区別がつかず、ボタンが黙って消える。各アプリは、
  同梱ファイルのURLがnilでないことをテストで確かめる

### 5.6 テストとCI

- テストはSwift Testingで書き、手元で`swift test`を走らせる。対象は純粋関数
  （バージョン文字列、mailtoの組み立て、レビューとプライバシーポリシーのURL、言語の解決、機種の識別子の
  文字列化、ライセンスの参照先の見せ方と同梱ファイルの読み込み）
- CIはLinuxで`swift format lint --strict`と`swiftlint --strict`だけを回す（`standards/swift.md`のCIの方針。
  SwiftUIを使うのでLinuxではビルドできない）
- `.github/dependabot.yml`を置く（`standards/github-actions.md`）

## 6. 著作権と問い合わせ先

- 全アプリの`project.yml`で`INFOPLIST_KEY_NSHumanReadableCopyright`を`© 2026 YUIAMI Creative`にする
  - `©`は素のU+00A9を使う。異体字セレクタ（U+FE0E）は付けない
  - 著作権は翻訳しない。日本語環境でも英語の表記のまま出す（`InfoPlist.xcstrings`にも訳を入れず、
    画面では`Text(verbatim:)`で出す）
- 問い合わせ先は`support@yuiami.jp`に揃える。tinyのWebフォーム（`yuiami.jp/contact/`）へのリンクは
  フィードバックのメールに置き換える

## 7. 規約と雛形の更新

- `~/.claude/standards/swift.md`の「設定画面（Settings）」の節を、この設計書の3章と4章の要点に書き換える。
  今の「`LabeledContent`のみ、中央寄せや装飾はしない」は、1ページ型だけの決まりになる
- `/swift-app-init`の雛形に、AppAboutKitの参照と、1ページ型の設定画面の雛形を入れる

## 8. 移行の計画

順番:

1. AppAboutKitを作り、Froshikiを置き換えて基準にする
2. `standards/swift.md`と`/swift-app-init`を更新する
3. 残りのアプリへ1つずつ展開する（1アプリ1コミット）

アプリごとの行き先:

- Froshiki（タブ5ページ）: 情報タブを`AboutPage`に置き換える。一般タブのアイコンを`gear`から`gearshape`にする
- Transnap（サイドバー4ページ）: 上部タブへ移す。情報ページを`AboutPage`にする
- Fitto（サイドバー）: サイドバーのまま。下端の情報ページを`AboutPage`にする
- Koyori（macOS、タブ2ページ）: 情報タブを`AboutPage`にする。今の情報タブにある保存先の表示と変更は、
  「一般」タブを新しく作ってそこへ移す（タブは一般・Editor・情報の3つになる）
- BookMarkDown（macOSはタブ2ページ、iOSはシート）: macOSに情報タブを足す。iOSは`AboutSection`にする
- Hankaku・Kami（1ページ）: `AboutSection`にする
- Wabicha（macOSは1ページ、iOSはシート）: 両方`AboutSection`にする。効果音クレジットは`licenses`に移す
- Ofulog・RegiAwa・tiny（iOS）: `AboutSection`にする。tinyのオンボーディングとサービスのリクエストは別のセクションへ移す

プライバシーポリシーのページがyuiami.jpにないアプリ（Koyori・Ofulog・BookMarkDown）は、
ページができるまで`privacyPolicyURL`をnilにして行を出さない。App Store IDがまだないアプリも同じ扱いにする。
