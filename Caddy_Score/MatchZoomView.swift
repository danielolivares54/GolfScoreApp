import SwiftUI

// MARK: - Design tokens

private extension Color {
    static let cBg        = Color(red: 0.965, green: 0.953, blue: 0.925)
    static let cSurface   = Color.white
    static let cBorder    = Color(red: 0.890, green: 0.875, blue: 0.824)
    static let cRowDiv    = Color(red: 0.941, green: 0.929, blue: 0.898)
    static let cInk       = Color(red: 0.110, green: 0.137, blue: 0.129)
    static let cMuted     = Color(red: 0.431, green: 0.416, blue: 0.361)
    static let cFairway   = Color(red: 0.114, green: 0.627, blue: 0.310) // #1DA04F, verde de marca (logo)
    static let cFairwayL  = Color(red: 0.247, green: 0.420, blue: 0.290)
    static let cGreenHint = Color(red: 0.620, green: 0.729, blue: 0.627)
    static let cBrick     = Color(red: 0.659, green: 0.275, blue: 0.184)
    static let cGold      = Color(red: 0.784, green: 0.608, blue: 0.235)
    static let cSegBg     = Color(red: 0.906, green: 0.886, blue: 0.824)
    static let cDisabled  = Color(red: 0.855, green: 0.835, blue: 0.769)
}

// MARK: - ContentView

// MARK: - Tipos compartidos (vienen de la v1; la raíz de la app es ContentViewV2)

struct ScoreCorrection: Equatable {
    let hole: Int
    let alias: String
}

// MARK: - Archivo de resultado al cerrar ronda (CAMBIOS_CADDIE_v2.md #6)
// DTOs propios en vez de hacer Codable a WalletLine/PlayerModel (archivos congelados).

struct RoundResultLine: Codable {
    let label: String
    let scope: String
    let opponentAlias: String?
    let vueltaPoints: Int
    let presionPoints: Int
    let carryPoints: Int
    let carryActive: Bool
    let matchPoints: Int
    let unitsPoints: Int
    let vueltaMoney: Int
    let presionMoney: Int
    let carryMoney: Int
    let matchMoney: Int
    let unitsMoney: Int
    let totalMoney: Int
    // Solo para scope == "individual" (TEAM queda fuera, ver applyInterMatchStrokeCarry) —
    // nil en rondas cerradas antes de agregar este campo; el decoder sintetizado ya maneja
    // la ausencia de la key como nil al ser Optional.
    var f9Points: Int? = nil
    var b9Points: Int? = nil
}

struct RoundResultPlayer: Codable {
    let alias: String
    let name: String
    let strokesVsBase: Double
    let scores: [String: Int]  // "hoyo" -> gross
    let putts: [String: Int]   // "hoyo" -> putts
}

/// Una nota o penalidad anotada en un hoyo (se archiva con la ronda cerrada).
struct RoundResultNote: Codable, Equatable {
    let hole: Int
    let alias: String
    let text: String
}

struct RoundResultFile: Codable {
    let roundId: String
    let date: String
    let courseId: String
    let courseName: String
    let startHole: Int
    let players: [RoundResultPlayer]
    let lines: [RoundResultLine]
    let totalMoney: Int
    let closedAt: Date
    // Oyes ganados (rank 1) por alias en esta ronda — antes vivía solo en memoria
    // (oyesRanksByHole) y se perdía al cerrar. Optional con default nil: los archivos
    // guardados antes de este campo decodifican bien (ver MyHistoryView).
    var oyesWinsByAlias: [String: Int]? = nil
    // Notas y penalidades de la ronda (log). Optional: las rondas archivadas antes de este campo decodifican igual.
    var notes: [RoundResultNote]? = nil

    static func closedRoundsDirectory() -> URL? {
        guard let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.comDOG.Caddy-Score")
            ?? FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        return dir.appendingPathComponent("closed_rounds", isDirectory: true)
    }

    // Usado por RoundHistoryView — lee todas las rondas cerradas desde disco, más reciente primero.
    static func loadAll() -> [RoundResultFile] {
        guard let roundsDir = closedRoundsDirectory(),
              let files = try? FileManager.default.contentsOfDirectory(at: roundsDir, includingPropertiesForKeys: nil) else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let rounds = files
            .filter { $0.pathExtension == "json" }
            .compactMap { url -> RoundResultFile? in
                guard let data = try? Data(contentsOf: url) else { return nil }
                return try? decoder.decode(RoundResultFile.self, from: data)
            }
        return rounds.sorted { $0.closedAt > $1.closedAt }
    }
}

// MARK: - Shared utilities

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

extension View {
    @ViewBuilder
    func caddySheetDetents() -> some View {
        if #available(iOS 16.0, *) {
            self.presentationDetents([.large])
        } else { self }
    }
}


private func caddyMoneyColor(_ v: Int) -> Color { v > 0 ? .cFairwayL : v < 0 ? .cBrick : .cMuted }
private func caddyMoneyStr(_ v: Int) -> String { v == 0 ? "$0" : (v > 0 ? "+$\(v)" : "-$\(abs(v))") }
// Resultado de un hoyo como "E", "+2", "-1" (mismo formato que la columna Res del Zoom).
private func caddyResultStr(_ v: Int) -> String { v == 0 ? "E" : (v > 0 ? "+\(v)" : "\(v)") }

// Muestra strokes sin decimal cuando es entero, con un decimal cuando hay medio punto (ej. "1", "1.5").
private func caddyStrokeStr(_ v: Double) -> String {
    v.truncatingRemainder(dividingBy: 1) == 0 ? "\(Int(v))" : String(format: "%.1f", v)
}

// MARK: - Resultados sheet — Caddie Briefing por oponente

// Destino del detalle de unidades (Manual punto 14) — un matchup individual o una lane de parejas.
// Petición de log de unidades: match + segmento ("F9", "B9", "ALL" o nil = el segmento en juego).
struct UnitLogRequest: Identifiable {
    let id = UUID()
    let target: UnitLogTarget
    let segment: String?
}

enum UnitLogTarget: Identifiable {
    case individual(String)
    case pair(UUID)
    var id: String {
        switch self {
        case .individual(let alias): return "IND-\(alias)"
        case .pair(let laneId): return "PAR-\(laneId.uuidString)"
        }
    }
}

