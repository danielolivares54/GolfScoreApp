//
//  MatchDetailDataV2.swift
//  Caddie Score — Vista v2: detalle de UN match (datos y acciones)
//
//  Paridad con la v1: todo lo que ResultsSheetView muestra y hace para un match (individual o
//  pareja) se arma aquí con las MISMAS funciones de MatchManager que usa la v1 — buildResumen,
//  b9RefreshChip, individualCard/pairCard. No hay fórmulas nuevas ni reglas nuevas:
//  - Lectura: matchResumenV2, refreshStateV2, strokesSummaryV2, unitLog*V2.
//  - Acciones (carry / ajuste 50 / doble B9): llaman a las mismas funciones que los botones de la v1.
//

import Foundation

extension MatchManager {

    // MARK: Lectura

    /// "B9" si ya hay scores en el segundo nueve jugado, si no "F9" — igual que ResultsSheetView.currentSegment (v1).
    var currentSegmentV2: String {
        let back = Array(playOrder().suffix(9))
        let hasBackData = back.contains { hole in players.contains { getScore(hole: hole, player: $0.alias) > 0 } }
        return hasBackData ? "B9" : "F9"
    }

    /// Línea de strokes de la v1 (la que sale en dorado bajo F9/B9). Los números y el orden son los de la v1.
    func strokesSummaryV2(for target: UnitLogTarget) -> String? {
        switch target {
        case .individual(let opp): return individualStrokeSummaryLine(opponentAlias: opp)
        case .pair(let laneId):    return pairStrokeSummaryLine(laneId: laneId)
        }
    }

    /// Estado de los botones Carry / Ajuste 50 / Doble B9 (v1: variables de individualCard/pairCard + b9RefreshChip).
    struct RefreshStateV2 {
        let f9Tied: Bool
        let carryActive: Bool
        let adjust50Active: Bool
        let doublePressActive: Bool
        let carryRequester: String?
        /// Quién puede pedir el Carry (individual: el que perdió el F9; pareja: sus compañeros).
        let candidates: [String]

        /// Mismo texto que la v1 sobre los botones.
        var statusText: String {
            if carryActive { return "Carry B9 activo · \(carryRequester ?? "")" }
            if adjust50Active { return "Ajuste 50 activo" }
            if f9Tied { return "F9 empatado — Carry/Ajuste 50/Doble B9 no aplican" }
            if candidates.count > 1 { return "Perdieron F9 — elige el refresh de B9" }
            return "\(candidates.first ?? "") perdió F9 — elige el refresh de B9"
        }
    }

    /// Qué botones del refresh de B9 ofrece la plantilla (tag) de ese match. Sin plantilla conocida, los tres.
    /// Doble B9 es de las apuestas y es común: siempre se ofrece; la plantilla solo decide Carry y Ajuste 50.
    struct RefreshOptionsV2: Equatable {
        var carry = true
        var adjust50 = true
        var doubleB9 = true
        var any: Bool { carry || adjust50 || doubleB9 }
    }

    func refreshOptionsV2(for target: UnitLogTarget) -> RefreshOptionsV2 {
        let templateId: String?
        switch target {
        case .individual(let opp): templateId = betValues(forOpponent: opp).templateId
        case .pair:                templateId = activeTemplateId
        }
        guard let templateId,
              let tpl = BetTemplateStore.shared.entries.first(where: { $0.id == templateId }) else { return RefreshOptionsV2() }
        return RefreshOptionsV2(carry: tpl.carryB9Available, adjust50: tpl.adjust50Available, doubleB9: true)
    }

    func refreshStateV2(for target: UnitLogTarget) -> RefreshStateV2 {
        switch target {
        case .individual(let opp):
            let candidates = individualCarryEligibleRequester(opponentAlias: opp).map { [$0] } ?? []
            let carryOn = isIndividualCarryActive(opponentAlias: opp)
            let adjustOn = isIndividualAdjust50Active(opponentAlias: opp)
            return RefreshStateV2(
                f9Tied: candidates.isEmpty && !carryOn && !adjustOn,
                carryActive: carryOn, adjust50Active: adjustOn,
                doublePressActive: isIndividualDoublePressActive(opponentAlias: opp),
                carryRequester: individualCarryRequesterByOpponent[opp], candidates: candidates)
        case .pair(let laneId):
            let candidates = pairCarryEligibleTeam(laneId: laneId)
            let carryOn = isPairCarryActive(laneId: laneId)
            let adjustOn = isPairAdjust50Active(laneId: laneId)
            return RefreshStateV2(
                f9Tied: candidates.isEmpty && !carryOn && !adjustOn,
                carryActive: carryOn, adjust50Active: adjustOn,
                doublePressActive: isPairDoublePressActive(laneId: laneId),
                carryRequester: pairCarryRequesterByLane[laneId], candidates: candidates)
        }
    }

