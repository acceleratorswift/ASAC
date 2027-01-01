import SwiftUI

// MARK: - Memory formats (prototype: Text, Media, Audio)

enum MemoryFormat: String, Codable, CaseIterable, Identifiable {
    case text = "Text"
    case media = "Media"
    case audio = "Audio"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .text: return "doc.text.fill"
        case .media: return "photo.on.rectangle.angled"
        case .audio: return "mic.fill"
        }
    }
    var tagline: String {
        switch self {
        case .text: return "Write down your thoughts"
        case .media: return "Preserve your photos and videos"
        case .audio: return "Record a voice or sound"
        }
    }
}

enum MemoryFormatDetail: String, Codable, CaseIterable, Identifiable {
    case textEntry = "Text Entry"
    case photo = "Photo"
    case video = "Video"
    case voiceNote = "Voice Note"
    case soundClip = "Sound Clip"

    var id: String { rawValue }
    var format: MemoryFormat {
        switch self {
        case .textEntry: return .text
        case .photo, .video: return .media
        case .voiceNote, .soundClip: return .audio
        }
    }
}

// MARK: - Feelings

enum Feeling: String, Codable, CaseIterable, Identifiable {
    case happy = "Happy"
    case calm = "Calm"
    case grateful = "Grateful"
    case excited = "Excited"
    case reflective = "Reflective"
    case hopeful = "Hopeful"
    case tired = "Tired"
    case sad = "Sad"

    var id: String { rawValue }
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .calm: return "😌"
        case .grateful: return "🥰"
        case .excited: return "🤩"
        case .reflective: return "🤔"
        case .hopeful: return "🌱"
        case .tired: return "😴"
        case .sad: return "😢"
        }
    }
    var tint: Color {
        switch self {
        case .happy, .excited: return Color(red: 255/255, green: 211/255, blue: 128/255)
        case .calm, .hopeful: return Color(red: 152/255, green: 226/255, blue: 200/255)
        case .grateful: return Color(red: 244/255, green: 180/255, blue: 212/255)
        case .reflective: return Color(red: 184/255, green: 167/255, blue: 232/255)
        case .tired: return Color(red: 168/255, green: 178/255, blue: 220/255)
        case .sad: return Color(red: 140/255, green: 184/255, blue: 240/255)
        }
    }
}

// MARK: - Globe styles the user can pick in Recording

struct GlobeStyle: Identifiable, Equatable {
    let id: String
    let name: String
    let imageName: String
    let accent: Color
    let vibe: String

    static let all: [GlobeStyle] = [
        GlobeStyle(id: "aurora", name: "Aurora", imageName: "Globe1", accent: Color(red: 168/255, green: 132/255, blue: 249/255), vibe: "Soft violet swirls"),
        GlobeStyle(id: "ocean", name: "Ocean", imageName: "Globe2", accent: Color(red: 96/255, green: 178/255, blue: 245/255), vibe: "Deep blue currents"),
        GlobeStyle(id: "nebula", name: "Nebula", imageName: "Globe3", accent: Color(red: 232/255, green: 150/255, blue: 216/255), vibe: "Rosy stardust"),
        GlobeStyle(id: "comet", name: "Comet", imageName: "Globe4", accent: Color(red: 255/255, green: 208/255, blue: 148/255), vibe: "Warm golden glow"),
        GlobeStyle(id: "lunar", name: "Lunar", imageName: "Globe5", accent: Color(red: 152/255, green: 224/255, blue: 226/255), vibe: "Quiet moonlight")
    ]
}

// MARK: - User-created memory globe

struct MemoryGlobe: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var date: Date
    var location: String
    var formatDetail: MemoryFormatDetail
    var feeling: Feeling
    var globeStyleID: String
    var note: String
    var mediaData: Data?
    var mediaIsVideo: Bool
    var audioData: Data?
    var reviewCount: Int
    var lastReviewedDate: Date?

    var format: MemoryFormat { formatDetail.format }

    var globeStyle: GlobeStyle {
        GlobeStyle.all.first { $0.id == globeStyleID } ?? GlobeStyle.all[0]
    }

    init(
        id: UUID = UUID(),
        title: String,
        date: Date = Date(),
        location: String = "",
        formatDetail: MemoryFormatDetail,
        feeling: Feeling,
        globeStyleID: String,
        note: String = "",
        mediaData: Data? = nil,
        mediaIsVideo: Bool = false,
        audioData: Data? = nil,
        reviewCount: Int = 0,
        lastReviewedDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.location = location
        self.formatDetail = formatDetail
        self.feeling = feeling
        self.globeStyleID = globeStyleID
        self.note = note
        self.mediaData = mediaData
        self.mediaIsVideo = mediaIsVideo
        self.audioData = audioData
        self.reviewCount = reviewCount
        self.lastReviewedDate = lastReviewedDate
    }
}

