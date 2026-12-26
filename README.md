# Select

Select is a modified, security-hardened fork of [Viz](https://github.com/alienator88/Viz) by Alin Lupascu, based on version 2.3.3. It is not affiliated with the original project. The original README follows this section.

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

---

# Viz (original README)

### Project Status: On Hold
> As you may have noticed, development on the app has basically stopped since end of 2025, so I wanted to provide some context.
>
> Between a new job, joining a friend who is building a SaaS company, and other life priorities, I no longer have the time needed to actively maintain or continue development on the project.
>
> Another major reason is that I previously relied on my work MacBook for development. After changing jobs, I no longer have access to a Mac device that I can use for personal development work, which means I’m currently unable to build, test, or release updates for the app.
>
> Because of that, issue responses, feature work, PR reviews, and new releases are effectively on hold indefinitely for now.
>
> The project is not abandoned entirely, and I’d still like to return to it someday if circumstances change. For now though, I want to be transparent that active development is no longer possible on my end.
>
> Thank you to everyone who has used the app, reported issues, submitted ideas, or contributed. I genuinely appreciate all of the support the project has received.


<p align="center">
  <img src="https://github.com/alienator88/Viz/assets/6263626/46db3bc2-e5ac-48e6-af45-4affe6aeb55c" width="128" height="128" />
   <br />
   <strong>Status: </strong>On Hold 
   <br />
   <strong>Version: </strong>2.3.3
   <br />
   <a href="https://github.com/alienator88/Viz/releases"><strong>Download</strong></a>
    · 
   <a href="https://github.com/alienator88/Viz/commits">Commits</a>
   <br />
   <br />
</p>
</br>

Extract text from images, videos, QR codes, barcodes and colors with a simple snip mechanism.


## Features
- Very quick extraction process (Can set fidelity between fast and accurate as per the Apple Vision framework)
- Can extract text based on all languages or select your language in settings for quicker/accurate captures
- Copies to clipboard automatically, ready to paste
- Post-processing option to execute shell commands when capture is taken. Can use the captured text via `[ocr]` token within the shell commands
- Customizable hotkeys for the main app functions
- Shows copied text in a floating window, which can be set to auto-hide as well after a custom wait period
- Enable or disable line breaks in the extracted text
- Append multiple text snippets to the clipboard by enabling Append option in Settings, otherwise it only holds one snippet at a time
- Saves captures in History and persists app restarts
- Launch at login option



## Preview
![Screenshot 2025-03-28 at 4 01 31 PM](https://github.com/user-attachments/assets/fdf8c000-b892-4632-8404-b985931f418f)


### Text Extraction Demo
https://github.com/user-attachments/assets/409044dd-3765-48df-9017-0f6376ed11f8


### QR/Barcode Extraction Demo
https://github.com/user-attachments/assets/c75c9b47-9724-4b5a-ab51-363e8249fabb


### Color Picker Demo
https://github.com/user-attachments/assets/bacbf405-d2e4-496c-b79e-fde000361962

### History View
![history](https://github.com/user-attachments/assets/66c7c6f7-60e0-49fd-8050-0741e829aa6f)


## Requirements
- macOS 14 or later


## Getting the original Viz

<details>
  <summary>Releases</summary>

Pre-compiled, always up-to-date versions are available from my [releases](https://github.com/alienator88/Viz/releases) page.
</details>

<details>
  <summary>Homebrew</summary>

You can add the app via Homebrew:
```
brew install viz
```
</details>


## License
> [!IMPORTANT]
> Viz is licensed under Apache 2.0 with [Commons Clause](https://commonsclause.com/). This means that you can do anything you'd like with the source, modify it, contribute to it, etc., but the license explicitly prohibits any form of monetization for Viz or any modified versions of it. See full license [HERE](https://github.com/alienator88/Sentinel/blob/main/LICENSE.md)



## Some of my apps

[Pearcleaner](https://github.com/alienator88/Pearcleaner) - An opensource app cleaner with privacy in mind

[Sentinel](https://github.com/alienator88/Sentinel) - A GUI for controlling gatekeeper status on your mac

[Viz](https://github.com/alienator88/Viz) - Utility for extracting text from images, videos, qr/barcodes

[PearHID](https://github.com/alienator88/PearHID) - Remap your macOS keyboard with a simple SwiftUI frontend
