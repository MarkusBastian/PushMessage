import Foundation
import UIKit

@MainActor
@Observable
final class PushService {
    var titleText: String = "Eilmeldung!!!"
    var bodyText: String = "Hallöchen, was auch immer."
    static let shared = PushService()
    var isSending: Bool = false
    var successMessage: String? = nil
    var errorMessage: String? = nil
    var deviceIdMarkus: String = "1234567890"
    var deviceIdSabine: String = "1234567890"
    var connectUrl: String = "https://ap.msbastian.ddnss.de:1958/TV2026/"
    var deviceId: String = ""
    var iPhoneName: String = ""
    var playSound: Bool = true 

    init() {
        self.iPhoneName = UIDevice.current.identifierForVendor?.uuidString == "8AF5F53B-2A7C-4A59-B5C6-4286AE724EB1" ? "Markus iPhone" : "Sabine iPhone"
    }
    
    // Basic Auth credentials (consider moving to Keychain for production)
    private let authUsername: String = "raspberry"
    private let authPassword: String = "Gavewe14nupe+"

    // Update this endpoint if your PHP script expects a different path
//    private let debugUrl = "https://ap.msbastian.ddnss.de:1958/TV2026/"
    private let debugUrl = "http://localhost:1958/"

    private func basicAuthHeaderValue() -> String {
        let credentials = "\(authUsername):\(authPassword)"
        guard let data = credentials.data(using: .utf8) else { return "" }
        let base64 = data.base64EncodedString()
        return "Basic \(base64)"
    }

    func sendPush(title: String, body: String) async throws {
        guard let url = URL(string: debugUrl) else { throw PushServiceError.invalidURL }

        let payload = PushPayload(iPhoneName: iPhoneName, title: title, body: body, playSound: playSound)
        let data = try JSONEncoder().encode(payload)

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = data

        isSending = true
        defer { isSending = false }

        #if DEBUG
            connectUrl = debugUrl
        #endif
        try await performRaspiRequestWithoutResponse(endpoint: "sendpush.php", method: "POST", requestBody: data, headers: nil)
    }
    
    
    // Helper function to perform HTTP requests without expecting a response body.
    // Method and headers are configurable for flexible usage.
    private func performRaspiRequestWithoutResponse(endpoint: String, method: String = "POST", requestBody: Data? = nil, headers: [String: String]? = nil) async throws {
        guard let url = URL(string: connectUrl + endpoint) else {
            throw URLError(.badURL)
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        // Merge provided headers with defaults and add Basic Auth
        var allHeaders: [String: String] = [
            "accept": "application/json",
            "Content-Type": "application/json",
            "Authorization": basicAuthHeaderValue()
        ]
        if let headers = headers {
            for (key, value) in headers { allHeaders[key] = value }
        }
        for (key, value) in allHeaders { request.setValue(value, forHTTPHeaderField: key) }
        
        request.httpBody = requestBody

        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode != 200 {
                errorMessage = "HTTP Status: \(httpResponse.statusCode)"
            }
            if let result = String(data: data, encoding: .utf8) {
                if result.contains("success") {
                    successMessage = "Erfolgreich gesendet"
                }
            }
        } catch {
            errorMessage = "Verbindung zum Server konnte nicht hergestellt werden: " + connectUrl + endpoint
        }
    }
}
