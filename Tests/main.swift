import Foundation

let opening = Board(seed:1)
assert(opening.items.isEmpty && opening.count(1) == 2 && opening.count(-1) == 2)
for move in opening.moves(1) {
    var placed = opening
    _ = placed.resolve(.land(move), player: 1)
    assert(placed.items.isEmpty)
}
for slide in TurnState().slides(on: opening) {
    var shifted = opening
    _ = shifted.resolve(.slide(slide), player: 1)
    assert(shifted.items.count == 1 && slide.cells.contains(shifted.items.keys.first!))
}

var board = Board()
board.items = [8:.twin,2:.lift,27:.twin,33:.lift]
var steal = Board()
steal.items = [8:.steal]
steal.stones[0] = -1
steal.stones[1] = -1
steal.stones[35] = -1
let effects = steal.resolve(.land(8),player:1)
assert(effects.flatMap(\.targets).count == 3)
assert(steal.count(1) == 7 && steal.stones[35] == -1)
for (item, destination) in [(Item.right,9),(.left,7),(.lift,2),(.down,14)] {
    var position = Board()
    position.items = [8:item]
    let steps = position.resolve(.land(8),player:1)
    assert(steps.count >= 4 && position.stones[destination] == 1)
    guard case .flip = steps[1].action, case .slide = steps[3].action else { fatalError() }
    assert(steps[3].before.stones[14] == 1)
    var turn = TurnState()
    _ = turn.finish(.land(8),on:position)
    assert(turn.player == -1 && turn.streak == 0)
}
assert(board.moves(1).sorted() == [8,13,22,27])
let combo = board.resolve(.land(8),player:1)
assert(combo.filter{if case .trigger = $0.action {return true};return false}.count == 2)
assert(board.stones[32] == 1 && board.stones[2] == 1 && board.stones[8] == 1)
for e in 0..<4 {
    let s = Slide(edge:e,line:0)
    var b = Board(seed:1)
    b.items = [s.cells[5]:.steal, s.cells[2]:.lift]
    assert(b.allows(s))
    _ = b.resolve(.slide(s),player:1)
    assert(b.items.count + b.stones.filter{$0 == Board.wild}.count == 3 && b.items[s.cells[0]] == .steal && b.items[s.cells[3]] == .lift)
    b.items = [s.cells[0]:.right]
    b.stones[s.cells[5]] = 1
    _ = b.resolve(.slide(s),player:1)
    assert(b.items.count + b.stones.filter{$0 == Board.wild}.count == 2 && b.items[s.cells[1]] == .right)
    assert(b.stones[s.cells[0]] == 1 && b.items[s.cells[0]] == nil)
    _ = b.resolve(.slide(s),player:1)
    assert(b.items.count + b.stones.filter{$0 == Board.wild}.count == 3 && b.items[s.cells[2]] == .right)
    var packed = Board(seed:1)
    for i in s.cells { packed.stones[i] = 1 }
    packed.stones[s.cells[2]] = 0
    _ = packed.resolve(.slide(s),player:1)
    assert(packed.items.count == 1 && packed.items[s.cells[3]] != nil)
    let frames = packed.resolve(.slide(s),player:1)
    assert(frames.count == 1 && packed.items.count == 1)

}

var game = TurnState()
var b = Board(seed:1)
let first = Action.slide(Slide(edge:0,line:2))
_ = b.resolve(first,player:game.player)
_ = game.finish(first,on:b)
assert(game.player == -1 && game.streak == 1)
assert(!game.slides(on:b).contains(Slide(edge:1,line:2)))
b.items[12] = .lift
assert(!b.moves(-1).contains(12))
let before = b.stones
let rejected = b.resolve(.land(12),player:-1)
assert(rejected.isEmpty && b.stones == before && b.items[12] != nil)
let second = Action.slide(Slide(edge:0,line:3))
_ = b.resolve(second,player:game.player)
_ = game.finish(second,on:b)
assert(game.player == 1 && game.slides(on:b).isEmpty)
let drop = Action.land(b.moves(1)[0])
_ = b.resolve(drop,player:game.player)
_ = game.finish(drop,on:b)
assert(game.streak == 0 && game.last == nil && !game.slides(on:b).isEmpty)
var comboTurn = TurnState()
_ = comboTurn.finish(.land(8),on:board)
assert(comboTurn.player == -1 && comboTurn.streak == 0)
var full = Board()
full.stones = (0..<36).map { $0%2 == 0 ? 1 : -1 }
full.items = [:]
var finalTurn = TurnState()
_ = finalTurn.finish(.land(35),on:full)
assert(finalTurn.finished)
// The reported 0–10 position still has movable rows and unused items.
for winner in [-1, 1] {
    var position = Board()
    position.stones = Array(repeating: 0, count: 36)
    for i in [9,13,14,15,19,20,21,25,27,34] { position.stones[i] = winner }
    position.items = [1:.down,2:.steal,8:.down,26:.right,29:.twin,33:.left]
    var state = TurnState()
    assert(position.allows(Slide(edge: 0, line: 2)))
    let pass = state.finish(.land(34), on: position)
    assert(pass == nil && state.finished && state.actions(on: position).isEmpty)
    assert(state.slides(on: position).isEmpty && state.computer(on: position) == nil)
}

var knockout = Board()
knockout.items = [8:.steal]
_ = knockout.resolve(.land(8), player: 1)
var knockoutTurn = TurnState()
_ = knockoutTurn.finish(.land(8), on: knockout)
assert(knockout.count(-1) == 0 && knockoutTurn.finished)

for n in 0..<1000 {
    var rng = DrawStream(value:UInt64(n)), state = TurnState(), position = Board(seed:UInt64(n)), moves = 0
    while !state.finished {
        let actions = state.actions(on:position)
        let action = actions[Int(rng.next() % UInt64(actions.count))]
        var plain = position
        plain.items = [:]
        assert(plain.moves(state.player) == position.moves(state.player))
        _ = position.resolve(action,player:state.player)
        _ = state.finish(action,on:position)
        assert(position.items.keys.allSatisfy{position.stones[$0] == 0})
        moves += 1
        assert(state.streak <= 2 && moves <= 180)
    }
}
print("All checks passed")
var lesson = Lesson.board, lessonState = TurnState()
for action in Lesson.sequence {
    assert(lessonState.actions(on:lesson).contains(action))
    let frames = lesson.resolve(action,player:lessonState.player,canSpawn:false)
    assert(lesson.items.isEmpty)
    _ = lessonState.finish(action,on:lesson)
    print(action,lesson.count(1),lesson.count(-1),Moment(player:1,frames:frames,after:lessonState).combo)
}
assert(lesson.count(1) > lesson.count(-1))
for level in [Level.easy,.normal,.hard] {
    var record = Record(level), state = TurnState(), b = Board(seed:record.seed)
    while !state.finished {
        let choice = state.computer(on:b,level:level)!
        assert(state.actions(on:b).contains(choice))
        record.moves.append(choice)
        _ = b.resolve(choice,player:state.player)
        _ = state.finish(choice,on:b)
    }
    let decoded = try JSONDecoder().decode(Record.self, from: JSONEncoder().encode(record))
    assert(decoded.timeline().last?.frames.last?.after == b)
}
print("1000 seeded games, tutorial and replay OK")
assert(game.preview(.slide(Slide(edge:0,line:8)),on:b) == nil)
var previewTurn = TurnState()
let pending = previewTurn.preview(first,on:opening)!
assert(pending.forecast?.items.isEmpty == true)
assert(pending.frames.last?.after.items.count == 1)
previewTurn = pending.after
let after = pending.frames.last!.after
assert(previewTurn.preview(.slide(Slide(edge:1,line:2)),on:after) == nil)
let next = previewTurn.preview(second,on:after)!
assert(next.after.preview(first,on:next.frames.last!.after) == nil)
let legal = opening.moves(1)[0]
assert(TurnState().preview(.land(legal),on:opening)?.forecast == TurnState().preview(.land(legal),on:opening)?.frames.last?.after)
print("Forecast and rejected moves OK")

var cells = Set<Int>()
for seed in 1...200 {
    var shifted = Board(seed:UInt64(seed))
    _ = shifted.resolve(first,player:1)
    cells.formUnion(shifted.items.keys)
}
assert(cells == [12,13,14,17])
var old = Record(.local,seed:3)
old.moves = [first]
old.edgeSpawnCount = nil
var saved = Board(seed:3)
_ = saved.resolve(first,player:1,legacySpawn:true)
assert(saved.items[12] != nil && old.timeline().last!.frames.last!.after == saved)
old.migrate()
old.moves.append(second)
_ = saved.resolve(second,player:-1)
assert(old.timeline().last!.frames.last!.after == saved)
print("Vacancy selection and legacy replay OK")

for item in [Item.allLeft,.allRight,.allUp,.allDown] {
    var test = Board(seed:32)
    test.items = [8:item,0:.erase,35:.twin]
    test.stones[30] = Board.wild
    let frames = test.resolve(.land(8),player:1)
    let movement = frames.first { $0.action == .trigger(8,item) }!
    let s = Slide(edge:item.sweep!,line:0)
    for i in 0..<36 {
        let x = (i%6+s.dx+6)%6, y = (i/6+s.dy+6)%6
        assert(movement.before.stones[i] == movement.after.stones[6*y+x])
        assert(movement.before.items[i] == movement.after.items[6*y+x])
    }
}
var wild = Board()
wild.stones = Array(repeating:0,count:36)
wild.stones[2] = Board.wild
wild.stones[1] = -1
wild.stones[3] = 1
assert(wild.count(1) == 1 && wild.count(-1) == 1)
assert(wild.captures(0,1) == [1] && wild.captures(4,-1) == [3])
var choices = Set<[Int]>()
for seed in 0..<50 {
    var test = Board(seed:UInt64(seed))
    test.items = [8:.erase]
    test.stones[35] = Board.wild
    for i in [0,1,2,3,4] { test.stones[i] = -1 }
    let initial = test
    let targets = test.resolve(.land(8),player:1).flatMap(\.targets)
    assert(Set(targets).count == 3 && targets.allSatisfy{test.stones[$0] == 0})
    assert(test.stones[35] == Board.wild)
    assert(TurnState().preview(.land(8),on:initial)?.forecast == test)
    choices.insert(targets.sorted())
}
assert(choices.count > 1)
print("Rare movement, rainbow and random removal OK")

let playerMoment = TurnState().preview(.land(8), on: opening)!
let cpuFrame = Frame(before: opening, after: opening, action: .trigger(8, .erase), targets: [])
let cpuMoment = Moment(player: -1, frames: [cpuFrame, cpuFrame], after: TurnState())
assert(Level.normal.highlight(in: [playerMoment, cpuMoment])?.player == 1)
assert(Level.local.highlight(in: [playerMoment, cpuMoment])?.combo == 2)
var legacyArchive = Archive()
legacyArchive.personalBests = nil
legacyArchive.stats[Level.normal.rawValue] = Stats(wins: 7, best: 9)
let oldData = try JSONEncoder().encode(legacyArchive)
var restored = try JSONDecoder().decode(Archive.self, from: oldData)
restored.prepare()
assert(restored.stats[Level.normal.rawValue]?.wins == 7)
assert(restored.stats[Level.normal.rawValue]?.best == 0)
restored.stats[Level.normal.rawValue]?.best = 4
restored.prepare()
assert(restored.stats[Level.normal.rawValue]?.best == 4)
print("Personal highlights and archive migration OK")

