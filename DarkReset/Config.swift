import Foundation

enum Config {
    // PON AQUÍ TU WORKER
    static let worker = "https://TU-WORKER.workers.dev"

    // Secreto compartido entre app y worker
    static let appSecret = "DARKRESET-APP-01"

    // Súbela en cada release
    static let version = "1"

    // Key máster local
    static let masterKey = "DARKRESET10"

    // Déjalos vacíos y se ocultan los botones
    static let contact = ""
    static let discord = ""
}