// MARK: - Match Zoom — historia completa hoyo por hoyo de un match (Bloque 6 "Reporte Vivo")
//
// Se abre tocando la matchCard compacta en Resultado. Reusa exactamente los mismos datos que
// ya calcula MatchManager (individualZoomRows/pairZoomRows/walletSnapshot) — no agrega cálculo
// nuevo. Toggle F9/B9 para no listar 18 hoyos de golpe; abajo, el mismo desglose de dinero.

struct MatchZoomView: View {
    @ObservedObject var matchManager: MatchManager
    let target: UnitLogTarget
    @Environment(\.dismiss) private var dismiss
    @State private var segment: String
    @State private var tableWidth: CGFloat = 0
    /// Golpe tocado: abre la misma hoja de corrección de la Tarjeta (score, putts, oye, unidades) sin salir del detalle.
    @State private var correction: CorrectionTargetV2?
    /// Celdas incompletas (punto naranja), como en la Tarjeta; se recalcula al abrir y al cerrar la corrección.
    @State private var gaps: [Int: Set<String>] = [:]

    // Permite abrir el Zoom ya posicionado en F9 o B9 (ej. al tocar ese segmento en matchCard)
    // en vez de arrancar siempre en F9.
    init(matchManager: MatchManager, target: UnitLogTarget, initialSegment: String = "F9") {
        self.matchManager = matchManager
        self.target = target
        self._segment = State(initialValue: initialSegment)
    }

    private var zoomTitle: String {
        switch target {
        case .individual(let opp): return "\(matchManager.yoAlias) vs \(opp)"
        case .pair(let laneId):
            guard let lane = matchManager.lanes.first(where: { $0.id == laneId }) else { return "Pareja" }
            return "\(lane.base.joined(separator: "+")) vs \(lane.opp.joined(separator: "+"))"
        }
    }

    // Los 9 hoyos del segmento activo, EN ORDEN de juego — se renderizan todos (jugados o no),
    // para que la tabla llene la pantalla de forma predecible y no dependa de cuántos hoyos
    // ya se jugaron (antes dejaba un hueco enorme entre los datos y la barra de dinero).
    private var segmentHolesOrdered: [Int] {
        let order = matchManager.playOrder()
        return Array(segment == "F9" ? order.prefix(9) : order.suffix(9))
    }

    // Marca de stroke — mismo lenguaje visual que el resto de la app (project_architecture_sot):
    // ● = 1 stroke, ◐ = 0.5. En dorado para que salte a la vista como "aquí hay ventaja".
    private func strokeMark(_ value: Double) -> String {
        if value <= 0.001 { return "" }
        let whole = Int(value)
        let half = abs(value - Double(whole) - 0.5) < 0.001
        if whole == 0 && half { return "◐" }
        if whole >= 1 && !half { return String(repeating: "●", count: max(1, whole)) }
        return "●\(caddyStrokeStr(value))"
    }

    private var strokeGold: Color { Color(red: 0.831, green: 0.627, blue: 0.090) } // mismo dorado de "Oyes ganador"

    // Mismo texto que ya se ve en matchCard ("DAN F9 7/4 · B9 7/3 C-9") — se repite aquí como
    // subtítulo porque el Zoom es donde el caddie audita hoyo por hoyo y necesita el mismo dato
    // de referencia sin volver a la tarjeta compacta.
    private var strokesSubtitle: String? {
        switch target {
        case .individual(let opp): return matchManager.individualStrokeSummaryLine(opponentAlias: opp)
        case .pair(let laneId): return matchManager.pairStrokeSummaryLine(laneId: laneId)
        }
    }

    // Un color fijo por posición de compañero dentro de una pareja — permite distinguir a cada
    // uno sin repetir su nombre en cada fila (el nombre ya aparece una sola vez en el header).
    private static let partnerColors: [Color] = [.cFairway, Color(red: 0.204, green: 0.396, blue: 0.573)]
    private func partnerColor(_ idx: Int) -> Color { Self.partnerColors[idx % Self.partnerColors.count] }

    // Anchos fijos de las columnas que no escalan con el ancho de pantalla.
    private let holeColWidth: CGFloat = 42 // hoyo + "P{par} H{hcp}" debajo
    private let resColWidth: CGFloat = 44
    private let accumColWidth: CGFloat = 78 // vuelta + presión juntas, mismo tamaño que Res

