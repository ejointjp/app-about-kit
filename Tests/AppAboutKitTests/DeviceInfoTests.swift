import Testing

@testable import AppAboutKit

/// 機種の識別子のバイト列を文字列にする。読めないものは失敗として扱う。
@Suite("DeviceInfo")
struct DeviceInfoTests {

    @Test("UTF-8のバイト列を文字列にする")
    func model() {
        #expect(DeviceInfo.modelString(Array("Mac16,1".utf8)) == "Mac16,1")
        #expect(DeviceInfo.modelString(Array("iPhone17,1".utf8)) == "iPhone17,1")
    }

    @Test("空のバイト列は失敗（nil）として扱う")
    func empty() {
        #expect(DeviceInfo.modelString([]) == nil)
    }

    @Test("UTF-8として読めないバイト列はnil")
    func notUTF8() {
        #expect(DeviceInfo.modelString([0xFF, 0xFE]) == nil)
    }
}
