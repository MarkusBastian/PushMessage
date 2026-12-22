import Foundation

@MainActor
@Observable
final class PushService {
    var titleText: String = "Test"
    var bodyText: String = "Hello from the app"
    
    static let shared = PushService()

    var isSending: Bool = false
    var lastResultMessage: String? = nil

    var connectUrl: String = "https://ap.msbastian.ddnss.de:1958/TV2026/"

    // Basic Auth credentials (consider moving to Keychain for production)
    private let authUsername: String = "raspberry"
    private let authPassword: String = "Gavewe14nupe+"

    // Update this endpoint if your PHP script expects a different path
//    private let endpointString = "https://ap.msbastian.ddnss.de:1958/TV2026/sendpush.php"
    // debug
    private let debugUrl = "https://ap.msbastian.ddnss.de:1958/TV2026/"
//    private let debugUrl = "http://localhost:1958/"

    private func basicAuthHeaderValue() -> String {
        let credentials = "\(authUsername):\(authPassword)"
        guard let data = credentials.data(using: .utf8) else { return "" }
        let base64 = data.base64EncodedString()
        return "Basic \(base64)"
    }

    func sendPush(from: String, title: String, body: String) async throws {
        guard let url = URL(string: debugUrl) else { throw PushServiceError.invalidURL }

        let payload = PushPayload(deviceId: from, title: title, body: body)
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
        guard let url = URL(string: debugUrl + endpoint) else {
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
                let httpResponse = response as? HTTPURLResponse
                lastResultMessage = httpResponse!.description
            }
            if let result = String(data: data, encoding: .utf8) {
                if result.contains("success") {
                    lastResultMessage = "success"
                }
            }
        } catch {
            lastResultMessage = "Verbindung zum Server konnte nicht hergestellt werden: " + connectUrl + endpoint
        }
    }

}
