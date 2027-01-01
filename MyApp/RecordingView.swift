import SwiftUI
import AVFoundation

struct RecordingView: View {
    @EnvironmentObject private var state: AppState
    @Binding var selectedTab: AppTab

    @State private var format: MemoryFormat = .text
    @State private var mediaFormatDetail: MemoryFormatDetail = .photo
    @State private var audioFormatDetail: MemoryFormatDetail = .voiceNote
    @State private var title: String = ""
    @State private var date: Date = Date()
    @State private var location: String = ""
    @State private var note: String = ""
    @State private var mediaData: Data? = nil
    @State private var mediaIsVideo: Bool = false
    @State private var audioData: Data? = nil
    @State private var selectedGlobeStyleID: String = GlobeStyle.all[0].id
    @State private var feeling: Feeling? = nil
    @State private var showMediaPicker = false
    @State private var showSavedAlert = false
    @State private var showFeelingHint = false
    @State private var showContentHint = false

    private var currentFormatDetail: MemoryFormatDetail {
        switch format {
        case .text: return .textEntry
        case .media: return mediaFormatDetail
        case .audio: return audioFormatDetail
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                ScreenHeader(eyebrow: "ADD YOUR MEMORY", title: "Record",
                             subtitle: "Everything is worth recording.")

                formatPicker
                detailsCard
                globePicker
                feelingPicker   // Always immediately before the Save Memory button
                saveButton
                hintCard
                Spacer(minLength: 110)
            }
            .padding(.horizontal, 20)
        }
        .appScreen()
        .sheet(isPresented: $showMediaPicker) {
            MediaPicker { data, isVideo in
                mediaData = data
                mediaIsVideo = isVideo
                mediaFormatDetail = isVideo ? .video : .photo
            }
        }
        .alert("Memory saved", isPresented: $showSavedAlert) {
            Button("View my globes") { selectedTab = .globes }
            Button("Keep recording", role: .cancel) { }
        } message: {
            Text("Your globe has been added to your galaxy.")
        }
    }

    // MARK: Text / Media / Audio (prototype choice)

    private var formatPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose a format")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)

            VStack(spacing: 10) {
                ForEach(MemoryFormat.allCases) { item in
                    let isSelected = format == item
                    Button {
                        format = item
                        showContentHint = false
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(isSelected ? Color.appLavender : Color.appSurface2.opacity(0.75))
                                    .frame(width: 42, height: 42)
                                Image(systemName: item.icon)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(isSelected ? Color.appBackground : Color.appLavender)
                            }
                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.rawValue)
                                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text(item.tagline)
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.62))
                            }
                            Spacer()
                            ZStack {
                                Circle()
                                    .stroke(isSelected ? Color.appLavender : Color.white.opacity(0.25), lineWidth: 1.5)
                                    .frame(width: 20, height: 20)
                                if isSelected {
                                    Circle().fill(Color.appLavender).frame(width: 11, height: 11)
                                }
                            }
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.appSurface.opacity(0.92))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(isSelected ? Color.appLavender.opacity(0.7) : Color.white.opacity(0.06), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Title, date, location, content

    private var detailsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            FieldLabel("Title")
            TextField("Give this memory a title", text: $title)
                .font(.system(size: 16, weight: .regular, design: .rounded))
                .foregroundStyle(.white)
                .padding(13)
                .background(inputBackground)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel("Date")
                    DatePicker("", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .colorScheme(.dark)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(inputBackground)
                }
                VStack(alignment: .leading, spacing: 6) {
                    FieldLabel("Location (optional)")
                    TextField("e.g. Hokkaido", text: $location)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 11)
                        .background(inputBackground)
                }
            }

            Divider().background(Color.white.opacity(0.1))

            switch format {
            case .text:
                VStack(alignment: .leading, spacing: 8) {
                    FieldLabel("Write down your thoughts")
                    ZStack(alignment: .topLeading) {
                        if note.isEmpty {
                            Text("What's worth remembering today?")
                                .font(.system(size: 14, weight: .regular, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.28))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                        }
                        TextEditor(text: $note)
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .foregroundStyle(.white)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 130)
                            .padding(8)
                    }
                    .background(inputBackground)
                    if showContentHint && note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HintText(text: "Write a few words, or choose another format.")
                    }
                }

            case .media:
                VStack(alignment: .leading, spacing: 10) {
                    FieldLabel("Preserve your photos and videos")
                    HStack(spacing: 8) {
                        ForEach([MemoryFormatDetail.photo, .video], id: \.self) { item in
                            Button {
                                mediaFormatDetail = item
                            } label: {
                                Text(item.rawValue)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(mediaFormatDetail == item ? Color.appBackground : Color.white.opacity(0.8))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(mediaFormatDetail == item ? Color.appLavender : Color.appSurface2.opacity(0.8)))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if let data = mediaData {
                        ZStack(alignment: .topTrailing) {
                            if mediaIsVideo {
                                VideoPreview(data: data)
                                    .frame(height: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            } else if let img = UIImage(data: data) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 180)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            Button {
                                mediaData = nil
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(.white)
                                    .padding(8)
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        Button {
                            showMediaPicker = true
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle.angled")
                                    .font(.system(size: 28))
                                    .foregroundStyle(Color.appLavender)
                                Text("Choose a photo or video")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                                Text("From your library")
                                    .font(.system(size: 12, weight: .regular, design: .rounded))
                                    .foregroundStyle(Color.white.opacity(0.55))
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 130)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.appBackground.opacity(0.75))
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.09)))
                            )
                        }
                        .buttonStyle(.plain)
                    }

                    TextField("Add a caption (optional)", text: $note)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(inputBackground)

                    if showContentHint && mediaData == nil {
                        HintText(text: "Choose a photo or video first.")
                    }
                }

            case .audio:
                VStack(alignment: .leading, spacing: 10) {
                    AudioRecorderView(audioData: $audioData, formatDetail: $audioFormatDetail)
                    TextField("Add a note (optional)", text: $note)
                        .font(.system(size: 14, weight: .regular, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(12)
                        .background(inputBackground)
                    if showContentHint && audioData == nil {
                        HintText(text: "Record or choose an audio clip first.")
                    }
                }
            }
        }
        .appCard()
    }

    // MARK: Choose the globe

    private var globePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose your globe")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text("This is the globe that will appear in your galaxy.")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.6))

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(GlobeStyle.all) { style in
                        let selected = selectedGlobeStyleID == style.id
                        Button {
                            selectedGlobeStyleID = style.id
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle()
                                        .stroke(selected ? style.accent : Color.white.opacity(0.12), lineWidth: selected ? 2.5 : 1)
                                        .frame(width: 76, height: 76)
                                        .shadow(color: selected ? style.accent.opacity(0.5) : .clear, radius: 8)
                                    Image(style.imageName)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 62, height: 62)
                                }
                                Text(style.name)
                                    .font(.system(size: 12, weight: selected ? .semibold : .medium, design: .rounded))
                                    .foregroundStyle(selected ? .white : Color.white.opacity(0.6))
                            }
                            .frame(width: 84)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .appCard(padding: 14)
    }

    // MARK: How are you feeling? — before Save Memory

    private var feelingPicker: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("How are you feeling?")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("Required")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(feeling == nil ? Color.appGold : Color.appLavender)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 8)], spacing: 8) {
                ForEach(Feeling.allCases) { item in
                    let selected = feeling == item
                    Button {
                        feeling = item
                        showFeelingHint = false
                    } label: {
                        HStack(spacing: 6) {
                            Text(item.emoji)
                            Text(item.rawValue)
                                .font(.system(size: 13, weight: selected ? .semibold : .medium, design: .rounded))
                        }
                        .foregroundStyle(selected ? Color.appBackground : Color.white.opacity(0.85))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(
                            Capsule()
                                .fill(selected ? Color.appLavender : Color.appSurface2.opacity(0.85))
                        )
                        .overlay(Capsule().stroke(selected ? item.tint : Color.white.opacity(0.08), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }

            if showFeelingHint && feeling == nil {
                HintText(text: "Choose how you're feeling before saving your memory.")
            }
        }
        .appCard(padding: 14)
    }

    private var saveButton: some View {
        Button(action: saveMemory) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                Text("Save Memory")
            }
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.appBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.appLavender)
                    .shadow(color: Color.appBright.opacity(0.35), radius: 12, y: 4)
            )
        }
        .buttonStyle(.plain)
    }

    private var hintCard: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "pawprint.fill")
                .foregroundStyle(Color.appLavender)
                .padding(.top, 2)
            Text("Every globe you create can unlock one of your 10 pets. Check the Unlock Guide on My Pets to see each mission.")
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.appLavender.opacity(0.08)))
    }

    private var inputBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Color.appBackground.opacity(0.75))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func saveMemory() {
        guard let chosenFeeling = feeling else {
            showFeelingHint = true
            return
        }
        let trimmedNote = note.trimmingCharacters(in: .whitespacesAndNewlines)
        switch format {
        case .text:
            if trimmedNote.isEmpty { showContentHint = true; return }
        case .media:
            if mediaData == nil { showContentHint = true; return }
        case .audio:
            if audioData == nil { showContentHint = true; return }
        }

        let globe = MemoryGlobe(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? defaultTitle() : title,
            date: date,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            formatDetail: currentFormatDetail,
            feeling: chosenFeeling,
            globeStyleID: selectedGlobeStyleID,
            note: trimmedNote,
            mediaData: format == .media ? mediaData : nil,
            mediaIsVideo: format == .media ? mediaIsVideo : false,
            audioData: format == .audio ? audioData : nil
        )
        state.addGlobe(globe)

        // Reset form
        title = ""
        location = ""
        note = ""
        mediaData = nil
        audioData = nil
        feeling = nil
        showContentHint = false
        showFeelingHint = false

        if state.newlyUnlockedPet == nil {
            showSavedAlert = true
        }
    }

    private func defaultTitle() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return "Memory — \(f.string(from: date))"
    }
}

private struct FieldLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.white.opacity(0.75))
    }
}

private struct HintText: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(Color.pink.opacity(0.9))
    }
}

// MARK: - Video preview

private struct VideoPreview: View {
    let data: Data
    @State private var player: AVPlayer? = nil

    var body: some View {
        ZStack {
            Color.black
            if let player {
                PlayerView(player: player)
                    .onAppear { player.play() }
            }
        }
        .onAppear {
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("preview-\(UUID().uuidString).mov")
            try? data.write(to: url)
            player = AVPlayer(url: url)
        }
    }
}

private struct PlayerView: UIViewRepresentable {
    let player: AVPlayer
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.addSublayer(layer)
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {
        uiView.layer.sublayers?.first { $0 is AVPlayerLayer }?.frame = uiView.bounds
    }
}

#Preview {
    RecordingView(selectedTab: .constant(.record))
        .environmentObject(AppState())
}
