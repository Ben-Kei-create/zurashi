import Foundation

struct Slide: Equatable, Codable {
    let edge: Int, line: Int
    static func swipe(cell: Int, dx: Double, dy: Double, unit: Double) -> Slide? {
        let x = abs(dx), y = abs(dy)
        guard (0..<36).contains(cell), max(x,y) >= max(16, unit * 0.42) else { return nil }
        if x > y * 1.25 { return Slide(edge: dx > 0 ? 0 : 1, line: cell / 6) }
        if y > x * 1.25 { return Slide(edge: dy > 0 ? 2 : 3, line: cell % 6) }
        return nil
    }
    var dx: Int { [1,-1,0,0][edge] }
    var dy: Int { [0,0,1,-1][edge] }
    var cells: [Int] {
        (0..<6).map { i in
            let n = edge % 2 == 0 ? i : 5-i
            return edge < 2 ? line*6+n : n*6+line
        }
    }
}

enum Item: String, CaseIterable, Codable {
    case twin = "分身", lift = "上", down = "下", left = "左", right = "右", steal = "逆転"

    case allUp = "全体・上", allDown = "全体・下", allLeft = "全体・左", allRight = "全体・右"
    case erase = "−3", rainbow = "虹駒"

    var sweep: Int? {
        switch self {
        case .allRight: return 0
        case .allLeft: return 1
        case .allDown: return 2
        case .allUp: return 3
        default: return nil
        }
    }

    static func draw(using rng: inout DrawStream, classic:Bool = false) -> Item {
        let value = rng.next()
        if !classic {
            switch value % 100 {
            case 80..<88: return .erase
            case 88..<96: return [Item.allRight,.allLeft,.allDown,.allUp][Int(value % 4)]
            case 96...99: return .rainbow
            default: break
            }
        }
        return [Item.twin, .twin, .lift, .down, .left, .right, .steal][Int(value % 7)]
    }

    var detail: String {
        switch self {
        case .allUp,.allDown,.allLeft,.allRight: return "盤面全体を" + String(rawValue.suffix(1)) + "に1マス動かす"
        case .erase: return "相手の石をランダムに最大3枚消す"
        case .rainbow: return "両色の挟む端に使える。得点・生存には含まない"
        case .twin: return "上下に自分の石を作る"
        case .down: return "縦一列を下に1マス動かす"
        case .left: return "横一列を左に1マス動かす"
        case .lift: return "縦一列を上に1マス動かす"
        case .right: return "横一列を右に1マス動かす"
        case .steal: return "近い相手の石を最大3枚裏返す"
        }
    }
}
enum Action: Equatable, Codable {
    case slide(Slide), land(Int), flip([Int]), trigger(Int,Item), spawn(Int)
}
struct Frame {
    let before: Board, after: Board, action: Action
    let targets: [Int]
}
struct Board: Codable, Equatable {
    var rng: DrawStream
    var stones = Array(repeating:0,count:36)
    var items: [Int:Item] = [:]
    init(seed: UInt64 = UInt64.random(in: 1...UInt64.max)) {
        rng = DrawStream(value: seed)
        stones[14] = -1
        stones[21] = -1
        stones[15] = 1
        stones[20] = 1
    }
    static let wild = 2
    func token(at i:Int) -> Item? { stones[i] == Self.wild ? .rainbow : items[i] }
    var hasBothColors: Bool { stones.contains(1) && stones.contains(-1) }
    func count(_ player:Int) -> Int { stones.filter{$0 == player}.count }
    func captures(_ i:Int,_ player:Int) -> [Int] {
        var result = [Int]()
        for dx in -1...1 {
            for dy in -1...1 where dx != 0 || dy != 0 {
                var x = i%6+dx, y = i/6+dy, ray = [Int]()
                while (0..<6).contains(x) && (0..<6).contains(y) {
                    let j = y*6+x
                    if stones[j] != -player {
                        if stones[j] == player || stones[j] == Self.wild { result += ray }
                        break
                    }
                    ray.append(j)
                    x += dx
                    y += dy
                }
            }
        }
        return result
    }
    func canPlace(_ i: Int, player: Int) -> Bool {
        stones.indices.contains(i) && stones[i] == 0 && !captures(i, player).isEmpty
    }
    func moves(_ p:Int) -> [Int] {
        stones.indices.filter { canPlace($0, player: p) }
    }
    func allows(_ s:Slide) -> Bool {
        let line = s.cells
        let first = line[0]
        return line.contains { stones[$0] != stones[first] || items[$0] != items[first] }
    }

