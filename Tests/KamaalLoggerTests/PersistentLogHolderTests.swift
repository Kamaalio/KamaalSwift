import Testing
import Foundation
import KamaalLogger

@Suite(.timeLimit(.minutes(1)))
struct PersistentLogHolderTests {
    @Test
    func `Restores the newest 100 entries with their type categories`() async throws {
        let file = Self.historyFile()
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let persistence = LogPersistence(fileURL: file, filter: { $0 })
        let holder = LogHolder(persistence: persistence)
        let logger = KamaalLogger(from: Self.self, holder: holder)

        for index in 0 ..< 100 {
            logger.info("Entry \(index)")
        }
        try await holder.flush()

        let reopened = LogHolder(persistence: persistence)
        KamaalLogger(from: Self.self, holder: reopened).info("Entry 100")
        try await reopened.flush()

        let restored = await LogHolder(persistence: persistence).logs
        #expect(restored.map(\.message) == (1 ... 100).map { "Entry \($0)" })
        #expect(Set(restored.map(\.label)) == ["PersistentLogHolderTests"])
    }

    @Test
    func `Persists approved redacted entries and preserves structured values`() async throws {
        let file = Self.historyFile()
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let persistence = LogPersistence(fileURL: file) { entry in
            guard entry.label == "Approved" else { return nil }

            return HoldedLog(
                label: entry.label,
                level: entry.level,
                message: "Redacted",
                timestamp: entry.timestamp,
                fields: entry.fields(includingPrivate: true),
            )
        }
        let holder = LogHolder(persistence: persistence)
        let json = LogField("counts", object: ["count": 2], privacy: .public)
        let hidden = LogField("private-key", "private-value")
        KamaalLogger(label: "Approved", holder: holder).warning("original-secret", fields: [json, hidden])
        KamaalLogger(label: "Unapproved", holder: holder).info("dropped-secret")
        try await holder.flush()

        let live = try #require(await holder.logs.first)
        #expect(live.message == "original-secret")
        #expect(live.fields(includingPrivate: true) == [json, hidden])
        let data = try String(contentsOf: file, encoding: .utf8)
        #expect(!data.contains("secret"))
        #expect(!data.contains("private-key"))
        #expect(!data.contains("private-value"))

        let restored = await LogHolder(persistence: persistence).logs
        #expect(restored.map(\.message) == ["Redacted"])
        let entry = try #require(restored.first)
        #expect(entry.level == .warning)
        #expect(entry.timestamp == live.timestamp)
        #expect(entry.fields(includingPrivate: true) == [json])
    }

    @Test
    func `Retries a pending write after the file becomes available`() async throws {
        let file = Self.historyFile()
        let directory = file.deletingLastPathComponent()
        defer { try? FileManager.default.removeItem(at: directory) }
        try Data().write(to: directory)

        let persistence = LogPersistence(fileURL: file, filter: { $0 })
        let holder = LogHolder(persistence: persistence)
        KamaalLogger(from: Self.self, holder: holder).info("Pending")
        await #expect(throws: (any Error).self) { try await holder.flush() }
        #expect(await holder.logs.map(\.message) == ["Pending"])

        try FileManager.default.removeItem(at: directory)
        try await holder.flush()
        #expect(await LogHolder(persistence: persistence).logs.map(\.message) == ["Pending"])
    }

    @Test
    func `Persists concurrent captures in the holder's insertion order`() async throws {
        let file = Self.historyFile()
        defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
        let persistence = LogPersistence(fileURL: file, filter: { $0 })
        let holder = LogHolder(persistence: persistence)
        let logger = KamaalLogger(from: Self.self, holder: holder)

        await withTaskGroup(of: Void.self) { group in
            for index in 0 ..< 120 {
                group.addTask { logger.info("Entry \(index)") }
            }
        }
        try await holder.flush()

        let live = await holder.logs
        let restored = await LogHolder(persistence: persistence).logs
        #expect(live.count == 100)
        #expect(restored == live)
    }

    @Test
    func `Replaces a malformed history after capturing an entry`() async throws {
        let file = Self.historyFile()
        let directory = file.deletingLastPathComponent()
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("invalid history".utf8).write(to: file)

        let persistence = LogPersistence(fileURL: file, filter: { $0 })
        let holder = LogHolder(persistence: persistence)
        KamaalLogger(from: Self.self, holder: holder).info("Recovered")
        try await holder.flush()

        #expect(await LogHolder(persistence: persistence).logs.map(\.message) == ["Recovered"])
    }

    private static func historyFile() -> URL {
        URL.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("history.json")
    }
}