    /// La tabla de conceptos de un match (F9, B9, Match, Carry, Ajuste 50, Unidades, Total), idéntica a la de
    /// la v1: copia de ResultsSheetView.individualCard/pairCard + buildResumen, con las mismas llamadas.
    func matchResumenV2(for target: UnitLogTarget) -> MatchResumen? {
        func sg(_ v: Int) -> String { v > 0 ? "+\(v)" : "\(v)" }
        func chips(_ vuelta: Int, _ pres: [Int]) -> [String] { [sg(vuelta)] + pres.map(sg) }

        let yo = yoAlias
        let wallet = walletSnapshot().lines.first { line in
            switch target {
            case .individual(let opp): return line.opponentAlias == opp
            case .pair(let laneId):    return line.laneId == laneId
            }
        }

        var jugador = yo, oponente = "", strokes = 0
        var f9V = 0, b9V = 0
        var f9Pres: [Int] = [], b9Pres: [Int] = []
        var carryActive = false, doublePressActive = false, adjust50Active = false
        var carryVuelta = 0, carryPres: [Int] = []
        var entries: [UnitLogEntry] = []
        var sign = 1
        var baseName = "", oppName = ""

        switch target {
        case .individual(let opp):
            oponente = opp
            strokes = individualStrokesConvenio(opponentAlias: opp)
            f9V = individualF9Vuelta(opponentAlias: opp)
            b9V = individualZoomRows(opponentAlias: opp, segmentOverride: "B9").last?.vueltaAccum ?? 0
            f9Pres = individualF9Presion(opponentAlias: opp)
            b9Pres = individualB9Presion(opponentAlias: opp)
            carryActive = isIndividualCarryActive(opponentAlias: opp)
            doublePressActive = isIndividualDoublePressActive(opponentAlias: opp)
            adjust50Active = isIndividualAdjust50Active(opponentAlias: opp)
            carryVuelta = individualCarryResultB9(opponentAlias: opp)
            carryPres = individualCarryPresionB9(opponentAlias: opp)
            for seg in ["F9", "B9"] {
                entries += unitLogEntriesForZoom(segmentOverride: seg, includeIndividual: true, includePair: false)
                    .filter { $0.scope == .individual && $0.vs == opp }
            }
        case .pair(let laneId):
            guard let lane = lanes.first(where: { $0.id == laneId }) else { return nil }
            // La billetera de pareja viene del lado base: la v1 pasa los chips desde la perspectiva de yo
            // y luego los regresa a la del lado base (mismo `sign` dos veces). Se conserva igual.
            // Todo se muestra desde el lado del usuario: si juega contra la base, jugador = su lado y las cifras y el dinero se invierten.
            sign = pairUserSign(lane)
            baseName = lane.base.joined(separator: "+")
            oppName = lane.opp.joined(separator: "+")
            jugador = sign == 1 ? baseName : oppName
            oponente = sign == 1 ? oppName : baseName
            strokes = pairStrokesConvenio(laneId: laneId)
            f9V = pairF9Vuelta(laneId: laneId)
            b9V = pairZoomRows(laneId: laneId, segmentOverride: "B9").last?.vueltaAccum ?? 0
            f9Pres = pairF9Presion(laneId: laneId)
            b9Pres = pairB9Presion(laneId: laneId)
            carryActive = isPairCarryActive(laneId: laneId)
            doublePressActive = isPairDoublePressActive(laneId: laneId)
            adjust50Active = isPairAdjust50Active(laneId: laneId)
            carryVuelta = pairCarryResultB9(laneId: laneId)
            carryPres = pairCarryPresionB9(laneId: laneId)
            for seg in ["F9", "B9"] {
                entries += unitLogEntriesForZoom(segmentOverride: seg, includeIndividual: false, includePair: true)
                    .filter { $0.scope == .parejas && $0.player == baseName && $0.vs == oppName }
            }
        }
        entries.sort { $0.hole < $1.hole }

        let f9 = f9V * sign, b9 = b9V * sign
        let f9p = f9Pres.map { $0 * sign }, b9p = b9Pres.map { $0 * sign }
        let matchRaw = f9 + b9
        let unidades = wallet?.unitsPoints ?? 0
        let roundDone = isRoundComplete()

        let unitLines: [String] = entries.isEmpty ? ["Sin unidades registradas"] : entries.map(\.lineV2)
        let campoTotal = sign * entries.filter { !$0.type.hasPrefix("OYES") }.reduce(0) { $0 + $1.units }
        let oyesTotal = sign * entries.filter { $0.type.hasPrefix("OYES") }.reduce(0) { $0 + $1.units }

        return MatchResumen(
            jugador: jugador, oponente: oponente, strokes: strokes,
            tag: betValues(forOpponent: oponente).vueltaValue,
            carryActivo: carryActive, dobleB9: doublePressActive,
            f9: ConceptoMatch(nombre: "F9", chips: chips(f9, f9p), monto: wallet?.f9Money ?? 0,
                              detalle: ["Vuelta F9: \(sg(f9))", "Presiones F9: " + (f9p.isEmpty ? "—" : f9p.map(sg).joined(separator: " · "))]),
            b9: ConceptoMatch(nombre: "B9", chips: chips(b9, b9p), monto: wallet?.b9Money ?? 0,
                              detalle: ["Vuelta B9: \(sg(b9))", "Presiones B9: " + (b9p.isEmpty ? "—" : b9p.map(sg).joined(separator: " · "))]
                                + (doublePressActive ? ["Doble B9: vuelta y presión de B9 ×2"] : [])),
            match: ConceptoMatch(nombre: "Match", chips: [sg(matchRaw)], monto: wallet?.matchMoney ?? 0,
                                 detalle: ["Suma de F9 + B9: \(sg(matchRaw))",
                                           roundDone ? "Ronda completa: el match ya se cobra" : "Se suma al terminar los 18 hoyos"]),
            carry: ConceptoMatch(nombre: "Carry", chips: chips(carryVuelta * sign, carryPres.map { $0 * sign }), monto: wallet?.carryMoney ?? 0,
                                 detalle: ["Vuelta del Carry B9: \(sg(carryVuelta * sign))",
                                           "Presiones del Carry: " + (carryPres.isEmpty ? "—" : carryPres.map { sg($0 * sign) }.joined(separator: " · ")),
                                           "Carry se paga con la apuesta original (Doble B9 no lo afecta)"]),
            unidades: ConceptoMatch(nombre: "Unidades", chips: [sg(unidades)], monto: wallet?.unitsMoney ?? 0,
                                    detalle: ["Campo \(sg(campoTotal)) · Oyes \(sg(oyesTotal))"] + unitLines),
            ajuste: (adjust50Active && (wallet?.adjust50Money ?? 0) != 0)
                ? ConceptoMatch(nombre: "Ajuste 50", chips: [sg(wallet?.adjust50Points ?? 0)], monto: wallet?.adjust50Money ?? 0,
                                detalle: ["Ajuste 50 activo en B9"])
                : nil
        )
    }

