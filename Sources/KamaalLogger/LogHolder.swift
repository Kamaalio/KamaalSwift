//
//  LogHolder.swift
//
//
//  Created by Kamaal M Farah on 20/09/2022.
//

import Foundation
import KamaalStructures

/// A bounded log buffer. Entries are available as soon as a logging call returns.
public actor LogHolder {
    private let storage: Storage

    private struct Entry {
        let captured: HoldedLog
        let persisted: HoldedLog?
    }

    private final class Storage: @unchecked Sendable {
        // The lock keeps snapshots, subscription replay, and synchronous appends in insertion order.
        private let lock = NSLock()
        private let history: PersistentLogFile?
        private var needsRestore: Bool
        private var items: Queue<Entry>
        private var subscribers: [UUID: AsyncStream<HoldedLog>.Continuation] = [:]

        init(max: Int?, history: PersistentLogFile?) {
            self.history = history
            self.needsRestore = history != nil
            self.items = .init(max: max)
            try? self.restoreIfNeeded()
        }

        deinit {
            for subscriber in self.subscribers.values {
                subscriber.finish()
            }
        }

        var logs: [HoldedLog] {
            self.lock.withLock {
                try? self.restoreIfNeeded()
                return self.items.array.map(\.captured)
            }
        }

        func append(_ log: HoldedLog) {
            let approved = self.history?.approvedEntry(log)
            self.lock.withLock {
                if let max = self.items.max, max <= 0 {
                    return
                }
                try? self.restoreIfNeeded()
                let evictsSavedEntry = self.items.count == self.items.max && self.items.array.first?.persisted != nil
                self.items.enqueue(Entry(captured: log, persisted: approved))
                if !self.needsRestore, approved != nil || evictsSavedEntry {
                    self.enqueueHistory()
                }
                for subscriber in self.subscribers.values {
                    subscriber.yield(log)
                }
            }
        }

        func flush() async throws {
            try self.lock.withLock { try self.restoreIfNeeded() }
            try await self.history?.flush()
        }

        private func restoreIfNeeded() throws {
            guard self.needsRestore, let history, let limit = self.items.max else { return }
            let saved = try history.restore()
            let captured = self.items.array
            let restored = saved.suffix(limit).map { Entry(captured: $0, persisted: $0) }
            self.items = .init(max: limit)
            for entry in (restored + captured).suffix(limit) {
                self.items.enqueue(entry)
            }
            self.needsRestore = false
            if !captured.isEmpty {
                self.enqueueHistory()
            }
        }

        private func enqueueHistory() {
            self.history?.enqueue(self.items.array.compactMap(\.persisted))
        }

        func logEntries() -> AsyncStream<HoldedLog> {
            self.lock.withLock {
                try? self.restoreIfNeeded()
                let limit = self.items.max
                let policy: AsyncStream<HoldedLog>.Continuation.BufferingPolicy =
                    limit.map { .bufferingNewest(Swift.max($0, 0)) } ?? .unbounded
                let (stream, continuation) = AsyncStream<HoldedLog>.makeStream(bufferingPolicy: policy)
                if let limit, limit <= 0 {
                    continuation.finish()
                    return stream
                }

                let id = UUID()
                continuation.onTermination = { [weak self] _ in
                    // Termination can race with a yield while the lock is held.
                    Task { self?.removeSubscriber(id) }
                }
                for entry in self.items.array {
                    continuation.yield(entry.captured)
                }
                self.subscribers[id] = continuation
                return stream
            }
        }

        private func removeSubscriber(_ id: UUID) {
            self.lock.withLock {
                self.subscribers[id] = nil
            }
        }
    }

    /// A nil limit retains all entries. A nonpositive limit disables buffering.
    public init(max: Int? = 100) {
        self.storage = Storage(max: max, history: nil)
    }

    /// Restores an on-device history and writes approved entries in the background.
    /// The limit applies to restored and newly captured entries together.
    /// A nonpositive limit disables capture and leaves the file untouched.
    public init(max: Int = 100, persistence: LogPersistence) {
        let history = max > 0 ? PersistentLogFile(configuration: persistence) : nil
        self.storage = Storage(max: max, history: history)
    }

    /// Writes pending history or throws if the file is unavailable.
    public func flush() async throws {
        try await self.storage.flush()
    }

    /// A snapshot in insertion order, from oldest to newest.
    public var logs: [HoldedLog] {
        self.storage.logs
    }

    /// Replays buffered entries, then delivers new entries in insertion order.
    /// Each stream keeps at most the holder's configured capacity of unread entries,
    /// dropping the oldest unread entries when the consumer falls behind.
    /// The stream finishes when the holder is released or capture is disabled.
    public func logEntries() -> AsyncStream<HoldedLog> {
        self.storage.logEntries()
    }

    nonisolated func addLog(_ log: HoldedLog) {
        self.storage.append(log)
    }

    /// Singleton of ``LogHolder`` to be used globally.
    public static let shared = LogHolder()
}

/// A captured diagnostic entry.
public struct HoldedLog: Hashable, Sendable {
    /// The label of the log.
    public let label: String
    /// The type of the log as ``LogTypes``.
    public let level: LogLevels
    /// The message that was logged.
    public let message: String
    /// The time the log has been logged.
    public let timestamp: Date
    private let recordedFields: [LogField]

    /// Memberwise initializer.
    /// - Parameters:
    ///   - label: The label of the log.
    ///   - level: The level of the log as ``LogLevels``.
    ///   - message: The message that was logged.
    ///   - timestamp: The time the log has been logged.
    public init(label: String, level: LogLevels, message: String, timestamp: Date) {
        self.init(label: label, level: level, message: message, timestamp: timestamp, fields: [])
    }

    /// Creates an entry with structured fields for use in a persistence filter.
    public init(label: String, level: LogLevels, message: String, timestamp: Date, fields: [LogField]) {
        self.label = label
        self.level = level
        self.message = message
        self.timestamp = timestamp
        self.recordedFields = fields
    }

    /// Returns public fields in their original order, including repeated names.
    /// Enable private access only in a trusted developer view.
    public func fields(includingPrivate: Bool = false) -> [LogField] {
        if includingPrivate {
            return self.recordedFields
        }
        return self.recordedFields.filter { $0.privacy == .public }
    }

    /// Returns visible JSON payloads in field order. When none are available, returns a
    /// single JSON object containing the original message under the `message` key.
    public func jsonObjects(includingPrivate: Bool = false) throws -> [Data] {
        let objects = self.fields(includingPrivate: includingPrivate).compactMap { field -> Data? in
            guard case let .json(data) = field.value else { return nil }
            return data
        }
        if objects.isEmpty {
            return try [LogField.encodeJSON(["message": self.message])]
        }
        return objects
    }
}
