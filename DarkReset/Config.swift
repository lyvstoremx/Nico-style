import Foundation

enum Config {
    // Vacío = modo visual: sin worker, sin descargas, cualquier key entra
    static let worker = ""

    // Se llena cuando conecten su worker
    static let appSecret = ""

    static let version = "1"

    // Key máster local
    static let masterKey = "DARKRESET10"

    // Vacíos: los botones de contacto se ocultan
    static let contact = ""
    static let discord = ""
}