    // MARK: Detalle de unidades (mismo contenido que la v1)

    func unitLogTitleV2(_ target: UnitLogTarget) -> String {
        switch target {
        case .individual(let opp): return "Unidades · \(yoAlias) vs \(opp)"
        case .pair(let laneId):
            guard let lane = lanes.first(where: { $0.id == laneId }) else { return "Unidades · Pareja" }
            return "Unidades · \(lane.base.joined(separator: "+")) vs \(lane.opp.joined(separator: "+"))"
        }
    }

    /// segment: "F9", "B9" o "ALL" (los dos nueves).
    func unitLogEntriesV2(_ target: UnitLogTarget, segment: String?) -> [UnitLogEntry] {
        let segs: [String?] = segment == "ALL" ? ["F9", "B9"] : [segment]
        switch target {
        case .individual(let opp):
            return segs.flatMap { unitLogEntriesForZoom(segmentOverride: $0, includeIndividual: true, includePair: false) }
                .filter { $0.scope == .individual && $0.vs == opp }
                .sorted { $0.hole < $1.hole }
        case .pair(let laneId):
            guard let lane = lanes.first(where: { $0.id == laneId }) else { return [] }
            let player = lane.base.joined(separator: "+")
            let vs = lane.opp.joined(separator: "+")
            return segs.flatMap { unitLogEntriesForZoom(segmentOverride: $0, includeIndividual: false, includePair: true) }
                .filter { $0.scope == .parejas && $0.player == player && $0.vs == vs }
                .sorted { $0.hole < $1.hole }
        }
    }

    // MARK: Acciones — las mismas llamadas que los botones de la v1 (b9RefreshChip)

