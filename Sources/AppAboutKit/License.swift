import Foundation

/// ライセンス情報の1項目。翻訳が要る文は、アプリ側のカタログで訳してから渡す。
public struct License: Sendable, Identifiable {
    /// ライブラリや素材の名前。
    public let name: String
    /// ライセンスの種類（例: `MIT License`）。空なら出さない。
    public let kind: String
    /// 本文。空なら出さない。
    public let text: String
    /// 全文やクレジットの参照先。同梱ファイルかWebのページ。nilならボタンを出さない。
    ///
    /// 同梱ファイルは、macOSでは既定のアプリで開く。iOSは`openURL`でアプリ内のファイルを開けないので、
    /// 中身をUTF-8のテキストとして読み、ナビゲーションの先で見せる。iOSで読めない（ファイルがない、
    /// UTF-8でない、空）ときはログに残してボタンを出さない。
    public let link: URL?

    public var id: String { name }

    public init(name: String, kind: String, text: String, link: URL? = nil) {
        self.name = name
        self.kind = kind
        self.text = text
        self.link = link
    }
}
