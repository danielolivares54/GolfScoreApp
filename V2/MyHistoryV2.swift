//
//  MyHistoryV2.swift
//  Caddie Score — Vista v2, Paso 9: mis estadísticas (Acumulado = promedio ± desviación · Este match = número de hoyos)
//
//  Mismas cifras que MyHistoryView: salen de MyHistoryData (las fórmulas se movieron tal cual para compartirlas).
//  Datos: histograma de resultados, golpes (medal, bruto) y putts por nueve, promedio vs par por tipo de hoyo,
//  impacto del stroke y oyes/dinero acumulados.
//

import SwiftUI

struct MyHistoryV2: View {
    @Environment(\.dismiss) private var dismiss
    @State private var rounds: [RoundResultFile] = []
    /// Solo para vistas previas: rondas de muestra en lugar de leer closed_rounds del disco.
    private let sampleRounds: [RoundResultFile]?

    init(sampleRounds: [RoundResultFile]? = nil) { self.sampleRounds = sampleRounds }

    private var stats: MyHistoryData.Stats { MyHistoryData.stats(for: rounds) }
    /// rounds viene de la más nueva a la más vieja: first = último match cerrado.
    private var lastFigures: MyHistoryData.RoundFigures? { rounds.first.flatMap { MyHistoryData.figures(for: $0) } }

