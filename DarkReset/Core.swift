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

final class AppState: ObservableObject {
    @Published var unlocked = false
    @Published var key = ""
    @Published var plan = "free"
    @Published var license = "FREE"
    @Published var error: String?
    @Published var busy = false
    @Published var selected = Set<String>()
    @Published var catalog = [String]()
    @Published var game = "normal"
    @Published var toast: String?
    @Published var settings = false

    let deviceId = Device.id
    private var token: String?

    var isMaster: Bool {
        key.trimmingCharacters(in: .whitespaces).uppercased() == Config.masterKey
    }

    var bundle: String { game == "normal" ? GamePath.bundles[0] : GamePath.bundles[1] }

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

        guard Gate.enabled else {
            unlocked = true
            plan = "demo"
            license = "DEMO"
            return
        }

        do {
            let out = try await Gate.session(key: clean, device: deviceId)
            guard out.ok else { error = Gate.reason(out.reason); return }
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
        guard Gate.enabled, let token else { return }
        if let list = try? await Gate.catalog(token: token) {
            catalog = list
            _ = await Packages.sync(list, token: token, device: deviceId)
        }
    }

    func syncAndApply() async {
        guard !selected.isEmpty else { flash("Selecciona un parche"); return }
        guard GamePath.installed(bundle: bundle) else { flash("Free Fire no instalado"); return }
        busy = true
        defer { busy = false }

        let names = Array(selected)

        if Gate.enabled, let token {
            let failed = await Packages.sync(names, token: token, device: deviceId)
            let done = Patcher.apply(names, bundle: bundle)
            guard done > 0 else { flash("No se pudo aplicar"); return }
            Patcher.respring()
            flash(failed > 0 ? "\(done) aplicados · \(failed) sin bajar" : "\(done) parches aplicados")
            return
        }

        let done = Patcher.apply(names, bundle: bundle)
        if done > 0 {
            Patcher.respring()
            flash("\(done) aplicados")
        } else {
            flash("Sin .3106 en caché")
        }
    }

    func clearAll() {
        Packages.clear()
        let n = Patcher.clear(bundle: bundle)
        Patcher.respring()
        flash(n > 0 ? "\(n) quitados" : "Nada que quitar")
    }
}
