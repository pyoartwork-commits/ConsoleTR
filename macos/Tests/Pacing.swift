import AppKit
import ScreenCaptureKit

// Offline engine that, like Ollama here, works on one request at a time in arrival order.
@MainActor final class SingleSlot: TranslationProvider {
    var maxConcurrentRequests: Int { 1 }
    private var queue: [UUID] = []
    var calls: [String] = [], cancels = 0, mostQueued = 0
    func translate(_ text: String) async throws -> String {
        let id = UUID()
        queue.append(id)
        calls.append(text)
        mostQueued = max(mostQueued, queue.count)
        defer { queue.removeAll { $0 == id } }
        do {
            while queue.first != id { try await Task.sleep(for: .milliseconds(10)) }
            try await Task.sleep(for: .milliseconds(500))
        } catch { cancels += 1; throw error }
        return "TR: " + text
    }
}

@main struct Pacing {
    @MainActor static func main() async throws {
        setvbuf(stdout, nil, _IOLBF, 0)
        guard await SubtitleReader.waitForAccurate() else { throw AppFailure("Doğru OCR modeli yüklenemedi.") }
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        let game = NSWindow(contentRect: CGRect(x: 100, y: 150, width: 800, height: 500), styleMask: [.borderless], backing: .buffered, defer: false)
        game.backgroundColor = .black
        func label(_ text: String, _ origin: CGPoint, width: CGFloat = 300) -> NSTextField {
            let field = NSTextField(labelWithString: text)
            field.font = .systemFont(ofSize: 26)
            field.textColor = .white
            field.frame = CGRect(origin: origin, size: CGSize(width: width, height: 40))
            game.contentView?.addSubview(field)
            return field
        }
        _ = label("Find the key", CGPoint(x: 500, y: 430))
        _ = label("Reach the garage", CGPoint(x: 500, y: 390))
        _ = label("Retrieve the package", CGPoint(x: 500, y: 350))
        let caption = label("", CGPoint(x: 120, y: 50), width: 560)
        caption.alignment = .center
        let standing = label("", CGPoint(x: 120, y: 125), width: 560)
        standing.alignment = .center
        game.orderFrontRegardless()
        defer { game.orderOut(nil) }
        try await Task.sleep(for: .milliseconds(350))
        let content = try await SCShareableContent.currentProcess
        guard let window = content.windows.first(where: { Int($0.windowID) == game.windowNumber }) else { throw AppFailure("Deneme penceresi bulunamadı.") }
        let model = Controller(), provider = SingleSlot()
        // Objectives in the top right are only read with per-line overlays; the band is turned on
        // from step 3.
        model.style.subtitleBand = false
        model.live = true
        let target = CaptureTarget(id: "game", title: "Oyun testi", filter: SCContentFilter(desktopIndependentWindow: window), displayID: nil, windowID: window.windowID)
        model.targets = [target]
        model.selection = target.id
        model.start(using: provider)
        defer { model.stop() }
        func shown() -> [String] {
            app.windows.filter { $0 is NSPanel && $0.isVisible }
                .flatMap { $0.contentView?.subviews.compactMap { ($0 as? NSTextField)?.stringValue } ?? [] }
        }
        func wait(_ message: String, seconds: Double = 15, _ condition: () -> Bool) async throws {
            let end = ContinuousClock.now + .milliseconds(Int(seconds * 1000))
            while !condition() {
                if ContinuousClock.now > end { throw AppFailure(message) }
                try await Task.sleep(for: .milliseconds(20))
            }
        }
        let clock = ContinuousClock()
        func elapsed(since start: ContinuousClock.Instant) -> Double {
            let d = start.duration(to: clock.now)
            return Double(d.components.seconds) + Double(d.components.attoseconds) / 1e18
        }

        // 1. Three objectives are waiting for the only slot when a caption appears.
        try await wait("Görev metinleri çeviriye gönderilmedi.") { !provider.calls.isEmpty }
        caption.stringValue = "Kratos: Open the door."
        let appeared = clock.now
        try await wait("Altyazı çevirisi gelmedi.") { shown().contains("TR: Kratos: Open the door.") }
        let captionDelay = elapsed(since: appeared)
        print(String(format: "Bekleyen görevlere rağmen altyazı çevirisi: %.0f ms", captionDelay * 1000),
              "istekler:", provider.calls, "en fazla sıra:", provider.mostQueued, "iptal:", provider.cancels)
        guard captionDelay < 1.3, provider.mostQueued == 1 else { throw AppFailure("Altyazı görevlerin arkasında bekledi.") }

        // 2. The line leaves the screen; its translation must stay readable.
        try await Task.sleep(for: .milliseconds(400))
        caption.stringValue = ""
        let gone = clock.now
        try await Task.sleep(for: .milliseconds(1200))
        guard shown().contains("TR: Kratos: Open the door.") else { throw AppFailure("Çeviri satır kaybolunca hemen silindi.") }
        try await wait("Çeviri okuma süresinden sonra kaldırılmadı.", seconds: 8) { !shown().contains("TR: Kratos: Open the door.") }
        print(String(format: "Kaybolan satırın çevirisi %.1f s ekranda kaldı.", elapsed(since: gone)))

        // 3. A new caption replaces the previous one without an empty gap.
        try await wait("Görev çevirileri tamamlanmadı.") { !model.tracks.isEmpty && model.tracks.allSatisfy { $0.value != nil } }
        model.style.subtitleBand = true
        caption.stringValue = "Wait for me."
        try await wait("İlk altyazı çevrilmedi.") { shown().contains("TR: Wait for me.") }
        try await Task.sleep(for: .milliseconds(300))
        func panel(_ text: String) -> NSWindow? {
            app.windows.first { $0 is NSPanel && $0.isVisible && $0.contentView?.subviews.contains { ($0 as? NSTextField)?.stringValue == text } == true }
        }
        let firstBand = panel("TR: Wait for me.")?.frame
        caption.stringValue = "Follow me."
        var gaps = 0, samples = 0
        while !shown().contains("TR: Follow me.") {
            samples += 1
            if !shown().contains(where: { $0 == "TR: Wait for me." }) { gaps += 1 }
            if samples > 400 { throw AppFailure("Yeni altyazı çevrilmedi.") }
            try await Task.sleep(for: .milliseconds(20))
        }
        try await Task.sleep(for: .milliseconds(100))
        let captions = shown().filter { $0 == "TR: Wait for me." || $0 == "TR: Follow me." }
        print("Geçişte boş örnek:", gaps, "/", samples, "geçişten sonra altyazı katmanları:", captions)
        guard gaps == 0, captions == ["TR: Follow me."] else { throw AppFailure("Altyazı geçişinde boşluk veya çift katman oluştu.") }
        // Both captions are shown in one band fixed at the bottom of the window, centred, at the
        // same height, although "Follow me." is shorter than "Wait for me.".
        let fixedBottom = game.frame.minY + model.style.bandBottom * game.frame.height
        guard let firstBand, let secondBand = panel("TR: Follow me.")?.frame,
              abs(firstBand.minY - fixedBottom) < 1, abs(secondBand.minY - fixedBottom) < 1,
              abs(firstBand.midX - game.frame.midX) < 2, abs(secondBand.midX - game.frame.midX) < 2 else {
            throw AppFailure("Altyazı şeridi altta sabit durmadı.")
        }
        print("Altyazı şeridi iki satırda aynı yerde:", Int(firstBand.minY), Int(secondBand.minY), "pencere ortası:", Int(game.frame.midX), Int(secondBand.midX))

        // 4. Translations remain listed in memory after they leave the screen.
        let pairs = model.recent.map { "\($0.original) → \($0.translation)" }
        print("Son çeviriler:", pairs)
        guard pairs.contains("Kratos: Open the door. → TR: Kratos: Open the door."), pairs.first == "Follow me. → TR: Follow me." else {
            throw AppFailure("Son çeviriler listesi eksik.")
        }
        // 5. A line that stays on screen near the captions (like a status bar did) must not flash
        //    in the band while the next caption is being translated.
        caption.stringValue = ""
        standing.stringValue = "Stay with me."
        try await wait("Sabit satır çevrilmedi.") { model.recent.contains { $0.original == "Stay with me." } }
        caption.stringValue = "Okay, so what, we just wait?"
        try await wait("Altyazı çevrilmedi.") { shown().contains("TR: Okay, so what, we just wait?") }
        try await Task.sleep(for: .milliseconds(300))
        caption.stringValue = "Sit tight."
        var flashes = 0, steps = 0
        while !shown().contains("TR: Sit tight.") {
            steps += 1
            if shown().contains("TR: Stay with me.") { flashes += 1 }
            if steps > 400 { throw AppFailure("Yeni altyazı çevrilmedi.") }
            try await Task.sleep(for: .milliseconds(20))
        }
        print("Geçişte sabit satırın şeride girdiği örnek:", flashes, "/", steps)
        guard flashes == 0 else { throw AppFailure("Ekranda duran başka bir satır altyazılar arasında şeride girdi.") }

        // 6. Text elsewhere on screen, like a sign mid-screen, a phone card on the right or the
        //    objectives in the top right, is not translated and never replaces the band's caption.
        standing.stringValue = ""
        caption.stringValue = "Where are you going?"
        try await wait("Altyazı çevrilmedi.") { shown().contains("TR: Where are you going?") }
        _ = label("We need to talk about Ciri.", CGPoint(x: 220, y: 230), width: 360)
        _ = label("Hello?", CGPoint(x: 620, y: 150), width: 150)
        var intruded = 0
        for _ in 0..<150 {
            if shown().contains(where: { $0 == "TR: We need to talk about Ciri." || $0 == "TR: Hello?" || $0.hasPrefix("TR: Find the key") }) { intruded += 1 }
            try await Task.sleep(for: .milliseconds(20))
        }
        let asked = provider.calls.filter { $0.contains("Ciri") || $0.contains("Hello") }
        print("Altyazı dışındaki cümleler: şeride giren örnek", intruded, "/ 150, çeviri isteği:", asked, "şerit:", shown())
        guard intruded == 0, asked.isEmpty, let kept = panel("TR: Where are you going?")?.frame, abs(kept.minY - fixedBottom) < 1 else {
            throw AppFailure("Altyazı dışındaki bir cümle çevrildi veya şeritteki altyazının yerini aldı.")
        }
        print("Tek sıralı çeviri önceliği, okuma süresi, kesintisiz geçiş, sabit altyazı şeridi, altyazı dışı cümleler ve son çeviriler testleri geçti.")
    }
}