    // Rotate stones and items together. Only landing and cloning can cover an item.
    mutating func resolve(_ first:Action, player:Int, legacySpawn:Bool = false, classicItems:Bool = false) -> [Frame] {
        if case .land(let i) = first, !canPlace(i, player: player) { return [] }
        var frames = [Frame]()
        var queue = [first]
        while !queue.isEmpty {
            let action = queue.removeFirst()
            let old = self
            var hits = [Int]()
            var targets = [Int]()
            switch action {
            case .slide(let s):
                let line = s.cells
                for (n,i) in line.enumerated() {
                    let source = line[(n+5)%6]
                    stones[i] = old.stones[source]
                    items[i] = old.items[source]
                    if stones[i] != 0 { hits.append(i) }
                }
                if frames.isEmpty {
                    let vacant = line.filter { stones[$0] == 0 && items[$0] == nil }
                    if legacySpawn {
                        if vacant.contains(line[0]) { queue.append(.spawn(line[0])) }
                    } else if !vacant.isEmpty {
                        let index = Int(rng.next() % UInt64(vacant.count))
                        queue.append(.spawn(vacant[index]))
                    }
                }
            case .land(let i):
                stones[i] = player
                hits = [i]
            case .flip(let ids):
                for i in ids { stones[i] = player }
            case .spawn(let i):
                guard stones[i] == 0 && items[i] == nil else { continue }
                let token = Item.draw(using:&rng,classic:classicItems || legacySpawn)
                if token == .rainbow { stones[i] = Self.wild }
                else { items[i] = token }
            case .trigger(let i,let item):
                switch item {
                case .allRight,.allLeft,.allUp,.allDown:
                    guard let edge = item.sweep else { continue }
                    for axis in 0..<6 {
                        let cells = Slide(edge:edge,line:axis).cells
                        for (n,dest) in cells.enumerated() {
                            let source = cells[(n+5)%6]
                            stones[dest] = old.stones[source]
                            items[dest] = old.items[source]
                            if stones[dest] != 0 { hits.append(dest) }
                        }
                    }
                    // A second effect from the same clone travels with the board.
                    let direction = Slide(edge:edge,line:0)
                    queue = queue.map { event in
                        guard case .trigger(let origin,let pending) = event else { return event }
                        let x = (origin%6 + direction.dx + 6) % 6
                        let y = (origin/6 + direction.dy + 6) % 6
                        return .trigger(y*6+x,pending)
                    }
                case .erase:
                    var enemies = stones.indices.filter { stones[$0] == -player }
                    while targets.count < 3 && !enemies.isEmpty {
                        let j = enemies.remove(at:Int(rng.next() % UInt64(enemies.count)))
                        targets.append(j)
                        stones[j] = 0
                    }
                case .rainbow:
                    stones[i] = Self.wild
                case .down:
                    queue.insert(.slide(Slide(edge:2,line:i%6)),at:0)
                case .left:
                    queue.insert(.slide(Slide(edge:1,line:i/6)),at:0)
                case .lift:
                    queue.insert(.slide(Slide(edge:3,line:i%6)),at:0)
                case .right:
                    queue.insert(.slide(Slide(edge:0,line:i/6)),at:0)
                case .steal:
                    func distance(_ j: Int) -> Int {
                        let x = j%6-i%6, y = j/6-i/6
                        return x*x + y*y
                    }
                    let enemies = stones.indices.filter { stones[$0] == -player }
                    targets = Array(enemies.sorted { (distance($0),$0) < (distance($1),$1) }.prefix(3))
                    if !targets.isEmpty { queue.insert(.flip(targets), at:0) }
                case .twin:
                    hits = [i-6,i+6].filter{stones.indices.contains($0) && stones[$0] != Self.wild}
                    for j in hits { stones[j] = player }
                }
            }
            var flips = Set<Int>()
            for i in hits {
                if let item = items.removeValue(forKey:i) {
                    stones[i] = player
                    queue.append(.trigger(i,item))
                }
                if stones[i] == player || stones[i] == Self.wild { flips.formUnion(captures(i,player)) }
            }
            if !flips.isEmpty { queue.insert(.flip(flips.sorted()),at:0) }
            frames.append(Frame(before:old,after:self,action:action,targets:targets))
        }
        return frames
    }
}

