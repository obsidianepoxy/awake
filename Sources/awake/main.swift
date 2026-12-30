import Foundation
import AppKit
import SwiftUI

import PowerAssertions
import AwakeCore

/// Read the assertions IOKit is holding right now.
func loadAssertions() -> [Assertion] {
    var buffer = [awake_item](repeating: awake_item(), count: Int(AWAKE_MAX))
    let count = Int(awake_assertions(&buffer, AWAKE_MAX))
    if count <= 0 { return [] }

    var out: [Assertion] = []
    out.reserveCapacity(count)

    for i in 0..<count {
        var item = buffer[i]
        let name = withUnsafePointer(to: &item.name) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: Int(AWAKE_NAME)) { String(cString: $0) }
        }
        let type = withUnsafePointer(to: &item.type) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: Int(AWAKE_TYPE)) { String(cString: $0) }
        }
        out.append(Assertion(pid: item.pid, name: name, type: type, level: item.level))
    }
    return out
}

if CommandLine.arguments.contains("--dump") {
    print(formatTable(loadAssertions()), terminator: "")
    exit(0)
}

AwakeApp.main()
