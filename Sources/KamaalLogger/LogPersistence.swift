import Foundation

/// Configuration for an on-device log history.
public struct LogPersistence: Sendable {
    let fileURL: URL
    let filter: @Sendable (HoldedLog) -> HoldedLog?

    /// - Parameters:
    ///   - fileURL: A file owned by a single log holder.
    ///   - filter: Returns an approved entry or nil to omit it from the file.
    ///     Review the message too, since only fields carry privacy metadata.
    ///     The filter runs on logging callers and must not log back to the holder.
    public init(fileURL: URL, filter: @escaping @Sendable (HoldedLog) -> HoldedLog?) {
        self.fileURL = fileURL
        self.filter = filter
    }
}

final class PersistentLogFile: @unchecked Sendable {
    private let configuration: LogPersistence
    private let worker = DispatchQueue(label: "KamaalLogger.persistence", qos: .utility)
    private let lock = NSLock()
    private var pending: [HoldedLog]?
    private var isScheduled = false

    init(configuration: LogPersistence) {
        self.configuration = configuration
    }

    func approvedEntry(_ log: HoldedLog) -> HoldedLog? {
        guard let approved = self.configuration.filter(log) else { return nil }

        return .init(
            label: approved.label,
            level: approved.level,
            message: approved.message,
            timestamp: approved.timestamp,
            fields: approved.fields(),
        )
    }

    func restore() throws -> [HoldedLog] {
        do {
            let data = try Data(contentsOf: self.configuration.fileURL)
            return try JSONDecoder().decode([StoredLog].self, from: data).compactMap(\.entry)
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            return []
        } catch is DecodingError {
            return []
        }
    }

    func enqueue(_ snapshot: [HoldedLog]) {
        self.lock.withLock {
            self.pending = snapshot
            guard !self.isScheduled else { return }
            self.isScheduled = true
            self.worker.async { self.writeInBackground() }
        }
    }

    func flush() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            self.worker.async {
                continuation.resume(with: Result { try self.writePending() })
            }
        }
    }

    private func writeInBackground() {
        let didWrite = (try? self.writePending()) != nil
        self.lock.withLock {
            if didWrite, self.pending != nil {
                self.worker.async { self.writeInBackground() }
            } else {
                self.isScheduled = false
            }
        }
    }

    private func writePending() throws {
        let snapshot = self.lock.withLock {
            let latest = self.pending
            self.pending = nil
            return latest
        }
        guard let snapshot else { return }

        do {
            try self.write(snapshot)
        } catch {
            self.lock.withLock {
                self.pending = self.pending ?? snapshot
            }
            throw error
        }
    }

    private func write(_ entries: [HoldedLog]) throws {
        var file = self.configuration.fileURL
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(entries.map(StoredLog.init))
        #if os(iOS)
        try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #else
        try data.write(to: file, options: .atomic)
        #endif

        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try file.setResourceValues(values)
    }

    private struct StoredField: Codable {
        let name: String
        let value: LogField.Value
    }

    private struct StoredLog: Codable {
        private let label: String
        private let level: String
        private let message: String
        private let timestamp: Date
        private let fields: [StoredField]

        init(_ entry: HoldedLog) {
            self.label = entry.label
            self.level = entry.level.rawValue
            self.message = entry.message
            self.timestamp = entry.timestamp
            self.fields = entry.fields().map { StoredField(name: $0.name, value: $0.value) }
        }

        var entry: HoldedLog? {
            guard let level = LogLevels(rawValue: self.level) else { return nil }

            return .init(
                label: self.label,
                level: level,
                message: self.message,
                timestamp: self.timestamp,
                fields: self.fields.map { LogField(name: $0.name, value: $0.value, privacy: .public) },
            )
        }
    }
}
