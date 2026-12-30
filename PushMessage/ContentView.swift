//
//  ContentView.swift
//  PushMessage
//
//  Created by Markus B. on 15.12.26.
//

import SwiftUI
import Observation

struct ContentView: View {
    @State private var errorMessage: String?
    @State private var successMessage: String?
    @Bindable private var pushService = PushService.shared

    var body: some View {
        NavigationStack {
            Form {
                Section("Dieses Gerät") {
                    Text(pushService.iPhoneName)
                        .foregroundStyle(.orange)
                }
                Section("Nachricht") {
                    TextField("Titel", text: $pushService.titleText)
                        .foregroundStyle(.blue)
                    TextField("Text", text: $pushService.bodyText, axis: .vertical)
                        .lineLimit(2...15)
                }
                if let msg = successMessage ?? pushService.successMessage {
                    Section {
                        Text(msg).foregroundStyle(.green)
                    }
                }
                if let err = errorMessage ?? pushService.errorMessage {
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
                    .buttonStyle(.glassProminent)
                    .disabled(pushService.isSending)
                    Toggle("Alarm", isOn: $pushService.playSound)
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
            try await pushService.sendPush(title: pushService.titleText, body: pushService.bodyText)
            successMessage = pushService.successMessage ?? "Gesendet"
            errorMessage = nil
        } catch {
            errorMessage = pushService.successMessage ?? (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

}

#Preview {
    ContentView()
}
