import SwiftUI

private let holoItems: [(String, String)] = [
    ("holo_neon", "Neón"), ("holo_neon_negro", "Neón Negro"), ("holo_3d", "3D"),
    ("holo_arcoiris", "Arcoíris"), ("holo_rojo", "Rojo")
]

private let texItems: [(String, String)] = [
    ("textura_1", "Textura 1"), ("textura_2", "Textura 2"), ("textura_3", "Textura 3"),
    ("textura_4", "Textura 4"), ("textura_5", "Textura 5")
]

struct HologramsView: View {
    var body: some View { SectionShell(title: "HOLOGRAMAS", icon: "sparkles", items: holoItems) }
}

struct TexturasView: View {
    var body: some View { SectionShell(title: "TEXTURAS", icon: "square.grid.2x2", items: texItems) }
}

struct SectionShell: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let title: String
    let icon: String
    let items: [(String, String)]

    var body: some View {
        ZStack {
            GridBackground()
            ScrollView {
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: icon).foregroundStyle(Theme.cyan)
                        Text(title).font(Theme.font(20, .bold)).tracked(3).foregroundStyle(Theme.text)
                        Spacer()
                        Button { dismiss() } label: { Image(systemName: "xmark").foregroundStyle(Theme.dim) }
                    }
                    .padding(.top, 10)

                    ForEach(items, id: \.0) { item in
                        Button {
                            if state.selected.contains(item.0) { state.selected.remove(item.0) }
                            else { state.selected.insert(item.0) }
                        } label: {
                            Card {
                                HStack {
                                    Text(item.1.uppercased()).font(Theme.font(15, .demi)).tracked(2).foregroundStyle(Theme.text)
                                    Spacer()
                                    Badge(text: state.selected.contains(item.0) ? "ON" : "OFF",
                                          color: state.selected.contains(item.0) ? Theme.ok : Theme.dim)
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
