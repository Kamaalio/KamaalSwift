import Testing
import KamaalLogger

@Suite(.timeLimit(.minutes(1)))
struct LogHolderTests {
    @Test
    func `Streams buffered and new entries in order`() async throws {
        let holder = LogHolder()
        let logger = KamaalLogger(label: "Persistence", holder: holder)
        let fields: [LogField] = [.init("source", "cache", privacy: .public)]
        logger.info("Buffered", fields: fields)

        var entries = await holder.logEntries().makeAsyncIterator()
        logger.warning("New")

        let buffered = try #require(await entries.next())
        let new = try #require(await entries.next())
        #expect(buffered.message == "Buffered")
        #expect(buffered.fields() == fields)
        #expect(new.message == "New")
    }

    @Test
    func `A slow subscriber keeps the newest 100 entries in capture order`() async {
        let stream: AsyncStream<HoldedLog>
        let snapshot: [HoldedLog]
        do {
            let holder = LogHolder()
            let logger = KamaalLogger(label: "Concurrent", holder: holder)
            stream = await holder.logEntries()
            await withTaskGroup(of: Void.self) { group in
                for index in 0 ..< 120 {
                    group.addTask { logger.info("Entry \(index)") }
                }
            }
            snapshot = await holder.logs
        }

        var observed: [HoldedLog] = []
        for await entry in stream {
            observed.append(entry)
        }
        #expect(snapshot.count == 100)
        #expect(observed == snapshot)
    }

    @Test
    func `Disabled capture finishes with no entries`() async {
        let holder = LogHolder(max: 0)
        let logger = KamaalLogger(label: "Disabled", holder: holder)
        var entries = await holder.logEntries().makeAsyncIterator()

        logger.info("Console only")

        let entry = await entries.next()
        #expect(entry == nil)
    }
}
