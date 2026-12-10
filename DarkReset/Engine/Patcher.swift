import Foundation

enum Patcher {
    @discardableResult
    static func apply(_ names: [String], bundle: String) -> Int {
        guard let app = GamePath.app(bundle: bundle) else { return -1 }
        var done = 0
        for name in names {
            let src = Packages.file(name)
            guard FileManager.default.fileExists(atPath: src.path) else { continue }
            for dir in [app, app.appendingPathComponent("Documents")] {
                guard FileManager.default.fileExists(atPath: dir.path) else { continue }
                let dst = dir.appendingPathComponent("\(name).3106")
                try? FileManager.default.removeItem(at: dst)
                if (try? FileManager.default.copyItem(at: src, to: dst)) != nil {
                    chmod(dst.path, 0o644)
                    done += 1
                }
            }
        }
        return done
    }

    @discardableResult
    static func clear(bundle: String) -> Int {
        guard let app = GamePath.app(bundle: bundle) else { return 0 }
        var n = 0
        for dir in [app, app.appendingPathComponent("Documents")] {
            guard let items = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) else { continue }
            for f in items where f.pathExtension == "3106" {
                try? FileManager.default.removeItem(at: f)
                n += 1
            }
        }
        return n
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
