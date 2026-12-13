//
//  B9InicioV2.swift
//  Caddie Score — Vista v2: hoja "Empieza el B9"
//
//  Al terminar el F9, todos los matches (individuales y parejas) en una sola lista, con su tag y sus
//  valores originales, y los botones Carry / Ajuste 50 / Doble B9 que el tag ofrece. No hay reglas
//  nuevas: los botones llaman a las mismas funciones que el Detalle (toggleCarryV2, toggleAdjust50V2,
//  toggleDoublePressV2).
//

import SwiftUI

extension MatchManager {
    /// Matches a los que la hoja "Empieza el B9" les puede servir: F9 no empatado (o ya con refresh activo).
    func b9InicioRowsV2() -> [ResultadoRowV2] {
        resultadoRowsV2().filter { row in
            let options = refreshOptionsV2(for: row.target)
            return options.any && !refreshStateV2(for: row.target).f9Tied
        }
    }

    /// "Doble B9 a todos": prende Doble B9 en los matches con F9 no empatado que aún no lo tienen (no apaga ninguno).
    func turnOnDoublePressForAllV2() {
        for row in resultadoRowsV2() {
            let state = refreshStateV2(for: row.target)
            if !state.f9Tied && !state.doublePressActive { toggleDoublePressV2(for: row.target) }
        }
    }
}

struct B9InicioV2: View {
    @ObservedObject var matchManager: MatchManager
    @Environment(\.dismiss) private var dismiss

    /// Compañero elegido para el Carry de cada pareja (por id de fila).
    @State private var carryChoice: [String: String] = [:]
    /// Match cuya apuesta (tag, valores y lo que cuenta) se está editando desde esta hoja.
    @State private var editingBet: MatchManager.ResultadoRowV2?

