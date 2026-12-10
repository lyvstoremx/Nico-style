import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @State private var section: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                gameCard
                licenseCard
                patchGrid
                sectionRows
                patchStudio
                footer
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
        .sheet(item: Binding(get: { section.map(Ident.init) }, set: { section = $0?.value })) { item in
            if item.value == "holo" { HologramsView() } else { TexturasView() }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("DARK RESET").font(Theme.font(24, .bold)).tracked(3).foregroundStyle(Theme.text)
                Text("EXTERNAL V2").font(Theme.font(10, .demi)).tracked(3).foregroundStyle(Theme.cyan)
            }
            Spacer()
            Button { state.copyId() } label: { Image(systemName: "doc.on.doc").foregroundStyle(Theme.dim) }
                .padding(.trailing, 14)
            Button { state.settings = true } label: { Image(systemName: "gearshape.fill").foregroundStyle(Theme.text) }
        }
        .padding(.top, 8)
        .sheet(isPresented: $state.settings) { SettingsView() }
    }

    private var gameCard: some View {
        Card {
            HStack(spacing: 10) {
                Image(systemName: "flame.fill").foregroundStyle(Theme.cyan)
                Text("FREE FIRE").font(Theme.font(14, .bold)).tracked(1.5).foregroundStyle(Theme.text)
                Spacer()
                Badge(text: "NORMAL", color: state.game == "normal" ? Theme.ok : Theme.dim).onTapGesture { state.game = "normal" }
                Badge(text: "MAX", color: state.game == "max" ? Theme.ok : Theme.dim).onTapGesture { state.game = "max" }
            }
        }
    }

    private var licenseCard: some View {
        Card {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.ok)
                VStack(alignment: .leading, spacing: 2) {
                    Text(state.license).font(Theme.font(14, .bold)).tracked(2).foregroundStyle(Theme.text)
                    Text("ID \(state.deviceId)").font(Theme.font(10, .regular)).foregroundStyle(Theme.dim).lineLimit(1)
                }
                Spacer()
                Badge(text: "ACTIVA", color: Theme.ok)
            }
        }
    }

    private var patchGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(text: "PATCH OPTIONS")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                OptionTile(name: "aim_drag", label: "Aim Drag", icon: "scope", pro: false, selected: $state.selected)
                OptionTile(name: "aim_cuello", label: "Aim Neck", icon: "scope", pro: false, selected: $state.selected)
                OptionTile(name: "aim_head_antena", label: "Antenna", icon: "antenna.radiowaves.left.and.right", pro: true, selected: $state.selected)
                OptionTile(name: "aim_pecho", label: "Aim Body", icon: "figure.stand", pro: false, selected: $state.selected)
                OptionTile(name: "aim_pecho_antena", label: "Aim Chest", icon: "figure.stand", pro: true, selected: $state.selected)
                OptionTile(name: "aim_drag_antena", label: "Magic", icon: "wand.and.stars", pro: true, selected: $state.selected)
            }
        }
    }

    private var sectionRows: some View {
        VStack(spacing: 10) {
            row(title: "HOLOGRAMAS", icon: "sparkles", count: 5) { section = "holo" }
            row(title: "TEXTURAS", icon: "square.grid.2x2", count: 5) { section = "tex" }
        }
    }

    private func row(title: String, icon: String, count: Int, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Card {
                HStack(spacing: 10) {
                    Image(systemName: icon).foregroundStyle(Theme.cyan)
                    Text(title).font(Theme.font(14, .demi)).tracked(2).foregroundStyle(Theme.text)
                    Spacer()
                    Text("\(count)").font(Theme.font(12, .demi)).foregroundStyle(Theme.dim)
                    Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(Theme.dim)
                }
            }
        }
    }

    private var patchStudio: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "hammer.fill").foregroundStyle(Theme.cyan)
                    Text("PATCH STUDIO").font(Theme.font(14, .demi)).tracked(2).foregroundStyle(Theme.text)
                    Spacer()
                    Badge(text: "PRO", color: Theme.cyan)
                }
                Text("Parches activos: \(state.selected.count)").font(Theme.font(11, .regular)).foregroundStyle(Theme.dim)
                PrimaryButton(title: "APLICAR Y ACTIVAR", enabled: !state.busy) { Task { await state.syncAndApply() } }
                Button { state.clearAll() } label: {
                    Text("QUITAR TODO")
                        .font(Theme.font(12, .demi)).tracked(2).foregroundStyle(Theme.dim)
                        .frame(maxWidth: .infinity).padding(.vertical, 10)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
                }
            }
        }
    }

    private var footer: some View {
        Text("DARK RESET · EXTERNAL V2").font(Theme.font(10, .demi)).tracked(2).foregroundStyle(Theme.dim).padding(.top, 10)
    }
}

struct Ident: Identifiable {
    let value: String
    var id: String { value }
}
