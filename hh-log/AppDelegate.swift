import Cocoa
import CoreMIDI

class AppDelegate: NSObject, NSApplicationDelegate {
    var midiClient = MIDIClientRef()
    var midiInputPort = MIDIPortRef()
    var midiLogger = MIDIEventLogger.shared // 数据共享模型

    func applicationDidFinishLaunching(_ notification: Notification) {
        // 初始化MIDI客户端
        MIDIClientCreate("MIDI Client" as CFString, nil, nil, &midiClient)
        MIDIInputPortCreate(midiClient, "Input Port" as CFString, midiReadCallback, Unmanaged.passUnretained(self).toOpaque(), &midiInputPort)

        // 打开所有MIDI设备
        let sourceCount = MIDIGetNumberOfSources()
        for i in 0..<sourceCount {
            let source = MIDIGetSource(i)
            MIDIPortConnectSource(midiInputPort, source, nil)
        }

        print("MIDI环境已初始化，监听MIDI设备...")
    }

    func applicationWillTerminate(_ notification: Notification) {
        MIDIPortDispose(midiInputPort)
        MIDIClientDispose(midiClient)
    }
}

// MIDI读取回调函数
let midiReadCallback: MIDIReadProc = { packetList, refCon, _ in
    let appDelegate = Unmanaged<AppDelegate>.fromOpaque(refCon!).takeUnretainedValue()
    var packet = packetList.pointee.packet // 获取第一个数据包

    for _ in 0..<packetList.pointee.numPackets {
        let data = packet.data
        let length = Int(packet.length)

        if length >= 2 { // MIDI 数据至少需要 2 字节
            let status = data.0
            let key = data.1
            let velocity = data.2

            // 过滤掉 Note Off 事件
            if (status & 0xF0) == 0x80 || ((status & 0xF0) == 0x90 && velocity == 0) {
                continue
            }

            // 格式化时间戳
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let timestamp = dateFormatter.string(from: Date())

            // 获取按键对应的颜色
            let colorName = getColorNameForMidiKey(key)

            // 生成日志
            let logMessage = "\(timestamp) + Key \(key) (\(colorName))"
            
            // 写入日志到共享数据模型
            DispatchQueue.main.async {
                appDelegate.midiLogger.addLog(logMessage)
            }

            // 打印到控制台
            print(logMessage)
        }

        // 移动到下一个数据包
        packet = withUnsafePointer(to: packet) {
            $0.withMemoryRebound(to: UInt8.self, capacity: MemoryLayout<MIDIPacket>.size) {
                UnsafeRawPointer($0).advanced(by: MemoryLayout<MIDIPacket>.size)
                    .assumingMemoryBound(to: MIDIPacket.self)
            }
        }.pointee
    }
}

// 获取按键对应的颜色名称
func getColorNameForMidiKey(_ midiNote: UInt8) -> String {
    let lowestNote: UInt8 = 21  // A0
    let highestNote: UInt8 = 108  // C8

    if midiNote < 33 {
        return "Deep Color (Low Note)"
    }

    let noteInOctave = midiNote % 12
    let isBlackKey = (noteInOctave == 1 || noteInOctave == 3 || noteInOctave == 6 || noteInOctave == 8 || noteInOctave == 10)

    if isBlackKey {
        return "Black"
    }

    switch noteInOctave {
    case 0: return "Red"       // C 音 -> 红色
    case 2: return "Orange"    // D 音 -> 橙色
    case 4: return "Yellow"    // E 音 -> 黄色
    case 5: return "Green"     // F 音 -> 绿色
    case 7: return "Blue"      // G 音 -> 蓝色
    case 9: return "Cyan"      // A 音 -> 靛色
    case 11: return "Purple"   // B 音 -> 紫色
    default: return "White"    // 默认白色
    }
}
