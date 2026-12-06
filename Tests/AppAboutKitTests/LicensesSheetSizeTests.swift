import CoreGraphics
import Testing

@testable import AppAboutKit

/// macOSのライセンス情報のシートを、開くときのウインドウからはみ出さない大きさにする。
@Suite("LicensesSheetSize")
struct LicensesSheetSizeTests {

    @Test("ウインドウの大きさがわからなければ、いちばん大きい480×480で出す")
    func unknownWindow() {
        #expect(LicensesSheetSize.fitting(in: nil) == CGSize(width: 480, height: 480))
    }

    @Test("十分に大きいウインドウでは480×480のまま")
    func largeWindow() {
        #expect(LicensesSheetSize.fitting(in: CGSize(width: 800, height: 600)) == CGSize(width: 480, height: 480))
    }

    @Test("小さいウインドウでは、幅は左右の余白、高さは下の余白を引いた大きさに縮める")
    func smallWindow() {
        // Wabichaの設定ウインドウ（中身420×422）
        #expect(LicensesSheetSize.fitting(in: CGSize(width: 420, height: 422)) == CGSize(width: 380, height: 402))
    }

    @Test("幅と高さは別々に縮める")
    func eachAxis() {
        // Transnap（幅は足りて、高さが足りない）
        #expect(LicensesSheetSize.fitting(in: CGSize(width: 480, height: 432)) == CGSize(width: 440, height: 412))
        // 幅だけ足りない
        #expect(LicensesSheetSize.fitting(in: CGSize(width: 460, height: 900)) == CGSize(width: 420, height: 480))
    }

    @Test("とても小さいウインドウでも、読める大きさ（320×240）より小さくはしない")
    func tinyWindow() {
        #expect(LicensesSheetSize.fitting(in: CGSize(width: 200, height: 100)) == CGSize(width: 320, height: 240))
    }
}
