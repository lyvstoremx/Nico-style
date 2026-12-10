import SwiftUI

private struct Pack: Identifiable {
    let id: String
    let label: String
}

private let holoItems: [Pack] = [
    Pack(id: "holo_neon", label: "Neón"),
    Pack(id: "holo_neon_negro", label: "Neón Negro"),
    Pack(id: "holo_3d", label: "3D"),
    Pack(id: "holo_arcoiris", label: "Arcoíris"),
    Pack(id: "holo_rojo", label: "Rojo")
]

private let texItems: [Pack] = [
    Pack(id: "textura_1", label: "Textura 1"),
    Pack(id: "textura_2", label: "Textura 2"),
    Pack(id: "textura_3", label: "Textura 3"),
    Pack(id: "textura_4", label: "Textura 4"),
    Pack(id: "textura_5", label: "Textura 5")
]

struct HologramsView: View {
    var body: some View {
        SectionShell(title: "HOLOGRAMAS", icon: "sparkles", items: holoItems)
    }
}

struct TexturasView: View {
    var body: some View {
        SectionShell(title: "TEXTURAS", icon: "square.grid.2x2", items: texItems)
    }
}

struct SectionShell: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let title: String
    let icon: String
    let items: [Pack]

    var body: some View {
        ZStack {
            GridBackground()
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: icon).foregroundStyle(Theme.cyan)
                        Text(title)
                            .font(Theme.font(20, .bold))
                            .tracked(3)
                            .foregroundStyle(Theme.text)
                        Spacer()
                        Button { dismiss() } label: {
                            Image(systemName: "xmark").foregroundStyle(Theme.dim)
                        }
                    }
                    .padding(.top, 10)

                    ForEach(items) { item in
                        Button {
                            if state.selected.contains(item.id) {
                                state.selected.remove(item.id)
                            } else {
                                state.selected.insert(item.id)
                            }
                        } label: {
                            Card {
                                HStack {
                                    Text(item.label.uppercased())
                                        .font(Theme.font(15, .demi))
                                        .tracked(2)
                                        .foregroundStyle(Theme.text)
                                    Spacer()
                                    Badge(text: state.selected.contains(item.id) ? "ON" : "OFF",
                                          color: state.selected.contains(item.id) ? Theme.ok : Theme.dim)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
    }
}