    // Ancho de cada columna de jugador, calculado a partir del ancho real de pantalla (tableWidth)
    // para que la tabla (H + jugador + jugador + Res + Acum) siempre quepa completa sin recortarse.
    // Antes estos 122pt eran fijos y solo cabían en los iPhones más anchos (~430pt).
    // El piso de 70 forzaba overflow en iPhones normales (~390pt): 268 fijos + 2×70 = 408 > 390,
    // así que la columna Acum (la última del HStack) quedaba parcialmente recortada por el
    // ScrollView (solo vertical, sin scroll horizontal). El piso bajó a 50 — solo protege el
    // estado inicial (tableWidth == 0 antes de que GeometryReader mida), nunca fuerza overflow
    // en un ancho real de pantalla.
    private var playerColWidth: CGFloat {
        let fixedColumns = holeColWidth + resColWidth + accumColWidth
        let gaps: CGFloat = 10 * 4 // 4 espacios en el HStack de 5 elementos
        let paddings: CGFloat = 32 + 32 // padding de la caja blanca (16x2) + padding horizontal de la fila (16x2)
        let available = tableWidth - fixedColumns - gaps - paddings
        return max(50, available / 2)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { outerGeo in
                ZStack {
                    Color(red: 0.965, green: 0.953, blue: 0.925).ignoresSafeArea()
                    VStack(spacing: 0) {
                        if let line = strokesSubtitle {
                            Text(line)
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundColor(.cMuted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                                .padding(.horizontal, 16).padding(.top, 10)
                        }
                        Picker("", selection: $segment) {
                            Text("F9").tag("F9")
                            Text("B9").tag("B9")
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 4)
                        Text("Toca un golpe para corregirlo")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.cMuted)
                            .padding(.bottom, 8)

                        ScrollView {
                            VStack(spacing: 0) {
                                switch target {
                                case .individual(let opp): individualTable(opp: opp)
                                case .pair(let laneId):     pairTable(laneId: laneId)
                                }
                            }
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(red: 0.890, green: 0.875, blue: 0.824), lineWidth: 1))
                            .padding(.horizontal, 16)
                        }

                    }
                }
                .onAppear { tableWidth = outerGeo.size.width }
                .onChange(of: outerGeo.size.width) { _, newValue in tableWidth = newValue }
            }
            .navigationTitle(zoomTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cerrar") { dismiss() } } }
        }
        .sheet(item: $correction) { target in
            CorrectionSheetV2(target: target, matchManager: matchManager).presentationDetents([.large])
        }
        .onAppear { gaps = matchManager.incompleteCellsV2() }
        .onChange(of: correction?.id) { _, _ in gaps = matchManager.incompleteCellsV2() }
    }

    // MARK: Tabla individual — se listan los 9 hoyos del segmento, jugados o no.

    @ViewBuilder
    private func individualTable(opp: String) -> some View {
        let rowsByHole = Dictionary(uniqueKeysWithValues: matchManager.individualZoomRows(opponentAlias: opp, segmentOverride: segment).map { ($0.hole, $0) })
        let holes = segmentHolesOrdered
        let presionSeries = matchManager.individualPresionSeries(opponentAlias: opp, holes: holes)
        // Último hoyo jugado de este segmento — su acumulado ES el subtotal del segmento
        // (vuelta vuelve a 0 al inicio de cada segmento, ver individualZoomRows).
        let lastPlayedIdx = Array(holes.enumerated()).last { rowsByHole[$0.element] != nil }?.offset
        let subtotalVuelta = lastPlayedIdx.flatMap { rowsByHole[holes[$0]]?.vueltaAccum } ?? 0
        let subtotalPres = lastPlayedIdx.map { presionSeries[$0] } ?? []
        let yoStrokesTotal = holes.compactMap { rowsByHole[$0]?.yoGross }.reduce(0, +)
        let oppStrokesTotal = holes.compactMap { rowsByHole[$0]?.oppGross }.reduce(0, +)
        let strokeTotals: [(alias: String, total: Int, color: Color)] = [
            (matchManager.yoAlias, yoStrokesTotal, .cInk),
            (opp, oppStrokesTotal, .cInk)
        ]

        // Con el Carry activo, cada hoyo de B9 muestra además cómo queda con carry (dorado).
        let carryAccumInd: [Int: (vuelta: Int, pres: [Int])] = segment == "B9"
            ? matchManager.carryAccumByHole(laneId: nil, opponentAlias: opp) : [:]
        let whyByHole = matchManager.holeWhyV2(opponentAlias: opp, segment: segment)
        zoomHeaderRow(rightAliases: [opp])
        ForEach(Array(holes.enumerated()), id: \.offset) { idx, hole in
            if let r = rowsByHole[hole] {
              VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    zoomHoleCell(hole)
                    playerScoreCell(alias: matchManager.yoAlias, hole: hole, gross: r.yoGross, net: r.yoNet, strokes: r.yoStrokes, carryExtra: matchManager.individualCarryExtraStroke(opponentAlias: opp, alias: matchManager.yoAlias, hole: hole), carryDiverges: matchManager.individualCarryDivergesAtHole(opponentAlias: opp, hole: hole), isMySide: true, color: .cInk, width: playerColWidth)
                    playerScoreCell(alias: opp, hole: hole, gross: r.oppGross, net: r.oppNet, strokes: r.oppStrokes, carryExtra: matchManager.individualCarryExtraStroke(opponentAlias: opp, alias: opp, hole: hole), carryDiverges: matchManager.individualCarryDivergesAtHole(opponentAlias: opp, hole: hole), isMySide: false, color: .cInk, width: playerColWidth)
                    zoomResultCell(r.result, carry: carryAccumInd[hole] != nil ? matchManager.individualCarryHoleResults(opponentAlias: opp, hole: hole)?.with : nil)
                    zoomAccumCell(vuelta: r.vueltaAccum, pres: presionSeries[idx], carry: carryAccumInd[hole])
                }
                // El porqué de este hoyo (en una línea que se ajusta, no se corta).
                if let why = whyByHole[hole] {
                    Text(why)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.cMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
              }
              .padding(.horizontal, 16).padding(.vertical, 13)
            } else {
                zoomPlaceholderRow(hole: hole)
            }
            if idx < holes.count - 1 { Color(red: 0.941, green: 0.929, blue: 0.898).frame(height: 1) }
        }
        let carryResult: Int? = (segment == "B9" && matchManager.isIndividualCarryActive(opponentAlias: opp))
            ? matchManager.individualCarryResultB9(opponentAlias: opp) : nil
        zoomSubtotalRow(segment: segment, vuelta: subtotalVuelta, pres: subtotalPres, strokes: strokeTotals, carry: carryResult)
    }

    // Suma de golpes crudos por jugador en el segmento — para el subtotal del Zoom de pareja.
    // Función normal (no @ViewBuilder): el for/if anidado para llenar el diccionario no es
    // representable como bloque de ViewBuilder.
    private func pairStrokeTotals(lane: LaneModel, holes: [Int], rowsByHole: [Int: PairZoomRow]) -> [(alias: String, total: Int, color: Color)] {
        var totals: [String: Int] = [:]
        for hole in holes {
            guard let r = rowsByHole[hole] else { continue }
            for p in r.basePlayers + r.oppPlayers { totals[p.alias, default: 0] += p.gross }
        }
        return lane.base.enumerated().map { ($1, totals[$1] ?? 0, partnerColor($0)) }
             + lane.opp.enumerated().map { ($1, totals[$1] ?? 0, partnerColor($0)) }
    }

    // MARK: Tabla parejas — mismo criterio: los 9 hoyos del segmento, jugados o no.

    @ViewBuilder
    private func pairTable(laneId: UUID) -> some View {
        if let lane = matchManager.lanes.first(where: { $0.id == laneId }) {
            let sign = lane.base.contains(matchManager.yoAlias) ? 1 : -1
            let rowsByHole = Dictionary(uniqueKeysWithValues: matchManager.pairZoomRows(laneId: laneId, segmentOverride: segment).map { ($0.hole, $0) })
            let holes = segmentHolesOrdered
            let presionSeriesRaw = matchManager.pairPresionSeries(laneId: laneId, holes: holes)
            let lastPlayedIdx = Array(holes.enumerated()).last { rowsByHole[$0.element] != nil }?.offset
            let subtotalVuelta = lastPlayedIdx.flatMap { rowsByHole[holes[$0]].map { $0.vueltaAccum * sign } } ?? 0
            let subtotalPresRaw = lastPlayedIdx.map { presionSeriesRaw[$0] } ?? []
            let subtotalPres = subtotalPresRaw.map { $0 * sign }
            let strokeTotals = pairStrokeTotals(lane: lane, holes: holes, rowsByHole: rowsByHole)

            let carryAccumPair: [Int: (vuelta: Int, pres: [Int])] = segment == "B9"
                ? matchManager.carryAccumByHole(laneId: laneId, opponentAlias: nil) : [:]
            zoomHeaderRow(rightAliases: lane.opp, leftAliases: lane.base)
            ForEach(Array(holes.enumerated()), id: \.offset) { idx, hole in
                if let r = rowsByHole[hole] {
                    let pres = presionSeriesRaw[idx].map { $0 * sign }
                    HStack(spacing: 10) {
                        zoomHoleCell(hole)
                        pairSideCell(r.basePlayers, hole: hole, laneId: laneId, isMySide: sign == 1, width: playerColWidth)
                        pairSideCell(r.oppPlayers, hole: hole, laneId: laneId, isMySide: sign == -1, width: playerColWidth)
                        zoomResultCell(r.result * sign, carry: carryAccumPair[hole] != nil ? matchManager.pairCarryHoleResults(laneId: laneId, hole: hole).map { $0.with * sign } : nil)
                        zoomAccumCell(vuelta: r.vueltaAccum * sign, pres: pres, carry: carryAccumPair[hole].map { ($0.vuelta * sign, $0.pres.map { $0 * sign }) })
                    }
                    .padding(.horizontal, 16).padding(.vertical, 13)
                } else {
                    zoomPlaceholderRow(hole: hole)
                }
                if idx < holes.count - 1 { Color(red: 0.941, green: 0.929, blue: 0.898).frame(height: 1) }
            }
            let carryResult: Int? = (segment == "B9" && matchManager.isPairCarryActive(laneId: laneId))
                ? matchManager.pairCarryResultB9(laneId: laneId) * sign : nil
            zoomSubtotalRow(segment: segment, vuelta: subtotalVuelta, pres: subtotalPres, strokes: strokeTotals, carry: carryResult)
            // En parejas la línea del porqué no se hizo todavía (mejor bola y strokes por pareja no salen directo de las filas).
            Text("El porqué de cada hoyo solo está en los matches individuales.")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.cMuted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16).padding(.vertical, 10)
        } else {
            zoomPlaceholderRow(hole: 0)
        }
    }

    // Un jugador, una celda: bruto siempre, y si recibió stroke ese hoyo, el neto + el punto
    // de stroke (símbolo común de caddie: ● = 1, ◐ = 0.5) en rojo/verde según de qué lado lo
    // recibe (verde = yo/mi equipo, rojo = el oponente) — antes era dorado uniforme, pero el
    // caddie necesita ver de un vistazo quién lleva la ventaja, no solo que existe.
    // Si el stroke viene de una apuesta de Carry activa (B9), se agrega además una "C" aparte
    // con el mismo esquema de color — el Carry es una apuesta adicional, no se mezcla con el
    // punto de hándicap base.
    // Sin nombre — ya aparece una sola vez en el header de la columna (zoomHeaderNames).
    // Si este jugador tuvo evento(s) de unidad ese hoyo (Oyes, Birdie, Sandy…), el número bruto
    // se encierra en un círculo — igual que en una tarjeta de golf en papel (birdie = 1 círculo,
    // eagle/doble evento = 2 círculos concéntricos) — en vez de un símbolo aparte.
    /// Un golpe, tocable: abre la corrección de ese jugador en ese hoyo. Con punto naranja si le falta algo (score o putts).
    private func playerScoreCell(alias: String, hole: Int, gross: Int, net: Double, strokes: Double, carryExtra: Double = 0, carryDiverges: Bool = false, isMySide: Bool, color: Color, width: CGFloat) -> some View {
        Button {
            correction = matchManager.correctionTargetV2(hole: hole, alias: alias)
        } label: {
            scoreCellContent(alias: alias, hole: hole, gross: gross, net: net, strokes: strokes, carryExtra: carryExtra, carryDiverges: carryDiverges, isMySide: isMySide, color: color, width: width)
                .frame(minHeight: 44)
                .overlay(alignment: .topLeading) {   // pegado al golpe, para que no parezca de la columna de al lado
                    if gaps[hole]?.contains(alias) == true {
                        Circle().fill(Color(red: 0.706, green: 0.325, blue: 0.035)).frame(width: 9, height: 9).offset(x: -2, y: 1)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Corregir el hoyo \(hole) de \(alias)")
    }

    private func scoreCellContent(alias: String, hole: Int, gross: Int, net: Double, strokes: Double, carryExtra: Double = 0, carryDiverges: Bool = false, isMySide: Bool, color: Color, width: CGFloat) -> some View {
        let hasStroke = strokes > 0.001
        let hasCarry = carryExtra > 0.001
        let sideColor: Color = isMySide ? .cFairwayL : .cBrick
        let unitCount = matchManager.unitEventCount(alias: alias, hole: hole)
        // El neto que se muestra con la flecha "→" debe reflejar TODO lo que bajó el bruto ese
        // hoyo (stroke normal + Carry si aplica) — el stroke de Carry aplica mecánicamente en
        // todos los hoyos de B9 desde la activación, así que el neto siempre lo refleja.
        let adjustedNet = net - carryExtra
        return HStack(spacing: 4) {
            if gross > 0 {
                Text("\(gross)")
                    .font(.system(size: 17, weight: .bold, design: .monospaced))
                    .foregroundColor(color)
                    .padding(unitCount > 0 ? 3 : 0)
                    .overlay(unitCount >= 1 ? Circle().stroke(Color.cFairway, lineWidth: 1.3) : nil)
                    .overlay(unitCount >= 2 ? Circle().stroke(Color.cFairway, lineWidth: 1.3).padding(-3) : nil)
                if hasStroke || hasCarry {
                    Text("→\(caddyStrokeStr(adjustedNet))")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(.cFairwayL)
                    if hasStroke {
                        Text(strokeMark(strokes))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(sideColor)
                    }
                    // La "C" solo se marca cuando el Carry realmente cambia quién gana este hoyo
                    // vs el resultado sin Carry — no en cada hoyo donde el stroke aplica. La
                    // mayoría de los hoyos el stroke no altera nada (ya se ganaba/perdía igual),
                    // así que marcarlos todos solo agrega ruido sin información nueva.
                    if hasCarry, carryDiverges {
                        Text("C")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(sideColor)
                    }
                }
            } else {
                Text("—").font(.system(size: 14, design: .monospaced)).foregroundColor(.cDisabled)
            }
        }
        .frame(width: width, alignment: .leading)
        .lineLimit(1)
    }

    // Lado de pareja: los 1-2 jugadores de ese lado, cada uno coloreado según su posición fija
    // (mismo orden y color que en zoomHeaderRow) en vez de repetir su nombre en cada fila.
    private func pairSideCell(_ players: [PairBallLine], hole: Int, laneId: UUID, isMySide: Bool, width: CGFloat) -> some View {
        HStack(spacing: 8) {
            ForEach(Array(players.enumerated()), id: \.element.alias) { idx, p in
                let strokes = p.individualStrokes + p.laneStrokes
                let carryExtra = matchManager.pairCarryExtraStroke(laneId: laneId, alias: p.alias, hole: hole)
                let carryDiverges = matchManager.pairCarryDivergesAtHole(laneId: laneId, hole: hole)
                playerScoreCell(alias: p.alias, hole: hole, gross: p.gross, net: p.net, strokes: strokes, carryExtra: carryExtra, carryDiverges: carryDiverges, isMySide: isMySide, color: partnerColor(idx), width: width / CGFloat(max(players.count, 1)))
            }
        }
        .frame(width: width, alignment: .leading)
    }

    // MARK: Sub-vistas de tabla

    private func zoomHeaderRow(rightAliases: [String], leftAliases: [String]? = nil) -> some View {
        HStack(spacing: 10) {
            zoomHeader("H", holeColWidth)
            zoomHeaderNames(leftAliases ?? [matchManager.yoAlias], playerColWidth)
            zoomHeaderNames(rightAliases, playerColWidth)
            zoomHeader("Res", resColWidth)
            zoomHeader("Acum", accumColWidth)
        }
        .padding(.horizontal, 16).padding(.top, 14).padding(.bottom, 10)
    }

    // Nombre(s) de columna — en parejas, cada compañero toma el color fijo de su posición
    // (partnerColor) para que las filas de abajo se puedan leer por color sin repetir texto.
    private func zoomHeaderNames(_ aliases: [String], _ width: CGFloat) -> some View {
        HStack(spacing: 3) {
            ForEach(Array(aliases.enumerated()), id: \.offset) { idx, alias in
                if idx > 0 {
                    Text("+").font(.system(size: 11, weight: .bold)).foregroundColor(.cMuted)
                }
                Text(alias)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(aliases.count > 1 ? partnerColor(idx) : .cMuted)
            }
        }
        .frame(width: width, alignment: .leading)
        .lineLimit(1)
    }

    private func zoomHeader(_ text: String, _ width: CGFloat) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold)).foregroundColor(.cMuted)
            .frame(width: width, alignment: .leading)
            .lineLimit(1)
    }

    // Hoyo + Par + HCP (stroke index) juntos — el HCP en el mismo dorado que las marcas de
    // stroke, para ver de un vistazo en qué hoyos aplica ventaja sin tener que buscarlo aparte.
    private func zoomHoleCell(_ hole: Int) -> some View {
        let h = matchManager.getHole(hole)
        return VStack(alignment: .leading, spacing: 1) {
            Text("\(hole)")
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(.cMuted)
            if let h = h {
                HStack(spacing: 3) {
                    Text("P\(h.par)")
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .foregroundColor(.cDisabled)
                    Text("H\(h.si)")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(strokeGold)
                }
            }
        }
        .frame(width: holeColWidth, alignment: .leading)
    }

    private func zoomResultCell(_ result: Int, carry: Int? = nil) -> some View {
        let color: Color = result > 0 ? .cFairwayL : result < 0 ? .cBrick : .cMuted
        let label = result == 0 ? "E" : result > 0 ? "+\(result)" : "\(result)"
        // Si el Carry cambia el resultado de este hoyo, se muestra debajo en dorado cómo queda con carry.
        return VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 17, weight: .bold, design: .monospaced))
                .foregroundColor(color)
            if let c = carry, c != result {
                Text("C \(c == 0 ? "E" : c > 0 ? "+\(c)" : "\(c)")")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.cGold)
            }
        }
        .frame(width: resColWidth, alignment: .leading)
    }

    // Acumulado corrido hasta este hoyo — vuelta Y presión juntas (completo, no solo vuelta),
    // para auditar a mano, fila por fila, que el total final cuadra con ambos conceptos.
    // Mismo tamaño que zoomResultCell (17pt) — este número es el que define el resultado real
    // del segmento (no el resultado aislado de un solo hoyo), no puede verse más chico que ese.
    private func zoomAccumCell(vuelta: Int, pres: [Int], carry: (vuelta: Int, pres: [Int])? = nil) -> some View {
        let color: Color = vuelta > 0 ? .cFairwayL : vuelta < 0 ? .cBrick : .cMuted
        let label = vuelta == 0 ? "E" : vuelta > 0 ? "+\(vuelta)" : "\(vuelta)"
        // Vuelta arriba, presiones abajo en una segunda línea que envuelve si hace falta —
        // antes iban todas en una sola fila con .lineLimit(1), y con 3+ presiones activas a la
        // vez (sí pasa, ver hoyo 7 del ejemplo de parejas) el texto se truncaba a "+…" y
        // ocultaba el valor. Nunca se debe esconder una presión (CAMBIOS_CADDIE_v2.md #5).
        let presText = pres.map { $0 > 0 ? "+\($0)" : "\($0)" }.joined(separator: " ")
        return VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 17, weight: .bold, design: .monospaced))
                .foregroundColor(color)
            if !pres.isEmpty {
                Text(presText)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(.cInk)
            }
            // Acumulado con Carry (vuelta + presiones) cuando difiere del normal.
            if let c = carry, c.vuelta != vuelta || c.pres != pres {
                Text("C \(c.vuelta == 0 ? "E" : c.vuelta > 0 ? "+\(c.vuelta)" : "\(c.vuelta)")"
                     + (c.pres.isEmpty ? "" : " " + c.pres.map { $0 > 0 ? "+\($0)" : "\($0)" }.joined(separator: " ")))
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.cGold)
            }
        }
        .frame(width: accumColWidth, alignment: .leading)
    }

    // Fila de cierre explícita al terminar los 9 hoyos del segmento — el acumulado de la última
    // fila ya es el subtotal correcto (vuelta reinicia en 0 por segmento), pero se destaca aparte
    // en vez de dejar que se confunda con una fila de hoyo más. Debajo, la suma de golpes crudos
    // de cada jugador en el segmento (mismo OUT/IN que la tira GOLPES, aquí junto al resultado).
    private func zoomSubtotalRow(segment: String, vuelta: Int, pres: [Int], strokes: [(alias: String, total: Int, color: Color)], carry: Int? = nil) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Text("Subtotal \(segment)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.cMuted)
                Spacer()
                zoomAccumCell(vuelta: vuelta, pres: pres)
                // Resultado final del Carry (un solo número) — el detalle de en qué hoyos
                // realmente cambió algo ya se ve marcado hoyo por hoyo arriba con la "C" en la
                // fila de cada hoyo, no hace falta repetir la lista completa aquí.
                if let c = carry {
                    let cColor: Color = c > 0 ? .cFairwayL : c < 0 ? .cBrick : .cMuted
                    let cLabel = c == 0 ? "E" : c > 0 ? "+\(c)" : "\(c)"
                    HStack(spacing: 1) {
                        Text("C").font(.system(size: 9, weight: .bold)).foregroundColor(.cGold)
                        Text(cLabel).font(.system(size: 16, weight: .bold, design: .monospaced)).foregroundColor(cColor)
                    }
                }
            }
            HStack(spacing: 14) {
                ForEach(Array(strokes.enumerated()), id: \.offset) { _, s in
                    HStack(spacing: 4) {
                        Text(s.alias)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.cMuted)
                        Text("\(s.total)")
                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundColor(s.color)
                    }
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(Color(red: 0.941, green: 0.929, blue: 0.898))
    }


    // Hoyo del segmento todavía sin anotar — se muestra igual (atenuado) para que la tabla
    // siempre llene las 9 filas del segmento, en vez de dejar un hueco vacío hasta la barra de dinero.
    private func zoomPlaceholderRow(hole: Int) -> some View {
        HStack(spacing: 10) {
            zoomHoleCell(hole)
            Text("sin anotar")
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.cDisabled)
            Spacer()
        }
        .padding(.horizontal, 16).padding(.vertical, 13)
        .opacity(0.55)
    }

}

