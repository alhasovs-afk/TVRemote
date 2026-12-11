import SwiftUI

struct RemoteView: View {
    @StateObject private var remote = SamsungRemote()
    @State private var address = UserDefaults.standard.string(forKey: "tvAddress") ?? ""
    @State private var port = "8001"

    private let buttonSize: CGFloat = 62

    var body: some View {
        ZStack {
            Color(red: 0.035, green: 0.055, blue: 0.10).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    header
                    connectionCard
                    HStack(spacing: 14) {
                        actionButton("⏻", title: "Питание", color: .red) { remote.send("KEY_POWER") }
                        actionButton("⌂", title: "Домой") { remote.send("KEY_HOME") }
                        actionButton("↩", title: "Назад") { remote.send("KEY_RETURN") }
                    }
                    navigationPad
                    HStack(spacing: 18) {
                        volumeColumn
                        playbackColumn
                        channelColumn
                    }
                    HStack(spacing: 12) {
                        smallKey("Источник", code: "KEY_SOURCE")
                        smallKey("Меню", code: "KEY_MENU")
                        smallKey("Mute", code: "KEY_MUTE")
                    }
                    Text("Телефон и телевизор должны быть в одной сети Wi‑Fi.")
                        .font(.footnote).foregroundStyle(.white.opacity(0.55))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 28)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("TV Remote").font(.system(size: 28, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text("Samsung Smart TV · M Series").font(.subheadline).foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Circle().fill(remote.isConnected ? Color.green : Color.orange).frame(width: 9, height: 9)
            Text(remote.status).font(.caption).foregroundStyle(.white.opacity(0.7)).lineLimit(1)
        }
    }

    private var connectionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Подключение").font(.headline).foregroundStyle(.white)
            HStack(spacing: 10) {
                TextField("IP телевизора, например 192.168.1.25", text: $address)
                    .keyboardType(.numbersAndPunctuation).textInputAutocapitalization(.never)
                    .autocorrectionDisabled().padding(12).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                TextField("Порт", text: $port).keyboardType(.numberPad).frame(width: 66)
                    .padding(12).background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            }
            Button {
                UserDefaults.standard.set(address, forKey: "tvAddress")
                remote.connect(host: address, port: port)
            } label: {
                Label(remote.isConnected ? "Переподключить" : "Подключить", systemImage: "wifi")
                    .fontWeight(.semibold).frame(maxWidth: .infinity).padding(.vertical, 13)
                    .background(Color.blue, in: RoundedRectangle(cornerRadius: 14))
            }.buttonStyle(.plain)
            Text("На телевизоре подтвердите запрос на подключение, если он появится.")
                .font(.caption).foregroundStyle(.white.opacity(0.55))
        }
        .padding(16).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }

    private var navigationPad: some View {
        VStack(spacing: 6) {
            keyCircle("▲", code: "KEY_UP")
            HStack(spacing: 6) {
                keyCircle("◀", code: "KEY_LEFT")
                Button { remote.send("KEY_ENTER") } label: {
                    Text("OK").font(.headline).frame(width: buttonSize, height: buttonSize)
                        .background(Color.blue.opacity(0.8), in: Circle())
                }.buttonStyle(.plain)
                keyCircle("▶", code: "KEY_RIGHT")
            }
            keyCircle("▼", code: "KEY_DOWN")
        }.padding(12).background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 24))
    }

    private var volumeColumn: some View {
        VStack(spacing: 9) {
            Text("ЗВУК").font(.caption2.bold()).foregroundStyle(.white.opacity(0.55))
            tallKey("+", code: "KEY_VOLUP")
            tallKey("−", code: "KEY_VOLDOWN")
        }.frame(maxWidth: .infinity)
    }
    private var playbackColumn: some View {
        VStack(spacing: 9) {
            Text("ПЛЕЕР").font(.caption2.bold()).foregroundStyle(.white.opacity(0.55))
            keyCircle("⏯", code: "KEY_PLAYPAUSE")
            keyCircle("⏹", code: "KEY_STOP")
        }.frame(maxWidth: .infinity)
    }
    private var channelColumn: some View {
        VStack(spacing: 9) {
            Text("КАНАЛ").font(.caption2.bold()).foregroundStyle(.white.opacity(0.55))
            tallKey("CH+", code: "KEY_CHUP")
            tallKey("CH−", code: "KEY_CHDOWN")
        }.frame(maxWidth: .infinity)
    }

    private func actionButton(_ symbol: String, title: String, color: Color = .white.opacity(0.1), action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(symbol).font(.system(size: 23, weight: .semibold)).frame(width: 62, height: 48)
                Text(title).font(.caption2).foregroundStyle(.white.opacity(0.7))
            }.frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(color, in: RoundedRectangle(cornerRadius: 17))
        }.buttonStyle(.plain)
    }
    private func keyCircle(_ title: String, code: String) -> some View {
        Button { remote.send(code) } label: {
            Text(title).font(.system(size: 21, weight: .semibold)).frame(width: buttonSize, height: buttonSize)
                .background(.white.opacity(0.10), in: Circle())
        }.buttonStyle(.plain)
    }
    private func tallKey(_ title: String, code: String) -> some View {
        Button { remote.send(code) } label: {
            Text(title).font(.system(size: 17, weight: .bold)).frame(maxWidth: .infinity).frame(height: 52)
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
        }.buttonStyle(.plain)
    }
    private func smallKey(_ title: String, code: String) -> some View {
        Button { remote.send(code) } label: {
            Text(title).font(.caption.bold()).frame(maxWidth: .infinity).padding(.vertical, 14)
                .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }.buttonStyle(.plain)
    }
}
