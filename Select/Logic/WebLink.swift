//
//  WebLink.swift
//  Viz
//
//  Added in the fork.
//

import Foundation

/// Returns a link only when the whole text is a single http(s) address.
func webURL(from text: String) -> URL? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, trimmed.rangeOfCharacter(from: .whitespacesAndNewlines) == nil else { return nil }

    let lowered = trimmed.lowercased()
    let hasScheme = lowered.hasPrefix("http://") || lowered.hasPrefix("https://")
    guard let url = URL(string: hasScheme ? trimmed : "https://\(trimmed)"),
          let host = url.host,
          url.user == nil, url.password == nil,
          host.range(of: #"^([a-zA-Z0-9\-]+\.)+[a-zA-Z]{2,}$"#, options: .regularExpression) != nil
    else { return nil }
    return url
}
