import Foundation
import Combine

class MIDIEventLogger: ObservableObject {
    static let shared = MIDIEventLogger() // 单例实例

    @Published var logs: String = "" // 用于存储日志内容

    init() {}

    func addLog(_ log: String) {
        logs.append(log + "\n")
    }
}
