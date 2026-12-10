import Foundation

enum GamePath {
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

    static func installed(bundle: String) -> Bool { app(bundle: bundle) != nil }
}
