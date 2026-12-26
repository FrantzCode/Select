//
//  HistoryStore.swift
//  Viz
//
//  Added in the fork: local, owner-only storage for the capture history.
//

import Foundation

enum HistoryRetention: String, CaseIterable, Identifiable {
    case forever
    case thirtyDays
    case sevenDays
    case sessionOnly

    static let defaultsKey = "historyRetention"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .forever: return "Forever"
        case .thirtyDays: return "30 days"
        case .sevenDays: return "7 days"
        case .sessionOnly: return "Until Select quits"
        }
    }

    private var maxAge: TimeInterval? {
        switch self {
        case .forever, .sessionOnly: return nil
        case .thirtyDays: return 30 * 86_400
        case .sevenDays: return 7 * 86_400
        }
    }

    func prune(_ entries: [HistoryEntry], now: Date = Date()) -> [HistoryEntry] {
        guard let maxAge = maxAge else { return entries }
        return entries.filter { entry in
            guard let date = entry.date else { return true }
            return now.timeIntervalSince(date) <= maxAge
        }
    }
}

struct HistoryStore {
    let directory: URL

    var fileURL: URL { directory.appendingPathComponent("historyItems.json") }

    /// Returns nil when there is no readable history.
    func load() -> [HistoryEntry]? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        if let entries = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            return entries
        }
        // Keep an unreadable file instead of overwriting it on the next save.
        let backup = directory.appendingPathComponent("historyItems.unreadable-\(UUID().uuidString).json")
        try? FileManager.default.moveItem(at: fileURL, to: backup)
        return nil
    }

    /// Writes atomically. The file is readable by its owner only from the moment it exists.
    func save(_ entries: [HistoryEntry]) throws {
        let fileManager = FileManager.default
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        try fileManager.setAttributes([.posixPermissions: 0o700], ofItemAtPath: directory.path)

        let data = try JSONEncoder().encode(entries)
        let temporary = directory.appendingPathComponent(".historyItems-\(UUID().uuidString).tmp")
        guard fileManager.createFile(atPath: temporary.path, contents: data, attributes: [.posixPermissions: 0o600]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        guard rename(temporary.path, fileURL.path) == 0 else {
            let code = errno
            try? fileManager.removeItem(at: temporary)
            throw POSIXError(POSIXErrorCode(rawValue: code) ?? .EIO)
        }
    }

    func delete() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        try FileManager.default.removeItem(at: fileURL)
    }
}
