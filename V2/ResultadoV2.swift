//
//  ResultadoV2.swift
//  Caddie Score — Vista v2, fase P1: pantalla Resultado (solo lectura)
//
//  Mismos números que la v1: todo sale de MatchManager.resultadoRowsV2() (que llama las mismas
//  funciones que ResultsSheetView). Tocar una fila abre el detalle hoyo por hoyo que ya existe
//  (MatchZoomView). Diseño: DESIGN_SPEC.md §3.5 — sin "vs", golpes en palabras, hasta 3 parejas.
//

import SwiftUI

struct ResultadoV2: View {
    @ObservedObject var matchManager: MatchManager
    @Environment(\.dismiss) private var dismiss
    /// Match abierto a pantalla completa (MatchDetailV2: todo lo de la v1 + botones Carry/Ajuste 50/Doble B9).
    @State private var detailRow: MatchManager.ResultadoRowV2?
    /// Log de unidades del match tocado en la columna Unid (misma vista que la v1: UnitLogDetailView).
    @State private var unitLogRow: MatchManager.ResultadoRowV2?
    /// Hoyo actual COMPARTIDO con la v1 y HoleScreenV2 (para la etiqueta "‹ Hoyo N").
    @AppStorage(AppKeys.currentHoleIndex) private var currentHoleIndex = 0
    /// La hoja "Empieza el B9" (refresh y apuesta de cada match): se puede volver a abrir desde aquí durante todo el B9.
    @State private var showB9Inicio = false
    /// Desglose del total por match (individuales y parejas).
    @State private var totalExpanded = false

    private var currentHole: Int {
        let order = matchManager.playOrder()
        return order.indices.contains(currentHoleIndex) ? order[currentHoleIndex] : 1
    }