    var body: some View {
        let stats = self.stats
        ZStack {
            CSV2.background.ignoresSafeArea()
            VStack(spacing: 0) {
                header(matches: stats.matchesCounted)
                ScrollView {
                    VStack(spacing: CSV2.s2) {
                        if rounds.isEmpty {
                            Text("Sin rondas cerradas todavía").font(.v2Body).foregroundStyle(CSV2.secondary)
                                .frame(maxWidth: .infinity).padding(CSV2.s3)
                        } else {
                            histogramCard(stats)
                            strokesPuttsCard
                            parTypeCard(stats)
                            strokeImpactCard(stats)
                            moneyCard(stats)
                        }
                    }
                    .padding(CSV2.s2)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)   // columnas de ancho fijo: la tabla crece hasta XXXL
        .onAppear { rounds = sampleRounds ?? RoundResultFile.loadAll() }
    }

    private func header(matches: Int) -> some View {
        HStack {
            BackButtonV2 { dismiss() }
            Spacer()
            Text("Mi historial · \(matches) match\(matches == 1 ? "" : "es")").font(.v2Name).foregroundStyle(CSV2.ink)
        }
        .padding(.horizontal, CSV2.s2)
    }

    // MARK: Piezas

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        CardV2 {
            VStack(alignment: .leading, spacing: 12) { content() }
                .padding(CSV2.s2).frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text).capsStyleV2()
    }

    private func columnHeader(_ accumulated: String, last: String = "Este match") -> some View {
        HStack {
            Spacer()
            Text(accumulated).frame(width: 112, alignment: .trailing)
            Text(last).frame(width: 84, alignment: .trailing)
        }
        .capsStyleV2()
    }

    private func twoColRow(_ label: String, acc: String, last: String, color: Color = CSV2.ink) -> some View {
        HStack {
            Text(label).font(.v2Body).foregroundStyle(CSV2.secondary)
            Spacer()
            Text(acc).font(.system(.body, weight: .bold).monospacedDigit()).foregroundStyle(color)
                .frame(width: 112, alignment: .trailing)
            Text(last).font(.system(.body, weight: .bold).monospacedDigit()).foregroundStyle(color)
                .frame(width: 84, alignment: .trailing)
        }
    }

    /// "40.5 ± 2.1" para golpes y putts.
    private func averageText(_ spread: MyHistoryData.Spread?) -> String {
        guard let spread else { return "—" }
        let mean = String(format: "%.1f", spread.mean)
        return spread.std.map { "\(mean) ± \(String(format: "%.1f", $0))" } ?? mean
    }

    private func valueRow(_ label: String, _ value: String, color: Color = CSV2.ink) -> some View {
        HStack {
            Text(label).font(.v2Body).foregroundStyle(CSV2.secondary)
            Spacer()
            Text(value).font(.system(.title3, weight: .bold).monospacedDigit()).foregroundStyle(color)
        }
    }

    // MARK: Resultados por hoyo (número de hoyos, no porcentaje)

    /// Acumulado: promedio de hoyos por ronda ± σ. Este match: los hoyos de la última ronda cerrada.
    private func countRow(_ label: String, _ keyPath: KeyPath<MyHistoryData.ScoreCounts, Int>, color: Color) -> some View {
        let acc = MyHistoryData.countSpread(rounds: rounds, keyPath)
        let last = lastFigures.flatMap { $0.counts.total > 0 ? "\($0.counts[keyPath: keyPath])" : nil }
        return twoColRow(label, acc: averageText(acc), last: last ?? "—", color: color)
    }

    private func histogramCard(_ stats: MyHistoryData.Stats) -> some View {
        card {
            caption("Hoyos por resultado")
            columnHeader("Prom. ± σ")
            countRow("Birdie o menos", \.birdieOrLess, color: CSV2.green)
            countRow("Par", \.par, color: CSV2.ink)
            countRow("Bogey", \.bogey, color: CSV2.red)
            countRow("Doble bogey", \.double, color: CSV2.red)
            countRow("Triple o más", \.tripleOrMore, color: CSV2.red)
            Text("Acumulado: promedio de hoyos por ronda ± desviación estándar (con 2 o más rondas cerradas). Este match: los hoyos de la última ronda cerrada.")
                .font(.v2Label).foregroundStyle(CSV2.secondary)
        }
    }

    // MARK: Golpes y putts (promedio por ronda y último match)

    private func averageRow(_ label: String, _ keyPath: KeyPath<MyHistoryData.RoundFigures, Int?>) -> some View {
        let acc = MyHistoryData.figureSpread(rounds: rounds, keyPath)
        let last = lastFigures?[keyPath: keyPath].map { "\($0)" } ?? "—"
        return twoColRow(label, acc: averageText(acc), last: last)
    }

    private var strokesPuttsCard: some View {
        card {
            caption("Golpes (medal, bruto)")
            columnHeader("Prom. ± σ")
            averageRow("F9", \.strokesF9)
            averageRow("B9", \.strokesB9)
            averageRow("Total 18", \.strokesTotal)
            RowDividerV2()
            caption("Putts")
            columnHeader("Prom. ± σ")
            averageRow("F9", \.puttsF9)
            averageRow("B9", \.puttsB9)
            averageRow("Total 18", \.puttsTotal)
            Text("F9 y B9 siguen el orden de juego de cada ronda. Solo cuentan rondas con ese nueve completo.")
                .font(.v2Label).foregroundStyle(CSV2.secondary)
        }
    }

    // MARK: Promedio vs par por tipo de hoyo

    private func parTypeRow(_ label: String, par: Int, _ stats: MyHistoryData.Stats) -> some View {
        HStack {
            Text(label).font(.v2Body).foregroundStyle(CSV2.secondary)
            Spacer()
            if let avg = stats.average(forPar: par) {
                Text(avg >= 0 ? "+\(String(format: "%.1f", avg))" : String(format: "%.1f", avg))
                    .font(.system(.title3, weight: .bold).monospacedDigit())
                    .foregroundStyle(avg > 0.05 ? CSV2.red : avg < -0.05 ? CSV2.green : CSV2.ink)
                if let dev = stats.stdDev(forPar: par) {
                    Text("± \(String(format: "%.1f", dev))").font(.v2Label).foregroundStyle(CSV2.secondary)
                }
            } else {
                Text("—").font(.system(.title3, weight: .bold)).foregroundStyle(CSV2.secondary)
            }
        }
    }

    private func parTypeCard(_ stats: MyHistoryData.Stats) -> some View {
        card {
            caption("Promedio vs. par por tipo de hoyo")
            parTypeRow("Par 3", par: 3, stats)
            parTypeRow("Par 4", par: 4, stats)
            parTypeRow("Par 5", par: 5, stats)
            Text("Promedio de golpes vs. par · ± desviación estándar (qué tan parejo juegas ese tipo de hoyo).")
                .font(.v2Label).foregroundStyle(CSV2.secondary)
        }
    }

    // MARK: Impacto del stroke

    private func strokeImpactCard(_ stats: MyHistoryData.Stats) -> some View {
        card {
            caption("Impacto del stroke")
            valueRow("Cuando recibo — gano o empato", "\(Int((stats.receiveWinOrTiePct * 100).rounded()))%", color: CSV2.green)
            valueRow("   Decidió victoria", "\(stats.receiveDecidedWin)", color: CSV2.green)
            valueRow("   Decidió empate", "\(stats.receiveDecidedTie)", color: CSV2.unitFg)
            valueRow("   No fue factor", "\(stats.receiveNoFactor)", color: CSV2.secondary)
            RowDividerV2()
            valueRow("Cuando doy — igual gano o empato", "\(Int((stats.giveWinOrTiePct * 100).rounded()))%", color: CSV2.green)
            Text("de \(stats.giveTotal) hoyos donde le di stroke a un rival").font(.v2Label).foregroundStyle(CSV2.secondary)
        }
    }

    // MARK: Oyes y dinero

    private func moneyCard(_ stats: MyHistoryData.Stats) -> some View {
        let last = rounds.first.map { MyHistoryData.money(for: $0) }
        return card {
            caption("Dinero acumulado")
            columnHeader("Acumulado")
            moneyRow("Individual", stats.moneyIndividual, last: last?.individual)
            moneyRow("Parejas", stats.moneyParejas, last: last?.parejas)
            moneyRow("Total", stats.moneyTotal, last: last?.total, big: true)
        }
    }

    private func moneyRow(_ label: String, _ acc: Int, last: Int?, big: Bool = false) -> some View {
        HStack {
            Text(label).font(.v2Body).foregroundStyle(CSV2.secondary)
            Spacer()
            MoneyTextV2(amount: acc, size: big ? 22 : 18, weight: .semibold).frame(width: 112, alignment: .trailing)
            Group {
                if let last { MoneyTextV2(amount: last, size: big ? 22 : 18, weight: .semibold) }
                else { Text("—").font(.v2Body).foregroundStyle(CSV2.secondary) }
            }
            .frame(width: 84, alignment: .trailing)
        }
    }
}

// MARK: - Datos de "Mi Historial"
//
// Las cifras salen de las rondas cerradas (closed_rounds/*.json). Antes vivían en RoundHistoryView (v1, eliminada).

enum MyHistoryData {
    enum HoleResult { case win, tie, loss }

