import SwiftUI
import AVFoundation

struct GlobesView: View {
    @EnvironmentObject private var state: AppState
    @Binding var selectedTab: AppTab

    @State private var formatFilter: MemoryFormat? = nil   // nil = All
    @State private var sort: GlobeSort = .newest
    @State private var activeGlobeID: UUID? = nil
    @State private var detailGlobe: MemoryGlobe? = nil
    @State private var spinAngle: Double = 0
    @State private var dragBaseAngle: Double = 0

    private var sortedGlobes: [MemoryGlobe] {
        let filtered = state.globes.filter { formatFilter == nil || $0.format == formatFilter }
        switch sort {
        case .newest: return filtered.sorted { $0.date > $1.date }
        case .oldest: return filtered.sorted { $0.date < $1.date }
        case .mostReviewed: return filtered.sorted { $0.reviewCount != $1.reviewCount ? $0.reviewCount > $1.reviewCount : $0.date > $1.date }
        }
    }

    private var focusedID: UUID? {
        if let active = activeGlobeID, sortedGlobes.contains(where: { $0.id == active }) { return active }
        return sortedGlobes.first?.id
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                ScreenHeader(eyebrow: "YOUR GALAXY", title: "My Globes",
                             subtitle: "Every globe here is a memory you created. Spin the galaxy to explore.")

                formatFilters
                sortRow
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)