    var body: some View {
        // Se calcula UNA vez por render (resultadoRowsV2 recorre el dinero y los hoyos de cada match).
        let rows = matchManager.resultadoRowsV2()
        let individualRows = rows.filter { !$0.isPair }
        let pairRows = rows.filter { $0.isPair }
        return ZStack {
            CSV2.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: CSV2.s2) {
                    header
                    if !rows.isEmpty { totalCard(rows) }
                    PairsNoticeCardV2(matchManager: matchManager)
                    if rows.isEmpty {
                        Text("Configura jugadores en Setup para ver resultados.")
                            .font(.v2Body).foregroundStyle(CSV2.secondary)
                            .multilineTextAlignment(.center).padding(CSV2.s3)
                    }
                    if !individualRows.isEmpty { matchesCard(title: "Individual", rows: individualRows) }
                    if !pairRows.isEmpty { matchesCard(title: "Parejas", rows: pairRows) }
                }
                .padding(CSV2.s2)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)   // columnas de ancho fijo: la tabla crece hasta XXXL
        .fullScreenCover(item: $detailRow) { row in
            MatchDetailV2(matchManager: matchManager, row: row)
        }
        .sheet(isPresented: $showB9Inicio) { B9InicioV2(matchManager: matchManager) }
        .sheet(item: $unitLogRow) { row in
            NavigationStack {
                UnitLogEditableV2(matchManager: matchManager, target: row.target, segment: "ALL")
            }
        }
    }

    // MARK: Cabecera

    private var header: some View {
        VStack(alignment: .leading, spacing: CSV2.s1) {
            BackButtonV2(title: "Hoyo \(currentHole)") { dismiss() }
            Text(progressTitle).font(.v2Name).foregroundStyle(CSV2.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// "Al hoyo 14 · B9 en juego" mientras se juega; "Ronda completa · 18 hoyos" al terminar (ver `resultadoProgressTitleV2`).
    private var progressTitle: String { matchManager.resultadoProgressTitleV2() }

    // MARK: Total de la ronda y refresh del B9

    /// Lo que llevas ganado o perdido en toda la ronda (la suma de todos los matches, el mismo número del historial),
    /// y el acceso a la hoja del refresh y la apuesta del B9 una vez terminado el F9.
    private func totalCard(_ rows: [MatchManager.ResultadoRowV2]) -> some View {
        let total = rows.reduce(0) { $0 + $1.money }
        let f9Done = matchManager.playOrder().prefix(9).allSatisfy { matchManager.isHoleComplete($0) }
        return CardV2 {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(total > 0 ? "Llevas ganado" : total < 0 ? "Llevas perdido" : "Vas en cero")
                        .font(.v2Name).foregroundStyle(CSV2.ink)
                    Spacer()
                    MoneyTextV2(amount: total, size: 30, weight: .heavy)
                }
                Button { withAnimation(.easeInOut(duration: 0.2)) { totalExpanded.toggle() } } label: {
                    HStack {
                        Text("Total de la ronda, todos los matches").font(.v2Label).foregroundStyle(CSV2.secondary)
                        Spacer()
                        Image(systemName: totalExpanded ? "chevron.up" : "chevron.down")
                            .font(.v2Label).foregroundStyle(CSV2.secondary)
                    }
                    .frame(minHeight: 32).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(totalExpanded ? "Oculta el desglose por match" : "Muestra el dinero de cada match")
                if totalExpanded {
                    // Desglose: cada individual y cada pareja con su dinero (la suma da el total). Tocar uno abre su detalle (zoom).
                    VStack(spacing: 0) {
                        ForEach(rows) { row in
                            RowDividerV2()
                            Button { detailRow = row } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(row.title).font(.v2Body).foregroundStyle(CSV2.ink)
                                        if let rivals = row.rivalsText {
                                            Text(rivals).font(.v2Label).foregroundStyle(CSV2.secondary)
                                        }
                                    }
                                    Spacer()
                                    MoneyTextV2(amount: row.money, size: 18, weight: .bold)
                                    Image(systemName: "chevron.right").font(.v2Label).foregroundStyle(CSV2.secondary)
                                }
                                .frame(minHeight: 48).contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint("Abre el detalle del match")
                            // Desglose de la apuesta de este match: F9, B9, Match, Carry, Ajuste y Unidades con su dinero.
                            if let resumen = matchManager.matchResumenV2(for: row.target) {
                                VStack(spacing: 4) {
                                    ForEach(resumen.filas) { fila in
                                        HStack {
                                            Text(fila.nombre).font(.v2Label).foregroundStyle(CSV2.secondary)
                                            Spacer()
                                            MoneyTextV2(amount: fila.monto, size: 14, weight: .semibold)
                                        }
                                    }
                                }
                                .padding(.leading, CSV2.s2).padding(.bottom, 8)
                            }
                        }
                    }
                }
                if f9Done {
                    Button { showB9Inicio = true } label: {
                        Label("Refresh y apuesta del B9", systemImage: "arrow.triangle.2.circlepath")
                            .font(.system(.subheadline, weight: .bold)).foregroundStyle(CSV2.ink)
                            .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                            .overlay(RoundedRectangle(cornerRadius: CSV2.rCell).stroke(CSV2.line, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CSV2.s2)
        }
    }

    // MARK: Tarjetas de matches

    private func matchesCard(title: String, rows: [MatchManager.ResultadoRowV2]) -> some View {
        CardV2 {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text(title).frame(maxWidth: .infinity, alignment: .leading)
                    // Una línea y escala mínima: con letra XXL las etiquetas no se parten ("UNI/D").
                    Text("F9").lineLimit(1).minimumScaleFactor(0.6).frame(width: ColumnV2.status, alignment: .trailing)
                    Text("B9").lineLimit(1).minimumScaleFactor(0.6).frame(width: ColumnV2.status, alignment: .trailing)
                    Text("Match").lineLimit(1).minimumScaleFactor(0.6).frame(width: ColumnV2.match, alignment: .trailing)
                    Text("Unid").lineLimit(1).minimumScaleFactor(0.6).frame(width: ColumnV2.units, alignment: .trailing)
                }
                .capsStyleV2()
                .padding(.horizontal, CSV2.s2).padding(.vertical, 12)

                ForEach(rows) { row in
                    RowDividerV2()
                    matchRow(row)
                }
            }
        }
    }

    private func matchRow(_ row: MatchManager.ResultadoRowV2) -> some View {
        // Dos zonas táctiles (sin botones anidados): nombre + F9 + B9 + Match abren el detalle del match;
        // la columna Unid abre el log de unidades (como la v1).
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                Button { detailRow = row } label: {
                    HStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.title).font(.v2Name).foregroundStyle(CSV2.ink)
                            if let rivals = row.rivalsText {
                                Text(rivals).font(.v2Label).foregroundStyle(CSV2.secondary)
                            }
                            strokesLine(row)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        f9Status(row)
                            .frame(width: ColumnV2.status, alignment: .trailing)
                        MatchStatusV2(net: row.b9Net, played: row.b9Played)
                            .frame(width: ColumnV2.status, alignment: .trailing)
                        matchStatus(row)
                            .frame(width: ColumnV2.match, alignment: .trailing)
                    }
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityHint("Abre el detalle del match")

                Button { unitLogRow = row } label: {
                    UnitsNetV2(net: row.unitsNet)
                        .frame(width: ColumnV2.units, alignment: .trailing)
                        .frame(minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Unidades \(row.unitsNet)")
                .accessibilityHint("Abre el log de unidades")
            }
            Button { detailRow = row } label: {
                detailLine(row).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, CSV2.s2).padding(.vertical, 12)
        .frame(minHeight: 64)
    }

    /// Match = F9 + B9 (el concepto "Match" de matchResumenV2, el mismo número del detalle del match).
    private func matchStatus(_ row: MatchManager.ResultadoRowV2) -> some View {
        let net = matchManager.matchResumenV2(for: row.target)?.match.chips.first.flatMap { Int($0) } ?? 0
        return MatchStatusV2(net: net, played: row.f9Played + row.b9Played)
    }

    /// Resultado del F9: con F9 en cero y las tres apuestas activas el F9 "salió Carry" (B9 y Match con el precio combinado).
    @ViewBuilder private func f9Status(_ row: MatchManager.ResultadoRowV2) -> some View {
        if row.f9CarryPrice != nil {
            Text("Carry").font(.v2Label).bold().foregroundStyle(CSV2.unitFg)
        } else {
            MatchStatusV2(net: row.f9Net, played: row.f9Played)
        }
    }

    /// Lo que la v1 muestra bajo F9/B9, ahora con etiquetas y en una línea que se ajusta (no se corta):
    /// presiones de cada nueve y dinero del Carry (B9). Solo aparece si hay algo que mostrar.
    @ViewBuilder private func detailLine(_ row: MatchManager.ResultadoRowV2) -> some View {
        if !row.f9Presiones.isEmpty || !row.b9Presiones.isEmpty || row.carryActive || row.f9CarryPrice != nil {
            detailText(row)
                .font(.v2Label)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func detailText(_ row: MatchManager.ResultadoRowV2) -> Text {
        var parts: [Text] = []
        if row.f9CarryPrice != nil {
            // El precio por unidad queda en el detalle del match.
            parts.append(Text("F9 en cero · salió Carry").foregroundStyle(CSV2.secondary))
        }
        if !row.f9Presiones.isEmpty {
            parts.append(Text("F9 presiones ").foregroundStyle(CSV2.secondary)
                         + Text(signedList(row.f9Presiones)).foregroundStyle(CSV2.ink))
        }
        if !row.b9Presiones.isEmpty {
            parts.append(Text("B9 presiones ").foregroundStyle(CSV2.secondary)
                         + Text(signedList(row.b9Presiones)).foregroundStyle(CSV2.ink))
        }
        if row.carryActive {
            parts.append(Text("Carry").foregroundStyle(CSV2.secondary))   // sin monto: el dinero va en el detalle del match
        }
        guard var text = parts.first else { return Text("") }
        for part in parts.dropFirst() { text = text + Text("  ·  ").foregroundStyle(CSV2.secondary) + part }
        return text
    }

    /// "+3 −1" — mismo formato que el sub-renglón de la v1 (con el signo "−" de la v2).
    private func signedList(_ values: [Int]) -> String {
        values.map { $0 > 0 ? "+\($0)" : $0 < 0 ? "−\(-$0)" : "0" }.joined(separator: " ")
    }


    @ViewBuilder private func strokesLine(_ row: MatchManager.ResultadoRowV2) -> some View {
        if let receiver = row.strokesReceiver {
            StrokeTextV2(receiver: receiver, amount: row.strokesAmount)
        } else if row.strokesAmount > 0 {
            // Golpes definidos pero sin jugador que los reciba (pareja sin "lleva").
            Text("\(strokesTextV2(row.strokesAmount)) strokes").font(.v2Label).foregroundStyle(CSV2.stroke)
        } else {
            Text("sin strokes").font(.v2Label).foregroundStyle(CSV2.secondary)
        }
    }
}

/// Anchos de columna compartidos por la cabecera y las filas, para que todo quede alineado.
private enum ColumnV2 {
    static let status: CGFloat = 44
    static let units: CGFloat = 56
    static let match: CGFloat = 72
}

/// Unidades netas: "+2" verde, "−1" rojo, "E" gris (misma lectura que la columna UNID de la v1).
private struct UnitsNetV2: View {
    let net: Int
    var body: some View {
        let text = net > 0 ? "+\(net)" : net < 0 ? "−\(-net)" : "0"
        let color = net > 0 ? CSV2.green : net < 0 ? CSV2.red : CSV2.secondary
        Text(text).font(.system(.callout, weight: .bold).monospacedDigit()).foregroundStyle(color)
    }
}

#if DEBUG
#Preview("ResultadoV2 · ronda demo") {
    let manager = MatchManager()
    manager.loadDemo18()
    return ResultadoV2(matchManager: manager)
}
#endif
