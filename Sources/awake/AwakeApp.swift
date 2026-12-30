import SwiftUI
import AppKit
import AwakeCore

@MainActor
final class Model: ObservableObject {
    @Published var items: [Assertion] = []
    private var timer: Timer?

    func refresh() {
        items = loadAssertions()
    }

    func start() {
        refresh()
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func quit(_ a: Assertion) {
        if let app = NSRunningApplication(processIdentifier: a.pid) {
            app.forceTerminate()
        }
        refresh()
    }
}

struct ContentView: View {
    @EnvironmentObject var model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("awake").font(.headline)
            Text(summary(model.items)).font(.caption).foregroundStyle(.secondary)

            if model.items.isEmpty {
                Text("Nothing is holding a power assertion.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(model.items) { item in
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(item.name).font(.callout).bold()
                                    Text(item.type).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button("Quit") { model.quit(item) }
                                    .controlSize(.small)
                            }
                        }
                    }
                }
                .frame(maxHeight: 260)
            }

            Divider()
            HStack {
                Button("Refresh") { model.refresh() }
                Spacer()
                Button("Quit awake") { NSApplication.shared.terminate(nil) }
            }
        }
        .padding(12)
        .frame(width: 340)
    }
}

struct AwakeApp: App {
    @StateObject private var model = Model()

    var body: some Scene {
        MenuBarExtra("awake", systemImage: "moon.zzz.fill") {
            ContentView()
                .environmentObject(model)
                .onAppear { model.start() }
        }
        .menuBarExtraStyle(.window)
    }
}
