//
//  ContentView.swift
//  PushMessage
//
//  Created by Markus B. on 15.12.26.
//

import SwiftUI
import Observation

struct ContentView: View {
    @State private var deviceId: String = UIDevice.current.identifierForVendor?.uuidString
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @Bindable private var pushService = PushService.shared

    var body: some View {
        NavigationStack {
            Form {
                Section("Gerät") {
                    Text(deviceId)
                        .font(.footnote.monospaced())
                }
                Section("Nachricht") {
                    TextField("Titel", text: $pushService.titleText)
                    TextField("Text", text: $pushService.bodyText, axis: .vertical)
                        .lineLimit(2...5)
                }
                if let msg = successMessage {
                    Section {
                        Text(msg).foregroundStyle(.green)
                    }
                }
                if let err = errorMessage ?? pushService.lastResultMessage {
                    Section {
                        Text(err).foregroundStyle(.red)
                    }
                }
                Section {
                    Button {
                        Task {
                            await send()
                        }
                    } label: {
                        if pushService.isSending {
                            ProgressView()
                        } else {
                            Text("Nachricht senden")
                        }
                    }
                    .disabled(pushService.isSending)
                }
            }
            .navigationTitle("Push Nachricht")
        }
    }

    private func send() async {
        errorMessage = nil
        successMessage = nil
        do {
            try await pushService.sendPush(
                from: deviceId),
                title: pushService.titleText,
                body: pushService.bodyText
            )
            successMessage = pushService.lastResultMessage ?? "Gesendet"
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

}

#Preview {
    ContentView()
}
