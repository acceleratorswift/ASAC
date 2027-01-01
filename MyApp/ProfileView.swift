import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var state: AppState
    @Binding var selectedTab: AppTab
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var editingName = false
    @State private var nameDraft = ""

    private let months = ["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Hi"
        }
    }

    private var selectedMonthCount: Int {
        let cal = Calendar.current
        return state.globes.filter { cal.component(.month, from: $0.date) == selectedMonth }.count
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                header
                statsRow
                memoryTimeline
                recentlyReviewed
                companionsStrip
                quickActions
                Spacer(minLength: 110)
            }
            .padding(.horizontal, 20)
        }
        .appScreen()
        .sheet(isPresented: $editingName) {
            NameEditor(name: $nameDraft) { newName in
                state.userName = newName
            }
            .presentationDetents([.height(260)])
            .presentationBackground(Color.appSurface)
        }
    }

    // MARK: Header with mascots in the top-right corner

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(greeting),")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appLavender.opacity(0.9))
                Button {
                    nameDraft = state.userName
                    editingName = true
                } label: {
                    HStack(spacing: 6) {
                        Text(state.userName)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Image(systemName: "pencil.line")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color.appLavender.opacity(0.7))
                    }
                }
                .buttonStyle(.plain)
                Text("Everything is worth recording.")
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.68))
            }
            Spacer(minLength: 0)
            MascotCorner(compact: true)
                .offset(x: 12, y: -12)
        }
        .padding(.top, 12)
    }

    // MARK: Prototype stats: Memories recorded / Audio Memories / Media Files

    private var statsRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                StatTile(title: "Memories", subtitle: "recorded", value: state.memoriesCount, icon: "globe.americas.fill", tint: Color.appLavender)
                StatTile(title: "Audio", subtitle: "memories", value: state.audioCount, icon: "waveform", tint: Color.appBright)
                StatTile(title: "Media", subtitle: "files", value: state.mediaCount, icon: "photo.fill", tint: Color.appGold)
            }

            HStack(spacing: 10) {
                MiniStat(title: "Pets", value: state.petsCollectedCount == 0 ? "—" : "\(state.petsCollectedCount)/\(PetDef.all.count)", icon: "pawprint.fill")
                MiniStat(title: "Day streak", value: state.dayStreak == 0 ? "—" : "\(state.dayStreak)", icon: "flame.fill")
                MiniStat(title: "Days active", value: state.distinctDaysCount == 0 ? "—" : "\(state.distinctDaysCount)", icon: "calendar")
            }
        }
    }

    // MARK: Memory Timeline (Jan–Dec) with View All

    private var memoryTimeline: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Memory Timeline")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("\(months[selectedMonth - 1]) \(Calendar.current.component(.year, from: Date()))  •  \(selectedMonthCount == 0 ? "—" : "\(selectedMonthCount) memories")")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appLavender)
                }
                Spacer()
                Button {
                    selectedTab = .globes
                } label: {
                    HStack(spacing: 3) {
                        Text("View All")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(Color.appLavender)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 0) {
                ForEach(1...12, id: \.self) { m in
                    let hasMemories = state.globes.contains { Calendar.current.component(.month, from: $0.date) == m }
                    Button {
                        selectedMonth = m
                    } label: {
                        VStack(spacing: 6) {
                            Text(months[m-1])
                                .font(.system(size: 10, weight: selectedMonth == m ? .bold : .medium, design: .rounded))
                                .foregroundStyle(selectedMonth == m ? Color.appBackground : Color.white.opacity(0.65))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule().fill(selectedMonth == m ? Color.appLavender : Color.clear)
                                )
                            Circle()
                                .fill(hasMemories ? Color.appBright : Color.white.opacity(0.12))
                                .frame(width: 5, height: 5)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 2)

            if selectedMonthCount == 0 {
                Text("No memories in \(months[selectedMonth-1]) yet — your timeline fills as you record.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
            }
        }
        .appCard()
    }

    // MARK: Recently Reviewed (prototype card: title, location, created & reviewed dates)

    private var recentlyReviewed: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recently Reviewed")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            if let g = state.recentlyReviewedGlobe {
                Button {
                    state.selectedGlobeID = g.id
                    selectedTab = .globes
                } label: {
                    HStack(spacing: 14) {
                        Image(g.globeStyle.imageName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 66, height: 66)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(g.title)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            if !g.location.isEmpty {
                                Label(g.location, systemImage: "mappin.and.ellipse")
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundStyle(Color.appLavender)
                                    .lineLimit(1)
                            }
                            HStack(spacing: 8) {
                                Text("Created \(formatDate(g.date))")
                                Text("•")
                                Text("Reviewed \(formatDate(g.lastReviewedDate ?? g.date))")
                            }
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.55))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Color.white.opacity(0.35))
                    }
                    .appCard(padding: 12)
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.appSurface2.opacity(0.8))
                            .frame(width: 62, height: 62)
                        Image(systemName: "eye")
                            .font(.system(size: 22))
                            .foregroundStyle(Color.appLavender.opacity(0.6))
                    }
                    VStack(alignment: .leading, spacing: 5) {
                        Text("—")
                            .font(.system(size: 17, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Create and revisit a globe to see it here.")
                            .font(.system(size: 12, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.58))
                        HStack(spacing: 8) {
                            Text("Created —")
                            Text("•")
                            Text("Reviewed —")
                        }
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.4))
                    }
                    Spacer()
                }
                .appCard(padding: 12)
            }
        }
    }

    // MARK: Companion strip

    private var companionsStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Your companions")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    selectedTab = .pets
                } label: {
                    Text("Collected: \(state.petsCollectedCount)/\(PetDef.all.count)")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.appLavender)
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PetDef.all) { pet in
                        let unlocked = state.isPetUnlocked(pet)
                        Button {
                            selectedTab = .pets
                        } label: {
                            VStack(spacing: 4) {
                                ZStack {
                                    Circle()
                                        .fill(pet.accent.opacity(unlocked ? 0.18 : 0.05))
                                        .frame(width: 56, height: 56)
                                    Image(unlocked ? pet.imageName : pet.silhouetteName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 46, height: 46)
                                        .opacity(unlocked ? 1 : 0.3)
                                        .saturation(unlocked ? 1 : 0)
                                }
                                Text(unlocked ? pet.name : "???")
                                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                                    .foregroundStyle(unlocked ? Color.white.opacity(0.9) : Color.white.opacity(0.35))
                            }
                            .frame(width: 64)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }

    private var quickActions: some View {
        VStack(spacing: 10) {
            ActionButton(title: "Add a new memory", subtitle: "Text, media, or audio — choose your globe", icon: "plus.circle.fill", tint: Color.appBright) {
                selectedTab = .record
            }
            ActionButton(title: "Open your galaxy", subtitle: "Spin and revisit all your globes", icon: "globe.americas.fill", tint: Color.appLavender) {
                selectedTab = .globes
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: date)
    }
}

private struct StatTile: View {
    let title: String
    let subtitle: String
    let value: Int
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
            Text(value == 0 ? "—" : "\(value)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text(subtitle)
                    .font(.system(size: 10, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.appSurface.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(tint.opacity(0.18), lineWidth: 1)
                )
        )
    }
}

private struct MiniStat: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.appLavender.opacity(0.8))
            Text(title)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.6))
            Spacer(minLength: 2)
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.appSurface.opacity(0.65))
        )
    }
}

private struct ActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(tint.opacity(0.16))
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(tint)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.62))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Color.white.opacity(0.35))
            }
            .appCard(padding: 12)
        }
        .buttonStyle(.plain)
    }
}

private struct NameEditor: View {
    @Binding var name: String
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            Text("What should we call you?")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            TextField("Your name", text: $name)
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color.appBackground.opacity(0.8)))
            HStack {
                Button("Cancel") { dismiss() }
                    .foregroundStyle(Color.white.opacity(0.7))
                Spacer()
                Button("Save") {
                    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty { onSave(trimmed) }
                    dismiss()
                }
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.appBackground)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.appLavender))
            }
        }
        .padding(22)
    }
}

#Preview {
    ProfileView(selectedTab: .constant(.profile))
        .environmentObject(AppState())
}