            if state.globes.isEmpty {
                emptyGalaxy
            } else if sortedGlobes.isEmpty {
                emptyFilter
            } else {
                galaxyCanvas
            }
        }
        .appScreen()
        .sheet(item: $detailGlobe) { globe in
            GlobeDetailView(globe: globe) {
                state.markRevisited(globe.id)
                // refresh the bound globe in the sheet
                if let updated = state.globes.first(where: { $0.id == globe.id }) {
                    detailGlobe = updated
                }
            } onDelete: {
                state.deleteGlobe(globe.id)
                detailGlobe = nil
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color.appBackground)
        }
        .onChange(of: state.selectedGlobeID) { _, new in
            guard let new, let g = state.globes.first(where: { $0.id == new }) else { return }
            activeGlobeID = new
            state.markExplored(new)
            detailGlobe = g
        }
        .onChange(of: sort) { _, _ in
            // A gentle spin when switching the timing/order of globes (never on empty results)
            guard !sortedGlobes.isEmpty else { return }
            withAnimation(.easeInOut(duration: 1.1)) {
                spinAngle += 42
                dragBaseAngle = spinAngle
            }
        }
    }

    // MARK: Prototype format filters: All, Text, Media, Audio

    private var formatFilters: some View {
        HStack(spacing: 8) {
            ForEach([nil] + MemoryFormat.allCases.map { Optional($0) }, id: \.self) { item in
                let label = item?.rawValue ?? "All"
                let icon = item?.icon ?? "square.grid.2x2.fill"
                let selected = formatFilter == item
                Button {
                    formatFilter = item
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: icon).font(.system(size: 11, weight: .semibold))
                        Text(label).font(.system(size: 13, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(selected ? Color.appBackground : Color.white.opacity(0.85))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(selected ? Color.appLavender : Color.appSurface))
                    .overlay(Capsule().stroke(Color.white.opacity(selected ? 0 : 0.1), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Prototype sort filters: Newest First, Oldest First, Most Reviewed

    private var sortRow: some View {
        HStack(spacing: 8) {
            ForEach(GlobeSort.allCases) { option in
                let selected = sort == option
                Button {
                    sort = option
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: option.icon).font(.system(size: 10, weight: .semibold))
                        Text(option.rawValue).font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(selected ? Color.appLavender : Color.white.opacity(0.6))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        Capsule().fill(selected ? Color.appLavender.opacity(0.16) : Color.clear)
                    )
                    .overlay(Capsule().stroke(selected ? Color.appLavender.opacity(0.35) : Color.white.opacity(0.1), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    // MARK: Empty states

    private var emptyGalaxy: some View {
        VStack(spacing: 16) {
            Spacer()
            ZStack {
                Circle().stroke(Color.appLavender.opacity(0.2), lineWidth: 1).frame(width: 200, height: 200)
                Circle().stroke(Color.appBright.opacity(0.12), lineWidth: 1).frame(width: 260, height: 260)
                Circle().fill(Color.appBright.opacity(0.12)).frame(width: 150, height: 150).blur(radius: 25)
                Image(systemName: "sparkles")
                    .font(.system(size: 42))
                    .foregroundStyle(Color.appLavender)
            }
            Text("Your galaxy is waiting")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Globes appear here only when you create them. Add a text, media, or audio memory to light up your first globe.")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.68))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 34)
            Button {
                selectedTab = .record
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                    Text("Add your first memory")
                }
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.appBackground)
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .background(Capsule().fill(Color.appLavender))
            }
            .buttonStyle(.plain)
            Spacer()
            Spacer(minLength: 60)
        }
    }

    private var emptyFilter: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "moon.stars")
                .font(.system(size: 38))
                .foregroundStyle(Color.appLavender.opacity(0.6))
            Text("No \(formatFilter?.rawValue.lowercased() ?? "") globes yet")
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text("Try another filter, or record a new memory in this format.")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer()
            Spacer(minLength: 60)
        }
    }

    // MARK: Interactive galaxy

    private var galaxyCanvas: some View {
        GeometryReader { geo in
            let globes = sortedGlobes
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let positions = galaxyPositions(count: globes.count, center: center, size: geo.size)

            ZStack {
                // faint orbit rings
                ForEach([0.32, 0.58, 0.84], id: \.self) { scale in
                    Ellipse()
                        .stroke(Color.appLavender.opacity(0.1), lineWidth: 1)
                        .frame(width: geo.size.width * scale, height: geo.size.height * scale * 0.85)
                        .position(center)
                }

                // glowing core
                RadialGradient(colors: [Color.appBright.opacity(0.22), Color.appPurple.opacity(0.08), Color.clear],
                               center: .center, startRadius: 5, endRadius: min(geo.size.width, geo.size.height) * 0.45)
                    .frame(width: min(geo.size.width, geo.size.height), height: min(geo.size.width, geo.size.height))
                    .position(center)

                // interconnected constellation lines
                ForEach(Array(positions.indices), id: \.self) { i in
                    let next = (i + 1) % positions.count
                    if positions.count > 1 {
                        Path { path in
                            path.move(to: positions[i])
                            path.addLine(to: positions[next])
                        }
                        .stroke(
                            LinearGradient(colors: [Color.appGlow.opacity(0.35), Color.appLavender.opacity(0.15)], startPoint: .top, endPoint: .bottom),
                            lineWidth: 1.2
                        )
                    }
                }

                // globe nodes
                ForEach(Array(globes.indices), id: \.self) { i in
                    let globe = globes[i]
                    GalaxyGlobeNode(
                        globe: globe,
                        isFocused: focusedID == globe.id,
                        position: positions[i]
                    )
                    .onTapGesture {
                        activeGlobeID = globe.id
                        state.markExplored(globe.id)
                        detailGlobe = globe
                    }
                }
            }
            .rotationEffect(.degrees(spinAngle))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        spinAngle = dragBaseAngle + Double(value.translation.width * 0.35)
                    }
                    .onEnded { value in
                        dragBaseAngle = spinAngle
                        let inertia = Double((value.predictedEndTranslation.width - value.translation.width) * 0.12)
                        withAnimation(.easeOut(duration: 1.2)) {
                            spinAngle += inertia
                        }
                    }
            )
        }
        .overlay(alignment: .bottom) {
            VStack(spacing: 6) {
                Text("\(sortedGlobes.count) globe\(sortedGlobes.count == 1 ? "" : "s") in your galaxy")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appLavender)
                Text("Drag anywhere to spin the whole galaxy  •  Tap a globe to revisit")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
            }
            .padding(.bottom, 108)
        }
    }

    /// Arrange globes on golden-angle spiral orbits so they stay interconnected and never overlap.
    private func galaxyPositions(count: Int, center: CGPoint, size: CGSize) -> [CGPoint] {
        let maxRx = size.width * 0.37
        let maxRy = size.height * 0.36
        return (0..<count).map { i in
            let t = Double(i) / Double(max(count, 1))
            let radiusFactor = 0.24 + 0.76 * sqrt(t)
            let angle = Double(i) * 2.39996323 + 0.4  // golden angle
            return CGPoint(
                x: center.x + cos(angle) * maxRx * radiusFactor,
                y: center.y + sin(angle) * maxRy * radiusFactor
            )
        }
    }
}

private struct GalaxyGlobeNode: View {
    let globe: MemoryGlobe
    let isFocused: Bool
    let position: CGPoint

    @State private var pulse = false

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                if isFocused {
                    Circle()
                        .stroke(
                            AngularGradient(colors: [globe.globeStyle.accent.opacity(0.2), globe.globeStyle.accent, Color.white.opacity(0.8), globe.globeStyle.accent.opacity(0.2)], center: .center),
                            lineWidth: 2.5
                        )
                        .frame(width: 64, height: 64)
                        .scaleEffect(pulse ? 1.14 : 0.98)
                        .opacity(pulse ? 1 : 0.55)
                        .blur(radius: 0.4)
                }
                Circle()
                    .fill(globe.globeStyle.accent.opacity(isFocused ? 0.3 : 0.14))
                    .frame(width: 58, height: 58)
                    .blur(radius: 6)
                Image(globe.globeStyle.imageName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: isFocused ? 54 : 44, height: isFocused ? 54 : 44)
                    .shadow(color: globe.globeStyle.accent.opacity(0.5), radius: isFocused ? 12 : 6)
            }
            .frame(width: 70, height: 70)

            Text(globe.title)
                .font(.system(size: 10, weight: isFocused ? .semibold : .medium, design: .rounded))
                .foregroundStyle(isFocused ? .white : Color.white.opacity(0.72))
                .lineLimit(1)
                .frame(maxWidth: 86)
                .minimumScaleFactor(0.75)

            if globe.reviewCount > 0 {
                Label("\(globe.reviewCount)", systemImage: "eye.fill")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color.appLavender)
            }
        }
        .position(position)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { pulse = true }
        }
    }
}

