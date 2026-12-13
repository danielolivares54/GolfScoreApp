//
//  HistorialV2.swift
//  Caddie Score — Vista v2, Paso 9: historial de rondas cerradas
//
//  Mismos datos que RoundHistoryView (closed_rounds/*.json): fecha, campo, hoyo de salida, total, y por rival el
//  dinero, F9/B9, resultado del match y los strokes de esa ronda. Los strokes van en una línea azul
//  ("DAN recibe 8 → próximo: recibe 7"); la parte de "próximo" solo aparece en la ronda más reciente contra cada rival.
//  Individuales y parejas van en grupos separados, cada uno con su subtotal.
//

import SwiftUI

struct HistorialV2: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var directory = PlayerDirectoryStore.shared
    @State private var rounds: [RoundResultFile] = []
    @State private var selectedPlayerName: String
    @State private var showStats = false
    @State private var showPicker = false

    /// Solo para vistas previas: rondas de muestra en lugar de leer closed_rounds del disco.
    private let sampleRounds: [RoundResultFile]?

    init(initialPlayerName: String = "Todos", sampleRounds: [RoundResultFile]? = nil) {
        _selectedPlayerName = State(initialValue: initialPlayerName)
        self.sampleRounds = sampleRounds
    }

    // MARK: Datos (mismas reglas que la v1)

    private func name(for round: RoundResultFile, alias: String?) -> String? {
        guard let alias else { return nil }
        return round.players.first { $0.alias == alias }?.name
    }

    private var playerNames: [String] {
        var names = Set<String>()
        for round in rounds {
            for line in round.lines where line.scope == "individual" {
                if let n = name(for: round, alias: line.opponentAlias) { names.insert(n) }
            }
        }
        for entry in directory.entries where entry.active { names.insert(entry.name) }
        return ["Todos"] + names.sorted()
    }

    private var filteredRounds: [RoundResultFile] {
        guard selectedPlayerName != "Todos" else { return rounds }
        return rounds.filter { round in
            round.lines.contains { $0.scope == "individual" && name(for: round, alias: $0.opponentAlias) == selectedPlayerName }
        }
    }

    /// La ronda más reciente contra cada rival define el stroke del próximo match (rounds viene de más nueva a más vieja).
    private var mostRecentRoundIdByName: [String: String] {
        var out: [String: String] = [:]
        for round in rounds {
            for line in round.lines where line.scope == "individual" {
                if let n = name(for: round, alias: line.opponentAlias), out[n] == nil { out[n] = round.roundId }
            }
        }
        return out
    }

    // MARK: Cuerpo

    var body: some View {
        // Una vez por render (no por ronda ni por rival): las rondas a mostrar y cuál es la más reciente de cada rival.
        let shownRounds = filteredRounds
        let latest = mostRecentRoundIdByName
        return ZStack {
            CSV2.background.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: CSV2.s2) {
                        if shownRounds.isEmpty {
                            Text("Sin rondas cerradas todavía").font(.v2Body).foregroundStyle(CSV2.secondary)
                                .frame(maxWidth: .infinity).padding(CSV2.s3)
                        }
                        ForEach(shownRounds, id: \.roundId) { roundCard($0, latestRoundByName: latest) }
                    }
                    .padding(CSV2.s2)
                }
            }
        }
        .onAppear { rounds = sampleRounds ?? RoundResultFile.loadAll() }
        .sheet(isPresented: $showPicker) { playerPicker }
        .sheet(isPresented: $showStats) { MyHistoryV2(sampleRounds: sampleRounds) }
    }

    private var header: some View {
        HStack(spacing: CSV2.s1) {
            BackButtonV2 { dismiss() }
            Spacer()
            Text("Historial").font(.v2Name).foregroundStyle(CSV2.ink)
            Spacer()
            Button { showPicker = true } label: {
                HStack(spacing: 4) {
                    Text(selectedPlayerName).font(.v2Body).lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(.caption, weight: .bold))
                }
                .foregroundStyle(CSV2.green).frame(minHeight: CSV2.minTap)
            }
            .buttonStyle(.plain)
            Button { showStats = true } label: {
                Image(systemName: "chart.bar.fill").font(.system(.title3)).foregroundStyle(CSV2.green)
                    .frame(width: CSV2.minTap, height: CSV2.minTap)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mi historial")
        }
        .padding(.horizontal, CSV2.s2)
    }

    private var playerPicker: some View {
        ZStack {
            CSV2.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("Filtrar por rival").font(.v2Name).foregroundStyle(CSV2.ink)
                    Spacer()
                    PrimaryButtonV2(title: "Cerrar") { showPicker = false }
                }
                .padding(CSV2.s2)
                ScrollView {
                    CardV2 {
                        VStack(spacing: 0) {
                            ForEach(Array(playerNames.enumerated()), id: \.offset) { index, name in
                                if index > 0 { RowDividerV2() }
                                Button {
                                    selectedPlayerName = name
                                    showPicker = false
                                } label: {
                                    HStack {
                                        Text(name).font(.v2Body).foregroundStyle(CSV2.ink)
                                        Spacer()
                                        if name == selectedPlayerName {
                                            Image(systemName: "checkmark").font(.system(.callout, weight: .bold)).foregroundStyle(CSV2.green)
                                        }
                                    }
                                    .padding(.horizontal, CSV2.s2).frame(minHeight: 56).contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, CSV2.s2)
                }
            }
        }
    }

    // MARK: Tarjeta de ronda

    private func roundCard(_ round: RoundResultFile, latestRoundByName: [String: String]) -> some View {
        let filtered = selectedPlayerName != "Todos"
        let individual = round.lines.filter { line in
            guard line.scope == "individual" else { return false }
            return !filtered || name(for: round, alias: line.opponentAlias) == selectedPlayerName
        }
        // Con un rival filtrado solo cuentan sus líneas; sin filtro, individuales y parejas van separados.
        let pairs = filtered ? [] : round.lines.filter { $0.scope == "parejas" }
        let individualTotal = individual.reduce(0) { $0 + $1.totalMoney }
        let pairsTotal = pairs.reduce(0) { $0 + $1.totalMoney }
        return CardV2 {
            VStack(spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(round.date) · \(round.courseName)").font(.v2Name).foregroundStyle(CSV2.ink)
                        Text("Sale H\(round.startHole)").font(.v2Label).foregroundStyle(CSV2.secondary)
                    }
                    Spacer()
                    MoneyTextV2(amount: individualTotal + pairsTotal, size: 22, weight: .semibold)
                }
                .padding(.horizontal, CSV2.s2).padding(.vertical, 12)
                if !individual.isEmpty {
                    sectionHeader("Individual", total: individualTotal)
                    ForEach(Array(individual.enumerated()), id: \.offset) { _, line in
                        RowDividerV2()
                        rivalRow(round: round, line: line, latestRoundByName: latestRoundByName)
                    }
                }
                if !pairs.isEmpty {
                    sectionHeader("Parejas", total: pairsTotal)
                    ForEach(Array(pairs.enumerated()), id: \.offset) { _, line in
                        RowDividerV2()
                        pairRow(round: round, line: line)
                    }
                }
                if let notes = round.notes, !notes.isEmpty, !filtered {
                    sectionHeader("Notas", total: nil)
                    ForEach(Array(notes.enumerated()), id: \.offset) { _, note in
                        RowDividerV2()
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(note.hole == 0 ? "Cierre" : "H\(note.hole)").font(.v2Body).foregroundStyle(CSV2.ink)
                            Text(note.alias).font(.v2Label).bold().foregroundStyle(CSV2.ink)
                            Text(note.text).font(.v2Label).foregroundStyle(CSV2.secondary)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, CSV2.s2).padding(.vertical, 10)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: CSV2.rCard))
        }
    }

    private func sectionHeader(_ title: String, total: Int?) -> some View {
        HStack {
            Text(title).capsStyleV2()
            Spacer()
            if let total { MoneyTextV2(amount: total, size: 14, weight: .semibold) }
        }
        .padding(.horizontal, CSV2.s2).padding(.vertical, 8)
        .background(CSV2.background.opacity(0.6))
        .overlay(alignment: .top) { RowDividerV2() }
    }

    /// Una pareja: "con FER" / "RIC – ANS", resultado del match en palabras y dinero (sin F9/B9: no se archivan para parejas).
    private func pairRow(round: RoundResultFile, line: RoundResultLine) -> some View {
        let yo = round.players.first?.alias ?? "DAN"
        let sides = line.label.split(separator: "/").map { $0.split(separator: "+").map(String.init) }
        let base = sides.first ?? [], opp = sides.count > 1 ? sides[1] : []
        let mine = base.contains(yo) ? base : opp
        let rivals = base.contains(yo) ? opp : base
        let partners = mine.filter { $0 != yo }
        let match = line.matchPoints > 0 ? "match ganado" : line.matchPoints < 0 ? "match perdido" : "match empatado"
        let color = line.matchPoints > 0 ? CSV2.green : line.matchPoints < 0 ? CSV2.red : CSV2.secondary
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(partners.isEmpty ? "Pareja" : "con " + partners.joined(separator: " – ")).font(.v2Body).foregroundStyle(CSV2.ink)
                    if !rivals.isEmpty { Text(rivals.joined(separator: " – ")).font(.v2Label).foregroundStyle(CSV2.secondary) }
                }
                Spacer()
                MoneyTextV2(amount: line.totalMoney, size: 17, weight: .semibold)
            }
            Text(match).font(.v2Label).foregroundStyle(color)
        }
        .padding(.horizontal, CSV2.s2).padding(.vertical, 12)
    }

    private func rivalRow(round: RoundResultFile, line: RoundResultLine, latestRoundByName: [String: String]) -> some View {
        let rivalName = name(for: round, alias: line.opponentAlias)
        let yoAlias = round.players.first?.alias ?? "DAN"
        let strokes = round.players.first { $0.alias == line.opponentAlias }?.strokesVsBase ?? 0
        let live = rivalName.flatMap { n in directory.entries.first { $0.name == n }?.strokesVsBase }
        let rival = line.opponentAlias ?? "—"
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(rivalName ?? rival).font(.v2Body).foregroundStyle(CSV2.ink)
                Spacer()
                MoneyTextV2(amount: line.totalMoney, size: 17, weight: .semibold)
            }
            resultLine(line)
            HStack(spacing: 6) {
                Circle().fill(CSV2.stroke).frame(width: 9, height: 9).opacity(abs(strokes) > 0.001 ? 1 : 0.35)
                Text(strokesLine(strokes: strokes, rival: rival, yo: yoAlias, next: nextStrokes(after: round, rivalName: rivalName, live: live)))
                    .font(.v2Label).foregroundStyle(CSV2.stroke)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, CSV2.s2).padding(.vertical, 12)
    }

    /// Todos los números del match, con las mismas etiquetas que el reloj y el iPhone: "F9 2 · B9 -1 · Pres 1 · Match 1 · Unid 0 · ganado".
    private func resultLine(_ line: RoundResultLine) -> Text {
        func number(_ label: String, _ value: Int?) -> Text {
            let n: Text
            if let v = value {
                n = Text("\(v)").foregroundStyle(v > 0 ? CSV2.green : v < 0 ? CSV2.red : CSV2.secondary)
            } else {
                n = Text("—").foregroundStyle(CSV2.secondary)
            }
            return Text("\(label) ").foregroundStyle(CSV2.secondary) + n
        }
        let dot = Text("  ·  ").foregroundStyle(CSV2.secondary)
        let verdict = line.matchPoints > 0 ? "ganado" : line.matchPoints < 0 ? "perdido" : "empatado"
        let color = line.matchPoints > 0 ? CSV2.green : line.matchPoints < 0 ? CSV2.red : CSV2.secondary
        var text = number("F9", line.f9Points) + dot + number("B9", line.b9Points)
            + dot + number("Pres", line.presionPoints)
        if line.carryActive { text = text + dot + number("Carry", line.carryPoints) }
        text = text + dot + number("Match", line.matchPoints)
        if line.unitsPoints != 0 { text = text + dot + number("Unid", line.unitsPoints) }
        return (text + dot + Text(verdict).foregroundStyle(color)).font(.v2Label)
    }

    /// "ROB recibe 8 → siguiente: recibe 7": los strokes de ese match y los del siguiente contra el mismo rival
    /// (la ronda más nueva que sigue en la lista; si no hay, lo que dice el directorio hoy).
    private func strokesLine(strokes: Double, rival: String, yo: String, next: Double?) -> String {
        func phrase(_ value: Double) -> String {
            guard abs(value) > 0.001 else { return "sin strokes" }
            return "\(value > 0 ? rival : yo) recibe \(strokesTextV2(value))"
        }
        var text = phrase(strokes)
        if let next {
            // Misma redacción corta: si no cambia quién recibe basta con la cantidad.
            let sameSide = (next > 0) == (strokes > 0) && abs(next) > 0.001 && abs(strokes) > 0.001
            text += " → siguiente: " + (sameSide ? "recibe \(strokesTextV2(next))" : phrase(next))
        }
        return text
    }

    /// Los strokes del match que sigue contra ese rival: la ronda más nueva con él (`rounds` va de nueva a vieja), o el directorio.
    private func nextStrokes(after round: RoundResultFile, rivalName: String?, live: Double?) -> Double? {
        guard let rivalName, let index = rounds.firstIndex(where: { $0.roundId == round.roundId }) else { return live }
        for newer in rounds[..<index].reversed() {
            if let line = newer.lines.first(where: { $0.scope == "individual" && name(for: newer, alias: $0.opponentAlias) == rivalName }),
               let value = newer.players.first(where: { $0.alias == line.opponentAlias })?.strokesVsBase {
                return value
            }
        }
        return live
    }
}

