import SwiftUI
import Combine
import PhotosUI
import AVFoundation

// MARK: - Photo / Video picker (Media format)

struct MediaPicker: UIViewControllerRepresentable {
    var onPick: (Data?, Bool) -> Void   // (data, isVideo)

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .any(of: [.images, .videos])
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let onPick: (Data?, Bool) -> Void
        init(onPick: @escaping (Data?, Bool) -> Void) { self.onPick = onPick }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let result = results.first else { return }
            let provider = result.itemProvider
            let isVideo = provider.hasItemConformingToTypeIdentifier(UTType.movie.identifier)
            let type = isVideo ? UTType.movie.identifier : UTType.image.identifier
            provider.loadDataRepresentation(forTypeIdentifier: type) { data, _ in
                DispatchQueue.main.async { self.onPick(data, isVideo) }
            }
        }
    }
}

// MARK: - Audio recorder (Audio format)

@MainActor
final class AudioRecorderModel: ObservableObject {
    @Published var isRecording = false
    @Published var elapsed: TimeInterval = 0
    @Published var levels: [CGFloat] = Array(repeating: 0.12, count: 28)
    @Published var recordedData: Data? = nil
    @Published var errorMessage: String? = nil

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var fileURL: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("memory-audio-\(UUID().uuidString).m4a")
    }
    private var currentURL: URL?

    var isPlaying: Bool { player?.isPlaying ?? false }

    func startRecording() {
        errorMessage = nil
        recordedData = nil
        let url = fileURL
        currentURL = url
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try AVAudioSession.sharedInstance().setActive(true)
            recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder?.isMeteringEnabled = true
            recorder?.record()
            isRecording = true
            elapsed = 0
            timer = Timer.scheduledTimer(withTimeInterval: 0.12, repeats: true) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self, self.isRecording else { return }
                    self.elapsed = self.recorder?.currentTime ?? 0
                    self.recorder?.updateMeters()
                    let avg = self.recorder?.averagePower(forChannel: 0) ?? -60
                    let norm = max(0.08, min(1, (avg + 60) / 45))
                    self.levels.append(CGFloat(norm))
                    if self.levels.count > 28 { self.levels.removeFirst() }
                }
            }
        } catch {
            errorMessage = "Microphone unavailable: \(error.localizedDescription)"
            isRecording = false
        }
    }

    func stopRecording() {
        recorder?.stop()
        timer?.invalidate()
        timer = nil
        isRecording = false
        if let url = currentURL, let data = try? Data(contentsOf: url) {
            recordedData = data
        }
        try? AVAudioSession.sharedInstance().setActive(false)
    }

    func togglePlayback() {
        guard let data = recordedData else { return }
        if let player, player.isPlaying {
            player.stop()
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(data: data)
            player?.play()
        } catch {
            errorMessage = "Couldn't play audio: \(error.localizedDescription)"
        }
    }

    func clear() {
        stopRecording()
        player?.stop()
        recordedData = nil
        elapsed = 0
        levels = Array(repeating: 0.12, count: 28)
        errorMessage = nil
    }

    deinit {
        timer?.invalidate()
        recorder?.stop()
        player?.stop()
    }
}

struct AudioRecorderView: View {
    @StateObject private var model = AudioRecorderModel()
    @Binding var audioData: Data?
    @Binding var formatDetail: MemoryFormatDetail
    @State private var showMediaPicker = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Record a voice or sound")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.85))

            HStack(spacing: 8) {
                ForEach([MemoryFormatDetail.voiceNote, .soundClip], id: \.self) { item in
                    Button {
                        formatDetail = item
                    } label: {
                        Text(item.rawValue)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(formatDetail == item ? Color.appBackground : Color.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(formatDetail == item ? Color.appLavender : Color.appSurface2.opacity(0.8)))
                    }
                    .buttonStyle(.plain)
                }
            }

            // Waveform
            HStack(alignment: .center, spacing: 3) {
                ForEach(Array(model.levels.enumerated()), id: \.offset) { _, level in
                    Capsule()
                        .fill(model.isRecording ? Color.appBright : Color.appLavender.opacity(0.55))
                        .frame(width: 5, height: max(8, level * 62))
                }
            }
            .frame(height: 68)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .animation(.linear(duration: 0.1), value: model.levels)

            HStack(spacing: 14) {
                Button {
                    if model.isRecording {
                        model.stopRecording()
                        audioData = model.recordedData
                    } else {
                        model.startRecording()
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(model.isRecording ? Color.red.opacity(0.9) : Color.appBright)
                            .frame(width: 58, height: 58)
                        Image(systemName: model.isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Color.appBackground)
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 4) {
                    Text(model.isRecording ? "Recording… tap to stop" : (model.recordedData != nil ? "Recording ready" : "Click the start button to start recording"))
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(timeString(model.elapsed))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appLavender)
                }

                Spacer()

                if model.recordedData != nil {
                    Button {
                        model.togglePlayback()
                    } label: {
                        Image(systemName: model.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Color.appLavender)
                    }
                    .buttonStyle(.plain)
                }
            }

            if let err = model.errorMessage {
                Text(err)
                    .font(.system(size: 12, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.pink)
            }

            // Allow importing an existing audio file as well
            Button {
                showMediaPicker = true
            } label: {
                Label("Choose an audio file instead", systemImage: "folder")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appLavender)
            }
            .buttonStyle(.plain)
            .sheet(isPresented: $showMediaPicker) {
                DocumentPicker { url in
                    if let data = try? Data(contentsOf: url) {
                        model.clear()
                        model.recordedData = data
                        audioData = data
                    }
                }
            }
        }
        .onChange(of: model.recordedData) { _, new in audioData = new }
        .onAppear {
            if let existing = audioData, model.recordedData == nil { model.recordedData = existing }
        }
    }

    private func timeString(_ t: TimeInterval) -> String {
        let m = Int(t) / 60
        let s = Int(t) % 60
        return String(format: "%02d:%02d", m, s)
    }
}

// MARK: - Simple document picker for audio files

struct DocumentPicker: UIViewControllerRepresentable {
    let onPick: (URL) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: true)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: (URL) -> Void
        init(onPick: @escaping (URL) -> Void) { self.onPick = onPick }
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if let url = urls.first { onPick(url) }
        }
    }
}