for color in [1, -1] {
    var last = wild
    last.stones = last.stones.map { $0 == color ? 0 : $0 }
    var state = TurnState()
    _ = state.finish(.land(0), on: last)
    assert(state.finished && last.count(color) == 0 && state.actions(on: last).isEmpty)
    var legacy = TurnState()
    _ = legacy.finish(.land(0), on: last, hasRecordedNext: true)
    assert(!legacy.finished)
}
for edge in 0..<4 {
    let expected = Slide(edge: edge, line: edge < 2 ? 1 : 4)
    assert(Slide.swipe(cell: 10, dx: Double(expected.dx * 30), dy: Double(expected.dy * 30), unit: 50) == expected)
}
assert(Slide.swipe(cell: 10, dx: 30, dy: 29, unit: 50) == nil)
assert(Slide.swipe(cell: 10, dx: 10, dy: 0, unit: 50) == nil)
print("Swipe directions, thresholds and wild elimination OK")

let seeds = Comeback.daily + Comeback.stages
assert(Set(seeds).count == 1107)
for seed in seeds {
    let problem = Comeback.build(seed: seed)!
    let start = problem.board
    assert(start.count(1) < start.count(-1))
    let wins = TurnState().actions(on:start).filter { move in
        let end = TurnState().preview(move, on:start)!.frames.last!.after
        return end.count(1) > end.count(-1)
    }
    assert(wins == [problem.solution])
}
let midnight = Date(timeIntervalSince1970: 1709164800)
let utc = TimeZone(secondsFromGMT:0)!
assert(Comeback.day(midnight, zone:utc) == Comeback.day(midnight.addingTimeInterval(-1), zone:utc) + 1)
var progress = ChallengeProgress()
for day in [5,5,6] { progress.record(day:day, stage:nil) }
assert(progress.streak == 2)
progress.record(day:9, stage:nil)
progress.record(day:nil, stage:11)
assert(progress.streak == 1 && progress.cleared == 2048)
print("1107 unique one-move puzzles, local date rollover and progress OK")

for count in 1...36 {
    let timing = FlipTiming(count)
    assert((0.54...1.0).contains(timing.duration))
    assert(timing.contacts.count == min(7,count))
    assert(zip(timing.contacts,timing.contacts.dropFirst()).allSatisfy { $0 < $1 })
    for i in 0..<count {
        assert(timing.progress(0,index:i) == 0)
        assert(timing.progress(1,index:i) > 0.99999)
    }
    for (n, t) in timing.contacts.enumerated() {
        let i = n*(count-1)/max(1,timing.contacts.count-1)
        let u = timing.progress(t,index:i)
        assert(abs(timing.height(u)) < 0.00001 && timing.rotation(u) > 0.99999)
    }
}
print("Flip duration, stagger, rotation and contact sync OK")

for count in 1...36 {
    let flip = FlipTiming(count)
    assert(flip.seconds(fast:false) == flip.duration)
    assert(flip.seconds(fast:true) == (count >= 4 ? 0.43 : 0.29))
    assert(flip.seconds(fast:true) < flip.seconds(fast:false))
}
print("Standard and fast flip speeds OK")

for player in [1,-1] {
    for cell in 0..<36 {
        var test = Board(seed:1)
        test.stones = Array(repeating:0,count:36)
        test.stones[cell] = player
        let frames = test.resolve(.trigger(cell,.twin),player:player)
        let adjacent = (0..<36).filter { (other: Int) -> Bool in
            let rowDistance = abs(other / 6 - cell / 6)
            let columnDistance = abs(other % 6 - cell % 6)
            return rowDistance + columnDistance == 1
        }
        assert(frames.first?.targets.sorted() == adjacent)
        assert(test.count(player) == adjacent.count+1)
    }
    var occupied = Board(seed:1)
    occupied.stones = Array(repeating:0,count:36)
    occupied.stones[14] = player
    occupied.stones[8] = -player
    occupied.stones[13] = Board.wild
    occupied.stones[15] = player
    let single = occupied.resolve(.trigger(14,.twin),player:player)
    assert(single.first?.targets == [20] && occupied.stones[20] == player)
    assert(occupied.stones[8] == -player && occupied.stones[13] == Board.wild)
    let prior = occupied
    let none = occupied.resolve(.trigger(14,.twin),player:player)
    assert(none.isEmpty && occupied == prior)
    _ = occupied.resolve(.trigger(14,.twin),player:player,legacyTwin:true)
    assert(occupied.stones[8] == player)
}
var lateral = Board(seed:3)
lateral.stones = Array(repeating:0,count:36)
lateral.stones[14] = 1
lateral.items[13] = .steal
let sequence8 = lateral.resolve(.trigger(14,.twin),player:1)
assert(sequence8.contains { $0.action == .trigger(13,.steal) })
print("Four-way twins, edges, occupancy, legacy and lateral combo OK")

assert(Item.catalog.count == 39 && !Item.catalog.contains(.rainbow))
assert(Set(Item.catalog).count == 39 && Item.allCases.count == 83)
assert(Item.odds.reduce(0) { $0 + $1.weight } == 100_000)
assert(Item.nova.percent == "0.005%" && Item.rainbow.percent == "4.00%")
assert(Item.mirror.area(from:0) == [35] && Item.mirror.area(from:14) == [21])
assert(Item.skipX.area(from:14) == [0,4,24,28])
assert(Item.knightBlast.area(from:0) == [8,13])
assert(Item.heart.area(from:0) == [14,15,20,21])
assert(Item.fortress.area(from:0) == [5,30,35])
assert(Item.bishop.area(from:14).count == 9 && Item.rook.area(from:14).count == 10)
assert(Item.nova.area(from:14).count == 19 && Item.nova.area(from:0).count == 15)
for n in 1...200 {
    var prior = Record(.local,seed:UInt64(n))
    prior.previousOddsCount = nil
    prior.moves = [first]
    var board12 = Board(seed:prior.seed)
    _ = board12.resolve(first,player:1,previousOdds:true)
    var loaded = try JSONDecoder().decode(Record.self,from:JSONEncoder().encode(prior))
    assert(loaded.timeline().last!.frames.last!.after == board12)
    loaded.migrate()
    loaded.moves.append(second)
    _ = board12.resolve(second,player:-1)
    assert(loaded.timeline().last!.frames.last!.after == board12)
}
let visible = Item.visibleCatalog(known:[])
assert(visible.count == 38 && visible.last == .nova && !visible.contains(.secret))
assert(Item.visibleCatalog(known:Set(visible)) == visible)
assert(Item.visibleCatalog(known:[.secret]) == visible + [.secret])
assert(Item.secret.percent == "0.001%")
for player in [1,-1] {
    for origin in 0..<36 {
        var test = Board(seed:1)
        test.stones = (0..<36).map { $0 % 2 == 0 ? -player : 0 }
        test.stones[origin] = player
        test.stones[(origin + 6) % 36] = Board.wild
        let before = test.stones
        let event = test.resolve(.trigger(origin,.secret),player:player)[0]
        for i in 0..<36 {
            let dx = abs(origin % 6 - i % 6), dy = abs(origin / 6 - i / 6)
            let hit = (dx == 0 || dy == 0 || dx == dy) && before[i] != Board.wild
            assert(event.after.stones[i] == (hit ? player : before[i]))
        }
    }
}
let hiddenSeed:UInt64 = 106911
var rareBoard = Board(seed:hiddenSeed)
var rareArchive = Archive()
rareArchive.prepare()
let firstRare = rareBoard.resolve(first,player:1)
assert(rareArchive.registerSpawns(firstRare) == .secret)
assert(rareArchive.registerSpawns(firstRare) == nil)
let persistedRare = try JSONDecoder().decode(Archive.self,from:JSONEncoder().encode(rareArchive))
assert(persistedRare.collection == [.secret])
var old38 = Record(.local, seed:hiddenSeed)
old38.beforeSecretCount = nil
old38.moves = [first]
old38.migrate()
let replay38 = old38.timeline()[0].frames.last!.after
assert(replay38.stones.contains(Board.wild) && replay38.items.isEmpty)
var new39 = Record(.local, seed:hiddenSeed)
new39.moves = [first]
assert(new39.timeline()[0].frames.last!.after == rareBoard)
let tickets = (0..<Item.ticketCount).map(Item.ticket)
for slot in Item.odds {
    assert(slot.weight > 0 && tickets.filter { $0 == slot.item }.count == slot.weight)
}
var demoBoards = Set<[Int]>()
for item in Item.catalog {
    let examples = item.demonstrations
    assert(examples.count == 2)
    var origins = Set<Int>()
    for frames in examples {
        guard let opening = frames.first, case .land(let cell) = opening.action,
              let trigger = frames.first(where:{ $0.action == .trigger(cell,item) }),
              let end = frames.last?.after else { fatalError(item.rawValue) }
        var board = opening.before
        assert(demoBoards.insert(board.stones).inserted && origins.insert(cell).inserted)
        assert(board.items == [cell:item] && board.canPlace(cell,player:1))
        assert(board.linkedLanding(cell,player:1) == nil)
        assert(board.scoreGap < 0 && trigger.before.scoreGap < 0 && end.scoreGap > 0, item.rawValue)
        assert(end.items.isEmpty)
        _ = board.resolve(.land(cell),player:1)
        assert(board == end)
    }
}
print("78 distinct skill-driven comebacks OK")
assert(Item.cross.area(from:0) == [1,6])
assert(Item.saltire.area(from:0) == [7])
for item in [Item.cross,.saltire] {
    var field = Board(seed:8)
    field.stones = Array(repeating:0,count:36)
    let area = item.area(from:14)
    field.stones[area[0]] = Board.wild
    field.stones[area[1]] = -1
    _ = field.resolve(.trigger(14,item),player:1)
    assert(field.stones[area[0]] == Board.wild)
    assert(area.dropFirst().allSatisfy { field.stones[$0] == 1 })
}
var book = Archive()
book.prepare()
assert(book.collection.isEmpty)
for item in Item.catalog { for frames in item.demonstrations { book.registerSpawns(frames) } }
assert(book.collection.isEmpty)
for n in 1...300 {
    var field = Board(seed:UInt64(n))
    let frames = field.resolve(first,player:1)
    let previous = book.collection, previousNext = book.nextCollection
    let seen = book.registerSpawns(frames)
    let tokens = field.items.values
    assert(book.collection == previous.union(tokens.filter { $0.isCollectible }))
    assert(book.nextCollection == previousNext.union(tokens.filter { $0.isNext }.map(\.baseItem)))
    let newToken = tokens.first { $0.isNext ? !previousNext.contains($0.baseItem) : $0.isCollectible && !previous.contains($0) }
    assert(seen == newToken?.baseItem)
    assert(book.registerSpawns(frames) == nil)
}
let decodedBook = try JSONDecoder().decode(Archive.self,from:JSONEncoder().encode(book))
assert(!book.collection.isEmpty && decodedBook.collection == book.collection)
for seed in seeds {
    let plain = Comeback.playable(seed:seed,known:[])!
    assert(plain.board.items.isEmpty)
}
print("39 skills, 100000 tickets, collection persistence and spoiler-free puzzles OK")