// MARK: - Globe detail pop-up

private struct GlobeDetailView: View {
    let globe: MemoryGlobe
    let onRevisit: () -> Void
    let onDelete: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var rotation: Double = 0
    @State private var pulse = false
    @State private var showDeleteConfirm = false
    @State private var isRevisited = false

    private var dateString: String {
        let f = DateFormatter()
        f.dateStyle = .long
        return f.string(from: globe.date)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)

                ZStack {
                    Circle()
                        .stroke(AngularGradient(colors: [globe.globeStyle.accent.opacity(0.15), globe.globeStyle.accent, .white, globe.globeStyle.accent.opacity(0.15)], center: .center),
                                lineWidth: 3)
                        .frame(width: 250, height: 250)
                        .scaleEffect(pulse ? 1.06 : 0.96)
                        .opacity(pulse ? 1 : 0.55)
                        .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: pulse)

                    Circle().fill(globe.globeStyle.accent.opacity(0.18)).frame(width: 210, height: 210).blur(radius: 18)

                    Image(globe.globeStyle.imageName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .rotation3DEffect(.degrees(rotation), axis: (x: 0, y: 1, z: 0))
                        .gesture(
                            DragGesture()
                                .onEnded { value in
                                    withAnimation(.easeOut(duration: 0.8)) {
                                        rotation += Double(value.translation.width * 0.6)
                                    }
                                }
                        )
                }
                .frame(height: 260)

