import SwiftUI

struct PetsView: View {
    @EnvironmentObject private var state: AppState
    @Binding var selectedTab: AppTab
    @State private var selectedPet: PetDef? = nil
    @State private var showGuide = false

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                ScreenHeader(eyebrow: "YOUR COMPANIONS", title: "My Pets",
                             subtitle: "Ten companions, each with their own value and mission.")

                progressCard

                HStack {
                    Text("All pets")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        showGuide = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "list.bullet.clipboard")
                            Text("Unlock guide")
                        }
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.appLavender)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color.appLavender.opacity(0.14)))
                    }
                    .buttonStyle(.plain)
                }

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(PetDef.all) { pet in
                        Button {
                            selectedPet = pet
                        } label: {
                            PetCard(pet: pet, unlocked: state.isPetUnlocked(pet))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Spacer(minLength: 110)
            }
            .padding(.horizontal, 20)
        }
        .appScreen()
        .sheet(item: $selectedPet) { pet in
            PetPopUp(pet: pet, isUnlocked: state.isPetUnlocked(pet))
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.appSurface)
        }
        .sheet(isPresented: $showGuide) {
            PetGuidePopUp()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.appSurface)
        }
    }

    private var progressCard: some View {
        let total = PetDef.all.count
        let collected = state.petsCollectedCount
        return HStack(spacing: 14) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.1), lineWidth: 6).frame(width: 62, height: 62)
                Circle()
                    .trim(from: 0, to: CGFloat(collected) / CGFloat(total))
                    .stroke(LinearGradient(colors: [Color.appLavender, Color.appBright], startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 62, height: 62)
                    .rotationEffect(.degrees(-90))
                Text("\(collected)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Collected: \(collected)/\(total)")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text(collected == 0 ? "Record a memory to meet your first companion." : "Each pet has a unique quality and mission.")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .appCard(padding: 14)
    }
}

private struct PetCard: View {
    let pet: PetDef
    let unlocked: Bool

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.appBackground.opacity(0.65))
                    .frame(height: 112)
                if unlocked {
                    Circle().fill(pet.accent.opacity(0.22)).frame(width: 94, height: 94).blur(radius: 6)
                    Image(pet.imageName).resizable().scaledToFit().frame(width: 88, height: 88)
                } else {
                    Image(pet.silhouetteName).resizable().scaledToFit().frame(width: 80, height: 90)
                        .opacity(0.32).saturation(0)
                    Image(systemName: "lock.fill").font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.6))
                        .offset(x: 34, y: -36)
                }
            }
            VStack(spacing: 3) {
                Text(pet.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(unlocked ? .white : Color.white.opacity(0.75))
                Text(pet.quality)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(unlocked ? pet.accent : Color.white.opacity(0.42))
            }
            .frame(maxWidth: .infinity)
        }
        .padding(9)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.appSurface.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(unlocked ? pet.accent.opacity(0.4) : Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}

/// Individual pet pop-up (matches the My Pets Pop-Up file: name, quality, unlock requirement, collected count)
private struct PetPopUp: View {
    @EnvironmentObject private var state: AppState
    let pet: PetDef
    let isUnlocked: Bool

    var body: some View {
        let progress = state.petProgress(pet)
        ScrollView {
            VStack(spacing: 16) {
                ZStack {
                    Circle().fill(pet.accent.opacity(isUnlocked ? 0.28 : 0.08)).frame(width: 190, height: 190).blur(radius: 10)
                    Circle().stroke(pet.accent.opacity(isUnlocked ? 0.6 : 0.18), lineWidth: 2).frame(width: 170, height: 170)
                    Image(isUnlocked ? pet.imageName : pet.silhouetteName)
                        .resizable().scaledToFit().frame(width: 150, height: 150)
                        .opacity(isUnlocked ? 1 : 0.32)
                        .saturation(isUnlocked ? 1 : 0)
                }
                .padding(.top, 12)

                VStack(spacing: 5) {
                    Text(pet.name)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    HStack(spacing: 6) {
                        Image(systemName: "sparkles")
                        Text(pet.quality)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(pet.accent)
                    Text(pet.bio)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(isUnlocked ? "Unlocked" : "Unlock Requirement",
                              systemImage: isUnlocked ? "checkmark.seal.fill" : "target")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(isUnlocked ? pet.accent : Color.appLavender)
                        Spacer()
                        Text("\(progress.current)/\(progress.target)")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.7))
                    }
                    Text(pet.requirement)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(.white)
                    ProgressView(value: Double(progress.current), total: Double(max(progress.target, 1)))
                        .tint(pet.accent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16).fill(Color.appBackground.opacity(0.65)))
                .padding(.horizontal, 20)

                Text("Collected: \(state.petsCollectedCount)/\(PetDef.all.count)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appLavender)
                    .padding(.bottom, 24)
            }
        }
    }
}

/// The full table shown in the My Pets Pop-Up prototype
private struct PetGuidePopUp: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Companion Guide")
                            .font(.system(size: 24, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Collected: \(state.petsCollectedCount)/\(PetDef.all.count)")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appLavender)
                    }
                    Spacer()
                    MascotCorner(compact: true)
                        .scaleEffect(0.62)
                        .offset(x: 24, y: -18)
                }

                ForEach(PetDef.all) { pet in
                    let unlocked = state.isPetUnlocked(pet)
                    HStack(alignment: .top, spacing: 10) {
                        Image(unlocked ? pet.imageName : pet.silhouetteName)
                            .resizable().scaledToFit().frame(width: 44, height: 44)
                            .opacity(unlocked ? 1 : 0.35)
                            .saturation(unlocked ? 1 : 0)
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 8) {
                                Text(pet.name)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(pet.quality)
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundStyle(pet.accent)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(pet.accent.opacity(0.15)))
                                Spacer()
                                Image(systemName: unlocked ? "checkmark.circle.fill" : "lock.fill")
                                    .foregroundStyle(unlocked ? pet.accent : Color.white.opacity(0.35))
                                    .font(.system(size: 13))
                            }
                            Text(pet.requirement)
                                .font(.system(size: 12, weight: .regular, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.72))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(12)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.appBackground.opacity(0.55)))
                }
            }
            .padding(20)
        }
    }
}

#Preview {
    PetsView(selectedTab: .constant(.pets))
        .environmentObject(AppState())
}
