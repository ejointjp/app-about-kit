import Foundation
import os

/// パッケージのログ。失敗は黙って捨てず、ここにerrorで残す。
enum AboutLog {
    static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "AppAboutKit",
        category: "AppAboutKit"
    )
}
