//
//  ContentView.swift
//  PushMessage
//
//  Created by Markus B. on 15.12.26.
//

import SwiftUI
import Observation

struct ContentView: View {
    @State private var deviceToken: String = "ac2c3d35b8eb471fc3f5f5603e3955d998468a073bc67846f283e91485810057"
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @Bindable private var pushService = PushService.shared

    var body: some View {
        NavigationStack {
            Form {
                Section("Gerät") {
                    TextField("Device Token", text: $deviceToken)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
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
                to: deviceToken.trimmingCharacters(in: .whitespacesAndNewlines),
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
