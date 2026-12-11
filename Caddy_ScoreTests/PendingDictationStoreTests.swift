//
//  PendingDictationStoreTests.swift
//  Caddy_ScoreTests
//
//  Los dictados que el reloj graba sin poder entregarlos al iPhone se guardan en una carpeta permanente y no se pierden
//  al reabrir la app (antes se cancelaban todos al abrir). Se borran al entregarse o a las 24 horas.
//

import Foundation
import Testing
@testable import Caddy_Score

struct PendingDictationStoreTests {
    private func makeStore() -> PendingDictationStore {
        PendingDictationStore(directory: FileManager.default.temporaryDirectory
            .appendingPathComponent("pending-test-\(UUID().uuidString)", isDirectory: true))
    }

    private func makeAudio(_ text: String = "hoyo cinco") throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("audio-\(UUID().uuidString).m4a")
        try Data(text.utf8).write(to: url)
        return url
    }

    @Test func aSavedDictationIsListedWithItsAudioCopied() throws {
        let store = makeStore()
        let source = try makeAudio()
        let entry = try #require(store.add(copying: source))
        #expect(store.count == 1)
        #expect(store.entries == [entry])
        #expect(try Data(contentsOf: store.fileURL(for: entry)) == Data("hoyo cinco".utf8))
        // El original puede borrarse (la carpeta temporal se limpia): la copia queda.
        try FileManager.default.removeItem(at: source)
        #expect(store.count == 1)
    }

    @Test func aDictationSurvivesReopeningTheApp() throws {
        let store = makeStore()
        try store.add(copying: makeAudio())
        // "Reabrir la app": otra instancia sobre la misma carpeta ve el mismo dictado.
        let reopened = PendingDictationStore(directory: store.directory)
        #expect(reopened.count == 1)
    }

    @Test func removingADeliveredDictationDeletesItsFile() throws {
        let store = makeStore()
        let entry = try #require(store.add(copying: makeAudio()))
        store.remove(id: entry.id)
        #expect(store.count == 0)
        #expect(!FileManager.default.fileExists(atPath: store.fileURL(for: entry).path))
    }

    @Test func onlyDictationsOlderThanADayExpire() throws {
        let store = makeStore()
        let now = Date()
        let old = try #require(store.add(copying: makeAudio("viejo"), now: now.addingTimeInterval(-25 * 3600)))
        let fresh = try #require(store.add(copying: makeAudio("nuevo"), now: now.addingTimeInterval(-3600)))
        #expect(store.expire(now: now) == 1)
        #expect(store.entries.map(\.id) == [fresh.id])
        #expect(!FileManager.default.fileExists(atPath: store.fileURL(for: old).path))
    }

    @Test func theSystemsFinishedTransferFindsItsEntryByFileName() throws {
        let store = makeStore()
        let entry = try #require(store.add(copying: makeAudio()))
        #expect(store.entry(forFile: store.fileURL(for: entry))?.id == entry.id)
        #expect(store.entry(forFile: URL(fileURLWithPath: "/tmp/otro.m4a")) == nil)
    }

    @Test func anIndexEntryWhoseFileIsGoneDoesNotCount() throws {
        let store = makeStore()
        let entry = try #require(store.add(copying: makeAudio()))
        try FileManager.default.removeItem(at: store.fileURL(for: entry))
        #expect(store.count == 0)
    }
}
