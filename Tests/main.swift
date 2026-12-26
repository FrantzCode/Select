import AppKit

var failures = 0
func check(_ name: String, _ passed: Bool) {
    print(passed ? "ok    \(name)" : "FAIL  \(name)")
    if !passed { failures += 1 }
}

let fm = FileManager.default
let sandbox = fm.temporaryDirectory.appendingPathComponent("viz-checks-\(UUID().uuidString)")
try fm.createDirectory(at: sandbox, withIntermediateDirectories: true)

// MARK: Post-processing: captured text must never run as code
let marker = sandbox.appendingPathComponent("pwned").path
let payloads = [
    "$(touch \(marker))", "`touch \(marker)`", "\"; touch \(marker); echo \"", "'; touch \(marker); '",
    "\\\"; touch \(marker) #", "${(e):-$(touch \(marker))}", "a\ntouch \(marker)\nb", "$VIZ_OCR", "-n", "*", "é 日本 🙂",
]
for template in ["print -r -- [ocr]", "print -r -- \"[ocr]\"", "x=[ocr]; print -r -- $x"] {
    for payload in payloads {
        let output = PostProcessing.run(template: template, capturedText: payload)
        check("\(template) keeps \(payload.debugDescription.prefix(30))", output == payload + "\n")
    }
}
_ = PostProcessing.run(template: "print -r -- '[ocr]'", capturedText: "'; touch \(marker); '")
check("no payload was executed", !fm.fileExists(atPath: marker))
check("NUL does not truncate", PostProcessing.run(template: "print -r -- [ocr]", capturedText: "a\0b") == "ab\n")
check("oversized text reports an error", PostProcessing.run(template: "true", capturedText: String(repeating: "x", count: 3_000_000)).hasPrefix("Unable to run"))

// MARK: History
func mode(_ url: URL) -> Int { ((try? fm.attributesOfItem(atPath: url.path))?[.posixPermissions] as? Int) ?? -1 }
func makeDefaults() -> UserDefaults {
    let name = "viz-checks-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    return defaults
}
let original = HistoryStore(directory: sandbox.appendingPathComponent("original"))
let store = HistoryStore(directory: sandbox.appendingPathComponent("fork"))
try fm.createDirectory(at: original.directory, withIntermediateDirectories: true)
let oldFormat = Data(##"[{"text":{"_0":{"id":"A","text":"old"}}},{"color":{"_0":{"id":"B","hex":"#FF0000","rgb":"(255,0,0)"}}}]"##.utf8)
try oldFormat.write(to: original.fileURL)

let defaults = makeDefaults()
let state = HistoryState(store: store, original: original, defaults: defaults)
check("imports the original history", state.historyItems.map(\.id) == ["A", "B"])
check("imported items are dated", state.historyItems.allSatisfy { $0.date != nil })
check("original file is untouched", try Data(contentsOf: original.fileURL) == oldFormat)
check("file is 0600", mode(store.fileURL) == 0o600)
check("folder is 0700", mode(store.directory) == 0o700)
state.add(.text(TextItem(text: "new")))
check("file is still 0600 after an update", mode(store.fileURL) == 0o600)
check("reloads from disk", HistoryState(store: store, original: original, defaults: defaults).historyItems.count == 3)
check("no temporary file left", try fm.contentsOfDirectory(atPath: store.directory.path) == ["historyItems.json"])

let stale = TextItem(text: "stale")
stale.date = Date(timeIntervalSinceNow: -8 * 86_400)
state.add(.text(stale))
check("7 days would erase a stale item", state.wouldErase(with: .sevenDays))
check("30 days would not", !state.wouldErase(with: .thirtyDays))
state.retention = .sevenDays
check("7 days drops only the stale item", state.historyItems.count == 3 && !state.historyItems.contains { $0.id == stale.id })
state.retention = .sessionOnly
check("session only deletes the file", !fm.fileExists(atPath: store.fileURL.path))
check("session only keeps items in memory", state.historyItems.count == 3)
state.add(.text(TextItem(text: "secret")))
check("session only never writes", !fm.fileExists(atPath: store.fileURL.path))
check("no second import", HistoryState(store: store, original: original, defaults: defaults).historyItems.isEmpty)
state.retention = .forever
state.historyItems.removeAll()
check("clearing deletes the file", !fm.fileExists(atPath: store.fileURL.path))

try Data("broken".utf8).write(to: store.fileURL)
check("unreadable history loads as empty", store.load() == nil)
check("unreadable history is kept aside", try fm.contentsOfDirectory(atPath: store.directory.path).contains { $0.hasPrefix("historyItems.unreadable-") })

// MARK: Links
for good in ["https://example.com/a?b=c", "example.com", "HTTP://Example.com", " www.example.co.uk/x \n", "http://example.com:8080"] {
    check("link: \(good.debugDescription)", webURL(from: good) != nil)
}
for bad in ["", "hello", "file:///etc/passwd", "javascript:alert(1).com", "https://bank.com@evil.com", "example.com and more", "ssh://example.com"] {
    check("not a link: \(bad.debugDescription)", webURL(from: bad) == nil)
}

// MARK: Screen capture, with stand-ins for /usr/sbin/screencapture
func fakeTool(_ name: String, _ body: String) throws -> URL {
    let url = sandbox.appendingPathComponent(name)
    try "#!/bin/sh\n\(body)\n".write(to: url, atomically: true, encoding: .utf8)
    try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: url.path)
    return url
}
func capture(_ tool: URL) -> NSImage? {
    var result: NSImage?, finished = false
    ScreenCaptureUtility(tool: tool).captureScreenSelection { result = $0; finished = true }
    let limit = Date(timeIntervalSinceNow: 10)
    while !finished && Date() < limit { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }
    check("capture completes", finished)
    return result
}
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 200, pixelsHigh: 100, bitsPerSample: 8, samplesPerPixel: 4,
                              hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
bitmap.size = NSSize(width: 100, height: 50)  // Retina: 144 dpi
let png = sandbox.appendingPathComponent("sample.png")
try bitmap.representation(using: .png, properties: [:])!.write(to: png)

let clipboardBefore = NSPasteboard.general.changeCount
let log = sandbox.appendingPathComponent("path").path
let image = capture(try fakeTool("select", "for f; do :; done; printf %s \"$f\" > '\(log)'; cp '\(png.path)' \"$f\""))
check("selection returns the image", image != nil)
check("Retina pixels are kept", image?.cgImage(forProposedRect: nil, context: nil, hints: nil)?.width == 200)
let capturedPath = try String(contentsOfFile: log, encoding: .utf8)
check("temporary capture is deleted", !fm.fileExists(atPath: (capturedPath as NSString).deletingLastPathComponent))
check("cancelling returns nothing", capture(try fakeTool("cancel", "exit 1")) == nil)
check("missing tool returns nothing", capture(sandbox.appendingPathComponent("absent")) == nil)
check("clipboard is untouched", NSPasteboard.general.changeCount == clipboardBefore)

try? fm.removeItem(at: sandbox)
print(failures == 0 ? "All checks passed" : "\(failures) check(s) failed")
exit(failures == 0 ? 0 : 1)
