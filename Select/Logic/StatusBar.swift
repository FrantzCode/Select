//
//  StatusBar.swift
//  Select
//
//  Added in the fork: menu bar icon and its panel, replacing SwiftUI's MenuBarExtra.
//

import AppKit
import SwiftUI

final class StatusBarController: NSObject {
    static let shared = StatusBarController()

    private var statusItem: NSStatusItem?
    private lazy var popover: NSPopover = {
        let popover = NSPopover()
        popover.behavior = .transient
        popover.appearance = NSAppearance(named: .darkAqua)
        let content = ContentView()
            .environmentObject(AppState.shared)
            .environmentObject(HistoryState.shared)
        let controller = NSHostingController(rootView: content)
        controller.sizingOptions = .preferredContentSize
        popover.contentViewController = controller
        return popover
    }()

    func install() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = Self.icon
        item.button?.setAccessibilityLabel("Select")
        item.button?.toolTip = "Select"
        item.button?.target = self
        item.button?.action = #selector(toggle)
        statusItem = item
    }

    @objc func toggle() {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            close()
        } else {
            // A menu bar app must be active for clicks elsewhere to close the panel.
            NSApp.activate(ignoringOtherApps: true)
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    func close() {
        popover.performClose(nil)
    }

    /// The app icon reduced to a frame and an S. As a template image, it follows
    /// the menu bar color.
    static let icon: NSImage = {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.set()

            let frame = NSBezierPath()
            frame.lineWidth = 1.5
            let low: CGFloat = 1.75, high: CGFloat = 16.25, arm: CGFloat = 4.5
            for (x, dx) in [(low, arm), (high, -arm)] {
                for (y, dy) in [(low, arm), (high, -arm)] {
                    frame.move(to: NSPoint(x: x + dx, y: y))
                    frame.line(to: NSPoint(x: x, y: y))
                    frame.line(to: NSPoint(x: x, y: y + dy))
                }
            }
            frame.stroke()

            let font = NSFont.systemFont(ofSize: 11, weight: .bold)
            let letter = NSAttributedString(string: "S", attributes: [.font: font, .foregroundColor: NSColor.black])
            let baseline = 9 - font.capHeight / 2
            letter.draw(at: NSPoint(x: 9 - letter.size().width / 2, y: baseline + font.descender))
            return true
        }
        image.isTemplate = true
        return image
    }()
}