let ranked = Item.visibleCatalog(known:[.secret])
let weights = Dictionary(uniqueKeysWithValues:Item.odds.map { ($0.item,$0.weight) })
assert(zip(ranked,ranked.dropFirst()).allSatisfy { weights[$0]! >= weights[$1]! })
assert(ranked.last == .secret && ranked.count == 39)
var linkedSkills = Set<Item>()
for seed in 1...600 {
    var field = Board(seed:UInt64(seed))
    field.directNext = false
    let skill = field.nextSkill
    var shifted = field
    let sequence = shifted.resolve(first,player:1)
    guard case .spawn(let cell) = sequence.last!.action else { fatalError() }
    assert(shifted.token(at:cell) == skill)
    var normal = field
    normal.items[8] = .erase
    _ = normal.resolve(.land(8),player:1)
    assert(normal.nextSkill == skill)
    let state = TurnState()
    assert(!state.accepts(.cast(15),on:field) && state.preview(.cast(15),on:field) == nil)
    if skill == .twin {
        var oldRecord = Record(.local,seed:UInt64(seed))
        oldRecord.moves = [.cast(15)]
        assert(!oldRecord.timeline()[0].frames.isEmpty)
    }
    for key in [Item.knight,.leap,.mirror] {
        var origin = field
        origin.stones[35] = -1; origin.stones[0] = -1
        origin.items[8] = key
        assert(origin.linkedLanding(8,player:1) == nil)
        origin.oldLinks = true
        assert(origin.linkedLanding(8,player:1) != nil || origin.nextSkill == .rainbow)
        origin.oldLinks = false
        origin.items[8] = .relay
        let landing = origin.linkedLanding(8,player:1)
        if !skill.isPayload { assert(landing == nil); continue }
        let landed = landing!.last!.after
        let targets = landed.ownStones(1)
        assert(targets.contains(8) && targets.contains(14))
        assert(!state.accepts(.link(8,35),on:origin))
        for target in targets {
            let action = Action.link(8,target)
            let result = state.preview(action,on:origin)!
            let trigger = result.frames[landing!.count]
            assert(trigger.action == .cast(target) && trigger.before == landed)
            assert(result.frames.last!.after.nextSkill == shifted.nextSkill)
            var album = Archive()
            assert(album.registerSpawns(result.frames) == skill)
            assert(album.nextCollection == [skill] && album.collection.isEmpty)
            linkedSkills.insert(key)
        }
    }
}
assert(linkedSkills.count == 3)
var chain15 = Board(seed:5)
chain15.stones = Array(repeating:0,count:36)
chain15.items = [13:.right,15:.pairY]
let chainFrames = chain15.resolve(.trigger(14,.twin),player:1)
assert(chainFrames.contains { $0.action == .trigger(16,.pairY) })
print("NEXT parity, random removal isolation, placement links, replay, unlocks and moving combos OK")


for n in 1...40 {
    var record = Record(.normal,seed:UInt64(n))
    var position = Board(seed:record.seed), turn = TurnState()
    while !turn.finished {
        let action = turn.computer(on:position,level:n == 1 ? .hard : .normal,useSkills:true)!
        guard let result = turn.preview(action,on:position) else {fatalError("Illegal CPU action")}
        position = result.frames.last!.after
        turn = result.after
        record.moves.append(action)
        assert(record.moves.count < 200)
    }
    let history = record.timeline()
    assert(history.last!.after.finished && history.last!.frames.last!.after == position)
}
print("CPU NEXT play and full match replay OK")

var invalid15 = Archive()
for invalid in [Action.slide(Slide(edge:-1,line:2)),.land(100),.cast(-1),.trigger(0,.secret),.flip([8]),.spawn(5),.cast(14)] {
    invalid15.active.moves = [invalid]
    let badData = try JSONEncoder().encode(invalid15)
    assert(Archive.restore(badData) == nil)
}
let cleanData = try JSONEncoder().encode(persistedRare)
assert(Archive.restore(cleanData)?.collection == [.secret])
print("Archive validation OK")
var linkedGames = 0
for seed in 1...10000 {
    var album = Archive()
    album.active = Record(.local,seed:UInt64(seed))
    var b = Board(seed:UInt64(seed))
    var state = TurnState()
    _ = b.resolve(first,player:1)
    _ = state.finish(first,on:b)
    album.active.moves = [first]
    guard let cell = b.items.keys.first, let landed = b.linkedLanding(cell,player:state.player)?.last?.after else {continue}
    album.active.pendingLanding = cell
    let data = try JSONEncoder().encode(album)
    let loaded = Archive.restore(data)!
    assert(loaded.active.pendingLanding == cell)
    let move = Action.link(cell,b.nextTargets(at:cell,landed:landed,player:state.player)[0])
    let result = state.preview(move,on:b)!
    album.active.pendingLanding = nil
    album.active.moves.append(move)
    let history = album.active.timeline()
    assert(history.count == 2 && history.last!.frames.last!.after == result.frames.last!.after)
    linkedGames += 1
    if linkedGames >= 10 { break }
}
assert(linkedGames > 0)
print("Saved target selection and linked replay OK")

assert(Stats().rateLabel == "未対局")
assert(Stats(losses:1).rateLabel == "勝率 0.0%")
assert(Stats(wins:1,losses:2,draws:1).rateLabel == "勝率 25.0%")
var outcome20 = Board(seed:20)
assert(outcome20.endReason == "両者とも打てる手なし")
outcome20.stones = (0..<36).map { $0 % 2 == 0 ? 1 : -1 }
assert(outcome20.endReason == "盤面がすべて埋まりました")
assert(outcome20.scoreGap == 0 && outcome20.resultLine.contains("引き分け"))
outcome20.stones = Array(repeating:1,count:36)
outcome20.stones[0] = Board.wild
assert(outcome20.endReason == "白の石が0枚" && outcome20.scoreGap == 35)
let date20 = Date(timeIntervalSince1970:1700000000)
var saved20 = Archive()
saved20.active.moves = [first]
assert(saved20.active.timeline()[0].moveLabel == "黒  3行目を右へ")
let old20 = try JSONEncoder().encode(saved20)
assert(Archive.restore(old20)?.active.completedAt == nil)
saved20.complete(outcome20,best:0,at:date20)
let data20 = try JSONEncoder().encode(saved20)
assert(Archive.restore(data20)?.recent.first?.completedAt == date20)
print("Result reasons, history, completion dates and win rates OK")

var replays21 = Archive()
for seed in 1...10 {
    replays21.active = Record(.normal, seed: UInt64(seed))
    replays21.complete(outcome20, best: seed)
}
assert(replays21.recent.map(\.seed) == [10,9,8])
replays21.recent += (1...7).reversed().map { Record(.normal,seed:UInt64($0)) }
let legacy21 = try JSONEncoder().encode(replays21)
var restored21 = Archive.restore(legacy21)!
restored21.prepare()
assert(restored21.recent.map(\.seed) == [10,9,8])
assert(restored21.stats[Level.normal.rawValue]?.played == 10)
assert(restored21.stats[Level.normal.rawValue]?.best == 10)
print("Three recent replays and cumulative stats OK")

var end26 = Board(seed:1)
end26.stones = [
    -1,-1,-1,-1,1,-1, -1,-1,1,1,1,-1,
    -1,1,1,1,1,-1, -1,1,1,1,1,-1,
    -1,-1,-1,1,-1,-1, 1,1,1,1,1,0
]
end26.items = [35:.mirror]
var turn26 = TurnState()
_ = turn26.finish(first,on:end26)
assert(turn26.player == -1 && !turn26.finished)
assert(turn26.guidance(on:end26)?.contains("残り1マス（スキル含む）") == true)
assert(turn26.guidance(on:end26)?.contains("置けません") == true)
assert(TurnState().guidance(on:opening) == nil)
assert(TurnState().guidance(on:end26)?.contains("置けません") == false)
assert(TurnState().preview(.land(8),on:opening)?.frames.last?.after.scoreGap == 3)
var local26 = Record(.local,seed:11)
assert(local26.rematchStartsWhite)
local26 = Record(.local,seed:12,whiteFirst:local26.rematchStartsWhite)
assert(local26.startsWhite && !local26.rematchStartsWhite)
assert(!Record(.normal,whiteFirst:true).startsWhite)
let move26 = Action.land(Board(seed:12).moves(-1)[0])
local26.moves = [move26]
var save26 = Archive()
save26.active = local26
let encoded26 = try JSONEncoder().encode(save26)
let restored26 = Archive.restore(encoded26)!.active
assert(restored26.timeline().first?.player == -1)
assert(restored26.timeline().first?.after.player == 1)
assert(restored26.timeline().first?.frames.last?.after == local26.initialTurn.preview(move26,on:Board(seed:12))?.frames.last?.after)
let reversal26 = Moment(player:1,frames:Item.steal.demonstrations[0],after:TurnState())
assert(reversal26.comebackCaption != nil)
assert(Level.local.replayPeak(in:[cpuMoment,reversal26])?.player == 1)
assert(Level.local.highlight(in:[cpuMoment,reversal26])?.combo == 2)
assert(Level.normal.replayPeak(in:[playerMoment])?.gain == playerMoment.gain)
print("Endgame guidance, opening lesson, alternating rematches and comeback highlights OK")

let reel28 = [playerMoment,cpuMoment,reversal26,playerMoment]
assert(Level.normal.replayPeakIndex(in:reel28) == 2)
assert(Level.local.replayPeakIndex(in:reel28) == 2)
assert(Level.local.replayPeakIndex(in:[playerMoment,cpuMoment]) == 1)
assert(Level.normal.replayPeakIndex(in:[cpuMoment]) == nil)
assert(Level.local.replayPeakIndex(in:[]) == nil)
assert(Level.local.replayPeakIndex(in:[reversal26,reversal26]) == 0)
assert(reversal26.replaySummary.contains("逆転"))
assert(playerMoment.replaySummary == "黒 4  白 1")
let white28 = Moment(player:-1,frames:reversal26.frames.map { frame in
    var a = frame.before, b = frame.after
    a.stones = a.stones.map { -$0 }
    b.stones = b.stones.map { -$0 }
    return Frame(before:a,after:b,action:frame.action,targets:frame.targets)
},after:TurnState())
assert(white28.replaySummary.contains("白が逆転"))
assert(Level.normal.replayPeakIndex(in:[white28,playerMoment]) == 1)
assert(Level.local.replayPeakIndex(in:[white28,playerMoment]) == 0)
print("Replay indices, black and white summaries, ties and CPU filtering OK")

