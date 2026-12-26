// Modified from the original Viz 2.3.3. See README.md.
//
//  AppState.swift
//  Grabber
//
//  Created by Alin Lupascu on 4/8/24.
//

import Foundation
import ServiceManagement
import SwiftUI
import Vision

class RecognizedContent: ObservableObject {
    static let shared = RecognizedContent()
    @Published var items = [TextItem]()
}

class AppState: ObservableObject {
    static let shared = AppState()
    @Published var isLaunchAtLoginEnabled: Bool = false
    @Published var cmdOutput: String = ""
    @Published var colorSample: ColorItem = ColorItem(hex: "", rgb: "")
    @AppStorage("selectedLanguageCode") private var selectedLanguageCode: String = "All"
    @AppStorage("selectedQuality") private var selectedQualityRaw: String = TextRecognitionQuality.accurate.rawValue

    var selectedLanguage: TextRecognitionLanguage {
        get {
            TextRecognitionLanguage.loadSupportedLanguages().first(where: { $0.code == selectedLanguageCode }) ?? TextRecognitionLanguage(id: "All", displayName: "All", code: nil)
        }
        set {
            selectedLanguageCode = newValue.code ?? "All"
            objectWillChange.send()
        }
    }

    var selectedQuality: TextRecognitionQuality {
        get {
            TextRecognitionQuality(rawValue: selectedQualityRaw) ?? .accurate
        }
        set {
            selectedQualityRaw = newValue.rawValue
            objectWillChange.send()
        }
    }

    init() {
        fetchLaunchAtLoginStatus()
    }

    func fetchLaunchAtLoginStatus() {
        // Fetch the actual launch at login status asynchronously
        DispatchQueue.global(qos: .background).async {
            let launchStatus = SMAppService.mainApp.status == .enabled
            DispatchQueue.main.async {
                self.isLaunchAtLoginEnabled = launchStatus
            }
        }
    }

}


struct TextRecognitionLanguage: Identifiable, Hashable {
    let id: String
    let displayName: String
    let code: String?

    static func loadSupportedLanguages() -> [TextRecognitionLanguage] {
        var languages: [TextRecognitionLanguage] = [
            TextRecognitionLanguage(id: "All", displayName: "All", code: nil)
        ]
        do {
            let supported = try VNRecognizeTextRequest().supportedRecognitionLanguages()
            for code in supported {
                let name: String
                if code == "vi-VT" {
                    name = "Vietnamese (Vietnam)"
                } else {
                    name = Locale.current.localizedString(forIdentifier: code) ?? code
                }
                languages.append(TextRecognitionLanguage(id: name, displayName: name, code: code))
            }
        } catch {
            printOS("Error loading supported languages: \(error)")
        }
        return languages
    }
}

enum TextRecognitionQuality: String, CaseIterable, Identifiable {
    case fast = "Fast"
    case accurate = "Accurate"

    var id: String { self.rawValue }
}

class HistoryState: ObservableObject {
    static let shared = HistoryState()

    @Published var historyItems: [HistoryEntry] = [] {
        didSet {
            saveToDisk()
        }
    }

    @Published var retention: HistoryRetention {
        didSet {
            defaults.set(retention.rawValue, forKey: HistoryRetention.defaultsKey)
            historyItems = retention.prune(historyItems)
        }
    }

    private static let importedKey = "originalHistoryImported"
    private let defaults: UserDefaults
    private let store: HistoryStore

    init(
        store: HistoryStore = HistoryStore(directory: HistoryState.supportDirectory(Bundle.main.bundleIdentifier ?? "Select")),
        original: HistoryStore = HistoryStore(directory: HistoryState.supportDirectory("Viz")),
        defaults: UserDefaults = .standard
    ) {
        self.store = store
        self.defaults = defaults
        let retention = defaults.string(forKey: HistoryRetention.defaultsKey).flatMap(HistoryRetention.init) ?? .forever
        self.retention = retention

        var entries = store.load() ?? []

        // First launch: copy the original app's history. Its file is left untouched.
        if !defaults.bool(forKey: Self.importedKey) {
            if entries.isEmpty, let data = try? Data(contentsOf: original.fileURL),
               let imported = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
                entries = imported.map { $0.dated(Date()) }
            }
            defaults.set(true, forKey: Self.importedKey)
        }

        historyItems = retention.prune(entries)
        // Property observers do not run during init.
        if !entries.isEmpty { saveToDisk() }
    }

    func add(_ entry: HistoryEntry) {
        historyItems = retention.prune(historyItems) + [entry]
    }

    func wouldErase(with newValue: HistoryRetention) -> Bool {
        if newValue == .sessionOnly { return retention != .sessionOnly && !historyItems.isEmpty }
        return newValue.prune(historyItems).count < historyItems.count
    }

    private static func supportDirectory(_ name: String) -> URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(name)
    }

    private func saveToDisk() {
        do {
            if retention == .sessionOnly || historyItems.isEmpty {
                try store.delete()
            } else {
                try store.save(historyItems)
            }
        } catch {
            printOS("Failed to save history: \(error.localizedDescription)")
        }
    }
}

enum HistoryEntry: Identifiable, Codable {
    case text(TextItem)
    case color(ColorItem)

    var id: String {
        switch self {
        case .text(let item): return item.id
        case .color(let item): return item.id
        }
    }

    /// Nil for captures saved by versions that did not record a date.
    var date: Date? {
        switch self {
        case .text(let item): return item.date
        case .color(let item): return item.date
        }
    }

    /// Gives undated captures a date, so that retention can apply to them.
    func dated(_ date: Date) -> HistoryEntry {
        guard self.date == nil else { return self }
        switch self {
        case .text(let item):
            item.date = date
            return .text(item)
        case .color(var item):
            item.date = date
            return .color(item)
        }
    }
}

class TextItem: Identifiable, Codable {
    let id: String
    var text: String
    var date: Date?

    init(text: String) {
        self.id = UUID().uuidString
        self.date = Date()
        self.text = text
    }
}

struct ColorItem: Identifiable, Codable {
    let id: String
    let hex: String
    let rgb: String
    var date: Date?
    var color: Color { Color(hex: hex) ?? Color.white }

    init(hex: String, rgb: String) {
        self.id = UUID().uuidString
        self.date = Date()
        self.hex = hex
        self.rgb = rgb
    }
}

struct LanguagePickerView: View {
    @ObservedObject var appState = AppState.shared
    let languages = TextRecognitionLanguage.loadSupportedLanguages()

    var body: some View {
        Picker("", selection: $appState.selectedLanguage) {
            ForEach(languages) { language in
                Text(language.displayName).tag(language)
            }
        }
        .pickerStyle(MenuPickerStyle())
    }
}


struct QualityPickerView: View {
    @ObservedObject var appState = AppState.shared

    var body: some View {
        Picker("", selection: $appState.selectedQuality) {
            ForEach(TextRecognitionQuality.allCases) { quality in
                Text(quality.rawValue).tag(quality)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
    }
}
