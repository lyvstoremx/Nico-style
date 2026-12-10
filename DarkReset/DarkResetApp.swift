import SwiftUI

@main
struct DarkResetApp: App {
    @StateObject private var state = AppState()
    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(state).preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var state: AppState
    var body: some View {
        ZStack {
            GridBackground()
            if state.unlocked { HomeView() } else { GateView() }
            if let toast = state.toast {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(Theme.font(13, .demi))
                        .tracked(1)
                        .foregroundStyle(Theme.text)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Theme.card)
                        .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
                        .clipShape(Capsule())
                        .padding(.bottom, 30)
                }
            }
        }
    }
}