assert(Item.relay.percent == "5.00%" && Item.mirror.pairPercent == "0.115385%")
assert(Item.secret.pairPercent == "0.000055%" && Item.leap.pairPercent == "0.131868%")
var nextBook29 = Archive()
for item in Item.catalog {
    assert(item.nextDemonstrations.count == 2)
    for frames in item.nextDemonstrations {
        let before = frames.first!.before
        guard case .land(let cell) = frames.first!.action,
              let cast = frames.first(where: { if case .cast = $0.action {return true}; return false }),
              case .cast(let target) = cast.action else {fatalError(item.rawValue)}
        assert(before.items[cell] == item.nextVariant && cast.castSkill == item && before.nextSkill == frames.last!.after.nextSkill)
        assert(cast.before.stones[target] == (item.nextTargetsEnemy ? -1 : 1) && target != cell)
        assert(TurnState().accepts(.link(cell,target),on:before))
        assert(cast.before.scoreGap < 0 && frames.last!.after.scoreGap > 0)
        assert(frames.contains { $0.action == .trigger(target,item) })
        assert(!frames.contains { $0.action == .trigger(cell,.relay) })
        nextBook29.registerSpawns(frames)
    }
}
assert(nextBook29.collection.isEmpty && nextBook29.nextCollection == Set(Item.catalog))
let book29data = try JSONEncoder().encode(nextBook29)
assert(Archive.restore(book29data)?.nextCollection == Set(Item.catalog))
assert(nextBook29.bookProgress == "39 / 77")
var oldGames29 = 0
for n in 1...15000 {
    var old = Archive()
    old.active = Record(.local,seed:UInt64(n))
    var position = Board(seed:UInt64(n))
    position.oldLinks = true
    _ = position.resolve(first,player:1)
    guard let cell = position.items.keys.first, let after = position.linkedLanding(cell,player:-1)?.last?.after else { continue }
    old.active.moves = [first]
    old.active.pendingLanding = cell
    var json = try JSONSerialization.jsonObject(with:JSONEncoder().encode(old)) as! [String:Any]
    var active = json["active"] as! [String:Any]
    active.removeValue(forKey:"standaloneNext")
    json["active"] = active
    let data = try JSONSerialization.data(withJSONObject:json)
    var restored = Archive.restore(data)!
    restored.prepare()
    assert(restored.active.timeline().last!.frames.last!.after == position)
    let move = Action.link(cell,after.ownStones(-1)[0])
    restored.active.pendingLanding = nil
    restored.active.moves.append(move)
    _ = position.resolve(move,player:-1)
    assert(restored.active.timeline().last!.frames.last!.after == position)
    oldGames29 += 1
    if oldGames29 == 5 {break}
}
assert(oldGames29 == 5)
print("Targeted NEXT, 78 linked reversals, split collection and legacy pending games OK")

assert(TurnAccent(playerMoment) == nil)
assert(TurnAccent(reversal26)?.comeback == true)
assert(TurnAccent(white28)?.headline == "白が逆転！")
let combo30 = Moment(player:1,frames:chainFrames,after:TurnState())
assert(combo30.combo == 3 && TurnAccent(combo30)?.headline == "3 COMBO")
for skill in Item.catalog {
    for frames in skill.nextDemonstrations {
        let move = Moment(player:1,frames:frames,after:TurnState())
        let accent = TurnAccent(move)!
        assert(accent.comeback && accent.headline == "黒が逆転！")
        assert(accent.detail == "\(-frames.first!.before.scoreGap)枚差から\(frames.last!.after.scoreGap)枚リード")
    }
}
func leadTest30(_ start: Int,_ end: Int) -> Moment {
    func position(_ gap: Int) -> Board {
        var b = Board(seed:2)
        for i in 0..<abs(gap) { b.stones[i] = gap.signum() }
        return b
    }
    let frame = Frame(before:position(start),after:position(end),action:.land(0),targets:[])
    return Moment(player:1,frames:[frame],after:TurnState())
}
assert(TurnAccent(leadTest30(-3,1)) == nil)
assert(TurnAccent(leadTest30(-4,1))?.comeback == true)
assert(TurnAccent(leadTest30(-4,0)) == nil)
assert(TurnAccent(leadTest30(0,5)) == nil)
print("Turn accents: full NEXT move, chains, both sides and quiet lead changes OK")

var finds31 = Archive()
finds31.active = Record(.local,seed:hiddenSeed)
finds31.prepare()
let secret31 = finds31.recordMove(first,frames:firstRare)!
assert(secret31.turn == 1 && !secret31.nextMode && secret31.item == .secret)
assert(finds31.active.moves == [first])
let ongoing31 = try JSONEncoder().encode(finds31)
var resumed31 = Archive.restore(ongoing31)!
resumed31.prepare()
assert(resumed31.active.discoveries == [secret31])
resumed31.complete(rareBoard,best:0)
resumed31.active = Record(.local,seed:1)
let complete31 = try JSONEncoder().encode(resumed31)
let saved31 = Archive.restore(complete31)!
assert(saved31.recent.first?.discoveries == [secret31] && saved31.active.discoveries == nil)
let linked31 = Item.secret.nextDemonstrations[0]
let cast31 = linked31.first { if case .cast = $0.action {return true}; return false }!
guard case .cast(let target31) = cast31.action, case .land(let cell31) = linked31[0].action else {fatalError()}
let link31 = Action.link(cell31,target31)
assert(finds31.recordMove(link31,frames:linked31)?.nextMode == true)
assert(finds31.active.discoveries?.last?.turn == 2)
assert(finds31.recordMove(link31,frames:linked31) == nil)
assert(finds31.recordMove(first,frames:firstRare) == nil)
assert(Set(finds31.active.discoveries!.map(\.id)).count == 2)
assert(finds31.active.moves.count == 4)
assert(finds31.nextMastery == [.secret] && finds31.mastery.isEmpty)
assert(finds31.active.masteries?.first?.turn == 2)
var old31 = Archive()
old31.active = Record(.local,seed:hiddenSeed)
old31.active.moves = [first]
old31.prepare()
assert(old31.collection.contains(.secret) && old31.active.discoveries == nil)
print("Per-match discoveries, separate NEXT entries, duplicate filtering and save migration OK")

let white32 = Record(.normal,seed:321,humanWhite:true)
assert(white32.playsWhite && white32.isCPU(1) && !white32.isCPU(-1))
assert(white32.initialTurn.player == 1 && !white32.startsWhite)
assert(white32.peakIndex(in:[reversal26,white28]) == 1)
assert(white32.personalBest(in:[playerMoment,cpuMoment]) == cpuMoment.combo)
let local32 = Record(.local,whiteFirst:true,humanWhite:true)
assert(!local32.isCPU(1) && !local32.isCPU(-1) && local32.initialTurn.player == -1)
assert(!local32.rematchStartsWhite && local32.humanSide == 1)
let legacy32 = try JSONDecoder().decode(Record.self,from:JSONEncoder().encode(Record(.normal)))
assert(!legacy32.playsWhite && legacy32.isCPU(-1))
var stats32 = Archive()
stats32.active = white32
var result32 = Board(seed:1)
result32.stones[0] = -1
stats32.complete(result32,best:2)
assert(stats32.stats[Level.normal.rawValue]?.wins == 1)
stats32.complete(result32,best:2)
assert(stats32.recent.count == 1 && stats32.stats[Level.normal.rawValue]?.wins == 1)
stats32.active = Record(.normal,seed:322,humanWhite:true)
result32.stones[0] = 1
stats32.complete(result32,best:0)
assert(stats32.stats[Level.normal.rawValue]?.losses == 1)
for level in [Level.easy,.normal,.hard] {
    var archive32 = Archive()
    archive32.active = Record(level,seed:321,humanWhite:true)
    var board32 = archive32.active.initialBoard
    var turn32 = archive32.active.initialTurn
    while !turn32.finished {
        let step = turn32.computer(on:board32,level:level,useSkills:true)!
        let move = turn32.preview(step,on:board32)!
        archive32.recordMove(step,frames:move.frames,player:move.player)
        board32 = move.frames.last!.after
        turn32 = move.after
        if archive32.active.moves.count == 1 {
            let data = try JSONEncoder().encode(archive32)
            archive32 = Archive.restore(data)!
            assert(archive32.active.playsWhite && turn32.player == -1)
        }
    }
    let history = archive32.active.timeline()
    assert(history.first?.player == 1 && history.last?.frames.last?.after == board32)
    let expected = history.filter { $0.player == -1 }.map(\.combo).max() ?? 0
    assert(archive32.active.personalBest(in:history) == expected)
    assert(history[archive32.active.peakIndex(in:history)!].player == -1)
    assert((archive32.active.victoryTitle() != nil) == (board32.scoreGap < 0))
    archive32.complete(board32,best:expected)
    let saved = try JSONEncoder().encode(archive32)
    let decoded = Archive.restore(saved)!
    assert(decoded.recent[0].playsWhite)
    assert(decoded.stats[level.rawValue]?.wins == (board32.scoreGap < 0 ? 1 : 0))
}
print("CPU black opening, white human results and highlights, restoration and local selection OK")

let variants33 = Item.catalog.map(\.nextVariant)
assert(Set((variants33 + Item.catalog).map(\.number)) == Set(1...78))
let counts33 = Dictionary(grouping:(0..<91000).map { Item.directTicket(UInt64($0)*100000) },by:{$0})
for base in Item.catalog {
    let card = base.nextVariant
    assert(card.isNext && card.baseItem == base && card.number == base.number + 39)
    // The normal-only card takes one twin ticket, leaving NEXT weights unchanged.
    assert(counts33[card]?.count == weights[base]! + (base == .twin ? 1 : 0))
}
assert((0..<100000).allSatisfy { Item.directTicket(UInt64($0)) != .relay })
var saved33 = 0
for n in 1...20000 {
    var fresh = Archive()
    fresh.active = Record(.local,seed:UInt64(n))
    var b = fresh.active.initialBoard
    guard b.nextSkill.isNext else { continue }
    let preview = b.nextSkill
    let spawn = b.resolve(first,player:1)
    guard let cell = b.items.keys.first, let after = b.linkedLanding(cell,player:-1)?.last?.after else { continue }
    assert(b.items[cell] == preview && fresh.recordMove(first,frames:spawn)?.title == preview.rawValue && fresh.nextMastery.isEmpty)
    fresh.active.pendingLanding = cell
    let data = try JSONEncoder().encode(fresh)
    var restored = Archive.restore(data)!
    restored.prepare()
    assert(restored.active.timeline().last!.frames.last!.after == b)
    let action = Action.link(cell,b.nextTargets(at:cell,landed:after,player:-1)[0])
    let frames = b.resolve(action,player:-1)
    restored.active.pendingLanding = nil
    assert(restored.recordMove(action,frames:frames,player:-1) == nil)
    assert(restored.nextMastery.contains(preview.baseItem) && !restored.mastery.contains(preview.baseItem))
    assert(restored.active.timeline().last!.frames.last!.after == b && b.nextSkill == after.nextSkill)
    var json = try JSONSerialization.jsonObject(with:data) as! [String:Any]
    var active = json["active"] as! [String:Any]
    active.removeValue(forKey:"targetedNext")
    json["active"] = active
    let oldData = try JSONSerialization.data(withJSONObject:json)
    let old = try JSONDecoder().decode(Archive.self,from:oldData)
    let oldBoard = old.active.timeline().last!.frames.last!.after
    assert(oldBoard.items[cell] == .relay && !oldBoard.directNext)
    if oldBoard.nextSkill.isPayload {
        assert(Archive.restore(oldData) != nil)
        saved33 += 1
    }
    if saved33 == 5 { break }
}
assert(saved33 == 5)
print("All 39 direct NEXT weights, 78 card numbers, preview persistence and both pending save formats OK")

