//
//  WatchShared.swift
//  Compartido por el iPhone y el Watch (mismo archivo en los dos targets).
//
//  El iPhone es el dueño del borrador del hoyo: transcribe, interpreta y aplica. El Watch solo graba, pinta
//  la tarjeta que recibe (`WatchCardDTO`) y manda órdenes (`WatchCommand`). Nada de lógica de golf aquí.
//

import Foundation

enum WatchKey {
    /// iPhone → Watch (applicationContext): la tarjeta propuesta y el hoyo en juego.
    static let card = "card"
    static let context = "context"
    /// iPhone → Watch: la respuesta a una pregunta ("cómo voy", "por qué").
    static let answer = "answer"
    /// Watch → iPhone (sendMessageData / transferFile metadata).
    static let command = "command"
    static let audioHole = "audioHole"
}

/// Lo que el Watch necesita para el inicio: hoyo en juego y par.
struct WatchContextDTO: Codable, Equatable {
    var hole: Int
    var par: Int
    var course: String
    var hasKey: Bool
    /// Distancia del hoyo desde el tee de salida. Sale del tee de salida que el usuario eligió en el Setup (tarjeta del campo); nil si no eligió.
    var teeDistance: Int? = nil
    /// El último hoyo ya anotado (con scores de todos); nil si aún no hay ninguno. El reloj lo muestra al dictar.
    var lastDone: Int? = nil
    /// El match está configurado en el iPhone (campo y al menos dos jugadores). Si no, el reloj pide configurarlo primero allá.
    var ready: Bool = true
    /// HCP del hoyo según la tarjeta del campo para el tee de salida elegido (tabla de Damas si el tee la usa). Con el tee sin elegir es el HCP de siempre; nil si el campo no lo trae.
    var hcp: Int? = nil
}

/// La tarjeta del hoyo tal como se va a anotar. Todo se calcula en el iPhone.
struct WatchCardDTO: Codable, Equatable {
    /// `saved` = el hoyo ya tenía ese score anotado y la dictada no lo toca.
    enum State: String, Codable { case ok, doubt, missing, saved }

    struct Row: Codable, Equatable, Identifiable {
        var alias: String
        var name: String
        var gross: Int?
        var putts: Int?
        var state: State
        /// Lo que oyó el iPhone o por qué es dudoso ("¿Anselmo o Ansel?").
        var note: String?
        var id: String { alias }
    }

    struct Chip: Codable, Equatable, Identifiable {
        enum Kind: String, Codable { case unit, oyes, note }
        var id: String
        var kind: Kind
        var text: String
    }

    /// Se acaba de anotar: la pantalla de resultado con Deshacer.
    struct Applied: Codable, Equatable {
        var hole: Int
        var message: String
        var canUndo: Bool
    }

    var hole: Int?
    var par: Int?
    /// El hoyo ya tenía datos: anotar los reemplaza.
    var replaces: Bool
    var rows: [Row]
    var chips: [Chip]
    var heard: String
    /// Aviso sin bloquear (p. ej. nombres que no se entendieron y se descartaron).
    var notice: String? = nil
    var canApply: Bool
    /// Mensaje del iPhone cuando algo no salió ("No entendí datos del hoyo…", "Falta la clave de OpenAI…").
    var error: String?
    var processing: Bool
    var applied: Applied?
    /// Sube con cada cambio: el Watch ignora lo viejo.
    var revision: Int

    static let empty = WatchCardDTO(hole: nil, par: nil, replaces: false, rows: [], chips: [], heard: "",
                                    canApply: false, error: nil, processing: false, applied: nil, revision: 0)
}

/// La respuesta a una pregunta hablada: corta y objetiva. El reloj la pinta y la dice en voz alta (`spoken`).
/// Todo se calcula en el iPhone; el `id` cambia con cada respuesta para que el reloj no repita la voz.
struct WatchAnswerDTO: Codable, Equatable {
    struct Line: Codable, Equatable {
        /// Jugador, pareja u hoyo.
        var label: String
        /// Los números ("3 -1") o el resultado ("pierdes").
        var value: String
        /// Segunda línea más pequeña (golpes, neto…).
        var detail: String? = nil
        /// -1 va perdiendo, 0 parejo, 1 va ganando: el color del valor.
        var tone: Int = 0
        /// Encabezado de grupo (el rival, la pareja).
        var header: Bool = false
    }