    // Conteo de hoyos por resultado vs. par. "Doble o peor" se separó en Doble (+2), Triple (+3)
    // y +4 o más para ver cuánto pesa cada tipo de desastre.
    struct ScoreCounts {
        var eagleOrBetter = 0, birdie = 0, par = 0, bogey = 0, double = 0, triple = 0, quadOrMore = 0
        var total: Int { eagleOrBetter + birdie + par + bogey + double + triple + quadOrMore }
        // Las cinco categorías de la estadística del match (Vista v2): birdie o menos, par, bogey, doble, triple o más.
        var birdieOrLess: Int { eagleOrBetter + birdie }
        var tripleOrMore: Int { triple + quadOrMore }

        mutating func add(diff: Int) {
            switch diff {
            case ..<(-1): eagleOrBetter += 1
            case -1:      birdie += 1
            case 0:       par += 1
            case 1:       bogey += 1
            case 2:       double += 1
            case 3:       triple += 1
            default:      quadOrMore += 1
            }
        }
    }

    // Cifras de UNA ronda cerrada (mías = round.players.first). F9/B9 siguen el orden de juego de
    // esa ronda (su startHole). Un nueve incompleto deja el valor en nil — no se promedia.
    struct RoundFigures {
        var counts = ScoreCounts()
        var strokesF9: Int?, strokesB9: Int?, strokesTotal: Int?
        var puttsF9: Int?, puttsB9: Int?, puttsTotal: Int?
    }

