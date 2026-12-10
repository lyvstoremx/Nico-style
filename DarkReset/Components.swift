import SwiftUI

struct GridBackground: View {
    var body: some View {
        ZStack {
            Theme.bg
            Canvas { ctx, size in
                var p = Path()
                var x: CGFloat = 0
                while x <= size.width { p.move(to: .init(x: x, y: 0)); p.addLine(to: .init(x: x, y: size.height)); x += 34 }
                var y: CGFloat = 0
                while y <= size.height { p.move(to: .init(x: 0, y: y)); p.addLine(to: .init(x: size.width, y: y)); y += 34 }
                ctx.stroke(p, with: .color(Theme.cyan.opacity(0.05)), lineWidth: 1)
            }
            RadialGradient(colors: [Theme.cyan.opacity(0.18), .clear], center: .top, startRadius: 0, endRadius: 400)
        }
        .ignoresSafeArea()
    }
}

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct Badge: View {
    let text: String
    var color: Color = Theme.dim
    var body: some View {
        Text(text)
            .font(Theme.font(10, .bold))
            .tracked(1)
            .foregroundStyle(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .overlay(RoundedRectangle(cornerRadius: 5).stroke(color.opacity(0.6), lineWidth: 1))
    }
}

struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text)
            .font(Theme.font(12, .demi))
            .tracked(2.2)
            .foregroundStyle(Theme.dim)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PrimaryButton: View {
    let title: String
    var enabled = true
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.font(17, .bold))
                .tracked(2)
                .foregroundStyle(Theme.bg)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(LinearGradient(colors: [Theme.cyan, Theme.deep], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .opacity(enabled ? 1 : 0.45)
        }
        .disabled(!enabled)
    }
}

struct LogoMark: View {
    var body: some View {
        if UIImage(named: "Logo") != nil {
            Image("Logo").resizable().scaledToFit().frame(height: 84)
        } else {
            Text("DARK RESET").font(Theme.font(30, .bold)).tracked(4).foregroundStyle(Theme.cyan)
        }
    }
}

struct OptionTile: View {
    let name: String
    let label: String
    let icon: String
    let pro: Bool
    @Binding var selected: Set<String>
    var on: Bool { selected.contains(name) }
    var body: some View {
        Button {
            if on { selected.remove(name) } else { selected.insert(name) }
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: icon).font(.system(size: 13)).foregroundStyle(on ? Theme.cyan : Theme.dim)
                    Spacer()
                    if pro { Badge(text: "PRO", color: Theme.cyan) }
                    Badge(text: on ? "ON" : "OFF", color: on ? Theme.ok : Theme.dim)
                }
                Text(label.uppercased())
                    .font(Theme.font(13, .demi))
                    .tracked(1)
                    .foregroundStyle(Theme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(on ? Theme.cyan : Theme.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}
