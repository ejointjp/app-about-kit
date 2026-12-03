import Foundation

/// フィードバックのメールに書き込む端末の情報。
public struct DeviceInfo: Sendable, Equatable {
    /// OSの名前（`macOS` / `iOS`）。
    public let osName: String
    /// OSのバージョン（例: `27.0.1`）。
    public let osVersion: String
    /// 機種の識別子（例: `Mac16,1` / `iPhone17,1`）。
    public let model: String

    public init(osName: String, osVersion: String, model: String) {
        self.osName = osName
        self.osVersion = osVersion
        self.model = model
    }

    /// 実行中の端末から読む。
    public static var current: DeviceInfo {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let osVersion = osVersionString(
            major: version.majorVersion, minor: version.minorVersion, patch: version.patchVersion
        )
        #if os(macOS)
            return DeviceInfo(osName: "macOS", osVersion: osVersion, model: macModel() ?? "unknown")
        #else
            return DeviceInfo(osName: "iOS", osVersion: osVersion, model: iOSModel())
        #endif
    }

    /// パッチが0なら省き（`27.0`）、0でなければ付ける（`27.0.1`）。
    static func osVersionString(major: Int, minor: Int, patch: Int) -> String {
        patch == 0 ? "\(major).\(minor)" : "\(major).\(minor).\(patch)"
    }

    #if os(macOS)
        /// `sysctl`の`hw.model`（例: `Mac16,1`）。読めなければログに残してnil。
        private static func macModel() -> String? {
            var size = 0
            guard sysctlbyname("hw.model", nil, &size, nil, 0) == 0, size > 0 else {
                AboutLog.logger.error("hw.modelの長さが読めない")
                return nil
            }
            var buffer = [CChar](repeating: 0, count: size)
            guard sysctlbyname("hw.model", &buffer, &size, nil, 0) == 0 else {
                AboutLog.logger.error("hw.modelが読めない")
                return nil
            }
            let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
            return modelString(bytes)
        }
    #else
        /// `utsname`の`machine`（例: `iPhone17,1`）。シミュレータでは模している機種の識別子を使う。
        private static func iOSModel() -> String {
            if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"], !simulated.isEmpty {
                return simulated
            }
            var info = utsname()
            guard uname(&info) == 0 else {
                // ログの組み立て中に書き換わらないよう、先に退避する
                let code = errno
                AboutLog.logger.error("unameが失敗したので、機種の識別子が読めない: errno \(code, privacy: .public)")
                return "unknown"
            }
            let bytes = withUnsafeBytes(of: &info.machine) { raw in
                Array(raw.prefix { $0 != 0 })
            }
            return modelString(bytes) ?? "unknown"
        }
    #endif

    /// 機種の識別子のバイト列を文字列にする。空か、UTF-8として読めなければログに残してnil。
    static func modelString(_ bytes: [UInt8]) -> String? {
        guard !bytes.isEmpty else {
            AboutLog.logger.error("機種の識別子が空")
            return nil
        }
        guard let model = String(bytes: bytes, encoding: .utf8) else {
            AboutLog.logger.error("機種の識別子をUTF-8として読めない")
            return nil
        }
        return model
    }
}