// MARK: - Pet definitions (exact 10 from My Pets Pop-Up prototype)

struct PetDef: Identifiable, Equatable {
    let id: String
    let name: String
    let quality: String
    let requirement: String
    let imageName: String
    let silhouetteName: String
    let accent: Color
    let bio: String

    static let all: [PetDef] = [
        PetDef(id: "lumi", name: "Lumi", quality: "Hope",
               requirement: "Save your first globe",
               imageName: "Pet_Lumi", silhouetteName: "Sil_Lumi",
               accent: Color(red: 185/255, green: 167/255, blue: 232/255),
               bio: "A little spark of hope that appears the moment your first memory enters the galaxy."),
        PetDef(id: "nora", name: "Nora", quality: "Kindness",
               requirement: "Save 5 globes",
               imageName: "Pet_Nora", silhouetteName: "Sil_Nora",
               accent: Color(red: 244/255, green: 180/255, blue: 212/255),
               bio: "Gentle and warm, Nora collects the kindness tucked into your everyday moments."),
        PetDef(id: "orion", name: "Orion", quality: "Wisdom",
               requirement: "Revisit 10 old memories",
               imageName: "Pet_Orion", silhouetteName: "Sil_Orion",
               accent: Color(red: 152/255, green: 188/255, blue: 245/255),
               bio: "A star-gazer who grows wiser each time you return to an older memory."),
        PetDef(id: "nova", name: "Nova", quality: "Courage",
               requirement: "Create your first audio memory",
               imageName: "Pet_Nova", silhouetteName: "Sil_Nova",
               accent: Color(red: 255/255, green: 195/255, blue: 140/255),
               bio: "Bold and bright, Nova loves hearing your voice captured in sound."),
        PetDef(id: "sylph", name: "Sylph", quality: "Gratitude",
               requirement: "Save memories on 5 different days",
               imageName: "Pet_Sylph", silhouetteName: "Sil_Sylph",
               accent: Color(red: 165/255, green: 226/255, blue: 196/255),
               bio: "Light as a breeze, Sylph thrives on little moments remembered across the days."),
        PetDef(id: "zephyr", name: "Zephyr", quality: "Freedom",
               requirement: "Create your first media memory",
               imageName: "Pet_Zephyr", silhouetteName: "Sil_Zephyr",
               accent: Color(red: 140/255, green: 216/255, blue: 238/255),
               bio: "Free-spirited and curious, Zephyr lives inside your photos and videos."),
        PetDef(id: "kaida", name: "Kaida", quality: "Resilience",
               requirement: "Maintain a 7-day memory streak",
               imageName: "Pet_Kaida", silhouetteName: "Sil_Kaida",
               accent: Color(red: 232/255, green: 154/255, blue: 168/255),
               bio: "Steady and strong, Kaida walks beside you through a full week of remembering."),
        PetDef(id: "pippa", name: "Pippa", quality: "Love",
               requirement: "Save 15 globes",
               imageName: "Pet_Pippa", silhouetteName: "Sil_Pippa",
               accent: Color(red: 248/255, green: 176/255, blue: 196/255),
               bio: "Full of affection, Pippa gathers all the love you've bottled up in 15 globes."),
        PetDef(id: "mika", name: "Mika", quality: "Curiosity",
               requirement: "Explore 10 previously saved globes",
               imageName: "Pet_Mika", silhouetteName: "Sil_Mika",
               accent: Color(red: 206/255, green: 180/255, blue: 250/255),
               bio: "Endlessly inquisitive, Mika loves exploring the globes you've already made."),
        PetDef(id: "rexis", name: "Rexis", quality: "Creativity",
               requirement: "Create 5 globes using different memory formats",
               imageName: "Pet_Rexis", silhouetteName: "Sil_Rexis",
               accent: Color(red: 255/255, green: 214/255, blue: 146/255),
               bio: "A maker at heart, Rexis celebrates every way you choose to tell your story.")
    ]
}

// MARK: - Sort options (prototype: Newest First, Oldest First, Most Reviewed)

enum GlobeSort: String, Codable, CaseIterable, Identifiable {
    case newest = "Newest First"
    case oldest = "Oldest First"
    case mostReviewed = "Most Reviewed"

    var id: String { rawValue }
    var icon: String {
        switch self {
        case .newest: return "arrow.down"
        case .oldest: return "arrow.up"
        case .mostReviewed: return "eye.fill"
        }
    }
}
