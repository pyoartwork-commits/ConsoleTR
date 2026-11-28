import AppKit
import Network

// A local stand-in for DeepL's API that answers with scripted status codes and records requests.
@MainActor final class FakeDeepL {
    struct Request { let authorization: String; let body: [String: Any] }
    var requests: [Request] = []
    var replies: [(Int, String)] = []
    private var listener: NWListener!
    private(set) var port: UInt16 = 0

    func start() async throws {
        listener = try NWListener(using: .tcp, on: .any)
        listener.newConnectionHandler = { [weak self] connection in
            Task { @MainActor in self?.serve(connection) }
        }
        listener.start(queue: .main)
        while listener.port == nil || listener.state != .ready { try await Task.sleep(for: .milliseconds(10)) }
        port = listener.port!.rawValue
    }

    private func serve(_ connection: NWConnection, buffer: Data = Data()) {
        if buffer.isEmpty { connection.start(queue: .main) }
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, done, _ in
            Task { @MainActor in
                var buffer = buffer
                if let data { buffer.append(data) }
                guard let end = buffer.range(of: Data("\r\n\r\n".utf8)) else {
                    if !done { self.serve(connection, buffer: buffer) }
                    return
                }
                let head = String(decoding: buffer[..<end.lowerBound], as: UTF8.self)
                let headers = head.split(separator: "\r\n").dropFirst().reduce(into: [String: String]()) { result, line in
                    let parts = line.split(separator: ":", maxSplits: 1)
                    if parts.count == 2 { result[parts[0].lowercased()] = parts[1].trimmingCharacters(in: .whitespaces) }
                }
                let length = Int(headers["content-length"] ?? "0") ?? 0
                let body = buffer[end.upperBound...]
                guard body.count >= length else { self.serve(connection, buffer: buffer); return }
                let json = (try? JSONSerialization.jsonObject(with: Data(body.prefix(length)))) as? [String: Any] ?? [:]
                self.requests.append(Request(authorization: headers["authorization"] ?? "", body: json))
                let (status, reply) = self.replies.isEmpty ? (500, "{}") : self.replies.removeFirst()
                let response = "HTTP/1.1 \(status) X\r\nContent-Type: application/json\r\nContent-Length: \(reply.utf8.count)\r\nConnection: close\r\n\r\n\(reply)"
                connection.send(content: Data(response.utf8), completion: .contentProcessed { _ in connection.cancel() })
            }
        }
    }
}

@main struct DeepLTest {
    @MainActor static func main() async throws {
        setvbuf(stdout, nil, _IOLBF, 0)
        func ok(_ text: String) -> (Int, String) { (200, #"{"translations":[{"detected_source_language":"EN","text":"\#(text)"}]}"#) }
        func expectFailure(_ fragment: String, _ work: () async throws -> String) async throws {
            do { _ = try await work(); throw AppFailure("Hata bekleniyordu: \(fragment)") }
            catch let failure as AppFailure where failure.message.contains(fragment) {}
        }

        // The key decides the host, and an empty key is refused before anything is sent.
        guard DeepLTranslator(key: "abc:fx").endpoint.host == "api-free.deepl.com",
              DeepLTranslator(key: "abc").endpoint.host == "api.deepl.com" else { throw AppFailure("DeepL adresi anahtara göre seçilmedi.") }
        do { _ = try ProviderChoice.deepl.make(address: "", names: "", deeplKey: "  "); throw AppFailure("Boş anahtar kabul edildi.") }
        catch let failure as AppFailure where failure.message.contains("anahtarını girin") {}

        let server = FakeDeepL()
        try await server.start()
        let endpoint = URL(string: "http://127.0.0.1:\(server.port)/v2/translate")!
        let deepl = DeepLTranslator(key: "test-key:fx", names: "Lamar", endpoint: endpoint)

        // 1. The speaker label stays verbatim and is not sent; tone and names go in the context.
        server.replies = [ok("Arabaya bin.")]
        let value = try await deepl.translate("Lamar: Get in the car.")
        let sent = server.requests.last!
        guard value == "Lamar: Arabaya bin.", sent.authorization == "DeepL-Auth-Key test-key:fx",
              sent.body["text"] as? [String] == ["Get in the car."], sent.body["target_lang"] as? String == "TR",
              sent.body["source_lang"] as? String == "EN", sent.body["formality"] as? String == "prefer_less",
              (sent.body["context"] as? String)?.contains("Lamar") == true else {
            throw AppFailure("DeepL isteği veya yanıtı yanlış: \(value) \(sent.body)")
        }
        print("DeepL isteği:", sent.body["text"]!, "→", value)

        // 2. Errors the user can act on.
        server.replies = [(403, "{}")]
        try await expectFailure("anahtarı geçersiz") { try await deepl.translate("Follow me.") }
        server.replies = [(456, "{}")]
        try await expectFailure("karakter sınırı doldu") { try await deepl.translate("Follow me.") }

        // 3. A rate limit is retried; a lasting one gives up after three tries.
        server.requests = []
        server.replies = [(429, "{}"), ok("Beni takip et.")]
        guard try await deepl.translate("Follow me.") == "Beni takip et.", server.requests.count == 2 else {
            throw AppFailure("Hız sınırından sonra yeniden denenmedi.")
        }
        server.requests = []
        server.replies = [(429, "{}"), (429, "{}"), (429, "{}"), (429, "{}")]
        try await expectFailure("HTTP 429") { try await deepl.translate("Follow me.") }
        guard server.requests.count == 3 else { throw AppFailure("Hız sınırında \(server.requests.count) istek gönderildi.") }
        try await expectFailure("ulaşılamadı") { try await DeepLTranslator(key: "k", endpoint: URL(string: "http://127.0.0.1:1/v2/translate")!).translate("Hi.") }
        print("Anahtar, karakter sınırı, hız sınırı ve bağlantı hataları doğrulandı.")

        // 4. End to end: the bundled video through the controller with DeepL.
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.finishLaunching()
        guard await SubtitleReader.waitForAccurate() else { throw AppFailure("Doğru OCR modeli yüklenemedi.") }
        server.replies = [ok("Kapıyı aç."), ok("Beni takip et."), ok("Kapıyı aç."), ok("Beni takip et.")]
        let model = Controller()
        model.video = URL(fileURLWithPath: CommandLine.arguments[1])
        model.start(using: deepl)
        var lines = [String: String]()
        while model.running {
            for track in model.tracks { if let value = track.value { lines[track.line.text] = value } }
            try await Task.sleep(for: .milliseconds(50))
        }
        print(model.status, lines, "çeviri:", model.translations, "son süre:", Int(model.translationMS), "ms")
        guard lines["Open the door."] == "Kapıyı aç.", lines["Follow me."] == "Beni takip et." else { throw AppFailure("Video DeepL ile çevrilmedi.") }
        print("DeepL sağlayıcısı testleri geçti.")
    }
}