                Text("Drag the globe to spin it")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))

                VStack(alignment: .leading, spacing: 10) {
                    Text(globe.title)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    HStack(spacing: 8) {
                        Label(globe.date == Calendar.current.startOfDay(for: Date()) ? "Today" : dateString, systemImage: "calendar")
                        if !globe.location.isEmpty {
                            Label(globe.location, systemImage: "mappin.and.ellipse")
                        }
                    }
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appLavender)

                    HStack(spacing: 8) {
                        Tag(icon: globe.format.icon, text: globe.formatDetail.rawValue, color: Color.appLavender)
                        Tag(icon: "face.smiling", text: "\(globe.feeling.emoji) \(globe.feeling.rawValue)", color: globe.feeling.tint)
                        Tag(icon: "eye.fill", text: "\(globe.reviewCount) revisit\(globe.reviewCount == 1 ? "" : "s")", color: Color.appGold)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 22)

                if isRevisited {
                    // Memory details are revealed only after the user revisits
                    VStack(alignment: .leading, spacing: 10) {
                        if let data = globe.mediaData {
                            if globe.mediaIsVideo {
                                GlobeVideoPlayer(data: data)
                                    .frame(height: 210)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            } else if let img = UIImage(data: data) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 210)
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                        if let audio = globe.audioData {
                            GlobeAudioPlayer(data: audio)
                        }
                        if !globe.note.isEmpty {
                            Text(globe.note)
                                .font(.system(size: 15, weight: .regular, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.85))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Text(globe.lastReviewedDate == nil ? "Revisited just now" : "Last revisited \(globe.lastReviewedDate!.formatted(date: .abbreviated, time: .shortened))")
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                    .padding(.horizontal, 22)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: "lock.circle")
                            .font(.system(size: 26))
                            .foregroundStyle(Color.appLavender.opacity(0.75))
                        Text("Revisit this globe to reveal your memory.")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .padding(.horizontal, 22)
                }

                HStack(spacing: 12) {
                    Button {
                        onRevisit()
                        withAnimation(.easeInOut(duration: 0.25)) { isRevisited = true }
                    } label: {
                        HStack(spacing: 7) {
                            Image(systemName: isRevisited ? "eye.fill" : "eye")
                            Text(isRevisited ? "Revisited" : "Revisit this memory")
                        }
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(isRevisited ? Color.white : Color.appBackground)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(
                            Capsule().fill(isRevisited ? Color.appSurface2 : Color.appLavender)
                        )
                        .overlay(Capsule().stroke(Color.appLavender.opacity(isRevisited ? 0.7 : 0), lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    Button { showDeleteConfirm = true } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color.white.opacity(0.6))
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Color.appSurface))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 40)
            }
        }
        .onAppear { pulse = true }
        .alert("Delete this globe?", isPresented: $showDeleteConfirm) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This memory will be removed from your galaxy.")
        }
    }
}

private struct Tag: View {
    let icon: String
    let text: String
    let color: Color
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(text).font(.system(size: 11, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 9)
        .padding(.vertical, 6)
        .background(Capsule().fill(color.opacity(0.14)))
    }
}

private struct GlobeAudioPlayer: View {
    let data: Data
    @State private var player: AVAudioPlayer? = nil
    @State private var playing = false
    @State private var progress: Double = 0
    @State private var timer: Timer? = nil

    var body: some View {
        HStack(spacing: 12) {
            Button {
                if let player, player.isPlaying {
                    player.stop()
                    playing = false
                } else {
                    do {
                        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
                        try AVAudioSession.sharedInstance().setActive(true)
                        player = try AVAudioPlayer(data: data)
                        player?.play()
                        playing = true
                        timer?.invalidate()
                        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                            progress = player?.currentTime ?? 0
                        }
                    } catch { playing = false }
                }
            } label: {
                ZStack {
                    Circle().fill(Color.appLavender).frame(width: 42, height: 42)
                    Image(systemName: playing ? "pause.fill" : "play.fill")
                        .foregroundStyle(Color.appBackground)
                }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text("Audio memory")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                ProgressView(value: progress, total: max(player?.duration ?? 1, 1))
                    .tint(Color.appLavender)
            }
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.appSurface))
        .onDisappear { timer?.invalidate(); player?.stop() }
    }
}

private struct GlobeVideoPlayer: View {
    let data: Data
    @State private var player: AVPlayer? = nil

    var body: some View {
        ZStack {
            Color.black
            if let player {
                GlobeVideoLayer(player: player).onAppear { player.play() }
            }
        }
        .onAppear {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("globe-video-\(UUID().uuidString).mov")
            try? data.write(to: url)
            player = AVPlayer(url: url)
        }
    }
}

private struct GlobeVideoLayer: UIViewRepresentable {
    let player: AVPlayer
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        layer.frame = v.bounds
        v.layer.addSublayer(layer)
        return v
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        uiView.layer.sublayers?.first { $0 is AVPlayerLayer }?.frame = uiView.bounds
    }
}

#Preview {
    GlobesView(selectedTab: .constant(.globes))
        .environmentObject(AppState())
}
