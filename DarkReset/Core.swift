import Foundation
import UIKit

enum Device {
    static var id: String {
        let raw = [UIDevice.current.identifierForVendor?.uuidString ?? "x",
                   UIDevice.current.model,
                   UIDevice.current.systemVersion].joined(separator: "|")
        var h: UInt64 = 5381
        for b in raw.utf8 { h = (h &* 33) &+ UInt64(b) }
        return String(h, radix: 16).uppercased()
    }
    static var model: String { UIDevice.current.model }
    static var ios: String { UIDevice.current.systemVersion }
}

enum FF {
    static let bundles = ["com.dts.freefireth", "com.dts.freefiremax"]

    static func app(bundle: String) -> URL? {
        let base = URL(fileURLWithPath: "/var/containers/Bundle/Application")
        guard let dirs = try? FileManager.default.contentsOfDirectory(at: base, includingPropertiesForKeys: nil) else { return nil }
        for d in dirs {
            guard let items = try? FileManager.default.contentsOfDirectory(at: d, includingPropertiesForKeys: nil) else { continue }
            for item in items where item.pathExtension == "app" {
                let plist = item.appendingPathComponent("Info.plist")
                if let data = try? Data(contentsOf: plist),
                   let raw = try? PropertyListSerialization.propertyList(from: data, format: nil),
                   let dict = raw as? [String: Any],
                   (dict["CFBundleIdentifier"] as? String) == bundle {
                    return item
                }
            }
        }
        return nil
    }

    static func respring() {
        var argv: [UnsafeMutablePointer<CChar>?] = ["killall", "-9", "SpringBoard"].map {
            $0.withCString { strdup($0) }
        }
        argv.append(nil)
        var pid = pid_t()
        posix_spawn(&pid, "/usr/bin/killall", nil, nil, &argv, environ)
        for a in argv { if a != nil { free(a) } }
    }
}

final class AppState: ObservableObject {
    @Published var unlocked = false
    @Published var key = ""
    @Published var plan = "free"
    @Published var license = "FREE"
    @Published var error: String?
    @Published var busy = false
    @Published var selected = Set<String>()
    @Published var installed = Set<String>()
    @Published var game = "normal"
    @Published var toast: String?
    @Published var settings = false

    let deviceId = Device.id
    private var token: String?

    var isMaster: Bool {
        key.trimmingCharacters(in: .whitespaces).uppercased() == Config.masterKey
    }

    func copyId() {
        UIPasteboard.general.string = deviceId
        flash("ID copiado")
    }

    func flash(_ text: String) {
        toast = text
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            if toast == text { toast = nil }
        }
    }

    func unlock() async {
        let clean = key.trimmingCharacters(in: .whitespaces).uppercased()
        guard !clean.isEmpty else { error = "Ingresa tu key"; return }
        error = nil
        busy = true
        defer { busy = false }

        if clean == Config.masterKey {
            unlocked = true
            plan = "master"
            license = "MASTER"
            await loadCatalog()
            return
        }

        do {
            let out = try await Api.session(key: clean, device: deviceId)
            guard out.ok else { error = Api.reason(out.reason); return }
            token = out.token
            plan = out.tier ?? "premium"
            license = plan.uppercased()
            unlocked = true
            await loadCatalog()
        } catch {
            self.error = "Sin conexión con el servidor"
        }
    }

    func loadCatalog() async {
        guard let token else { return }
        if let list = try? await Api.catalog(token: token) { installed = Set(list) }
    }

    func apply() async {
        guard !selected.isEmpty else { flash("Selecciona un parche"); return }
        busy = true
        defer { busy = false }
        let bundle = game == "normal" ? FF.bundles[0] : FF.bundles[1]
        guard let app = FF.app(bundle: bundle) else {
            flash("Free Fire no instalado")
            return
        }
        for name in selected {
            guard let data = try? await Api.pack(name, token: token ?? "", device: deviceId) else { continue }
            try? data.write(to: app.appendingPathComponent("\(name).3106"))
        }
        FF.respring()
        flash("Parches aplicados")
    }
}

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

enum Api {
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
