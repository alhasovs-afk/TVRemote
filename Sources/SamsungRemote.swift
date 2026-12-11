import Foundation
import Combine

@MainActor
final class SamsungRemote: NSObject, ObservableObject {
    @Published private(set) var isConnected = false
    @Published private(set) var status = "Не подключён"

    private var task: URLSessionWebSocketTask?
    private var session: URLSession?
    private var host = ""
    private var port = 8001

    func connect(host: String, port: String) {
        disconnect()
        let cleaned = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let portNumber = Int(port), (1...65535).contains(portNumber) else {
            status = "Введите IP и порт"
            return
        }
        self.host = cleaned
        self.port = portNumber
        status = "Подключаемся…"

        // Samsung M-series (2017) uses the local Smart View WebSocket API.
        var components = URLComponents()
        components.scheme = "ws"
        components.host = cleaned
        components.port = portNumber
        components.path = "/api/v2/channels/samsung.remote.control"
        components.queryItems = [URLQueryItem(name: "name", value: Data("TV Remote iPhone".utf8).base64EncodedString())]
        guard let url = components.url else { status = "Неверный IP-адрес"; return }

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        let newSession = URLSession(configuration: config, delegate: self, delegateQueue: .main)
        session = newSession
        let socket = newSession.webSocketTask(with: url)
        task = socket
        socket.resume()
        receiveNext()
    }

    func disconnect() {
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        session?.invalidateAndCancel()
        session = nil
        isConnected = false
    }

    func send(_ key: String) {
        guard let task, isConnected else {
            status = "Сначала подключитесь"
            return
        }
        let payload: [String: Any] = [
            "method": "ms.remote.control",
            "params": ["Cmd": "Click", "DataOfCmd": key, "Option": "false", "TypeOfRemote": "SendRemoteKey"]
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: payload),
              let text = String(data: data, encoding: .utf8) else { return }
        task.send(.string(text)) { [weak self] error in
            guard let error else { return }
            Task { @MainActor in
                self?.isConnected = false
                self?.status = "Связь прервана"
            }
        }
    }

    private func receiveNext() {
        task?.receive { [weak self] result in
            Task { @MainActor in
                guard let self else { return }
                switch result {
                case .success(let message):
                    self.isConnected = true
                    self.status = "Подключён"
                    if case .string(let text) = message, text.contains("ms.channel.connect") {
                        self.isConnected = true
                    }
                    self.receiveNext()
                case .failure:
                    self.isConnected = false
                    self.status = "Нет связи · проверьте IP"
                }
            }
        }
    }
}

extension SamsungRemote: URLSessionWebSocketDelegate {
    nonisolated func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        Task { @MainActor in
            self.isConnected = true
            self.status = "Подключён"
        }
    }
    nonisolated func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        Task { @MainActor in
            self.isConnected = false
            self.status = "Отключён"
        }
    }
}