    var id: String = UUID().uuidString
    var title: String
    var lines: [Line] = []
    /// Respuestas sin estructura (cualquier otra pregunta): solo texto.
    var text: String? = nil
    var spoken: String

    static func plain(_ text: String) -> WatchAnswerDTO { WatchAnswerDTO(title: "", text: text, spoken: text) }
}

/// Órdenes del Watch. `edit` es el lápiz, `clear` la goma.
enum WatchCommand: Codable, Equatable {
    case edit(alias: String, gross: Int, putts: Int?)
    case clear(alias: String)
    case removeChip(id: String)
    case apply
    case undo
    case discard
    /// Ampliar el update de un hoyo recién anotado a los hoyos anteriores (numérico).
    case explain
    /// "Cómo voy" desde el menú del inicio del reloj (sin dictar).
    case standings
}

/// Dictados que el reloj grabó sin poder entregarlos al iPhone. Cada audio se guarda en una carpeta permanente (no en la
/// temporal) con un índice en JSON, y solo se borra cuando el sistema confirma la entrega o pasan más de `maxAge`.
/// Sin lógica de golf: solo guarda, lista y quita. El spec (`WATCH_EXPERIENCIA_MATCH_SPEC.md`, regla 6) pide que el reloj
/// guarde la frase en cola cuando no hay iPhone cerca.
struct PendingDictationStore {
    struct Entry: Codable, Equatable, Identifiable {
        var id: String
        var fileName: String
        var createdAt: Date
    }

    /// Un dictado más viejo que esto ya no se manda: el hoyo en juego cambió y la propuesta ya no tiene sentido.
    static let maxAge: TimeInterval = 24 * 60 * 60

    let directory: URL
    private var indexURL: URL { directory.appendingPathComponent("index.json") }

    init(directory: URL) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    /// La carpeta de siempre del reloj (Application Support): sobrevive a cerrar y reabrir la app.
    static func standard() -> PendingDictationStore {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return PendingDictationStore(directory: base.appendingPathComponent("PendingDictations", isDirectory: true))
    }

    var entries: [Entry] {
        guard let data = try? Data(contentsOf: indexURL),
              let list = try? JSONDecoder().decode([Entry].self, from: data) else { return [] }
        // Un índice que apunta a un archivo que ya no existe no cuenta.
        return list.filter { FileManager.default.fileExists(atPath: fileURL(for: $0).path) }
    }

    var count: Int { entries.count }

    func fileURL(for entry: Entry) -> URL { directory.appendingPathComponent(entry.fileName) }

    /// Copia el audio a la carpeta permanente y lo anota en el índice. Devuelve la entrada, o nil si no se pudo guardar.
    @discardableResult
    func add(copying source: URL, now: Date = Date()) -> Entry? {
        let id = UUID().uuidString
        let name = "\(id).m4a"
        let entry = Entry(id: id, fileName: name, createdAt: now)
        do {
            try FileManager.default.copyItem(at: source, to: fileURL(for: entry))
        } catch { return nil }
        save(entries + [entry])
        return entry
    }

    /// Quita un dictado (ya se entregó, o se descartó) y borra su archivo.
    func remove(id: String) {
        let list = entries
        if let entry = list.first(where: { $0.id == id }) { try? FileManager.default.removeItem(at: fileURL(for: entry)) }
        save(list.filter { $0.id != id })
    }

    /// El que tiene este archivo (para ligar el aviso de "ya se entregó" del sistema con su entrada).
    func entry(forFile url: URL) -> Entry? {
        entries.first { fileURL(for: $0).lastPathComponent == url.lastPathComponent }
    }

    /// Descarta los dictados de más de `maxAge`; devuelve cuántos descartó.
    @discardableResult
    func expire(now: Date = Date()) -> Int {
        let old = entries.filter { now.timeIntervalSince($0.createdAt) > Self.maxAge }
        old.forEach { remove(id: $0.id) }
        return old.count
    }

    private func save(_ list: [Entry]) {
        guard let data = try? JSONEncoder().encode(list) else { return }
        try? data.write(to: indexURL, options: .atomic)
    }
}
