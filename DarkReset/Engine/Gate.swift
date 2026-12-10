import Foundation

struct SessionOut: Decodable {
    let ok: Bool
    let token: String?
    let tier: String?
    let reason: String?
}

struct CatalogOut: Decodable {
    let ok: Bool
    let packages: [String]?
}

enum Gate {
    static var enabled: Bool { !Config.worker.isEmpty }

    static func session(key: String, device: String) async throws -> SessionOut {
        var req = URLRequest(url: URL(string: "\(Config.worker)/session")!)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.setValue(Config.appSecret, forHTTPHeaderField: "x-app-secret")
        req.setValue(Config.version, forHTTPHeaderField: "x-app-version")
        req.httpBody = try JSONEncoder().encode(["key": key, "hwid": device, "tier": "premium"])
        let (data, _) = try await URLSession.shared.data(for: req)
        return try JSONDecoder().decode(SessionOut.self, from: data)
    }

    static func catalog(token: String) async throws -> [String] {
        let url = URL(string: "\(Config.worker)/catalog?t=\(token)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(CatalogOut.self, from: data).packages ?? []
    }

    static func pack(_ name: String, token: String, device: String) async throws -> Data {
        let url = URL(string: "\(Config.worker)/pkg/\(name)?t=\(token)&h=\(device)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return data
    }

    static func reason(_ code: String?) -> String {
        switch code {
        case "expired": return "Key vencida"
        case "device_mismatch": return "Key atada a otro dispositivo"
        case "outdated": return "Actualiza la app"
        case "unknown": return "Key inválida"
        default: return "No se pudo activar"
        }
    }
}
