import Foundation

/// ライセンス情報の1項目。翻訳が要る文は、アプリ側のカタログで訳してから渡す。
public struct License: Sendable, Identifiable {
    /// ライブラリや素材の名前。
    public let name: String
    /// ライセンスの種類（例: `MIT License`）。
    public let kind: String
    /// 本文。空なら出さない。
    public let text: String
    /// 全文やクレジットの参照先。同梱ファイル（開けるのはmacOSだけ）かWebのページ。nilならボタンを出さない。
    public let link: URL?

    public var id: String { name }

    public init(name: String, kind: String, text: String, link: URL? = nil) {
        self.name = name
        self.kind = kind
        self.text = text
        self.link = link
    }
}
