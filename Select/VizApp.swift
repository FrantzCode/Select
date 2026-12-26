// Modified from the original Viz 2.3.3. See README.md.
//
//  GrabberApp.swift
//  Grabber
//
//  Created by Alin Lupascu on 4/5/24.
//

import Carbon.HIToolbox
import SwiftUI
import KeyboardShortcuts

@main
struct VizApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @ObservedObject var appState = AppState.shared

    var body: some Scene {
        // The menu bar icon is managed by StatusBarController.
        Settings {
            SettingsView()
                .environmentObject(appState)
                .environmentObject(HistoryState.shared)
                .toolbarBackground(.clear)
                .movableByWindowBackground()
        }
    }
}


class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        StatusBarController.shared.install()

        KeyboardShortcuts.onKeyUp(for: .captureContent) {
            CaptureService.shared.captureContent()
        }

        KeyboardShortcuts.onKeyUp(for: .captureWebcam) {
            StatusBarController.shared.close()
            openWebcamCapture()
        }

        KeyboardShortcuts.onKeyUp(for: .eyedropper) {
            processColor()
        }

        KeyboardShortcuts.onKeyUp(for: .history) {
            StatusBarController.shared.close()
            openHistory()
        }

        KeyboardShortcuts.onKeyUp(for: .clear) {
            clearClipboard()
        }

    }

}


// Default shortcuts: Control-Option plus the first five keys of the number row.
// Key codes are physical positions; the comments give the French AZERTY legend.
extension KeyboardShortcuts.Name {
    static let captureContent = Self("captureContent", default: .init(carbonKeyCode: kVK_ISO_Section, carbonModifiers: controlKey | optionKey)) // ⌃⌥@
    static let captureWebcam = Self("captureWebcam", default: .init(.one, modifiers: [.control, .option])) // ⌃⌥&
    static let eyedropper = Self("eyedropper", default: .init(.two, modifiers: [.control, .option])) // ⌃⌥É
    static let history = Self("history", default: .init(.three, modifiers: [.control, .option])) // ⌃⌥"
    static let clear = Self("clear", default: .init(.four, modifiers: [.control, .option])) // ⌃⌥'
}
