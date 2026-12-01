//
//  UnidadesEditV2.swift
//  Caddie Score — Vista v2: corregir unidades y puestos de Oyes desde "Ver unidades"
//
//  Para errores de captura: los datos que hasta ahora solo se veían (o se cambiaban hoyo por hoyo en la Tarjeta)
//  quedan a un toque de la lista de unidades. No hay reglas nuevas: todo llama a las mismas funciones de
//  MatchManager que usa la Tarjeta (setOyesRanks, clearOyeRank, upsertUnitEvent, removeUnitEvent).
//

import SwiftUI

extension MatchManager {
    /// Tocar un puesto de Oyes: si ya era ese, se quita; si no, se pone (mismo comportamiento que la Tarjeta).
    func toggleOyesRankV2(hole: Int, alias: String, rank: Int) {
        if oyesRanksByHole[hole]?[alias] == rank {
            clearOyeRank(hole: hole, alias: alias)
        } else {
            var ranks = oyesRanksByHole[hole] ?? [:]
            ranks[alias] = rank
            setOyesRanks(hole: hole, ranksByAlias: ranks)
        }
    }

    /// Cambiar quién hizo una unidad capturada a mano: se quita y se vuelve a poner con el otro jugador.
    func moveUnitEventV2(_ event: UnitEvent, to alias: String) {
        guard alias != event.alias, players.contains(where: { $0.alias == alias }) else { return }
        removeUnitEvent(hole: event.hole, alias: event.alias, code: event.code)
        upsertUnitEvent(hole: event.hole, alias: alias, code: event.code, units: event.units, note: event.note)
    }
}

/// "Ver unidades" de un match: la lista de siempre, con lo que vale cada unidad y un botón para corregir.
struct UnitLogEditableV2: View {
    @ObservedObject var matchManager: MatchManager
    let target: UnitLogTarget
    let segment: String
    @State private var showEdit = false

    var body: some View {
        let entries = matchManager.unitLogEntriesV2(target, segment: segment)
        let unitValue = matchManager.betValuesV2(for: target).unitValue
        VStack(spacing: 0) {
            Text("En este match, 1 unidad vale $\(unitValue)")
                .font(.v2Label).foregroundStyle(CSV2.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, CSV2.s2).padding(.top, CSV2.s1)
            UnitLogDetailView(title: matchManager.unitLogTitleV2(target), entries: entries)
            Button { showEdit = true } label: {
                Text("Corregir unidades y puestos de Oyes")
                    .font(.system(.subheadline, weight: .bold)).foregroundStyle(CSV2.ink)
                    .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                    .overlay(RoundedRectangle(cornerRadius: CSV2.rCell).stroke(CSV2.line, lineWidth: 1.5))
            }
            .buttonStyle(.plain)
            .padding(CSV2.s2)
        }
        .sheet(isPresented: $showEdit) {
            NavigationStack { UnidadesEditV2(matchManager: matchManager) }
        }
    }
}

/// Editor de la ronda: puestos de Oyes por hoyo y unidades capturadas a mano.
struct UnidadesEditV2: View {
    @ObservedObject var matchManager: MatchManager
    @Environment(\.dismiss) private var dismiss

    @State private var openHole: Int?
    @State private var addHole: Int?
    @State private var addAlias: String?
    @State private var addCode: String?

    private var order: [Int] { matchManager.playOrder() }
    private var par3Holes: [Int] { order.filter { matchManager.getHole($0)?.par == 3 } }

