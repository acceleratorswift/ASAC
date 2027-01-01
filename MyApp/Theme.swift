import SwiftUI

extension Color {
    static let appBackground = Color(red: 23/255, green: 21/255, blue: 46/255)
    static let appDeep = Color(red: 16/255, green: 14/255, blue: 35/255)
    static let appSurface = Color(red: 41/255, green: 36/255, blue: 66/255)
    static let appSurface2 = Color(red: 58/255, green: 49/255, blue: 96/255)
    static let appLavender = Color(red: 185/255, green: 167/255, blue: 232/255)
    static let appViolet = Color(red: 77/255, green: 61/255, blue: 130/255)
    static let appPurple = Color(red: 117/255, green: 97/255, blue: 168/255)
    static let appBright = Color(red: 184/255, green: 143/255, blue: 252/255)
    static let appPale = Color(red: 232/255, green: 221/255, blue: 248/255)
    static let appGlow = Color(red: 168/255, green: 132/255, blue: 249/255)
    static let appGold = Color(red: 255/255, green: 216/255, blue: 140/255)
}

struct Starfield: View {
    let count: Int = 70
    let animate: Bool

    private var stars: [(x: CGFloat, y: CGFloat, size: CGFloat, delay: Double, duration: Double)] {
        (0..<count).map { i in
            let seed = Double(i) * 17.13
            let x = (sin(seed) * 43758.5453).truncatingRemainder(dividingBy: 1)
            let y = (sin(seed + 1.7) * 24634.6345).truncatingRemainder(dividingBy: 1)
            let s = (sin(seed + 4.1) * 13579.1357).truncatingRemainder(dividingBy: 1)
            return (
                x: abs(x),
                y: abs(y),
                size: 1.2 + abs(s) * 2.2,
                delay: Double(i) * 0.17,
                duration: 2.4 + abs(s) * 3.0
            )
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<count, id: \.self) { i in
                    let st = stars[i]
                    Circle()
                        .fill(i % 7 == 0 ? Color.appGold.opacity(0.75) : Color.white.opacity(0.6))
                        .frame(width: st.size, height: st.size)
                        .position(x: st.x * geo.size.width, y: st.y * geo.size.height)
                        .opacity(animate ? (i % 3 == 0 ? 0.3 : 0.85) : 0.6)
                        .animation(
                            animate ? .easeInOut(duration: st.duration).repeatForever(autoreverses: true).delay(st.delay) : nil,
                            value: animate
                        )
                }
            }
        }
    }
}

struct AppBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            // Nebula clouds
            RadialGradient(colors: [Color.appViolet.opacity(0.65), Color.appViolet.opacity(0.0)], center: .init(x: 0.85, y: 0.08), startRadius: 10, endRadius: 290)
                .ignoresSafeArea()
            RadialGradient(colors: [Color.appBright.opacity(0.22), Color.clear], center: .init(x: 0.1, y: 0.45), startRadius: 10, endRadius: 260)
                .ignoresSafeArea()
            RadialGradient(colors: [Color.appPurple.opacity(0.30), Color.clear], center: .init(x: 0.6, y: 0.92), startRadius: 10, endRadius: 300)
                .ignoresSafeArea()
            Starfield(animate: true)
                .ignoresSafeArea()
            content
        }
    }
}

extension View {
    func appScreen() -> some View { modifier(AppBackground()) }

    func appCard(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.appSurface.opacity(0.92))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Color.appLavender.opacity(0.16), lineWidth: 1)
                    )
            )
    }
}

/// The pets that live in the top-right corner of the prototype screens (no text, just the mascots).
struct MascotCorner: View {
    var compact: Bool = false
    @State private var float = false

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.appBright.opacity(0.16))
                .frame(width: compact ? 90 : 118, height: compact ? 90 : 118)
                .blur(radius: 12)
            Image("Pet_Lumi")
                .resizable()
                .scaledToFit()
                .frame(width: compact ? 68 : 88, height: compact ? 68 : 88)
                .offset(x: compact ? -22 : -28, y: float ? -3 : 3)
            Image("Pet_Nora")
                .resizable()
                .scaledToFit()
                .frame(width: compact ? 66 : 86, height: compact ? 66 : 86)
                .offset(x: compact ? 24 : 30, y: float ? 3 : -3)
        }
        .frame(width: compact ? 124 : 166, height: compact ? 92 : 120)
        .allowsHitTesting(false)
        .onAppear { float = true }
    }
}

struct ScreenHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 5) {
                Text(eyebrow)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appLavender.opacity(0.85))
                Text(title)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            MascotCorner(compact: true)
                .offset(x: 14, y: -14)
        }
        .padding(.top, 6)
    }
}

enum AppTab: String, CaseIterable {
    case profile = "Profile"
    case pets = "My Pets"
    case record = "Record"
    case globes = "My Globes"

    var icon: String {
        switch self {
        case .profile: return "person.crop.circle"
        case .pets: return "pawprint.fill"
        case .record: return "square.and.pencil"
        case .globes: return "globe.americas.fill"
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        ZStack {
                            if isSelected {
                                Circle()
                                    .fill(Color.appLavender.opacity(0.2))
                                    .frame(width: 42, height: 42)
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(isSelected ? Color.appLavender : Color.white.opacity(0.55))
                        }
                        .frame(height: 42)
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: isSelected ? .semibold : .regular, design: .rounded))
                            .foregroundStyle(isSelected ? Color.appLavender : Color.white.opacity(0.55))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 18)
        .background(
            Rectangle()
                .fill(Color(red: 41/255, green: 36/255, blue: 66/255).opacity(0.98))
                .overlay(alignment: .top) {
                    Rectangle().fill(Color.appLavender.opacity(0.16)).frame(height: 1)
                }
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