// Structurally valid coordinates can still break the shared shift rules.
for moves in [[Action.slide(Slide(edge:0,line:0))],
              [.slide(Slide(edge:0,line:2)),.slide(Slide(edge:1,line:2))],
              [.slide(Slide(edge:0,line:2)),.slide(Slide(edge:0,line:3)),.slide(Slide(edge:1,line:2))]] {
    var bad = Archive()
    bad.active.moves = moves
    let data = try JSONEncoder().encode(bad)
    assert(Archive.restore(data) == nil)
}

// Same visible NEXT, different private spawn positions and random removal streams.
var samples = [Board]()
for seed in 1...5000 {
    var position = Board(seed:UInt64(seed))
    guard position.nextSkill == .twin else { continue }
    position.items[8] = .erase
    position.stones[0] = -1
    position.stones[4] = -1
    position.stones[10] = -1
    samples.append(position)
    if samples.count == 12 { break }
}
assert(samples.count == 12)
let shiftTest = Action.slide(Slide(edge:0,line:2))
let actualSpawns = samples.map { TurnState().preview(shiftTest,on:$0)!.frames.last!.action }
assert(actualSpawns.contains { $0 != actualSpawns[0] })
for level in [Level.normal,.hard] {
    let choices = samples.map { TurnState().computer(on:$0,level:level,useSkills:true)! }
    assert(choices.allSatisfy { $0 == choices[0] })
}
print("Invalid shifts rejected and CPU choices independent of private draws OK")

assert(Comeback.shiftPractice?.solution == .slide(Slide(edge:0,line:5)))
assert(Comeback.shiftPractice?.board.items.isEmpty == true)

// CPU wins advance exactly one board, independent of color or difficulty.
var unlocked = Archive()
assert(unlocked.maxSize == 6 && !unlocked.cpuLevels.contains(.ultra))
for (index,level) in [Level.local,.normal,.hard,.easy,.hard,.normal].enumerated() {
    let n = index == 5 ? 8 : 6
    unlocked.active = Record(level,seed:UInt64(index+1),humanWhite:index == 5,size:n)
    var final = unlocked.active.initialBoard
    final.stones[0] = [1,0,-1,1,1,-1][index]
    unlocked.complete(final,best:0)
    assert(unlocked.maxSize == [6,6,6,8,8,8][index])
    assert(unlocked.unlockedThisMatch == [nil,nil,nil,8,nil,nil][index])
}
let sizeSave = try JSONEncoder().encode(unlocked)
assert(Archive.restore(sizeSave)?.maxSize == 8)
var priorWins = Archive()
priorWins.stats[Level.easy.rawValue] = Stats(wins:1)
assert(priorWins.maxSize == 8)
priorWins.stats[Level.ultra.rawValue] = Stats(wins:1)
assert(priorWins.maxSize == 8)
assert(Item.heart.area(from:0,size:8) == [27,28,35,36])
assert(Slide.swipe(cell:63,dx:42,dy:0,unit:40,size:8) == Slide(edge:0,line:7))
assert(Slide.swipe(cell:48,dx:42,dy:0,unit:40,size:7) == Slide(edge:0,line:6))
assert(Item.border.area(from:24,size:7).count == 24)
assert(Item.mirror.area(from:0,size:7) == [48])
assert(Item.pairX.area(from:42,size:7) == [43])
for edge in 0..<4 {
    var field = Board(seed:47,size:7)
    let slide = Slide(edge:edge,line:6)
    let line = slide.cells(size:7)
    assert(Set(line).count == 7)
    field.items[line.last!] = .nextMirror
    _ = field.resolve(.slide(slide),player:1)
    assert(field.items[line[0]] == .nextMirror)
}
for seed in 1...100 {
    let size = seed.isMultiple(of:2) ? 8 : 7
    var game = size == 7 ? Record(.ultra,seed:UInt64(seed),size:7) : Record(.easy,seed:UInt64(seed),size:8)
    var field = game.initialBoard, state = game.initialTurn
    assert(field.stones.count == size*size && field.moves(1).count == 4)
    assert(field.nextSkill == Record(.hard,seed:UInt64(seed)).initialBoard.nextSkill)
    var choices = DrawStream(value:UInt64(seed))
    while !state.finished {
        let options = state.matchActions(on:field)
        let move:Action
        if seed == 1 {
            move = state.computer(on:field,level:.ultra,useSkills:true)!
            assert(move == state.computer(on:field,level:.hard,useSkills:true))
        } else {
            move = options[Int(choices.next() % UInt64(options.count))]
        }
        let turn = state.preview(move,on:field)!
        field = turn.frames.last!.after
        state = turn.after
        game.moves.append(move)
        assert(field.stones.count == size*size && field.items.keys.allSatisfy { field.stones[$0] == 0 })
        assert(game.moves.count < 300)
    }
    let saved = try JSONEncoder().encode(game)
    let loaded = try JSONDecoder().decode(Record.self,from:saved)
    assert(loaded.checkedTimeline()?.last?.frames.last?.after == field)
}
print("Board unlocks, 7×7 and 8×8 wrapping, skill geometry, hard search and 100 match replays OK")

// A shared shift limit cannot end a live board with no placements.
for size in [6,7,8] {
    var stuck = Board(seed:2,size:size)
    stuck.stones = Array(repeating:0,count:size*size)
    stuck.stones[size+1] = 1
    stuck.stones[2*size+3] = -1
    assert(stuck.moves(1).isEmpty && stuck.moves(-1).isEmpty)
    var turn = TurnState()
    _ = turn.finish(.slide(Slide(edge:0,line:1)),on:stuck)
    var historical = turn
    _ = historical.finish(.slide(Slide(edge:2,line:3)),on:stuck,allowBonus:false)
    assert(historical.finished)
    _ = turn.finish(.slide(Slide(edge:2,line:3)),on:stuck)
    assert(!turn.finished && turn.bonusShift && turn.streak == 1 && turn.player == 1)
    assert(!turn.slides(on:stuck).contains(Slide(edge:3,line:3)))
    let rescue = turn.preview(.slide(Slide(edge:1,line:2)),on:stuck)!
    let opened = rescue.frames.last!.after
    assert(!rescue.after.finished && !rescue.after.bonusShift && rescue.after.streak == 2)
    assert(rescue.after.actions(on:opened).contains(.land(0)))
}
assert(Item.gameChanger.number == 79 && Item.gameChanger.percent == "0.001%")
assert(!Item.gameChanger.isPayload && Item.gameChanger.nextDemonstrations.isEmpty)
assert(!counts33.keys.contains(.gameChanger))
assert(Item.gameChanger.demonstrations.count == 2)
for frames in Item.gameChanger.demonstrations {
    assert(frames.compactMap(\.swipeNumber) == Array(1...10))
    assert(frames.last!.after.scoreGap > 0)
}
var changerSave = Archive()
changerSave.active = Record(.local,seed:165593)
let gcStart = changerSave.active.initialBoard
assert(gcStart.nextSkill == .gameChanger)
let gcShift = TurnState().preview(first,on:gcStart)!
let gcBoard = gcShift.frames.last!.after
assert(gcBoard.items[17] == .gameChanger && !gcBoard.isLink(17))
let gcDiscovery = changerSave.recordMove(first,frames:gcShift.frames)
assert(gcDiscovery?.item == .gameChanger && gcDiscovery?.nextMode == false)
assert(changerSave.collection == [.gameChanger] && changerSave.nextCollection.isEmpty)
let gcMove = gcShift.after.preview(.land(17),on:gcBoard)!
assert(gcMove.frames.compactMap(\.swipeNumber) == Array(1...10))
assert(gcMove.after.streak == 0 && gcMove.combo == 1)
for frame in gcMove.frames {
    if let _ = frame.swipeNumber, case .slide(let s) = frame.action {
        assert(frame.before.allows(s))
    }
    if case .spawn(let cell) = frame.action {
        var before = frame.before.rng
        assert(frame.after.token(at:cell) == Item.draw(using:&before))
    }
}
changerSave.recordMove(.land(17),frames:gcMove.frames)
let gcData = try JSONEncoder().encode(changerSave)
let gcHistory = Archive.restore(gcData)!.active.timeline()
assert(gcHistory.last!.frames.map(\.action) == gcMove.frames.map(\.action))
assert(gcHistory.last!.frames.last!.after == gcMove.frames.last!.after)
var legacyGC = Record(.local,seed:165593)
legacyGC.moves = [first]
legacyGC.beforeChangerCount = nil
assert(legacyGC.timeline().first!.frames.last!.after.items[17] == .twin)
print("Bonus shifts, normal-only Game Changer, ten swipes and pre-update replays OK")

// Only a win on the 8×8 Ultra board reveals the classic modes.
var secretBoards = Archive()
for (index,level) in [Level.hard,.ultra,.easy,.hard,.ultra,.ultra,.ultra].enumerated() {
    let size = [6,6,6,8,8,8,8][index]
    secretBoards.active = Record(level,seed:UInt64(index+1),humanWhite:index == 6,size:size)
    var end = secretBoards.active.initialBoard
    end.stones[0] = [1,1,1,1,-1,0,-1][index]
    secretBoards.complete(end,best:0)
    assert(secretBoards.ultraUnlocked)
    assert(secretBoards.maxSize == 8)
    assert(secretBoards.classicUnlocked == (index == 6))
}
let secretSave = try JSONEncoder().encode(secretBoards)
assert(Archive.restore(secretSave)?.classicUnlocked == true)
assert(!priorWins.classicUnlocked)
var classicPasses = 0
for seed in 1...32 {
    var match = Record(.ultra,seed:UInt64(seed),classic:true)
    var field = match.initialBoard, state = match.initialTurn
    var rng = DrawStream(value:UInt64(seed))
    assert(field.size == 8 && field.moves(1) == [19,26,37,44])
    while !state.finished {
        let legal = state.matchActions(on:field)
        assert(state.slides(on:field).isEmpty && !legal.isEmpty)
        let action = legal[Int(rng.next() % UInt64(legal.count))]
        guard case .land = action else { fatalError("Unexpected classic shift") }
        let moment = state.preview(action,on:field)!
        field = moment.frames.last!.after
        if moment.after.player == state.player && !moment.after.finished { classicPasses += 1 }
        state = moment.after
        match.moves.append(action)
        assert(field.classic && field.items.isEmpty && match.moves.count <= 60)
    }
    assert(field.moves(1).isEmpty && field.moves(-1).isEmpty)
    let saved = try JSONEncoder().encode(match)
    let loaded = try JSONDecoder().decode(Record.self,from:saved)
    assert(loaded.checkedTimeline()?.last?.frames.last?.after == field)
}
assert(classicPasses > 0)
print("Secret unlock, 32 classic matches, auto-pass and replay OK")

