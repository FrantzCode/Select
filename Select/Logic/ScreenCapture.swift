//
//  ScreenCapture.swift
//  Viz
//
//  Moved out of Utilities.swift and rewritten in the fork.
//

import AppKit

class ScreenCaptureUtility {
    private let tool: URL

    init(tool: URL = URL(fileURLWithPath: "/usr/sbin/screencapture")) {
        self.tool = tool
    }

    /// Lets the user select part of the screen. Completes with nil when cancelled.
    ///
    /// The capture goes through a private temporary folder rather than the
    /// clipboard: a cancelled selection can no longer pick up an older image, and
    /// other apps never see the screenshot.
    func captureScreenSelection(completion: @escaping (NSImage?) -> Void) {
        let fileManager = FileManager.default
        let folder = fileManager.temporaryDirectory.appendingPathComponent("viz-\(UUID().uuidString)", isDirectory: true)
        let file = folder.appendingPathComponent("capture.png")

        do {
            try fileManager.createDirectory(at: folder, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        } catch {
            printOS("Failed to create capture folder: \(error.localizedDescription)")
            completion(nil)
            return
        }

        let process = Process()
        process.executableURL = tool
        process.arguments = ["-i", "-x", file.path]  // '-i' for interactive selection, '-x' for no capture sounds

        process.terminationHandler = { _ in
            let data = try? Data(contentsOf: file)
            try? fileManager.removeItem(at: folder)
            DispatchQueue.main.async {
                completion(data.flatMap { NSImage(data: $0) })
            }
        }

        do {
            try process.run()
        } catch {
            try? fileManager.removeItem(at: folder)
            printOS("Failed to start screencapture: \(error.localizedDescription)")
            completion(nil)
        }
    }
}