    var body: some View {
        // Se recalcula en cada cambio del match (los botones escriben en matchManager).
        let rows = matchManager.resultadoRowsV2()
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                // Se abre sola al terminar el F9 y se puede volver a abrir durante todo el B9 (Resultado y menú ⋯).
                Text(matchManager.currentSegmentV2 == "B9" ? "Refresh y apuesta del B9" : "Empieza el B9")
                    .font(.v2Name).foregroundStyle(CSV2.ink)
                Text(matchManager.currentSegmentV2 == "B9" ? "Cambia el refresh o la apuesta de cada match"
                                                            : "F9 terminado · decide el refresh de cada match")
                    .font(.v2Label).foregroundStyle(CSV2.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CSV2.s2)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(rows) { row in matchCard(row) }
                }
                .padding(.horizontal, CSV2.s2)
            }

            HStack(spacing: 10) {
                Button { matchManager.turnOnDoublePressForAllV2() } label: {
                    Text("Doble B9 a todos")
                        .font(.system(.subheadline, weight: .bold)).foregroundStyle(CSV2.ink)
                        .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                        .overlay(RoundedRectangle(cornerRadius: CSV2.rCell).stroke(CSV2.line, lineWidth: 1.5))
                }
                .buttonStyle(.plain)
                Button { dismiss() } label: {
                    Text("Listo")
                        .font(.system(.subheadline, weight: .bold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                        .background(RoundedRectangle(cornerRadius: CSV2.rCell).fill(CSV2.green))
                }
                .buttonStyle(.plain)
            }
            .padding(CSV2.s2)
        }
        .background(CSV2.background.ignoresSafeArea())
        .sheet(item: $editingBet) { row in
            BetEditSheetV2(matchManager: matchManager, target: row.target, title: name(of: row))
        }
    }

    // MARK: Un match

    private func matchCard(_ row: MatchManager.ResultadoRowV2) -> some View {
        let target = row.target
        let state = matchManager.refreshStateV2(for: target)
        let options = matchManager.refreshOptionsV2(for: target)
        return CardV2 {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text(name(of: row)).font(.v2Name).foregroundStyle(CSV2.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Text(f9Text(row, tied: state.f9Tied)).font(.v2Label)
                        .foregroundStyle(state.f9Tied ? CSV2.secondary : CSV2.ink)
                }
                if let bet = row.betText {
                    Text(bet).font(.v2Label).foregroundStyle(CSV2.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button { editingBet = row } label: {
                    Label("Editar apuesta", systemImage: "pencil")
                        .font(.v2Label.weight(.bold)).foregroundStyle(CSV2.ink)
                        .frame(minHeight: CSV2.minTap, alignment: .leading)
                }
                .buttonStyle(.plain)

                if state.f9Tied {
                    Text(state.statusText).font(.v2Label).foregroundStyle(CSV2.secondary)
                } else {
                    HStack(spacing: 8) {
                        if options.carry {
                            tile("Carry", isOn: state.carryActive) {
                                matchManager.toggleCarryV2(for: target, requester: carryChoice[row.id])
                            }
                        }
                        if options.adjust50 {
                            tile("Ajuste 50", isOn: state.adjust50Active) {
                                matchManager.toggleAdjust50V2(for: target)
                            }
                        }
                        if options.doubleB9 {
                            tile("Doble B9", isOn: state.doublePressActive) {
                                matchManager.toggleDoublePressV2(for: target)
                            }
                        }
                    }
                    if state.adjust50Active { Adjust50StepPickerV2(matchManager: matchManager, target: target) }
                    if state.doublePressActive {
                        Text("Con Doble B9, todo lo del B9 vale el doble")
                            .font(.v2Label).foregroundStyle(CSV2.unitFg)
                    }
                    // Mismo caso que el Detalle: solo se pregunta cuando el Carry se lo pasa a la pareja que lo pidió.
                    if options.carry, case .pair(let laneId) = target,
                       matchManager.pairCarryNeedsRequesterChoice(laneId: laneId) {
                        carryPicker(row, state: state, laneId: laneId)
                    }
                }
            }
            .padding(CSV2.s2)
        }
        .opacity(state.f9Tied ? 0.6 : 1)
    }

    private func name(of row: MatchManager.ResultadoRowV2) -> String {
        if let rivals = row.rivalsText { return "\(row.title) vs \(rivals)" }
        return "vs \(row.title)"
    }

    /// Resultado del F9 desde el lado de yo: hoyos ganados − perdidos.
    private func f9Text(_ row: MatchManager.ResultadoRowV2, tied: Bool) -> String {
        if tied || row.f9Net == 0 { return "F9: empate" }
        return "F9: \(row.f9Net > 0 ? "+" : "")\(row.f9Net)"
    }

    private func tile(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title).font(.system(.callout, weight: .bold)).minimumScaleFactor(0.8).lineLimit(1)
                Text(isOn ? "Activo" : "Apagado").font(.v2Label)
            }
            .foregroundStyle(isOn ? Color.white : CSV2.ink)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background { RoundedRectangle(cornerRadius: CSV2.rCard).fill(isOn ? CSV2.ink : CSV2.surface) }
            .overlay(RoundedRectangle(cornerRadius: CSV2.rCard).stroke(isOn ? CSV2.ink : CSV2.line, lineWidth: 1.5))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(isOn ? "activo" : "apagado")")
    }

    private func carryPicker(_ row: MatchManager.ResultadoRowV2, state: MatchManager.RefreshStateV2, laneId: UUID) -> some View {
        let selected = carryChoice[row.id] ?? state.carryRequester ?? state.candidates.first
        return VStack(alignment: .leading, spacing: 8) {
            Text("¿Cuál de los dos lleva el stroke del Carry?").font(.v2Label).foregroundStyle(CSV2.secondary)
            HStack(spacing: 10) {
                ForEach(state.candidates, id: \.self) { alias in
                    Button {
                        carryChoice[row.id] = alias
                        // Si el Carry ya está activo, el cambio se aplica al momento (igual que en el Detalle).
                        if state.carryActive { matchManager.setPairCarryRequest(laneId: laneId, requesterAlias: alias) }
                    } label: {
                        Text(alias).font(.system(.body, weight: .bold))
                            .foregroundStyle(alias == selected ? .white : CSV2.ink)
                            .frame(maxWidth: .infinity, minHeight: 52)
                            .background { RoundedRectangle(cornerRadius: CSV2.rCell).fill(alias == selected ? CSV2.ink : CSV2.background) }
                            .overlay(RoundedRectangle(cornerRadius: CSV2.rCell).stroke(CSV2.line))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

#if DEBUG
#Preview("B9InicioV2 · demo 18") {
    let manager = MatchManager()
    manager.loadDemo18()
    return B9InicioV2(matchManager: manager)
}
#endif


/// Con Ajuste 50 activo: cuánto mueve cada hoyo de diferencia del F9 a los strokes del B9 (50% o ±1 stroke).
struct Adjust50StepPickerV2: View {
    @ObservedObject var matchManager: MatchManager
    let target: UnitLogTarget

    var body: some View {
        let step = matchManager.adjust50Step(for: target)
        VStack(alignment: .leading, spacing: 6) {
            Text("Ajuste 50: cada hoyo de diferencia del F9 quita o agrega…").font(.v2Label).foregroundStyle(CSV2.secondary)
            Picker("Ajuste 50", selection: Binding(
                get: { step >= 1 ? 1.0 : 0.5 },
                set: { matchManager.setAdjust50Step($0, for: target) }
            )) {
                Text("½ stroke (50%)").tag(0.5)
                Text("1 stroke (±1)").tag(1.0)
            }
            .pickerStyle(.segmented)
        }
    }
}