    static func figures(for round: RoundResultFile) -> RoundFigures? {
        guard let yo = round.players.first,
              let course = CourseCatalog.all.first(where: { $0.id == round.courseId }) else { return nil }
        let parByHole = Dictionary(course.holes.map { ($0.number, $0.par) }, uniquingKeysWith: { a, _ in a })

        var f = RoundFigures()
        for (holeStr, gross) in yo.scores {
            guard let holeNum = Int(holeStr), let par = parByHole[holeNum] else { continue }
            f.counts.add(diff: gross - par)
        }

        let start = max(1, min(18, round.startHole))
        let order = (0..<18).map { ((start - 1 + $0) % 18) + 1 }
        func sum(_ values: [String: Int], _ holes: ArraySlice<Int>) -> Int? {
            var total = 0
            for hole in holes {
                guard let v = values["\(hole)"], v > 0 else { return nil }
                total += v
            }
            return total
        }
        f.strokesF9 = sum(yo.scores, order[0..<9])
        f.strokesB9 = sum(yo.scores, order[9..<18])
        if let a = f.strokesF9, let b = f.strokesB9 { f.strokesTotal = a + b }
        f.puttsF9 = sum(yo.putts, order[0..<9])
        f.puttsB9 = sum(yo.putts, order[9..<18])
        if let a = f.puttsF9, let b = f.puttsB9 { f.puttsTotal = a + b }
        return f
    }

    struct Stats {
        var counts = ScoreCounts()
        var oyesWins = 0
        var moneyIndividual = 0
        var moneyParejas = 0
        // Hoyos donde YO recibí el stroke de ese rival
        var receiveDecidedWin = 0, receiveDecidedTie = 0, receiveNoFactor = 0
        // Hoyos donde YO le di el stroke a ese rival
        var giveWinOrTie = 0, giveTotal = 0
        var matchesCounted = 0
        // Diferencial (gross - par) de cada hoyo que jugué, agrupado por tipo de hoyo —
        // para el promedio y desviación estándar por par 3/4/5.
        var diffsByPar: [Int: [Int]] = [3: [], 4: [], 5: []]

        var moneyTotal: Int { moneyIndividual + moneyParejas }
        var receiveTotal: Int { receiveDecidedWin + receiveDecidedTie + receiveNoFactor }
        var receiveWinOrTiePct: Double {
            guard receiveTotal > 0 else { return 0 }
            return Double(receiveDecidedWin + receiveDecidedTie + (receiveNoFactor / 2)) / Double(receiveTotal)
        }
        var giveWinOrTiePct: Double {
            guard giveTotal > 0 else { return 0 }
            return Double(giveWinOrTie) / Double(giveTotal)
        }

        func average(forPar par: Int) -> Double? {
            let diffs = diffsByPar[par] ?? []
            guard !diffs.isEmpty else { return nil }
            return Double(diffs.reduce(0, +)) / Double(diffs.count)
        }

        // Desviación estándar poblacional — qué tan parejo juegas ese tipo de hoyo (bajo = consistente).
        func stdDev(forPar par: Int) -> Double? {
            let diffs = diffsByPar[par] ?? []
            guard diffs.count > 1, let mean = average(forPar: par) else { return nil }
            let variance = diffs.reduce(0.0) { $0 + pow(Double($1) - mean, 2) } / Double(diffs.count)
            return variance.squareRoot()
        }
    }

    static func stats(for rounds: [RoundResultFile]) -> Stats {
        var s = Stats()
        s.matchesCounted = rounds.count
        for round in rounds {
            guard let yo = round.players.first,
                  let course = CourseCatalog.all.first(where: { $0.id == round.courseId }) else { continue }
            let holesByNumber = Dictionary(uniqueKeysWithValues: course.holes.map { ($0.number, $0) })

            for (holeStr, gross) in yo.scores {
                guard let holeNum = Int(holeStr), let hole = holesByNumber[holeNum] else { continue }
                let diff = gross - hole.par
                s.counts.add(diff: diff)
                s.diffsByPar[hole.par, default: []].append(diff)
            }

            s.oyesWins += round.oyesWinsByAlias?[yo.alias] ?? 0

            // Dinero — individual y parejas por separado, se muestran los dos.
            for line in round.lines {
                if line.scope == "individual" { s.moneyIndividual += line.totalMoney }
                else if line.scope == "parejas" { s.moneyParejas += line.totalMoney }
            }

            for opp in round.players where opp.alias != yo.alias {
                for (holeStr, oppGross) in opp.scores {
                    guard let holeNum = Int(holeStr), let hole = holesByNumber[holeNum],
                          let yoGross = yo.scores[holeStr] else { continue }
                    let strokeCount = MatchManager.distributedStrokes(
                        total: abs(opp.strokesVsBase), hole: hole.number,
                        startHole: round.startHole, holes: course.holes)
                    guard strokeCount > 0.001 else { continue }
                    let yoReceives = opp.strokesVsBase < 0  // negativo = él me da el golpe a mí
                    let rawResult = Self.result(yoGross: Double(yoGross), oppGross: Double(oppGross))

                    if yoReceives {
                        let adjResult = Self.result(yoGross: Double(yoGross) - strokeCount, oppGross: Double(oppGross))
                        if rawResult == .loss, adjResult == .win {
                            s.receiveDecidedWin += 1
                        } else if rawResult == .loss, adjResult == .tie {
                            s.receiveDecidedTie += 1
                        } else {
                            s.receiveNoFactor += 1
                        }
                    } else {
                        s.giveTotal += 1
                        if rawResult == .win || rawResult == .tie { s.giveWinOrTie += 1 }
                    }
                }
            }
        }
        return s
    }

