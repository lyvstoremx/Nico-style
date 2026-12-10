import SwiftUI

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack {
            GridBackground()
            VStack(spacing: 14) {
                LogoMark()
                Text("DARK RESET").font(Theme.font(28, .bold)).tracked(4).foregroundStyle(Theme.text)
                Text("EXTERNAL V2").font(Theme.font(11, .demi)).tracked(3).foregroundStyle(Theme.cyan)
                Text("v\(Config.version)").font(Theme.font(12, .demi)).tracked(2).foregroundStyle(Theme.dim)
                Spacer()
                Button { dismiss() } label: {
                    Text("CERRAR").font(Theme.font(14, .bold)).tracked(2).foregroundStyle(Theme.cyan)
                }
            }
            .padding(30)
        }
    }
}