#if DEBUG
/// Rondas de muestra (CGM) para las vistas previas: una del 20 oct saliendo en el 10 y una del 13 oct.
enum HistorySamplesV2 {
    static var rounds: [RoundResultFile] {
        let course = CourseCatalog.default
        func scores(extra: Int) -> [String: Int] {
            Dictionary(uniqueKeysWithValues: course.holes.map { ("\($0.number)", $0.par + ($0.number >= 10 ? extra : 0)) })
        }
        func putts() -> [String: Int] { Dictionary(uniqueKeysWithValues: course.holes.map { ("\($0.number)", 2) }) }
        func line(_ rival: String, _ f9: Int, _ b9: Int, _ match: Int, _ money: Int) -> RoundResultLine {
            RoundResultLine(label: rival, scope: "individual", opponentAlias: rival, vueltaPoints: f9 + b9, presionPoints: 0,
                            carryPoints: 0, carryActive: false, matchPoints: match, unitsPoints: 0, vueltaMoney: 0,
                            presionMoney: 0, carryMoney: 0, matchMoney: 0, unitsMoney: 0, totalMoney: money,
                            f9Points: f9, b9Points: b9)
        }
        func pairLine(_ match: Int, _ money: Int) -> RoundResultLine {
            RoundResultLine(label: "DAN+FER/RIC+ANS", scope: "parejas", opponentAlias: nil, vueltaPoints: 0, presionPoints: 0,
                            carryPoints: 0, carryActive: false, matchPoints: match, unitsPoints: 0, vueltaMoney: 0,
                            presionMoney: 0, carryMoney: 0, matchMoney: 0, unitsMoney: 0, totalMoney: money)
        }
        func round(_ id: String, _ date: String, start: Int, rob: Double, fer: Double, closed: TimeInterval, extra: Int = 1) -> RoundResultFile {
            RoundResultFile(
                roundId: id, date: date, courseId: course.id, courseName: course.name, startHole: start,
                players: [
                    RoundResultPlayer(alias: "DAN", name: "Daniel", strokesVsBase: 0, scores: scores(extra: extra), putts: putts()),
                    RoundResultPlayer(alias: "ROB", name: "Roberto", strokesVsBase: rob, scores: scores(extra: 0), putts: [:]),
                    RoundResultPlayer(alias: "FER", name: "Fernando", strokesVsBase: fer, scores: scores(extra: 1), putts: [:]),
                ],
                lines: [line("ROB", 2, -1, 1, 425), line("FER", -1, -2, -1, -300), pairLine(1, 350)],
                totalMoney: 475, closedAt: Date(timeIntervalSinceNow: closed), oyesWinsByAlias: ["DAN": 2])
        }
        return [round("a", "20 oct", start: 10, rob: -8, fer: 3, closed: -86_400),
                round("b", "13 oct", start: 1, rob: -9, fer: 0, closed: -7 * 86_400, extra: 2)]
    }
}

#Preview("HistorialV2 · rondas de muestra") {
    HistorialV2(sampleRounds: HistorySamplesV2.rounds)
}
#endif
