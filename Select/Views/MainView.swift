// Modified from the original Viz 2.3.3. See README.md.
//
//  MainView.swift
//  Viz
//
//  Created by Alin Lupascu on 4/9/24.
//

import Foundation
import SwiftUI
import KeyboardShortcuts

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var historyState: HistoryState


    var body: some View {

        VStack(alignment: .center, spacing: 0) {

            HStack(alignment: .center, spacing: 10) {

                Text("S E L E C T")
                    .font(.system(size: 18, design: .rounded))
                    .bold()
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .purple, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .black, radius: 2, x: 0, y: 0)
                    .padding(.leading, 5)


                Spacer()

                HStack() {

                    Button {
                        openAppSettings()
                        StatusBarController.shared.close()
                    } label: {
                        Image(systemName: "gear")
                            .font(.system(size: 17))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)

                    Button {
                        NSApp.terminate(nil)
                    } label: {
                        Image(systemName: "x.circle.fill")
                            .font(.system(size: 18))
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
                .padding(4)
                .padding(.horizontal, 2)
                .background {
                    Capsule()
                        .fill(Color.secondary.opacity(0.2))
                }
            }
            .padding(6)


            HStack(spacing: 5) {
                VStack {
                    Button("Capture") {
                        CaptureService.shared.captureContent()
                        StatusBarController.shared.close()
                    }
                    .help("Capture section of screen to extract text and barcodes")
                    .buttonStyle(RoundedRectangleButtonStyle(image: "viewfinder", size: 15))

                    ShortcutEditorView(name: .captureContent)

                }


                VStack {
                    Button("Webcam") {
                        StatusBarController.shared.close()
                        openWebcamCapture()
                    }
                    .help("Open webcam capture window for OCR")
                    .buttonStyle(RoundedRectangleButtonStyle(image: "camera", size: 15))

                    ShortcutEditorView(name: .captureWebcam)

                }

                VStack {
                    Button("Color") {
                        StatusBarController.shared.close()
                        processColor()
                    }
                    .help("Capture hex/rgb value from click location")
                    .buttonStyle(RoundedRectangleButtonStyle(image: "eyedropper", size: 15))

                    ShortcutEditorView(name: .eyedropper)
                }

                VStack {
                    Button("History") {
                        openHistory()
                        StatusBarController.shared.close()
                    }
                    .help("Show history of captures from this session")
                    .buttonStyle(RoundedRectangleButtonStyle(image: "clock", size: 15))

                    ShortcutEditorView(name: .history)

                }

                VStack {
                    Button("Clear") {
                        clearClipboard()
                    }
                    .help("Clear clipboard contents and stored captures")
                    .buttonStyle(RoundedRectangleButtonStyle(image: "delete.left", size: 15))

                    ShortcutEditorView(name: .clear)
                }

            }
            .padding([.horizontal, .bottom, .top])


        }
        .background(Color("bg"))
        .frame(width: 600)
    }
}
