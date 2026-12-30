# awake

**Who is keeping this Mac awake?** A menu-bar app that lists the processes holding power
assertions — the reason the lid-open Mac will not sleep — with the assertion type and a Quit button.

```
swift build -c release
.build/release/awake --dump     # the same list, printed
.build/release/awake            # the menu bar app
```

## What's in it

| path | what |
| ---- | ---- |
| `Sources/PowerAssertions/power.m` | Objective-C: `IOPMCopyAssertionsByProcess` from IOKit, plus the process name from `proc_name` |
| `Sources/AwakeCore/Model.swift` | the `Assertion` struct, the summary line, the `--dump` table |
| `Sources/awake/AwakeApp.swift` | SwiftUI `MenuBarExtra` popover — the list, Refresh, Quit |
| `Sources/awake/main.swift` | `--dump` or the app |
| `Tests/AwakeCoreTests` | XCTest for the table and the summary |

## Why it is safe

- every CoreFoundation call is checked and every `CFRelease` is paired
- the C buffers are fixed-size and `CFStringGetCString` is bounded
- no force-unwraps in the Swift: the C strings are read through `withMemoryRebound` on a copy
- Quit asks `NSRunningApplication` for the pid — if the app is already gone, nothing happens
- `--dump` exits before any SwiftUI is created, so the CLI works headless (that is what CI runs)

## License

MIT