struct UnitLogDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let entries: [UnitLogEntry]

    // Hex fijos del Manual — no confundir con el sistema de colores de score (cFairwayL/cBrick).
    private let wonColor  = Color(red: 0x3F / 255.0, green: 0x6B / 255.0, blue: 0x4A / 255.0)  // #3F6B4A
    private let lostColor = Color(red: 0xA8 / 255.0, green: 0x46 / 255.0, blue: 0x2F / 255.0)  // #A8462F

    private var total: Int { entries.reduce(0) { $0 + $1.units } }
    // Oyes (OYES_RANK / OYESP_RANK) vs unidades de campo (birdie, S, etc.) — el Total es la suma de ambas.
    private var oyesTotal: Int { entries.filter { $0.type.hasPrefix("OYES") }.reduce(0) { $0 + $1.units } }
    private var campoTotal: Int { total - oyesTotal }
    private func signedLabel(_ v: Int) -> String { v > 0 ? "+\(v)" : "\(v)" }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                if entries.isEmpty {
                    Text("Sin unidades registradas en este match.")
                        .font(.caption).foregroundColor(.secondary)
                } else {
                    // Total arriba — cuánto llevas ganado/perdido en unidades antes de entrar
                    // al detalle hoyo por hoyo.
                    HStack {
                        Text("Total").font(.system(size: 13, weight: .bold)).foregroundColor(.secondary)
                        Spacer()
                        Text(total > 0 ? "+\(total)" : "\(total)")
                            .font(.system(size: 22, weight: .black, design: .monospaced))
                            .foregroundColor(total > 0 ? wonColor : total < 0 ? lostColor : .secondary)
                    }
                    .padding(.bottom, 4)
                    // Desglose del total: unidades de campo + oyes = unidades hechas en este match.
                    HStack(spacing: 14) {
                        Text("Campo \(signedLabel(campoTotal))")
                        Text("Oyes \(signedLabel(oyesTotal))")
                        Spacer()
                    }
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .padding(.bottom, 4)
                    Divider()
                    ForEach(entries) { e in entryRow(e) }
                }
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Cerrar") { dismiss() } } }
    }

    // Una sola línea por evento — quién la hizo, qué fue y contra quién, sin repetir en
    // columnas separadas (hoyo, tipo y rival ya caben en la misma oración).
    private func entryRow(_ e: UnitLogEntry) -> some View {
        let color = e.units > 0 ? wonColor : e.units < 0 ? lostColor : Color.secondary
        let typeLabel = e.detail ?? e.type
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text("H\(e.hole)")
                .font(.caption.monospacedDigit().bold())
                .foregroundColor(.secondary)
                .fixedSize()   // con letra grande "H14" no se parte en dos líneas
                .frame(minWidth: 30, alignment: .leading)
            if let parts = e.partsV2 {
                // "FER birdie → pierdes 1" / "Oyes: FER 1º, tú 3º → pierdes 1": quién y qué te deja (mismo texto que el detalle del match).
                HStack(spacing: 0) {
                    Text("\(parts.lead) ").fontWeight(.bold)
                    Text(parts.rest)
                }
                .font(.caption)
                .foregroundColor(color)
            } else {
                // Sin valor (3 Putt, orden de Oyes…): no hay quién gane ni pierda.
                HStack(spacing: 0) {
                    Text("\(e.player) ").fontWeight(.bold)
                    Text("marca unidad (0) · \(typeLabel)\(e.vs.map { " vs \($0)" } ?? "")")
                }
                .font(.caption)
                .foregroundColor(color)
            }
        }
    }
}