struct TurnState: Codable {
    private(set) var player = 1
    private(set) var streak = 0
    private(set) var last: Slide?
    private(set) var finished = false
    static let limit = 2

    func slides(on board: Board) -> [Slide] {
        guard !finished, (board.hasBothColors || replayLegacyTurn), streak < Self.limit, board.stones.contains(0) else { return [] }
        return (0..<24).map { Slide(edge: $0/6, line: $0%6) }.filter { slide in
            let inverse = Slide(edge: slide.edge ^ 1, line: slide.line)
            return last != inverse && board.allows(slide)
        }
    }

    func actions(on board: Board) -> [Action] {
        guard !finished else { return [] }
        return board.moves(player).map(Action.land) + slides(on: board).map(Action.slide)
    }

    func preview(_ action:Action, on board:Board) -> Moment? {
        guard actions(on: board).contains(action) else {return nil}
        var end = board, state = self
        let frames = end.resolve(action,player:player)
        _ = state.finish(action,on:end)
        return Moment(player:player,frames:frames,after:state)
    }

    // Only the chosen action counts. Automatic item effects belong to that turn.
    // A recorded continuation proves this historical turn used the old survival rule.
    private var replayLegacyTurn = false
    mutating func finish(_ action: Action, on board: Board, hasRecordedNext: Bool = false) -> Int? {
        replayLegacyTurn = hasRecordedNext && board.stones.contains(Board.wild)
        defer { replayLegacyTurn = false }
        switch action {
        case .slide(let s):
            last = s
            streak += 1
        case .land:
            last = nil
            streak = 0
        default: preconditionFailure("Expected a player action")
        }
        // Elimination takes priority over passes and any remaining shifts.
        guard board.hasBothColors || replayLegacyTurn else {
            finished = true
            return nil
        }
        player = -player
        if !actions(on: board).isEmpty { return nil }
        player = -player
        finished = actions(on: board).isEmpty
        return finished ? nil : -player
    }

    func computer(on board: Board, level: Level = .normal) -> Action? {
        let choices = actions(on: board)
        if level == .easy { return choices.randomElement() }
        var top = Int.min
        var choice: Action?
        for action in choices {
            var next = board
            // Never use the player's upcoming item draw to rank a move.
            next.rng = DrawStream(value: 1)
            let frames = next.resolve(action, player: player)
            if case .spawn(let cell) = frames.last?.action {
                next.items[cell] = nil
                next.stones[cell] = 0
            }
            var future = self
            _ = future.finish(action, on: next)
            var score = next.value(for: player, terminal: future.finished)
            if !future.finished {
                score += future.player == player ? 20 : 0
                if level == .hard {
                    var worst = future.player == player ? Int.min : Int.max
                    for reply in future.actions(on: next) {
                        var response = next
                        _ = response.resolve(reply, player: future.player)
                        let value = response.value(for: player, terminal: !response.hasBothColors || !response.stones.contains(0), mobility: false)
                        worst = future.player == player ? max(worst,value) : min(worst,value)
                    }
                    score = score / 3 + worst
                }
            }
            if score > top { top = score; choice = action }
        }
        return choice
    }
}

enum Level: String, Codable, CaseIterable {
    case easy = "やさしい", normal = "ふつう", hard = "強い", local = "ふたり"
}

struct DrawStream: Codable, Equatable {
    var value: UInt64
    mutating func next() -> UInt64 {
        value = value &* 6364136223846793005 &+ 1442695040888963407
        return value >> 16
    }
}

extension Board {
    func value(for p:Int, terminal:Bool, mobility:Bool = true) -> Int {
        let diff = count(p) - count(-p)
        if terminal { return diff.signum() * 10000 + diff }
        var score = diff * (stones.filter{$0 == 0}.count < 7 ? 9 : 4)
        if mobility {
            for side in [p,-p] {
                for i in moves(side) {
                    score += side*p*(items[i] == nil ? 2 : 10)
                }
            }
        }
        return score
    }
}