    /// Carry: si está activo lo cancela; si no, apaga Ajuste 50 y lo activa para `requester`
    /// (individual: el elegible; pareja: el compañero elegido, por defecto el primero elegible).
    func toggleCarryV2(for target: UnitLogTarget, requester: String?) {
        switch target {
        case .individual(let opp):
            if isIndividualCarryActive(opponentAlias: opp) {
                clearIndividualCarryRequest(opponentAlias: opp)
            } else {
                if isIndividualAdjust50Active(opponentAlias: opp) { setIndividualAdjust50(opponentAlias: opp, active: false) }
                if let eligible = individualCarryEligibleRequester(opponentAlias: opp) {
                    setIndividualCarryRequest(opponentAlias: opp, requesterAlias: eligible)
                }
            }
        case .pair(let laneId):
            if isPairCarryActive(laneId: laneId) {
                clearPairCarryRequest(laneId: laneId)
            } else {
                if isPairAdjust50Active(laneId: laneId) { setPairAdjust50(laneId: laneId, active: false) }
                let chosen = requester ?? pairCarryRequesterByLane[laneId] ?? pairCarryEligibleTeam(laneId: laneId).first
                if let alias = chosen { setPairCarryRequest(laneId: laneId, requesterAlias: alias) }
            }
        }
    }

    /// Ajuste 50: si está activo lo apaga; si no, apaga el Carry y lo activa.
    func toggleAdjust50V2(for target: UnitLogTarget) {
        switch target {
        case .individual(let opp):
            if isIndividualAdjust50Active(opponentAlias: opp) {
                setIndividualAdjust50(opponentAlias: opp, active: false)
            } else {
                if isIndividualCarryActive(opponentAlias: opp) { clearIndividualCarryRequest(opponentAlias: opp) }
                setIndividualAdjust50(opponentAlias: opp, active: true)
            }
        case .pair(let laneId):
            if isPairAdjust50Active(laneId: laneId) {
                setPairAdjust50(laneId: laneId, active: false)
            } else {
                if isPairCarryActive(laneId: laneId) { clearPairCarryRequest(laneId: laneId) }
                setPairAdjust50(laneId: laneId, active: true)
            }
        }
    }

    /// Doble B9: se prende/apaga solo (no depende de Carry ni de Ajuste 50).
    func toggleDoublePressV2(for target: UnitLogTarget) {
        switch target {
        case .individual(let opp):
            setIndividualDoublePress(opponentAlias: opp, active: !isIndividualDoublePressActive(opponentAlias: opp))
        case .pair(let laneId):
            setPairDoublePress(laneId: laneId, active: !isPairDoublePressActive(laneId: laneId))
        }
    }
}

// MARK: - El porqué de cada hoyo (zoom hoyo por hoyo)

extension MatchManager {
    /// Una línea por hoyo de un match individual: por qué se ganó, se perdió o se empató, y si ese hoyo abrió una presión.
    /// Solo lectura: sale de las mismas filas que pinta el zoom (`individualZoomRows`). No toca la respuesta hablada del reloj
    /// (`watchWhyV2` queda como está); los dos leen los mismos datos pero cada uno arma su texto.
    func holeWhyV2(opponentAlias opp: String, segment: String) -> [Int: String] {
        let order = playOrder()
        func position(_ hole: Int) -> Int { order.firstIndex(of: hole) ?? Int.max }
        let rows = individualZoomRows(opponentAlias: opp, segmentOverride: segment).sorted { position($0.hole) < position($1.hole) }
        var out: [Int: String] = [:]
        var previousOpen = 0
        for r in rows {
            let mine = r.yoGross, his = r.oppGross
            let net = "neto \(strokesTextV2(r.yoNet)) a \(strokesTextV2(r.oppNet))"
            var text: String
            if r.result > 0 {
                text = mine < his ? "Ganas \(mine) a \(his)" : "Ganas por tu stroke"
            } else if r.result < 0 {
                text = mine > his ? "Pierdes \(mine) a \(his)" : "Pierdes por su stroke"
            } else if mine == his {
                text = "Empate \(mine) a \(his)"
            } else {
                text = "Empate por \(r.yoStrokes > r.oppStrokes ? "tu" : "su") stroke (\(net))"
            }
            // Una presión nueva abierta en este hoyo: se dice cómo va la vuelta.
            if r.openPressures.count > previousOpen {
                let v = r.vueltaAccum
                let state = v > 0 ? "Vas \(v) arriba" : v < 0 ? "Vas \(-v) abajo" : "Vuelta pareja"
                text += ". \(state): abre presión"
            }
            previousOpen = r.openPressures.count
            out[r.hole] = text
        }
        return out
    }
}