// Skill collection: seeing CPU skills is not mastery; both local players can learn.
let normalDemo = Item.twin.demonstrations[0]
let nextDemo = Item.twin.nextDemonstrations[0]
var skillProgress = Archive()
skillProgress.active = Record(.normal,seed:985)
skillProgress.prepare()
_ = skillProgress.recordMove(.land(8),frames:normalDemo,player:-1)
assert(skillProgress.collection.contains(.twin) && skillProgress.mastery.isEmpty)
_ = skillProgress.recordMove(.land(8),frames:normalDemo,player:1)
assert(skillProgress.mastery == [.twin] && skillProgress.active.masteries?.count == 1)
_ = skillProgress.recordMove(.land(8),frames:normalDemo,player:1)
assert(skillProgress.active.masteries?.count == 1)
var nextProgress = Archive()
nextProgress.active = Record(.normal,seed:986,humanWhite:true)
nextProgress.prepare()
_ = nextProgress.recordMove(.land(8),frames:nextDemo,player:1)
assert(nextProgress.nextCollection.contains(.twin) && nextProgress.nextMastery.isEmpty)
_ = nextProgress.recordMove(.land(8),frames:nextDemo,player:-1)
assert(nextProgress.nextMastery == [.twin] && nextProgress.mastery.isEmpty)
let skillsData = try JSONEncoder().encode(nextProgress)
let skillsDecoded = try JSONDecoder().decode(Archive.self,from:skillsData)
assert(skillsDecoded.nextMastery == [.twin])
var localMastery = Archive()
localMastery.active = Record(.local,seed:987)
_ = localMastery.recordMove(.land(8),frames:normalDemo,player:-1)
assert(localMastery.mastery.contains(.twin))
assert(Record(.ultra).boardSize == 8)
var oldSize = try JSONSerialization.jsonObject(with:JSONEncoder().encode(Archive())) as! [String:Any]
oldSize["highestSize"] = 7
let oldSizeArchive = try JSONDecoder().decode(Archive.self,from:JSONSerialization.data(withJSONObject:oldSize))
assert(oldSizeArchive.maxSize == 8)
// Classic with shifts: preserve the green board, allow shift, never draw a skill.
var shiftedClassic = Record(.local,seed:774,classic:true,classicShift:true)
var classicBoard = shiftedClassic.initialBoard, classicState = shiftedClassic.initialTurn
let initialRNG = classicBoard.rng
assert(classicBoard.classic && classicBoard.allowsShift && classicBoard.size == 8)
let classicSlide = classicState.slides(on:classicBoard).first!
let classicShiftMoment = classicState.preview(.slide(classicSlide),on:classicBoard)!
classicBoard = classicShiftMoment.frames.last!.after
classicState = classicShiftMoment.after
shiftedClassic.moves.append(.slide(classicSlide))
assert(classicBoard.items.isEmpty && classicBoard.rng == initialRNG)
assert(classicShiftMoment.frames.allSatisfy { if case .spawn = $0.action { return false }; return true })
assert(classicState.streak == 1 && !classicState.slides(on:classicBoard).contains(Slide(edge:classicSlide.edge ^ 1,line:classicSlide.line)))
let shiftedData = try JSONEncoder().encode(shiftedClassic)
let shiftedDecoded = try JSONDecoder().decode(Record.self,from:shiftedData)
assert(shiftedDecoded.classicShift && shiftedDecoded.checkedTimeline()?.last?.frames.last?.after == classicBoard)
assert(Record(.local,classic:true).initialBoard.allowsShift == false)
print("Discovery vs human mastery, legacy 7×7 migration and both classic modes OK")

// Detail taps are pure lookups: they never unlock a card or change progress.
assert(Item.twin.availableCounterpart(known:[.twin],linked:[]) == nil)
assert(Item.nextTwin.availableCounterpart(known:[],linked:[.twin]) == nil)
assert(Item.twin.availableCounterpart(known:[.twin],linked:[.twin]) == .nextTwin)
assert(Item.nextTwin.availableCounterpart(known:[.twin],linked:[.twin]) == .twin)
assert(Item.gameChanger.availableCounterpart(known:[.gameChanger],linked:[.gameChanger]) == nil)
assert(Item.secret.availableCounterpart(known:[.secret],linked:[]) == nil)
print("Detail tap only switches between discovered counterparts OK")

// The rim uses the exact Arena border and the same crop/scale for every board.
for size in [6,7,8] { // 7 is historical replay only.
    let metrics = BoardMetrics(size:size)
    assert(metrics.canvasSide == Double(size+2)*100)
    assert(metrics.rimRadius*2 == metrics.gridSide+10)
    for width in [320.0,390.0,680.0] {
        let normal = metrics.displayRadius(width:width,expanded:false)
        let large = metrics.displayRadius(width:width,expanded:true)
        assert(abs(normal - (Double(size)*50+5)*width/(Double(size+2)*100)) < 0.00001)
        assert(abs(large - (Double(size)*50+5)*width/(Double(size)*100+28)) < 0.00001)
        assert(large + 3 * width / metrics.canvasSide * metrics.expandedScale < width/2)
    }
}
print("Board and animated rim share 6/8 geometry in assisted and expanded modes OK")

// Every swipe guide has a real, deterministic board simulation.
let rulePages = RuleGuidePage.pages
assert(rulePages.count == 12 && rulePages.allSatisfy { !$0.moments.isEmpty && !$0.explanation.isEmpty })
assert(rulePages[1].moments.first!.gain == 7) // placement plus three flips
assert(rulePages[4].moments.count == 3 && rulePages[4].moments.last!.after.streak == 0)
assert(rulePages[5].moments.first!.frames.contains { if case .spawn = $0.action { return true }; return false })
assert(rulePages[7].moments.first!.combo >= 2)
assert(rulePages[8].moments.count == 2)
for (index,moment) in rulePages[8].moments.enumerated() {
    let selection = moment.guideNextSelection!
    assert(selection.landing.last!.after == selection.activation.first!.before)
    assert(selection.candidates.count > 1 && selection.candidates.contains(selection.selected))
    let selectedColor = selection.activation.first!.before.stones[selection.selected]
    assert(selectedColor == (index == 0 ? moment.player : -moment.player))
    if case .cast(let target) = selection.activation.first!.action { assert(target == selection.selected) }
    else { fatalError("Expected cast after displayed NEXT targeting") }
}
assert(rulePages[9].moments.first!.frames.last!.after.stones[16] == Board.wild)
assert(rulePages[10].opening.size == 8)
assert(rulePages[11].moments.last!.after.finished)
print("All 12 isolated swipe-guide simulations OK")

assert(MissionCatalog.count == Set(MissionCatalog.seeds).count)
assert(Array(MissionCatalog.seeds.prefix(Comeback.stages.count)) == Comeback.stages)
var mp = MissionProgress()
assert(mp.nextIndex == 0 && mp.canPlay(0) && !mp.canPlay(1))
assert(mp.recordClear(1).isEmpty && mp.count == 0)
let ice = MissionReward.catalog.first { $0.id == "color.ice" }!
assert(!mp.select(ice) && mp.appearance == .standard)
assert(mp.recordClear(0) == [ice] && mp.count == 1 && mp.isCleared(0))
assert(mp.recordClear(0).isEmpty && mp.count == 1)
assert(mp.select(ice) && mp.appearance.color == ice.id)
let monoReward = MissionReward.catalog.first { $0.id == "rainbow.mono" }!
assert(!mp.select(monoReward) && !mp.appearance.monoWild)
for index in 1..<6 {
    _ = mp.recordClear(index)
}
assert(mp.count == 6 && mp.select(monoReward) && mp.appearance.monoWild)
let monoSave = try JSONEncoder().encode(mp)
assert(MissionProgress.load(monoSave).appearance.monoWild)
let rainbowDefault = MissionReward.catalog.first { $0.id == "rainbow.original" }!
assert(mp.select(rainbowDefault) && !mp.appearance.monoWild)
for index in 6..<MissionCatalog.count {
    assert(mp.canPlay(index) && !mp.canPlay(index+1))
    _ = mp.recordClear(index)
}
assert(MissionReward.catalog.allSatisfy(mp.isUnlocked))
// All five secret textures are genuinely locked and undisclosed until their
// designated consecutive-clear milestone, then can be selected and saved.
let secrets = MissionReward.catalog.filter { $0.category == .piece && $0.isSecret }
assert(secrets.count == 5 && secrets.map(\.required) == [25,35,75,125,300])
var secretProgress = MissionProgress()
for reward in secrets {
    assert(reward.displayName(unlocked:false) == "シークレット駒")
    while secretProgress.count < reward.required-1 {
        _ = secretProgress.recordClear(secretProgress.count)
    }
    assert(!secretProgress.isUnlocked(reward) && !secretProgress.select(reward))
    let gained = secretProgress.recordClear(reward.required-1)
    assert(gained.contains(reward) && secretProgress.isUnlocked(reward))
    assert(reward.displayName(unlocked:true) == reward.name)
    assert(secretProgress.select(reward) && secretProgress.appearance.piece == reward.id)
    let encoded = try JSONEncoder().encode(secretProgress)
    assert(MissionProgress.load(encoded).appearance.piece == reward.id)
}
print("Secret stone rewards: hidden until clear, five unlocks and persisted selection OK")

