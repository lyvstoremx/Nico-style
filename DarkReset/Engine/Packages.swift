import Foundation

enum Packages {
    static var dir: URL {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let d = base.appendingPathComponent("Packs", isDirectory: true)
        try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        return d
    }

    static func file(_ name: String) -> URL {
        dir.appendingPathComponent("\(name).3106")
    }

    static func has(_ name: String) -> Bool {
        FileManager.default.fileExists(atPath: file(name).path)
    }

    static func clear() {
        try? FileManager.default.removeItem(at: dir)
    }

    @discardableResult
    static func sync(_ names: [String], token: String, device: String) async -> Int {
        var failed = 0
        for name in names {
            if has(name) { continue }
            do {
                let data = try await Gate.pack(name, token: token, device: device)
                try data.write(to: file(name), options: .atomic)
            } catch {
                failed += 1
            }
        }
        return failed
    }
}