// MARK: - Cómo se lee una unidad (log de unidades y desplegable "Unidades" del detalle del match)

extension UnitLogEntry {
    /// Las unidades se guardan desde "tu lado" (`player`): positiva = la hizo tu lado, negativa = el rival (`vs`).
    /// Las de campo en parejas traen al jugador en `detail` ("FER · birdie").
    private var fieldActorV2: String {
        if scope == .parejas, !type.hasPrefix("OYES"), let d = detail, let r = d.range(of: " · ") { return String(d[..<r.lowerBound]) }
        return units > 0 ? player : (vs ?? "rival")
    }

    private func readableV2(_ text: String) -> String { text.replacingOccurrences(of: "_", with: " ").lowercased() }

    /// "Oyes: FER 1º, tú 3º": los puestos salen de `detail` ("rank 3 vs 1" = tú 3, rival 1; en parejas "best 1 vs 2" = lado base 1, rival 2).
    var oyesTextV2: String? {
        guard type.hasPrefix("OYES"), let d = detail else { return nil }
        let words = d.split(separator: " ").map(String.init)
        guard words.count == 4, words[2] == "vs", let mine = Int(words[1]), let his = Int(words[3]),
              words[0] == "rank" || words[0] == "best" else { return nil }
        let me = scope == .parejas ? player : "tú"
        return "Oyes: \(vs ?? "rival") \(his)º, \(me) \(mine)º"
    }

    /// Lo que deja la unidad: en individual se habla de ti ("ganas 1", "pierdes 1"); en parejas, del lado base.
    var effectV2: String {
        let n = abs(units)
        if scope == .parejas { return "\(player) \(units > 0 ? "gana" : "pierde") \(n)" }
        return "\(units > 0 ? "ganas" : "pierdes") \(n)"
    }

    /// (en negritas, resto) de la línea; nil si la unidad no tiene valor (3 Putt, orden de Oyes): ahí no hay quién gane ni pierda.
    var partsV2: (lead: String, rest: String)? {
        guard units != 0 else { return nil }
        if let oyes = oyesTextV2 {
            let lead = "Oyes:"
            return (lead, String(oyes.dropFirst(lead.count + 1)) + " → " + effectV2)
        }
        return (fieldActorV2, readableV2(detail ?? type) + " → " + effectV2)
    }

    /// La línea completa en texto plano: "H14 · FER birdie → pierdes 1". Sin valor: como antes.
    var lineV2: String {
        guard let parts = partsV2 else { return "H\(hole) · \(player) · \(detail ?? type) (0)" }
        return "H\(hole) · \(parts.lead) \(parts.rest)"
    }
}

extension MatchManager {
    /// Encabezado de Resultado: "Al hoyo 14 · B9 en juego" mientras se juega; "Ronda completa · 18 hoyos" cuando ya no queda ninguno por jugar.
    func resultadoProgressTitleV2() -> String {
        if isRoundComplete() { return "Ronda completa · \(playOrder().count) hoyos" }
        guard let last = lastHoleHeldV2() else { return "Sin hoyos anotados" }
        return "Al hoyo \(last) · \(currentSegmentV2) en juego"
    }
}

// MARK: - Corregir tocando un golpe (hoyo por hoyo y Tarjeta)

extension MatchManager {
    /// Celdas incompletas según `HoleAudit` (falta el score, o los putts de quien los lleva): hoyo → jugadores.
    func incompleteCellsV2() -> [Int: Set<String>] {
        var out: [Int: Set<String>] = [:]
        for status in HoleAudit.playedHoles(manager: self) where status.hasWarning {
            out[status.hole] = Set(status.missingScores + status.missingPutts)
        }
        return out
    }

    /// Lo que abre la hoja de corrección al tocar el golpe de un jugador en un hoyo: lo anotado, o el par y 2 putts si falta.
    func correctionTargetV2(hole: Int, alias: String) -> CorrectionTargetV2? {
        guard let player = players.first(where: { $0.alias == alias }) else { return nil }
        let par = getHole(hole)?.par ?? 4
        let score = getScore(hole: hole, player: alias), putts = getPutts(hole: hole, player: alias)
        return CorrectionTargetV2(hole: hole, par: par, alias: alias, playerName: player.name,
                                  score: score > 0 ? score : par, putts: putts > 0 ? putts : 2)
    }
}