    static func result(yoGross: Double, oppGross: Double) -> HoleResult {
        if yoGross < oppGross - 0.001 { return .win }
        if yoGross > oppGross + 0.001 { return .loss }
        return .tie
    }
}

// Promedio, desviación estándar y porcentajes (estadísticas de la v2).
// Acumulado = promedio de las rondas cerradas ± desviación estándar (poblacional, igual que "vs. par por tipo de hoyo");
// la desviación necesita al menos 2 rondas. "Este match" = la última ronda cerrada. Solo cuentan rondas CERRADAS.

extension MyHistoryData {
    struct Spread: Equatable {
        let mean: Double
        let std: Double?     // nil con una sola ronda
    }

    static func spread(_ values: [Double]) -> Spread? {
        guard !values.isEmpty else { return nil }
        let mean = values.reduce(0, +) / Double(values.count)
        guard values.count > 1 else { return Spread(mean: mean, std: nil) }
        let variance = values.reduce(0.0) { $0 + pow($1 - mean, 2) } / Double(values.count)
        return Spread(mean: mean, std: variance.squareRoot())
    }

    /// % de los hoyos de UNA ronda que fueron de ese resultado (nil si la ronda no tiene hoyos).
    static func percent(_ counts: ScoreCounts, _ keyPath: KeyPath<ScoreCounts, Int>) -> Double? {
        guard counts.total > 0 else { return nil }
        return Double(counts[keyPath: keyPath]) / Double(counts.total) * 100
    }

    /// Promedio y desviación del NÚMERO de hoyos de ese resultado por ronda (no porcentual).
    static func countSpread(rounds: [RoundResultFile], _ keyPath: KeyPath<ScoreCounts, Int>) -> Spread? {
        spread(rounds.compactMap { figures(for: $0) }.filter { $0.counts.total > 0 }.map { Double($0.counts[keyPath: keyPath]) })
    }

    /// Promedio y desviación (en %) de ese resultado a lo largo de las rondas.
    static func percentSpread(rounds: [RoundResultFile], _ keyPath: KeyPath<ScoreCounts, Int>) -> Spread? {
        spread(rounds.compactMap { figures(for: $0) }.compactMap { percent($0.counts, keyPath) })
    }

    /// Promedio y desviación de golpes o putts por nueve / 18 (solo rondas con ese nueve completo).
    static func figureSpread(rounds: [RoundResultFile], _ keyPath: KeyPath<RoundFigures, Int?>) -> Spread? {
        spread(rounds.compactMap { figures(for: $0) }.compactMap { $0[keyPath: keyPath] }.map(Double.init))
    }

    /// Dinero de UNA ronda cerrada: individual, parejas y total.
    static func money(for round: RoundResultFile) -> (individual: Int, parejas: Int, total: Int) {
        var individual = 0, parejas = 0
        for line in round.lines {
            if line.scope == "individual" { individual += line.totalMoney }
            else if line.scope == "parejas" { parejas += line.totalMoney }
        }
        return (individual, parejas, individual + parejas)
    }
}

#if DEBUG
#Preview("MyHistoryV2 · rondas de muestra") {
    MyHistoryV2(sampleRounds: HistorySamplesV2.rounds)
}
#endif
