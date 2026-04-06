import SwiftUI

@main
struct hh_logApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate // MIDI 事件监听器

    var body: some Scene {
        WindowGroup {
            ContentView() // 主界面
        }
    }
}