// MARK: - Resumen de match (Opción A · Tabla)

// Vista "Resumen de match" (Opción A · Tabla) — ver Caddie_MatchResumen_spec.
// Esta vista NO calcula nada: solo muestra valores ya calculados (MatchResumen).

// MARK: - Modelo (solo datos, sin cálculo)

struct ConceptoMatch: Identifiable {
    let id = UUID()
    var nombre: String          // "F9", "B9", "Match", "Carry", "Unidades"
    var chips: [String]         // ej. ["5","3","1"]
    var monto: Int              // pesos, ya calculado (+ gana jugador, − pierde)
    var detalle: [String]       // líneas del detalle al tocar
}

struct MatchResumen {
    var jugador: String
    var oponente: String
    var strokes: Int
    var tag: Int
    var carryActivo: Bool
    var dobleB9: Bool
    var f9: ConceptoMatch
    var b9: ConceptoMatch
    var match: ConceptoMatch
    var carry: ConceptoMatch
    var unidades: ConceptoMatch
    // Fila extra solo si Ajuste 50 está activo (no está en el spec original) — su dinero ya
    // forma parte del total de la billetera, así que se muestra para que la suma cuadre.
    var ajuste: ConceptoMatch? = nil

    var filas: [ConceptoMatch] {
        var b = b9
        b.nombre = dobleB9 ? "B9 ×2" : "B9"
        var r = [f9, b, match]
        if carryActivo { r.append(carry) }
        if let ajuste { r.append(ajuste) }
        r.append(unidades)
        return r
    }
    var total: Int { filas.reduce(0) { $0 + $1.monto } }
}

