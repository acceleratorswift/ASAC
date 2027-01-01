import SwiftUI

struct ContentView: View {
    @StateObject private var state = AppState()
    @State private var selectedTab: AppTab = .profile

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .profile:
                    ProfileView(selectedTab: $selectedTab)
                case .pets:
                    PetsView(selectedTab: $selectedTab)
                case .record:
                    RecordingView(selectedTab: $selectedTab)
                case .globes:
                    GlobesView(selectedTab: $selectedTab)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            CustomTabBar(selectedTab: $selectedTab)
        }
        .environmentObject(state)
        .preferredColorScheme(.dark)
        .overlay {
            if let pet = state.newlyUnlockedPet {
                PetUnlockOverlay(pet: pet) {
                    state.newlyUnlockedPet = nil
                    selectedTab = .pets
                } onDismiss: {
                    state.newlyUnlockedPet = nil
                }
            }
        }
    }
}

struct PetUnlockOverlay: View {
    let pet: PetDef
    let onViewPets: () -> Void
    let onDismiss: () -> Void
    @State private var appear = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 16) {
                Text("Congratulations!")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appLavender)
                    .padding(.top, 4)

                ZStack {
                    Circle()
                        .fill(pet.accent.opacity(0.25))
                        .frame(width: 180, height: 180)
                        .blur(radius: 12)
                    Circle()
                        .stroke(pet.accent.opacity(0.65), lineWidth: 2)
                        .frame(width: 170, height: 170)
                    Image(pet.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .scaleEffect(appear ? 1 : 0.6)
                }

                VStack(spacing: 5) {
                    Text(pet.name)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(pet.quality)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(pet.accent)
                    Text(pet.bio)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                }

                Text("Unlocked: \(pet.requirement)")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.65))
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    Button(action: onDismiss) {
                        Text("Later")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Button(action: onViewPets) {
                        Text("Meet my pets")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appBackground)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.appLavender)
                            )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 4)
            }
            .padding(24)
            .frame(maxWidth: 340)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color.appSurface)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .stroke(pet.accent.opacity(0.35), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 24)
            .scaleEffect(appear ? 1 : 0.9)
            .opacity(appear ? 1 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) { appear = true }
            }
        }
    }
}

#Preview {
    ContentView()
}
