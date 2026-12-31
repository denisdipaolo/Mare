import Foundation

struct Practice {
    var days = 0, streak = 0
    var hours = Array(repeating: 0, count: 24)
    init(_ starts: [Date], now: Date = Date(), calendar: Calendar = .current) {
        let dates = Set(starts.map { calendar.startOfDay(for: $0) })
        days = dates.count
        for start in starts { hours[calendar.component(.hour, from: start)] += 1 }
        var day = calendar.startOfDay(for: now)
        if !dates.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day)! }
        while dates.contains(day) {
            streak += 1
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
    }
}

struct Score {
    let seconds: Int
    static let preparation = 20
    var cues: [Int] { Array(stride(from: 0, to: seconds, by: 300)) + [seconds] }
    // Both bundled recordings are 48 kHz stereo PCM16 with a 44-byte WAV header.
    // Seeking between cues creates silent sparse regions without allocating a session-sized buffer.
    func write(to url: URL, bowl: Data, interval: Data) throws {
        let rate = 192000
        var header = Data(bowl.prefix(44))
        guard header.count == 44, interval.count > 44,
              header[12..<36] == interval[12..<36], seconds > 0 else { throw CocoaError(.fileReadCorruptFile) }
        let size = (seconds + Self.preparation) * rate + bowl.count
        for (offset, value) in [(4,size-8),(40,size-44)] {
            withUnsafeBytes(of: UInt32(value).littleEndian) { header.replaceSubrange(offset..<offset+4, with: $0) }
        }
        try header.write(to: url)
        let file = try FileHandle(forWritingTo: url)
        defer { try? file.close() }
        for cue in cues {
            try file.seek(toOffset: UInt64(44 + (cue + Self.preparation) * rate))
            try file.write(contentsOf: (cue == 0 || cue == seconds ? bowl : interval).dropFirst(44))
        }
    }
}
