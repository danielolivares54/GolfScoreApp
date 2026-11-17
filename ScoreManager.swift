import Foundation

class ScoreManager {
    static let shared = ScoreManager()

    private var scores: [String: [Int: GolfScoreRecord]] = [:]  // [Player: [Hole: Record]]
    private let fileName = "golf_scores.json"
    private let appGroupId = "group.comDOG.Caddy-Score"

    private var sharedContainerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupId)
    }

    // MARK: - Guardar un puntaje

    func saveScore(record: GolfScoreRecord) -> Bool {
        if scores[record.player] == nil {
            scores[record.player] = [:]
        }
        scores[record.player]?[record.hole] = record
        saveToDisk()
        return true
    }

    // MARK: - Quitar un puntaje (Deshacer de un hoyo capturado por voz que estaba vacío)

    func removeScore(player: String, hole: Int) {
        guard scores[player]?[hole] != nil else { return }
        scores[player]?[hole] = nil
        saveToDisk()
    }

    // MARK: - Editar un puntaje existente

    func editScore(player: String, hole: Int, newStrokes: Int, newPutts: Int, newPenalties: Int, newSpecialMark: SpecialMark) -> Bool {
        guard var existing = scores[player]?[hole] else { return false }

        let editEntry = EditHistoryEntry(
            previousStrokes: existing.strokes,
            previousPutts: existing.putts,
            previousPenalties: existing.penalties,
            timestamp: Date()
        )
        existing.editHistory.append(editEntry)

        existing.strokes = newStrokes
        existing.putts = newPutts
        existing.penalties = newPenalties
        existing.specialMark = newSpecialMark
        existing.isEdited = true

        scores[player]?[hole] = existing
        saveToDisk()
        return true
    }

    // MARK: - Obtener un puntaje específico

    func getScore(player: String, hole: Int) -> GolfScoreRecord? {
        return scores[player]?[hole]
    }

    // MARK: - Todos los records aplanados (para sync con MatchManager)

    func allRecords() -> [GolfScoreRecord] {
        var out: [GolfScoreRecord] = []
        for (_, holes) in scores {
            for (_, record) in holes {
                out.append(record)
            }
        }
        return out
    }

    // MARK: - Obtener todos los puntajes de un jugador

    // MARK: - Calcular totales por jugador

    // MARK: - Contar marcas especiales por hoyo

    // MARK: - Exportar todos los datos a JSON

    // MARK: - Guardar en disco

    private func saveToDisk() {
        guard let documentsURL = sharedContainerURL ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let fileURL = documentsURL.appendingPathComponent(fileName)

        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = .prettyPrinted
            let data = try encoder.encode(scores)
            try data.write(to: fileURL)
            print("✅ Puntajes guardados en: \(fileURL)")
        } catch {
            print("❌ Error guardando puntajes: \(error)")
        }
    }

    // MARK: - Cargar desde disco

    func loadFromDisk() {
        guard let documentsURL = sharedContainerURL ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let fileURL = documentsURL.appendingPathComponent(fileName)

        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }

        do {
            let data = try Data(contentsOf: fileURL)
            scores = try JSONDecoder().decode([String: [Int: GolfScoreRecord]].self, from: data)
            print("✅ Puntajes cargados desde disco")
        } catch {
            print("❌ Error cargando puntajes: \(error)")
        }
    }

    // MARK: - Cerrar ronda: borra todo lo persistido (único punto que borra datos)

    func clearAll() {
        scores.removeAll()
        saveToDisk()
    }
}