extension Record {
    func victoryTitle() -> String? {
        let history = timeline()
        guard let end = history.last?.frames.last?.after else { return nil }
        let winner = (end.count(1) - end.count(-1)).signum()
        guard winner != 0, level.credits(winner) else { return nil }
        let gap = history.compactMap { $0.frames.last?.after }.map { $0.count(-winner) - $0.count(winner) }.max() ?? 0
        if gap >= 10 { return "大逆転勝利！  \(gap)点差から逆転" }
        if end.count(-winner) == 0 { return "完全勝利！" }
        return gap > 0 ? "逆転勝利！" : "勝利！"
    }
}

enum Lesson {
    static var board: Board {
        // Fixed demonstration: the first shift draws a twin at row 3, column 3.
        var b = Board(seed: 2)
        b.stones = Array(repeating:0,count:36)
        for i in [15,22] { b.stones[i] = 1 }
        for i in [14,21,25,26,27,33,34] { b.stones[i] = -1 }
        b.items = [8:.steal,20:.right]
        return b
    }
    static let sequence: [Action] = [.slide(Slide(edge:0,line:2)),.slide(Slide(edge:1,line:5)),.land(14)]
}

struct Record: Codable {
    let seed: UInt64
    let level: Level
    var moves: [Action] = []
    // Missing in older archives. Only the pre-upgrade prefix uses edge spawning.
    var edgeSpawnCount: Int?
    var classicItemCount: Int?
    mutating func migrate() {
        if classicItemCount == nil { classicItemCount = moves.count }
        if edgeSpawnCount == nil { edgeSpawnCount = moves.count }
    }
    init(_ level:Level, seed:UInt64 = .random(in:1...UInt64.max)) {
        classicItemCount = 0
        edgeSpawnCount = 0
        self.level = level
        self.seed = seed
    }
    func timeline() -> [Moment] {
        var board = Board(seed:seed), state = TurnState()
        var result = [Moment]()
        for (index, action) in moves.enumerated() {
            let player = state.player
            let frames = board.resolve(action,player:player,legacySpawn:index < (edgeSpawnCount ?? moves.count),classicItems:index < (classicItemCount ?? moves.count))
            _ = state.finish(action,on:board,hasRecordedNext:index + 1 < moves.count)
            result.append(Moment(player:player,frames:frames,after:state))
        }
        return result
    }
}

struct Moment {
    let player: Int
    let frames: [Frame]
    let after: TurnState
    var forecast: Board? {
        guard let last = frames.last else {return nil}
        if case .spawn = last.action { return last.before }
        return last.after
    }
    var combo: Int { frames.filter { if case .trigger = $0.action { return true }; return false }.count }
    var gain: Int {
        guard let a = frames.first?.before, let b = frames.last?.after else { return 0 }
        return b.count(player)-a.count(player)+a.count(-player)-b.count(-player)
    }
}

extension Level {
    func credits(_ player: Int) -> Bool { self == .local || player == 1 }

    func highlight(in history: [Moment]) -> Moment? {
        history.filter { credits($0.player) }.max {
            ($0.combo, $0.gain) < ($1.combo, $1.gain)
        }
    }
}

struct Stats: Codable {
    var wins = 0, losses = 0, draws = 0, best = 0
}

struct Archive: Codable {
    var active = Record(.normal)
    var stats: [String:Stats] = [:]
    var recent: [Record] = []

    var personalBests: Bool? = true

    mutating func prepare() {
        active.migrate()
        guard personalBests != true else { return }
        for level in Level.allCases where level != .local {
            guard var row = stats[level.rawValue] else { continue }
            row.best = recent.filter { $0.level == level }
                .compactMap { level.highlight(in: $0.timeline())?.combo }.max() ?? 0
            stats[level.rawValue] = row
        }
        personalBests = true
    }

    mutating func complete(_ board:Board, best:Int) {
        let key = active.level.rawValue
        var row = stats[key] ?? Stats()
        let diff = board.count(1)-board.count(-1)
        if diff > 0 { row.wins += 1 }
        else if diff < 0 { row.losses += 1 }
        else { row.draws += 1 }
        row.best = max(row.best,best)
        stats[key] = row
        recent.insert(active,at:0)
        recent = Array(recent.prefix(10))
    }
}