// MARK: - Helpers

private func formatoMonto(_ n: Int) -> String {
    let s = n > 0 ? "+" : (n < 0 ? "−" : "")
    return "\(s)$\(abs(n).formatted(.number.locale(Locale(identifier: "es_MX"))))"
}
private func colorMonto(_ n: Int) -> Color {
    n > 0 ? .green : (n < 0 ? .red : .secondary)
}

// MARK: - Tarjeta Carry B9 (B9 normal vs B9 con el stroke del Carry)

struct CarryB9CardView: View {
    let data: CarryCardData
    let moneyB9: Int
    let moneyCarry: Int

    private let gold = Color.cGold

    private func signed(_ v: Int) -> String { v == 0 ? "E" : (v > 0 ? "+\(v)" : "\(v)") }
    private func presLabel(_ p: [Int]) -> String { p.isEmpty ? "—" : p.map { $0 > 0 ? "+\($0)" : "\($0)" }.joined(separator: " ") }
    private func money(_ n: Int) -> String { n == 0 ? "$0" : (n > 0 ? "+$\(n)" : "−$\(abs(n))") }
    private func fmt(_ v: Double) -> String { abs(v - v.rounded()) < 0.01 ? "\(Int(v.rounded()))" : String(format: "%.1f", v) }

    // Orden de juego de los hoyos de la tarjeta, para atenuar los hoyos previos al cambio.
    private var changeIndex: Int? {
        guard let h = data.changeHole else { return nil }
        return data.rows.firstIndex { $0.hole == h }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header
                ventajaCard
                resultadoCard
                tabla
                leyenda
            }
            .padding(14)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: Encabezado
    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Carry B9").font(.title3.weight(.bold))
            Text("\(data.title) · pide el carry: \(data.requester)")
                .font(.subheadline).foregroundStyle(.secondary)
        }
    }

    // MARK: Ventaja — lo que hace distinto al carry vs B9
    private var ventajaCard: some View {
        let delta = data.carryStrokes - data.normalStrokes
        return VStack(alignment: .leading, spacing: 6) {
            Text("VENTAJA").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Strokes en B9").font(.subheadline)
                Spacer()
                Text("\(fmt(data.normalStrokes))").font(.title3.weight(.semibold).monospacedDigit()).foregroundStyle(.secondary)
                Image(systemName: "arrow.right").font(.caption).foregroundStyle(.secondary)
                Text("\(fmt(data.carryStrokes))").font(.title2.weight(.bold).monospacedDigit()).foregroundStyle(gold)
                if abs(delta) > 0.001 {
                    Text(delta > 0 ? "+\(fmt(delta))" : "\(fmt(delta))")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(gold.opacity(0.2), in: RoundedRectangle(cornerRadius: 6))
                        .foregroundStyle(gold)
                }
            }
            if let h = data.changeHole, let r = data.changeRank {
                let added = delta > 0
                let who = (added ? data.receiverCarry : data.receiverNormal) ?? ""
                Text(added
                     ? "\(who) recibe un stroke más: cae en H\(h) (ventaja \(r) de B9). Antes de ese hoyo las dos tarjetas son iguales."
                     : "Se quita un stroke a \(who): el de H\(h) (ventaja \(r) de B9). Antes de ese hoyo las dos tarjetas son iguales.")
                    .font(.caption).foregroundStyle(.secondary)
            } else {
                Text("El carry no cambia los strokes de B9.").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .background(gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: Resultado B9 vs Carry
    private var resultadoCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("RESULTADO").font(.caption2.weight(.bold)).foregroundStyle(.secondary)
            HStack {
                Spacer().frame(width: 74)
                Text("B9").font(.caption.weight(.bold)).frame(maxWidth: .infinity)
                Text("Carry").font(.caption.weight(.bold)).foregroundStyle(gold).frame(maxWidth: .infinity)
            }
            compareRow("Vuelta", signed(data.vueltaNormal), signed(data.vueltaCarry), changed: data.vueltaNormal != data.vueltaCarry)
            compareRow("Presiones", presLabel(data.presNormal), presLabel(data.presCarry), changed: data.presNormal != data.presCarry)
            compareRow("Dinero", money(moneyB9), money(moneyCarry), changed: moneyB9 != moneyCarry)
            if !data.hasDifference {
                Text("El stroke extra no cambió ningún hoyo: el Carry da igual que B9 (se cobra aparte, como otra apuesta).")
                    .font(.caption).foregroundStyle(gold)
            }
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func compareRow(_ label: String, _ a: String, _ b: String, changed: Bool) -> some View {
        HStack {
            Text(label).font(.subheadline).frame(width: 74, alignment: .leading)
            Text(a).font(.subheadline.weight(.semibold).monospacedDigit()).frame(maxWidth: .infinity)
            Text(b).font(.subheadline.weight(.bold).monospacedDigit())
                .foregroundStyle(changed ? gold : .primary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 2)
                .background(changed ? gold.opacity(0.18) : .clear, in: RoundedRectangle(cornerRadius: 6))
        }
    }

    // MARK: Tabla hoyo por hoyo
    private var tabla: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text("H").frame(width: 30, alignment: .leading)
                Text("Golpes").frame(maxWidth: .infinity, alignment: .leading)
                Text("B9").frame(width: 36)
                Text("Carry").frame(width: 40).foregroundStyle(gold)
                Text("Acum B9").frame(width: 56)
                Text("Acum C").frame(width: 56).foregroundStyle(gold)
            }
            .font(.caption2.weight(.bold)).foregroundStyle(.secondary)
            .padding(.horizontal, 10).padding(.vertical, 6)
            Divider()
            ForEach(Array(data.rows.enumerated()), id: \.element.id) { idx, row in
                let before = (changeIndex.map { idx < $0 } ?? false)
                filaTabla(row).opacity(before ? 0.45 : 1)
                Divider()
            }
        }
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func filaTabla(_ r: CarryCardRow) -> some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(r.hole)").font(.subheadline.weight(.bold).monospacedDigit())
                Text("H\(r.si)").font(.system(size: 9)).foregroundStyle(gold)
            }
            .frame(width: 30, alignment: .leading)
            HStack(spacing: 6) {
                ForEach(r.players) { p in playerCell(p) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(signed(r.resultNormal)).font(.subheadline.monospacedDigit())
                .foregroundStyle(color(r.resultNormal)).frame(width: 36)
            Text(signed(r.resultCarry)).font(.subheadline.weight(r.diverges ? .bold : .regular).monospacedDigit())
                .foregroundStyle(r.diverges ? gold : color(r.resultCarry)).frame(width: 40)
            VStack(spacing: 0) {
                Text(signed(r.accumNormal)).font(.subheadline.monospacedDigit()).foregroundStyle(color(r.accumNormal))
                if !r.presNormal.isEmpty { Text(presLabel(r.presNormal)).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(.secondary) }
            }.frame(width: 56)
            VStack(spacing: 0) {
                Text(signed(r.accumCarry)).font(.subheadline.weight(.bold).monospacedDigit()).foregroundStyle(gold)
                if !r.presCarry.isEmpty { Text(presLabel(r.presCarry)).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(gold) }
            }.frame(width: 56)
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background((r.diverges || abs(r.strokeChange) > 0.001) ? gold.opacity(0.14) : .clear)
    }

    private func playerCell(_ p: CarryCardPlayer) -> some View {
        let added = p.strokesCarry > p.strokesNormal + 0.001
        let removed = p.strokesCarry < p.strokesNormal - 0.001
        return VStack(spacing: 0) {
            Text(p.gross > 0 ? "\(p.gross)" : "—")
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(p.isMySide ? Color.green : Color.red)
            Text(p.alias).font(.system(size: 8)).foregroundStyle(.secondary)
            if added {
                Text("●+").font(.system(size: 10, weight: .bold)).foregroundStyle(gold)
            } else if removed {
                Text("●−").font(.system(size: 10, weight: .bold)).foregroundStyle(gold).strikethrough()
            } else if p.strokesNormal > 0.001 {
                Text("●").font(.system(size: 10)).foregroundStyle(.secondary)
            } else {
                Text(" ").font(.system(size: 10))
            }
        }
        .frame(minWidth: 28)
    }

    private func color(_ v: Int) -> Color { v > 0 ? .green : (v < 0 ? .red : .secondary) }

    private var leyenda: some View {
        Text("● stroke de B9 · ●+ stroke que agrega el carry · ●− stroke que quita el carry. Los hoyos en dorado son donde el carry cambia el resultado; los hoyos atenuados son anteriores al cambio y las dos tarjetas son iguales.")
            .font(.caption2).foregroundStyle(.secondary)
    }
}

