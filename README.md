<p align="center">
  <img src="Select/Icon/Select.png" width="128" height="128" alt="Select icon" />
</p>

# Select

Select is a modified, security-hardened fork of [Viz](https://github.com/alienator88/Viz) by Alin Lupascu, based on version 2.3.3. It is not affiliated with the original project.

It is a macOS menu bar app that captures text, QR codes, barcodes and colors from the screen or the webcam. It requires macOS 14 or later.

### What changed

- **Post-processing:** captured text reaches the shell through an environment variable, so a QR code or on-screen text can no longer run commands. `[ocr]` is already quoted: do not put it inside single quotes, and do not pass it to `eval` or `sh -c`.
- **No self-updater:** the original downloads and installs releases without checking their signature. It was removed together with the AlinFoundation dependency. Select itself makes no network requests.
- **History:** stored on this Mac only, readable by your account only, with a retention setting. iCloud sync was removed. The original app's history is copied on first launch, and its file is left in place. The history is not encrypted.
- **Capture:** screenshots no longer go through the clipboard, and cancelling a capture no longer reads an older image.
- **Links in History:** only plain `http` and `https` addresses can be opened, and the full address is shown on hover.
- **Menu bar:** new icon, and a panel that opens reliably on click.
- **Default shortcuts:** Control-Option plus the first five keys of the number row (`@ & é " '` on a French AZERTY keyboard).

### Build and check

Open `Select.xcodeproj` in Xcode and run the `Select Release` scheme. The app is built as `Select.app`. The app is signed for local use only, so macOS may ask for the screen recording permission again after each build.

Run the checks with `Tests/run.sh`.

### License

Like Viz, Select is licensed under Apache 2.0 with the [Commons Clause](https://commonsclause.com/): it may not be sold. See [LICENSE.md](LICENSE.md) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
