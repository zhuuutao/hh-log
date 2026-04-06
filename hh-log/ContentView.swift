import SwiftUI

struct ContentView: View {
    @ObservedObject var midiLogger = MIDIEventLogger.shared // 使用共享实例

    var body: some View {
        VStack {
            Text("MIDI Log")
                .font(.largeTitle)
                .padding()

            ScrollView {
                Text(midiLogger.logs.isEmpty ? "Waiting for MIDI events..." : midiLogger.logs)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .border(Color.gray, width: 1)
            .padding()

            Button(action: {
                let pasteboard = NSPasteboard.general
                pasteboard.clearContents()
                pasteboard.setString(midiLogger.logs, forType: .string)
            }) {
                Text("Copy to Clipboard")
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.black)
                    .cornerRadius(5)
            }
        }
        .padding()
        .frame(minWidth: 400, minHeight: 300) // 设置窗口大小
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
