import CoreGraphics

#if os(macOS)
    import AppKit
    import SwiftUI
#endif

/// macOSでライセンス情報を出すシートの大きさ。
///
/// シートが親のウインドウより大きいと、ウインドウの外へはみ出して描かれる（1ページ型の設定の
/// Wabicha 420×450、Kami 460×520、Transnap 480×460）。そこで、開くときのウインドウの中身の大きさに
/// 合わせて縮める。十分に大きいウインドウでは`maximum`で出す。
enum LicensesSheetSize {
    /// いちばん大きいとき（1.2.0までの固定の大きさ）。
    static let maximum = CGSize(width: 480, height: 480)
    /// これより小さくはしない。ウインドウがこれより小さければ、はみ出すほうを選ぶ（読めなくなるので）。
    static let minimum = CGSize(width: 320, height: 240)
    /// ウインドウの縁とシートのあいだの余白。シートはウインドウの中身の上端に付くので、
    /// 幅は左右から、高さは下からだけ引く。
    static let margin: CGFloat = 20

    /// 中身の大きさが`container`のウインドウに出すときのシートの大きさ。nilなら`maximum`。
    static func fitting(in container: CGSize?) -> CGSize {
        guard let container else {
            return maximum
        }
        return CGSize(
            width: clamped(container.width - margin * 2, min: minimum.width, max: maximum.width),
            height: clamped(container.height - margin, min: minimum.height, max: maximum.height)
        )
    }

    private static func clamped(_ value: CGFloat, min lower: CGFloat, max upper: CGFloat) -> CGFloat {
        Swift.min(Swift.max(value, lower), upper)
    }

    #if os(macOS)
        /// `window`（ライセンス情報の行が載っている設定ウインドウ）に合わせた大きさ。
        /// ウインドウがわからなければログに残し、`maximum`で出す。
        @MainActor static func fitting(window: NSWindow?) -> CGSize {
            guard let window else {
                AboutLog.logger.error("設定ウインドウがわからないので、ライセンス情報を既定の大きさで出す")
                return maximum
            }
            return fitting(in: window.contentLayoutRect.size)
        }
    #endif
}

#if os(macOS)
    /// 開いているライセンス情報のシート。`.sheet(item:)`に渡す。
    ///
    /// 大きさは押したときに決まる。`isPresented`のフラグと別の`@State`に大きさを持つと、
    /// シートの中身が古い大きさ（480×480）のまま作られた（Wabicha、macOS 27.0.1）。
    struct LicensesSheet: Identifiable {
        let id = UUID()
        let size: CGSize
    }

    /// ビューが載っているウインドウ。`HostWindowReader`が書き、ボタンを押したときに読む。
    ///
    /// `NSApp.keyWindow`は使わない。押したウインドウがキーになっているとは限らず、
    /// メニューバー常駐のアプリ（Wabicha）では、設定ウインドウではないウインドウが返った。
    @MainActor final class HostWindow {
        weak var window: NSWindow?
    }

    /// 背景に置き、載っているウインドウを`HostWindow`に書く。
    struct HostWindowReader: NSViewRepresentable {
        let host: HostWindow

        func makeNSView(context: Context) -> ReaderView {
            ReaderView(host: host)
        }

        func updateNSView(_ nsView: ReaderView, context: Context) {}

        final class ReaderView: NSView {
            private let host: HostWindow

            init(host: HostWindow) {
                self.host = host
                super.init(frame: .zero)
            }

            @available(*, unavailable)
            required init?(coder: NSCoder) {
                fatalError("init(coder:) is not supported")
            }

            override func viewDidMoveToWindow() {
                super.viewDidMoveToWindow()
                host.window = window
            }
        }
    }
#endif