    /// Unidades capturadas a mano, en el orden de juego.
    private var manualEvents: [UnitEvent] {
        let position = Dictionary(uniqueKeysWithValues: order.enumerated().map { ($1, $0) })
        return matchManager.unitEventsByHole.values.flatMap { $0 }
            .sorted { (position[$0.hole] ?? 99, $0.alias) < (position[$1.hole] ?? 99, $1.alias) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: CSV2.s2) {
                Text("Aquí se corrigen errores de captura. Las reglas y el cálculo no cambian: el dinero se recalcula solo.")
                    .font(.v2Label).foregroundStyle(CSV2.secondary)
                oyesCard
                unitsCard
                addCard
                Text("Las unidades de campo (birdie, eagle…) se calculan de los golpes: para cambiarlas, corrige el golpe en la Tarjeta.")
                    .font(.v2Label).foregroundStyle(CSV2.secondary)
            }
            .padding(CSV2.s2)
        }
        .background(CSV2.background.ignoresSafeArea())
        .navigationTitle("Corregir unidades")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Listo") { dismiss() } } }
    }

    // MARK: Puestos de Oyes

    private var oyesCard: some View {
        CardV2 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Puestos de Oyes").capsStyleV2()
                if par3Holes.isEmpty {
                    Text("Este campo no tiene pares 3 en el orden de juego.").font(.v2Label).foregroundStyle(CSV2.secondary)
                }
                ForEach(par3Holes, id: \.self) { hole in oyesHole(hole) }
            }
            .padding(CSV2.s2)
        }
    }

    private func oyesHole(_ hole: Int) -> some View {
        let ranks = matchManager.oyesRanksByHole[hole] ?? [:]
        let summary = ranks.sorted { $0.value < $1.value }.map { "\($0.key) \($0.value)º" }.joined(separator: " · ")
        let repeated = Set(ranks.values).count != ranks.count
        let isOpen = openHole == hole
        return VStack(alignment: .leading, spacing: 8) {
            Button { openHole = isOpen ? nil : hole } label: {
                HStack {
                    Text("H\(hole)").font(.v2Body).bold().foregroundStyle(CSV2.ink)
                    Text(summary.isEmpty ? "Sin puestos" : summary).font(.v2Label)
                        .foregroundStyle(summary.isEmpty ? CSV2.warning : CSV2.secondary)
                    Spacer()
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").foregroundStyle(CSV2.secondary)
                }
                .frame(minHeight: CSV2.minTap)
            }
            .buttonStyle(.plain)
            if repeated {
                Text("Hay un puesto repetido en este hoyo.").font(.v2Label).foregroundStyle(CSV2.red)
            }
            if isOpen {
                ForEach(matchManager.players, id: \.alias) { player in rankRow(hole: hole, alias: player.alias) }
            }
        }
    }

    /// Mismos botones y mismas llamadas que "Oye · puesto" de la Tarjeta.
    private func rankRow(hole: Int, alias: String) -> some View {
        let current = matchManager.oyesRanksByHole[hole]?[alias]
        let count = max(2, matchManager.players.count)
        return HStack(spacing: 6) {
            Text(alias).font(.v2Body).bold().foregroundStyle(CSV2.ink).frame(width: 52, alignment: .leading)
            ForEach(1...count, id: \.self) { rank in
                let selected = current == rank
                Button {
                    matchManager.toggleOyesRankV2(hole: hole, alias: alias, rank: rank)
                } label: {
                    Text("\(rank)").font(.v2Body).foregroundStyle(selected ? CSV2.unitFg : CSV2.ink)
                        .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                        .background(selected ? CSV2.unitBg : CSV2.surface, in: RoundedRectangle(cornerRadius: CSV2.rCell))
                        .overlay(RoundedRectangle(cornerRadius: CSV2.rCell)
                            .strokeBorder(CSV2.unitLine, style: StrokeStyle(lineWidth: 2, dash: selected ? [] : [4, 3])))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(alias) puesto \(rank)\(selected ? ", elegido" : "")")
            }
        }
    }

    // MARK: Unidades capturadas

    private var unitsCard: some View {
        CardV2 {
            VStack(alignment: .leading, spacing: 4) {
                Text("Unidades capturadas").capsStyleV2()
                if manualEvents.isEmpty {
                    Text("No hay unidades capturadas a mano.").font(.v2Label).foregroundStyle(CSV2.secondary)
                }
                ForEach(manualEvents) { event in unitRow(event) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CSV2.s2)
        }
    }

    private func unitName(_ code: String) -> String {
        matchManager.manualUnitBetsV2.first { $0.tag.uppercased() == code.uppercased() }?.name ?? code
    }

    private func unitRow(_ event: UnitEvent) -> some View {
        HStack(spacing: 8) {
            Text("H\(event.hole)").font(.v2Label).bold().foregroundStyle(CSV2.secondary).frame(width: 34, alignment: .leading)
            Text(event.alias).font(.v2Body).bold().foregroundStyle(CSV2.ink)
            Text(unitName(event.code)).font(.v2Body).foregroundStyle(CSV2.ink).lineLimit(1)
            Spacer()
            // Cambiar quién la hizo: se quita y se vuelve a poner con el otro jugador.
            Menu {
                ForEach(matchManager.players.filter { $0.alias != event.alias }, id: \.alias) { player in
                    Button(player.alias) { matchManager.moveUnitEventV2(event, to: player.alias) }
                }
            } label: {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .frame(width: CSV2.minTap, height: CSV2.minTap)
            }
            .accessibilityLabel("Cambiar quién la hizo")
            Button(role: .destructive) {
                matchManager.removeUnitEvent(hole: event.hole, alias: event.alias, code: event.code)
            } label: {
                Image(systemName: "trash").frame(width: CSV2.minTap, height: CSV2.minTap)
            }
            .accessibilityLabel("Quitar unidad")
        }
        .foregroundStyle(CSV2.ink)
        .frame(minHeight: CSV2.minTap)
    }

    // MARK: Agregar

    private var addCard: some View {
        let bets = matchManager.manualUnitBetsV2
        let hole = addHole ?? order.first ?? 1
        let alias = addAlias ?? matchManager.players.first?.alias ?? ""
        let bet = bets.first { $0.tag == addCode } ?? bets.first
        return CardV2 {
            VStack(alignment: .leading, spacing: 10) {
                Text("Agregar unidad").capsStyleV2()
                if bets.isEmpty {
                    Text("No hay unidades manuales activas en el catálogo.").font(.v2Label).foregroundStyle(CSV2.secondary)
                } else {
                    HStack(spacing: 8) {
                        picker("Hoyo \(hole)") { ForEach(order, id: \.self) { h in Button("Hoyo \(h)") { addHole = h } } }
                        picker(alias) { ForEach(matchManager.players, id: \.alias) { p in Button(p.alias) { addAlias = p.alias } } }
                        picker(bet?.name ?? "Unidad") { ForEach(bets, id: \.id) { b in Button(b.name) { addCode = b.tag } } }
                    }
                    Button {
                        guard let bet else { return }
                        matchManager.upsertUnitEvent(hole: hole, alias: alias, code: bet.tag, units: bet.units)
                    } label: {
                        Text("Agregar").font(.system(.subheadline, weight: .bold)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                            .background(CSV2.green, in: RoundedRectangle(cornerRadius: CSV2.rCell))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(CSV2.s2)
        }
    }

    private func picker<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        Menu { content() } label: {
            Text(title).font(.v2Label).bold().foregroundStyle(CSV2.ink).lineLimit(1).minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: CSV2.minTap)
                .overlay(RoundedRectangle(cornerRadius: CSV2.rCell).stroke(CSV2.line, lineWidth: 1.5))
        }
    }
}

#if DEBUG
#Preview("UnidadesEditV2 · demo 18") {
    let manager = MatchManager()
    manager.loadDemo18()
    return NavigationStack { UnidadesEditV2(matchManager: manager) }
}
#endif
