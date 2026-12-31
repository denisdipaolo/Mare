import Foundation
var cal = Calendar(identifier:.gregorian)
cal.timeZone = TimeZone(identifier:"America/New_York")!
func date(_ day:Int,_ hour:Int) -> Date {
    cal.date(from:DateComponents(year:2026,month:3,day:day,hour:hour))!
}
let dates = [date(7,7),date(7,8),date(8,7),date(9,7)]
let p = Practice(dates,now:date(10,6),calendar:cal)
precondition(p.days == 3 && p.streak == 3 && p.hours[7] == 3)
precondition(Practice(dates,now:date(11,7),calendar:cal).streak == 0)
precondition(Practice(dates,now:date(9,8),calendar:cal).streak == 3)
precondition(Practice([]).days == 0)
let bowl = try Data(contentsOf:URL(fileURLWithPath:"Mare/Bowl.wav"))
let interval = try Data(contentsOf:URL(fileURLWithPath:"Mare/Interval.wav"))
for minutes in [5,15,20,60] {
    let score = Score(seconds:60*minutes)
    precondition(score.cues.count == minutes/5+1 && score.cues.last == minutes*60)
    let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at:tmp) }
    try score.write(to:tmp,bowl:bowl,interval:interval)
    let file = try FileHandle(forReadingFrom:tmp)
    defer {try? file.close()}
    let length = try file.seekToEnd()
    precondition(length == (score.seconds+20)*192000+bowl.count)
    try file.seek(toOffset:44)
    let silence = try file.read(upToCount:20*192000)
    precondition(silence == Data(count:20*192000))
    for i in 0...minutes/5 {
        let data = (i == 0 || i == minutes/5 ? bowl : interval).dropFirst(44)
        try file.seek(toOffset:UInt64(44+(20+i*300)*192000))
        let actual = try file.read(upToCount:data.count)
        precondition(actual == data)
    }
}
print("All history and audio checks passed")