// MARK: - Auditoría de hoyos (antes en HoleAuditView, v1)

// MARK: - Data model

struct HoleAuditStatus {
    let hole: Int
    let par: Int
    // strokes = golpes propios recibidos ese hoyo (0 si da golpes o no tiene handicap) — el
    // "neto personal" de cada jugador, sin depender de contra quién se compare.
    let playerData: [(alias: String, score: Int, putts: Int, strokes: Double)]
    // Jugadores cuyos putts se registran: el usuario siempre, los demás solo con apuesta de putts.
    let puttsTracked: Set<String>

    var isComplete: Bool     { playerData.allSatisfy { $0.score > 0 } }
    var missingScores: [String] { playerData.filter { $0.score == 0 }.map { $0.alias } }
    var missingPutts:  [String] {
        playerData.filter { $0.score > 0 && $0.putts == 0 && puttsTracked.contains($0.alias) }.map { $0.alias }
    }
    var hasWarning: Bool     { !missingScores.isEmpty || !missingPutts.isEmpty }
}

// MARK: - Audit helpers

enum HoleAudit {
    static func playedHoles(manager: MatchManager) -> [HoleAuditStatus] {
        holeWindow(manager: manager).compactMap { hole in
            let pd = manager.players.map { p in
                (alias: p.alias,
                 score: manager.getScore(hole: hole, player: p.alias),
                 putts: manager.getPutts(hole: hole, player: p.alias),
                 strokes: manager.distributedStrokes(total: p.strokesVsBase, hole: hole))
            }
            guard pd.contains(where: { $0.score > 0 }) else { return nil }
            return HoleAuditStatus(
                hole: hole,
                par: manager.getHole(hole)?.par ?? 4,
                playerData: pd,
                puttsTracked: Set(manager.players.map { $0.alias }.filter { manager.tracksPutts(alias: $0) })
            )
        }
    }

