import SwiftUI

struct GateView: View {
    @EnvironmentObject var state: AppState

    private var contact: URL? {
        Config.contact.isEmpty ? nil : URL(string: Config.contact)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                LogoMark().padding(.top, 40)

                Text("DARK RESET").font(Theme.font(38, .bold)).tracked(6).foregroundStyle(Theme.text).padding(.top, 14)
                Text("PATCH CONTROL CENTER").font(Theme.font(12, .demi)).tracked(4).foregroundStyle(Theme.cyan).padding(.top, 2)
                Text("EXTERNAL V2").font(Theme.font(11, .demi)).tracked(3).foregroundStyle(Theme.dim).padding(.top, 6)

                VStack(alignment: .leading, spacing: 8) {
                    SectionTitle(text: "ACCESS KEY")
                    TextField("", text: $state.key, prompt: Text("Enter Access Key").foregroundColor(Theme.dim))
                        .font(Theme.font(17, .medium))
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .foregroundColor(Theme.text)
                        .padding(14)
                        .background(Theme.card)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.top, 26)

                PrimaryButton(title: state.busy ? "VERIFICANDO…" : "UNLOCK", enabled: !state.busy) {
                    Task { await state.unlock() }
                }
                .padding(.top, 12)

                if let error = state.error {
                    Text(error.uppercased()).font(Theme.font(12, .demi)).tracked(1.5).foregroundStyle(Theme.bad).padding(.top, 10)
                }

                HStack(spacing: 10) {
                    Rectangle().fill(Theme.border).frame(height: 1)
                    Text("O").font(Theme.font(11, .demi)).foregroundStyle(Theme.dim)
                    Rectangle().fill(Theme.border).frame(height: 1)
                }
                .padding(.vertical, 18)

                if let contact {
                    Link(destination: contact) {
                        Text("ADQUIERE TU KEY AQUÍ")
                            .font(Theme.font(14, .bold)).tracked(2).foregroundStyle(Theme.cyan)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                    }
                } else {
                    Text("ADQUIERE TU KEY AQUÍ")
                        .font(Theme.font(14, .bold)).tracked(2).foregroundStyle(Theme.dim)
                        .frame(maxWidth: .infinity).padding(.vertical, 14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                }

                Card {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.ok)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("SISTEMA LISTO").font(Theme.font(13, .demi)).tracked(1.5).foregroundStyle(Theme.text)
                            Text("Esperando key de acceso").font(Theme.font(11, .regular)).foregroundStyle(Theme.dim)
                        }
                        Spacer()
                    }
                }
                .padding(.top, 18)

                Button { state.copyId() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "doc.on.doc")
                        Text("COPIAR ID DEL DISPOSITIVO").tracked(1.5)
                    }
                    .font(Theme.font(12, .demi)).foregroundStyle(Theme.dim)
                }
                .padding(.top, 14)

                Text("Desliza para comenzar").font(Theme.font(11, .regular)).foregroundStyle(Theme.dim).padding(.vertical, 24)
            }
            .padding(.horizontal, 20)
        }
    }
}
