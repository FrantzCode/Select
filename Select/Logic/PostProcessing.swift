//
//  PostProcessing.swift
//  Viz
//
//  Added in the fork: runs the user's shell commands without ever placing
//  captured text inside the shell source.
//

import Foundation

/// Runs the post-processing commands configured by the user.
///
/// Captured text is untrusted: a QR code or a web page can contain `$(...)`,
/// backticks or quotes. It is therefore handed to the shell through an
/// environment variable. The shell expands the variable, but never parses its
/// value as code.
enum PostProcessing {
    static let token = "[ocr]"
    static let variableName = "VIZ_OCR"

    /// `--` stops captured text starting with "-" from being read as an option.
    static let defaultCommands = "say -- [ocr];"

    static func script(from template: String) -> String {
        template.replacingOccurrences(of: token, with: "\"$\(variableName)\"")
    }

    static func run(template: String, capturedText: String) -> String {
        let process = Process()
        let pipe = Pipe()

        var environment = ProcessInfo.processInfo.environment
        // Environment values are C strings, so a NUL would silently truncate the text.
        environment[variableName] = capturedText.replacingOccurrences(of: "\0", with: "")

        process.executableURL = URL(fileURLWithPath: "/bin/zsh")
        process.arguments = ["-c", script(from: template)]
        process.environment = environment
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
        } catch {
            return "Unable to run post-processing commands: \(error.localizedDescription)"
        }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }
}