// Side, face tint and face pattern are independent and none is mandatory.
var independent = MissionProgress()
let fujiSide = MissionReward.catalog.first { $0.id == "piece.secret.fuji" }!
let blueFace = MissionReward.catalog.first { $0.id == "face.indigo" }!
let fujiFace = MissionReward.catalog.first { $0.id == "facePattern.fuji" }!
let plain = MissionReward.catalog.first { $0.id == "facePattern.none" }!
let originalTone = MissionReward.catalog.first { $0.id == "face.original" }!
assert(independent.appearance.faceColor == "face.original")
assert(independent.appearance.facePattern == "facePattern.none")
assert(!independent.select(blueFace) && !independent.select(fujiFace))
while independent.count < fujiSide.required { _ = independent.recordClear(independent.count) }
assert(independent.select(fujiSide) && independent.select(blueFace) && independent.select(fujiFace))
assert(independent.appearance.piece == fujiSide.id && independent.appearance.faceColor == blueFace.id && independent.appearance.facePattern == fujiFace.id)
assert(independent.select(plain) && independent.appearance.piece == fujiSide.id && independent.appearance.facePattern == plain.id)
assert(independent.appearance.faceColor == blueFace.id)
assert(independent.select(originalTone) && independent.appearance.faceColor == originalTone.id && independent.appearance.piece == fujiSide.id)
let independentSave = try JSONEncoder().encode(independent)
assert(MissionProgress.load(independentSave).appearance == independent.appearance)
print("Independent stone side, face color and optional pattern selection OK")
for category in MissionCategory.allCases {
    let reward = MissionReward.catalog.last { $0.category == category }!
    assert(mp.select(reward) && mp.appearance.value(category) == reward.id)
}
let savedMission = try JSONEncoder().encode(mp)
assert(MissionProgress.load(savedMission) == mp)
var oldMission = ChallengeProgress()
oldMission.record(day:90,stage:0)
oldMission.record(day:91,stage:2)
let legacyMissionData = try JSONEncoder().encode(oldMission)
assert(MissionProgress.load(Data(),legacy:legacyMissionData).count == 1)
for index in MissionCatalog.seeds.indices {
    let puzzle = MissionCatalog.puzzle(index)!
    var board = puzzle.board
    _ = board.resolve(puzzle.solution,player:1,canSpawn:false)
    assert(board.scoreGap > 0)
}
print("Sequential mission catalog, backward migration, unlock selection and all puzzle solutions OK")

var timedMini = MiniMatch(.tap,seed:1)
assert(timedMini.play(.slide(timedMini.turn.slides(on:timedMini.board)[0])) == nil)
timedMini.advance(5)
assert(timedMini.over && timedMini.play(.land(8)) == nil)
for mode in [MiniMatch.Mode.survival,.tap] {
    for seed in 1...12 {
        var mini = MiniMatch(mode,seed:UInt64(seed))
        var shifts = 0, taps = 0
        for _ in 0..<120 where !mini.over {
            let human = mini.turn.player == 1
            let legal = mini.turn.matchActions(on:mini.board)
            let action:Action
            mini.advance(1)
            if !human {
                assert(mini.remaining == 5)
                action = mini.turn.computer(on:mini.board,level:.easy,useSkills:true)!
            } else if let cell = mini.moves.first {
                action = legal.first {
                    switch $0 {
                    case .land(let i), .link(let i,_): return i == cell
                    default: return false
                    }
                }!
                taps += 1
            } else {
                assert(mode == .survival)
                if let cell = mini.board.moves(1).first { assert(mini.play(.land(cell)) == nil) }
                action = .slide(mini.slides[0])
                shifts += 1
            }
            let expected = mini.turn.preview(action,on:mini.board)!
            let result = mini.play(action)
            assert(result != nil && mini.board.stones == expected.frames.last!.after.stones)
            assert(mini.turn.player == expected.after.player && mini.turn.streak == expected.after.streak)
            assert(mini.score == (mode == .tap ? taps : shifts))
            assert(mode == .tap || (mini.placements == 3-taps && taps <= 3))
        }
        assert(mini.over)
    }
}
print("Restricted mini matches use standard turns and frames OK")

// Global NEXT effects use the selected enemy as a second placement before
// moving the board. Both colors and both supported sizes follow the same rule.
for size in [6,8] {
    for player in [1,-1] {
        for skill in [Item.allRight,.allLeft,.allUp,.allDown] {
            var origin = Board(seed:91,size:size)
            origin.stones = origin.stones.map { $0 * player }
            for index in 0...2 { origin.stones[index] = -player }
            origin.stones[3] = player
            origin.stones[size*size-1] = -player
            let cell = size*(size/2-2)+(size/2-1)
            origin.items[cell] = skill.nextVariant
            let landed = origin.linkedLanding(cell,player:player)!.last!.after
            assert(landed.stones[0] == -player)
            assert(origin.nextTargets(at:cell,landed:landed,player:player) == landed.ownStones(-player))
            assert(origin.nextTargets(at:cell,landed:landed,player:player,legacy:true) == landed.ownStones(player))
            let state = TurnState(whiteFirst:player == -1)
            assert(state.accepts(.link(cell,0),on:origin))
            assert(!state.accepts(.link(cell,3),on:origin))
            assert(state.accepts(.link(cell,3),on:origin,legacyEnemyNext:true))
            let action = Action.link(cell,0)
            var final = origin
            let frames = final.resolve(action,player:player)
            let cast = frames.firstIndex { $0.action == .cast(0) }!
            let trigger = frames.firstIndex { $0.action == .trigger(0,skill) }!
            assert(frames[cast].after.stones[0] == player)
            assert(cast < trigger && frames[cast+1].action == .flip([1,2]))
            assert(frames[trigger].before.stones[0...3].allSatisfy { $0 == player })
            var expected = frames[trigger].before
            _ = expected.resolve(.trigger(0,skill),player:player)
            assert(expected.stones == final.stones)
            var old = origin
            let oldFrames = old.resolve(.link(cell,3),player:player,legacyEnemyNext:true)
            assert(!oldFrames.isEmpty)
            assert(oldFrames.first { $0.action == .cast(3) }!.before == oldFrames.first { $0.action == .cast(3) }!.after)
        }
    }
}
print("Global NEXT enemy targeting, placement captures and board shift for both colors and sizes OK")

// Charm effects are the only sources of odds. Every possible combination
// of up to three unlocked charms retains exact, positive ticket weights.
let allCharms = CharmReward.catalog
assert(allCharms.count == 25 && allCharms.filter(\.isSecret).count == 5)
assert(allCharms.suffix(5).allSatisfy(\.isSecret))
let backgrounds = MissionReward.displayCatalog(.background)
assert(backgrounds.count == 14 && backgrounds.suffix(3).allSatisfy(\.isSecret))
assert(MissionReward.displayCatalog(.piece).suffix(5).allSatisfy(\.isSecret))
var charmProgress = MissionProgress()
assert(!charmProgress.toggleCharm(allCharms[0]) && charmProgress.charmOdds.isStandard)
while charmProgress.count < MissionCatalog.count { _ = charmProgress.recordClear(charmProgress.count) }
for charm in allCharms.prefix(3) { assert(charmProgress.toggleCharm(charm)) }
assert(!charmProgress.toggleCharm(allCharms[3]))
assert(charmProgress.equippedCharms.count == 3)
assert(charmProgress.toggleCharm(allCharms[0]) && charmProgress.toggleCharm(allCharms[3]))
let savedCharms = try JSONEncoder().encode(charmProgress)
assert(MissionProgress.load(savedCharms).equippedCharms == charmProgress.equippedCharms)
let baseOdds = SkillOdds()
for i in allCharms.indices {
    for j in i..<allCharms.count {
        for k in j..<allCharms.count {
            let odds = CharmReward.odds([allCharms[i],allCharms[j],allCharms[k]])
            let table = odds.table
            assert(table.allSatisfy { $0.weight > 0 })
            assert(table.reduce(0) { $0 + $1.weight } == Item.ticketCount * (odds.isStandard ? 1 : 100))
            assert(abs(odds.probability(.stone)-Double(odds.stoneDrops)) < 0.00001)
            for effect in odds.effects {
                let expected = baseOdds.probability(effect.family) * (1 + Double(effect.percent)/100)
                assert(abs(odds.probability(effect.family)-expected) < 0.00001)
            }
        }
    }
}
let oddsBoost = CharmReward.odds([allCharms[4],allCharms[19],allCharms[8]])
for size in [6,8] {
    var match = Record(.normal,seed:71,size:size,skillOdds:oddsBoost)
    var initial = match.initialBoard
    let state = match.initialTurn
    let slide = state.slides(on:initial).first!
    let next = initial.nextSkill
    let frames = initial.resolve(.slide(slide),player:state.player)
    let spawn = frames.first { if case .spawn = $0.action { return true }; return false }!
    if case .spawn(let cell) = spawn.action { assert(spawn.after.dealToken(at:cell) == next) }
    match.moves.append(.slide(slide))
    let restored = try JSONDecoder().decode(Record.self,from:JSONEncoder().encode(match))
    assert(restored.skillOdds == oddsBoost)
    assert(restored.checkedTimeline()?.last?.frames.last?.after == initial)
}
let woodReward = MissionReward.catalog.first { $0.id == "piece.wood" }!
let checkerReward = MissionReward.catalog.first { $0.id == "facePattern.checker" }!
assert(mp.select(woodReward,for:.black) && mp.select(checkerReward,for:.white))
assert(mp.select(backgrounds[1],for:.black) && mp.select(backgrounds[2],for:.white))
let blackLocal = mp.appearance(for:.black)
let whiteLocal = mp.appearance(for:.white)
assert(blackLocal.piece == woodReward.id && whiteLocal.piece == "piece.original")
assert(whiteLocal.facePattern == checkerReward.id && blackLocal.facePattern == "facePattern.none")
assert(blackLocal.background == backgrounds[1].id && whiteLocal.background == backgrounds[2].id)
let savedLocal = MissionProgress.load(try JSONEncoder().encode(mp))
assert(savedLocal.appearance(for:.black) == blackLocal && savedLocal.appearance(for:.white) == whiteLocal)
let split = LocalMatchStyle(layout:.faceToFace,black:blackLocal,white:whiteLocal)
assert(Record(.local,skillOdds:oddsBoost,localStyle:split).initialBoard.skillOdds == nil)
assert(Record(.local,classic:true,localStyle:split).initialBoard.skillOdds == nil)
assert(Record(.normal,classic:true,skillOdds:oddsBoost).initialBoard.skillOdds == nil)
assert(Record(.local,skillOdds:oddsBoost,spectator:SpectatorMatch(black:.normal,white:.hard)).initialBoard.skillOdds == nil)
// Preserve old 2P records with a frozen probability profile when decoded,
// while newly started 2P matches never receive such a profile.
var historical = try JSONSerialization.jsonObject(with:JSONEncoder().encode(Record(.normal,seed:8,skillOdds:oddsBoost))) as! [String:Any]
historical["level"] = Level.local.rawValue
historical.removeValue(forKey:"charmOwner")
let historicalLocal = try JSONDecoder().decode(Record.self,from:JSONSerialization.data(withJSONObject:historical))
assert(historicalLocal.initialBoard.skillOdds == oddsBoost)
// Both drop colors are possible using only a charm in ordinary 1P.
let dropOdds = CharmReward.odds([allCharms[24]])
for size in [6,8] {
    var seen = Set<Int>()
    for seed in 1...1000 {
        var record = Record(.normal,seed:UInt64(seed),size:size,skillOdds:dropOdds)
        var board = record.initialBoard
        let token = board.nextSkill
        guard let drop = token.dropColor else { continue }
        let slide = record.initialTurn.slides(on:board).first!
        let frames = board.resolve(.slide(slide),player:1)
        let frame = frames.first { if case .spawn = $0.action { return true }; return false }!
        guard case .spawn(let cell) = frame.action else { fatalError() }
        assert(frame.after.stones[cell] == drop && frame.after.items[cell] == nil)
        assert(frame.after.count(drop) == frame.before.count(drop)+1)
        seen.insert(drop)
        record.moves.append(.slide(slide))
        let restored = try JSONDecoder().decode(Record.self,from:JSONEncoder().encode(record))
        assert(restored.checkedTimeline()?.last?.frames.last?.after == board)
        if seen.count == 2 { break }
    }
    assert(seen == Set([1,-1]))
}
print("25 charms, three slots, all combinations, cosmetics neutral, 2P neutral, preserved legacy odds and direct stone drops OK")

