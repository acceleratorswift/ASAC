import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var userName: String = "Alex"
    @Published var globes: [MemoryGlobe] = []
    @Published var unlockedPetIDs: Set<String> = []
    @Published var revisitedGlobeIDs: Set<UUID> = []
    @Published var exploredGlobeIDs: Set<UUID> = []
    @Published var newlyUnlockedPet: PetDef? = nil
    @Published var selectedGlobeID: UUID? = nil

    private let storageKey = "memory-galaxy-state-v1"

    init() {
        load()
    }

    // MARK: - Stats (nil / empty -> dashes in UI)

    var memoriesCount: Int { globes.count }
    var audioCount: Int { globes.filter { $0.format == .audio }.count }
    var mediaCount: Int { globes.filter { $0.format == .media }.count }
    var textCount: Int { globes.filter { $0.format == .text }.count }
    var petsCollectedCount: Int { unlockedPetIDs.count }

    var dayStreak: Int {
        let cal = Calendar.current
        let days = Set(globes.map { cal.startOfDay(for: $0.date) })
        guard !days.isEmpty else { return 0 }
        var cursor = cal.startOfDay(for: Date())
        if !days.contains(cursor) {
            guard let y = cal.date(byAdding: .day, value: -1, to: cursor), days.contains(y) else { return 0 }
            cursor = y
        }
        var streak = 0
        while days.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    var longestStreak: Int {
        let cal = Calendar.current
        let days = Array(Set(globes.map { cal.startOfDay(for: $0.date) })).sorted()
        guard !days.isEmpty else { return 0 }
        var best = 1, run = 1
        for i in 1..<days.count {
            if let next = cal.date(byAdding: .day, value: 1, to: days[i-1]), cal.isDate(next, inSameDayAs: days[i]) {
                run += 1
                best = max(best, run)
            } else {
                run = 1
            }
        }
        return best
    }

    var distinctDaysCount: Int {
        Set(globes.map { Calendar.current.startOfDay(for: $0.date) }).count
    }

    var distinctFormatDetailsCount: Int {
        Set(globes.map { $0.formatDetail.rawValue }).count
    }

    var mostReviewedGlobe: MemoryGlobe? {
        globes.filter { $0.reviewCount > 0 }.max { $0.reviewCount < $1.reviewCount }
    }

    var recentlyReviewedGlobe: MemoryGlobe? {
        globes.filter { $0.lastReviewedDate != nil }.sorted { ($0.lastReviewedDate ?? .distantPast) > ($1.lastReviewedDate ?? .distantPast) }.first
    }

    func isPetUnlocked(_ pet: PetDef) -> Bool { unlockedPetIDs.contains(pet.id) }

    /// Progress towards a pet's unlock requirement, for display in the pop-up.
    func petProgress(_ pet: PetDef) -> (current: Int, target: Int, isComplete: Bool) {
        switch pet.id {
        case "lumi":  return (min(globes.count, 1), 1, globes.count >= 1)
        case "nora":  return (min(globes.count, 5), 5, globes.count >= 5)
        case "orion": return (min(revisitedGlobeIDs.count, 10), 10, revisitedGlobeIDs.count >= 10)
        case "nova":  return (audioCount >= 1 ? 1 : 0, 1, audioCount >= 1)
        case "sylph": return (min(distinctDaysCount, 5), 5, distinctDaysCount >= 5)
        case "zephyr": return (mediaCount >= 1 ? 1 : 0, 1, mediaCount >= 1)
        case "kaida": return (min(longestStreak, 7), 7, longestStreak >= 7)
        case "pippa": return (min(globes.count, 15), 15, globes.count >= 15)
        case "mika":  return (min(exploredGlobeIDs.count, 10), 10, exploredGlobeIDs.count >= 10)
        case "rexis": return (min(distinctFormatDetailsCount, 5), 5, globes.count >= 5 && distinctFormatDetailsCount >= 5)
        default: return (0, 1, false)
        }
    }

    // MARK: - Actions

    func addGlobe(_ globe: MemoryGlobe) {
        globes.insert(globe, at: 0)
        evaluatePetUnlocks()
        save()
    }

    func deleteGlobe(_ id: UUID) {
        globes.removeAll { $0.id == id }
        revisitedGlobeIDs.remove(id)
        exploredGlobeIDs.remove(id)
        if selectedGlobeID == id { selectedGlobeID = globes.first?.id }
        save()
    }

    /// Opening a globe's detail counts as exploring it.
    func markExplored(_ id: UUID) {
        exploredGlobeIDs.insert(id)
        evaluatePetUnlocks()
        save()
    }

    /// Explicit "Revisit this memory" action inside globe detail.
    func markRevisited(_ id: UUID) {
        guard let idx = globes.firstIndex(where: { $0.id == id }) else { return }
        globes[idx].reviewCount += 1
        globes[idx].lastReviewedDate = Date()
        revisitedGlobeIDs.insert(id)
        evaluatePetUnlocks()
        save()
    }

    private func evaluatePetUnlocks() {
        var latest: PetDef? = nil
        for pet in PetDef.all where !unlockedPetIDs.contains(pet.id) {
            if petProgress(pet).isComplete {
                unlockedPetIDs.insert(pet.id)
                latest = pet
            }
        }
        if let latest { newlyUnlockedPet = latest }
    }

    // MARK: - Persistence

    private struct Snapshot: Codable {
        var userName: String
        var globes: [MemoryGlobe]
        var unlockedPetIDs: [String]
        var revisitedGlobeIDs: [UUID]
        var exploredGlobeIDs: [UUID]
    }

    private func save() {
        let snap = Snapshot(
            userName: userName,
            globes: globes,
            unlockedPetIDs: Array(unlockedPetIDs),
            revisitedGlobeIDs: Array(revisitedGlobeIDs),
            exploredGlobeIDs: Array(exploredGlobeIDs)
        )
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let snap = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        userName = snap.userName
        globes = snap.globes
        unlockedPetIDs = Set(snap.unlockedPetIDs)
        revisitedGlobeIDs = Set(snap.revisitedGlobeIDs)
        exploredGlobeIDs = Set(snap.exploredGlobeIDs)
    }

    func resetAll() {
        userName = "Alex"
        globes = []
        unlockedPetIDs = []
        revisitedGlobeIDs = []
        exploredGlobeIDs = []
        newlyUnlockedPet = nil
        selectedGlobeID = nil
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
}