    static func incompleteCount(manager: MatchManager) -> Int {
        playedHoles(manager: manager).filter { $0.hasWarning }.count
    }

    static func focusedHole(manager: MatchManager) -> Int {
        let window = holeWindow(manager: manager)
        let lastWithData = window.last { hole in
            manager.players.contains { p in manager.getScore(hole: hole, player: p.alias) > 0 }
        }
        return lastWithData ?? manager.expectedNextHole()
    }

    // Los 18 hoyos en orden de juego — playedHoles() ya filtra a solo los que tienen algún
    // score anotado, así que esto cubre F9 y B9 a la vez. Antes devolvía solo un segmento de 9
    // (F9 o B9, el que tuviera datos), así que apenas se empezaba a anotar B9 los hoyos ya
    // auditados de F9 desaparecían de esta pantalla — Daniel: "la auditoría debe mostrar todo
    // el llenado a ese momento de F9 y B9", no solo el segmento vigente.
    static func holeWindow(manager: MatchManager) -> [Int] {
        manager.playOrder()
    }
}


#if DEBUG
#Preview("MatchZoomView · ROB F9") {
    let manager = MatchManager()
    manager.loadDemo18()
    return MatchZoomView(matchManager: manager, target: .individual("ROB"), initialSegment: "F9")
}

#Preview("MatchZoomView · ROB B9") {
    let manager = MatchManager()
    manager.loadDemo18()
    return MatchZoomView(matchManager: manager, target: .individual("ROB"), initialSegment: "B9")
}

#Preview("MatchZoomView · pareja") {
    let manager = MatchManager()
    manager.loadDemo18()
    return MatchZoomView(matchManager: manager, target: .pair(manager.lanes[0].id), initialSegment: "F9")
}

#Preview("UnitLogDetailView · FER") {
    let manager = MatchManager()
    manager.loadDemo18()
    let target = UnitLogTarget.individual("FER")
    return NavigationStack {
        UnitLogDetailView(title: manager.unitLogTitleV2(target), entries: manager.unitLogEntriesV2(target, segment: "ALL"))
    }
}
#endif