var observation = Archive()
let observing = SpectatorMatch(black:.normal,white:.hard)
observation.active = Record(.local,seed:91,size:6,spectator:observing)
assert(observation.active.isSpectating && observation.active.isCPU(1) && observation.active.isCPU(-1))
assert(observation.active.cpuDifficulty(for:1) == .normal && observation.active.cpuDifficulty(for:-1) == .hard)
var observingBoard = observation.active.initialBoard
var observingTurn = observation.active.initialTurn
for _ in 0..<12 {
    guard !observingTurn.finished,let action = observingTurn.computer(on:observingBoard,level:observation.active.cpuDifficulty(for:observingTurn.player),useSkills:true) else { break }
    let frames = observingBoard.resolve(action,player:observingTurn.player)
    assert(!frames.isEmpty)
    assert(observation.recordMove(action,frames:frames,player:observingTurn.player) == nil)
    _ = observingTurn.finish(action,on:observingBoard)
}
assert(observation.active.moves.count > 0)
observation.complete(observingBoard,best:99)
assert(observation.stats.isEmpty && observation.recent.isEmpty && observation.collection.isEmpty && observation.nextCollection.isEmpty && observation.mastery.isEmpty && observation.nextMastery.isEmpty)
assert(observation.maxSize == 6 && !observation.ultraUnlocked && !observation.classicUnlocked)
let restoredObservation = Archive.restore(try JSONEncoder().encode(observation))!
assert(restoredObservation.active.spectator == observing && restoredObservation.active.timeline().last?.frames.last?.after == observingBoard)
print("CPU spectator levels, replay, no player stats or discovery progression OK")

for humanWhite in [false,true] {
    let match = Record(.normal,seed:91,humanWhite:humanWhite,size:6,skillOdds:dropOdds)
    let human = humanWhite ? -1:1
    assert(match.charmOwner == human)
    let original = match.initialBoard
    assert(original.drawOdds(for:human) == dropOdds)
    assert(original.drawOdds(for:-human) == nil)
    for player in [1,-1] {
        var b = original
        let turn = TurnState(whiteFirst:player == -1)
        let expected = b.nextSkill(for:player)
        let move = turn.slides(on:b).first!
        let frames = b.resolve(.slide(move),player:player)
        let frame = frames.first { if case .spawn = $0.action { return true }; return false }!
        if case .spawn(let cell) = frame.action { assert(frame.after.dealToken(at:cell) == expected) }
        if player == -human {
            var unmodified = original
            unmodified.skillOdds = nil
            assert(expected == unmodified.nextSkill(for:player))
        }
    }
}
print("Player-only charm odds, CPU default odds and per-side NEXT consistency OK")

// Undo rewinds a human decision (plus CPU response) or exactly one local move.
for level in [Level.normal,.local] {
    var rewind = Archive()
    rewind.active = Record(level,seed:44,size:6,skillOdds:dropOdds)
    var original = rewind.active.initialBoard
    var turn = rewind.active.initialTurn
    let startBoard = original
    let first = turn.actions(on:original).first!
    let frames = original.resolve(first,player:turn.player)
    rewind.recordMove(first,frames:frames,player:turn.player)
    _ = turn.finish(first,on:original)
    if level != .local {
        let reply = turn.actions(on:original).first!
        let frames = original.resolve(reply,player:turn.player)
        rewind.recordMove(reply,frames:frames,player:turn.player)
        _ = turn.finish(reply,on:original)
    }
    assert(rewind.undoActive())
    assert(rewind.active.moves.isEmpty && rewind.active.initialBoard == startBoard)
    assert(rewind.active.checkedTimeline()?.isEmpty == true)
    let saved = try JSONEncoder().encode(rewind)
    assert(Archive.restore(saved)?.active.moves.isEmpty == true)
}
var pendingUndo = Archive()
pendingUndo.active.pendingLanding = 8
assert(pendingUndo.undoActive() && pendingUndo.active.pendingLanding == nil)
assert(!pendingUndo.undoActive())
print("Undo restores canonical board/RNG and cancels pending landing; no finished game rollback")

var skillRoute = MissionProgress()
let ordinaryCosmetics = MissionReward.catalog.filter { $0.required > 0 && !$0.isSecret }
let secretCosmetics = MissionReward.catalog.filter(\.isSecret)
let earnedFirst = skillRoute.recordSkillProgress(appeared:1,mastered:0)
assert(earnedFirst.count == 1 && earnedFirst.first == ordinaryCosmetics.first)
assert(skillRoute.select(ordinaryCosmetics[0]) && skillRoute.count == 0)
assert(!skillRoute.isUnlocked(secretCosmetics[0]))
let earnedSecret = skillRoute.recordSkillProgress(appeared:1,mastered:5)
assert(earnedSecret.contains(secretCosmetics[0]) && skillRoute.select(secretCosmetics[0]))
assert(skillRoute.recordSkillProgress(appeared:0,mastered:0).isEmpty && skillRoute.isUnlocked(secretCosmetics[0]))
let persistedSkillRoute = MissionProgress.load(try JSONEncoder().encode(skillRoute))
assert(persistedSkillRoute == skillRoute)
assert(persistedSkillRoute.isUnlocked(ordinaryCosmetics[0]))
var combinedRoutes = skillRoute
assert(!combinedRoutes.recordClear(0).contains(ordinaryCosmetics[0]))
assert(!skillRoute.isUnlocked(CharmReward.catalog[0]))
print("Normal play cosmetic unlocks, distinct secret mastery thresholds, persistence and no duplicate mission rewards OK")

// Display-only language changes must not change stable game identifiers.
assert(GameLanguage.allCases.count == 7)
assert(GameText.supportedEntryCount >= 470)
assert(GameText.text("設定",language:.ja) == "設定")
assert(GameText.text("設定",language:.en) == "Settings")
assert(GameText.text("設定",language:.zh) == "设置")
assert(GameText.text("設定",language:.ko) == "설정")
assert(GameText.text("設定",language:.fr) == "Paramètres")
assert(GameText.text("設定",language:.es) == "Ajustes")
assert(GameText.text("設定",language:.de) == "Einstellungen")
assert(GameText.text("ミッション #12",language:.en) == "Mission #12")
assert(GameText.text("分身 NEXT",language:.en) == "Clone NEXT")
assert(GameText.text("盤面全体を右に1マス動かす",language:.en) == "Shift the whole board one square Right")
assert(Item(rawValue:"分身") != nil)
print("Seven-language display catalogue verified")

// Easy starts with placements for either color. A shift remains legal if forced.
for size in [6,8] {
    for white in [false,true] {
        let position = Board(seed:38,size:size)
        let turn = TurnState(whiteFirst:white)
        let moves = position.moves(turn.player)
        for skills in [false,true] {
            for _ in 0..<12 {
                guard case .land(let cell) = turn.computer(on:position,level:.easy,useSkills:skills) else {
                    fatalError("Easy shifted instead of opening with a stone")
                }
                assert(moves.contains(cell))
                let response = turn.preview(.land(cell),on:position)!
                let after = response.frames.last!.after
                guard case .land = response.after.computer(on:after,level:.easy,useSkills:skills) else {
                    fatalError("Easy shifted on its opening reply")
                }
            }
        }
        var linked = position
        for cell in moves { linked.items[cell] = .nextTwin }
        guard case .link = turn.computer(on:linked,level:.easy,useSkills:true) else {
            fatalError("A NEXT landing should count as placing a stone")
        }
        var isolated = position
        isolated.stones = Array(repeating:0,count:size*size)
        isolated.stones[0] = 1
        isolated.stones[size*size-1] = -1
        assert(isolated.moves(turn.player).isEmpty)
        guard case .slide(let slide) = turn.computer(on:isolated,level:.easy,useSkills:true) else {
            fatalError("Easy must take a forced shift")
        }
        assert(turn.slides(on:isolated).contains(slide))
        isolated.classic = true
        assert(turn.computer(on:isolated,level:.easy) == nil)
    }
}
print("Easy placement openings, NEXT, forced shifts and no moves on both board sizes OK")

for mode in MiniMatch.Mode.allCases where mode.solo {
    for seed in 1...20 {
        var run = MiniMatch(mode,seed:UInt64(seed))
        for n in 0..<250 {
            if run.over { break }
            let shift = mode == .shift || (mode == .rhythm && n%2 == 1)
            assert(run.moves.isEmpty == shift && run.slides.isEmpty != shift)
            var action:Action
            if shift { action = .slide(run.slides[n%run.slides.count]) }
            else {
                let i = run.moves[n%run.moves.count]
                action = .land(i)
                if let end = run.board.linkedLanding(i,player:1)?.last?.after {
                    action = .link(i,run.board.nextTargets(at:i,landed:end,player:1)[0])
                }
            }
            let move = run.play(action)
            assert(move != nil && run.steps == n+1 && (0...20).contains(run.energy))
            if mode == .auto { assert(move!.frames.contains { if case .slide = $0.action { return true }; return false }) }
        }
        if seed == 1 { print(mode,run.steps,run.round,run.score) }
    }
}

#if DEBUG
do {
    var opened = Archive()
    let match = opened.active.seed
    opened.unlockEverything()
    assert(opened.collection == Set(Item.allCases.filter(\.isCollectible)) && opened.mastery == opened.collection)
    assert(opened.nextCollection == Set(Item.allCases.filter(\.isPayload)) && opened.nextMastery == opened.nextCollection)
    assert(opened.maxSize == 8 && opened.ultraUnlocked && opened.classicUnlocked)
    assert(opened.active.seed == match && opened.stats.values.allSatisfy { $0.played == 0 })
    assert(Archive.restore(try! JSONEncoder().encode(opened)) != nil)
    var missions = MissionProgress()
    missions.unlockEverything()
    assert(missions.nextIndex == nil)
    assert(MissionReward.catalog.allSatisfy { missions.isUnlocked($0) } && CharmReward.catalog.allSatisfy { missions.isUnlocked($0) })
    print("Developer unlock OK")
}
#endif
