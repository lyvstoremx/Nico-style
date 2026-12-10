import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var lang = "ES"
    @State private var about = false

    private var discord: URL? {
        Config.discord.isEmpty ? nil : URL(string: Config.discord)
    }

    var body: some View {
        ZStack {
            GridBackground()
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        Text("AJUSTES").font(Theme.font(20, .bold)).tracked(3).foregroundStyle(Theme.text)
                        Spacer()
                        Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(Theme.dim) }
                    }
                    .padding(.top, 10)

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("LICENCIA").font(Theme.font(11, .demi)).tracked(2).foregroundStyle(Theme.dim)
                            HStack {
                                Text(state.license).font(Theme.font(15, .demi)).tracked(2).foregroundStyle(Theme.text)
                                Spacer()
                                Badge(text: "ACTIVA", color: Theme.ok)
                            }
                            Text("ID \(state.deviceId)").font(Theme.font(10, .regular)).foregroundStyle(Theme.dim)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("IDIOMA").font(Theme.font(11, .demi)).tracked(2).foregroundStyle(Theme.dim)
                            HStack(spacing: 8) {
                                ForEach(["ES", "EN"], id: \.self) { code in
                                    Button { lang = code } label: {
                                        Badge(text: code, color: lang == code ? Theme.cyan : Theme.dim)
                                    }
                                }
                            }
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("DISPOSITIVO").font(Theme.font(11, .demi)).tracked(2).foregroundStyle(Theme.dim)
                            Text("\(Device.model) · iOS \(Device.ios)").font(Theme.font(13, .medium)).foregroundStyle(Theme.text)
                        }
                    }

                    Card {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("VERSIONES VERIFICADAS").font(Theme.font(11, .demi)).tracked(2).foregroundStyle(Theme.dim)
                            Text("App \(Config.version) · Parches 5").font(Theme.font(13, .medium)).foregroundStyle(Theme.text)
                        }
                    }

                    if let discord {
                        Link(destination: discord) {
                            Card {
                                HStack {
                                    Image(systemName: "bubble.left.and.bubble.right.fill").foregroundStyle(Theme.cyan)
                                    Text("DISCORD").font(Theme.font(14, .demi)).tracked(2).foregroundStyle(Theme.text)
                                    Spacer()
                                    Image(systemName: "arrow.up.right").font(.system(size: 11)).foregroundStyle(Theme.dim)
                                }
                            }
                        }
                    }

                    Button { about = true } label: {
                        Card {
                            HStack {
                                Image(systemName: "info.circle").foregroundStyle(Theme.cyan)
                                Text("ACERCA DE").font(Theme.font(14, .demi)).tracked(2).foregroundStyle(Theme.text)
                                Spacer()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
        .sheet(isPresented: $about) { AboutView() }
    }
}
