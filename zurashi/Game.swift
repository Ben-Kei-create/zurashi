import Foundation

struct Slide: Equatable {
    let edge: Int, line: Int
    var dx: Int { [1,-1,0,0][edge] }
    var dy: Int { [0,0,1,-1][edge] }
    var cells: [Int] {
        (0..<6).map { i in
            let n = edge % 2 == 0 ? i : 5-i
            return edge < 2 ? line*6+n : n*6+line
        }
    }
}

enum Item: String, CaseIterable {
    case twin = "分身", lift = "上", down = "下", left = "左", right = "右", steal = "逆転"

    static func draw() -> Item {
        [Item.twin, .twin, .lift, .down, .left, .right, .steal].randomElement()!
    }

    var detail: String {
        switch self {
        case .twin: return "上下に自分の石を作る"
        case .down: return "縦一列を下に1マス動かす"
        case .left: return "横一列を左に1マス動かす"
        case .lift: return "縦一列を上に1マス動かす"
        case .right: return "横一列を右に1マス動かす"
        case .steal: return "近い相手の石を最大3枚裏返す"
        }
    }
}
enum Action {
    case slide(Slide), land(Int), flip([Int]), trigger(Int,Item), spawn(Int)
}
struct Frame {
    let before: Board, after: Board, action: Action
    let targets: [Int]
}
struct Board {
    var stones = Array(repeating:0,count:36)
    var items: [Int:Item] = [:]
    init() {
        stones[14] = -1
        stones[21] = -1
        stones[15] = 1
        stones[20] = 1
    }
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
                        if stones[j] == player { result += ray }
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
    mutating func resolve(_ first:Action, player:Int) -> [Frame] {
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
                if frames.isEmpty && stones[line[0]] == 0 && items[line[0]] == nil {
                    queue.append(.spawn(line[0]))
                }
            case .land(let i):
                stones[i] = player
                hits = [i]
            case .flip(let ids):
                for i in ids { stones[i] = player }
            case .spawn(let i):
                guard stones[i] == 0 && items[i] == nil else { continue }
                items[i] = Item.draw()
            case .trigger(let i,let item):
                switch item {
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
                    targets = Array(enemies.sorted { distance($0) < distance($1) }.prefix(3))
                    if !targets.isEmpty { queue.insert(.flip(targets), at:0) }
                case .twin:
                    hits = [i-6,i+6].filter{stones.indices.contains($0)}
                    for j in hits { stones[j] = player }
                }
            }
            var flips = Set<Int>()
            for i in hits {
                if let item = items.removeValue(forKey:i) {
                    stones[i] = player
                    queue.append(.trigger(i,item))
                }
                if stones[i] == player { flips.formUnion(captures(i,player)) }
            }
            if !flips.isEmpty { queue.insert(.flip(flips.sorted()),at:0) }
            frames.append(Frame(before:old,after:self,action:action,targets:targets))
        }
        return frames
    }
}

struct TurnState {
    private(set) var player = 1
    private(set) var streak = 0
    private(set) var last: Slide?
    private(set) var finished = false
    static let limit = 2

    func slides(on board: Board) -> [Slide] {
        guard !finished, board.hasBothColors, streak < Self.limit, board.stones.contains(0) else { return [] }
        return (0..<24).map { Slide(edge: $0/6, line: $0%6) }.filter { slide in
            let inverse = Slide(edge: slide.edge ^ 1, line: slide.line)
            return last != inverse && board.allows(slide)
        }
    }

    func actions(on board: Board) -> [Action] {
        guard !finished else { return [] }
        return board.moves(player).map(Action.land) + slides(on: board).map(Action.slide)
    }

    // Only the chosen action counts. Automatic item effects belong to that turn.
    mutating func finish(_ action: Action, on board: Board) -> Int? {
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
        guard board.hasBothColors else {
            finished = true
            return nil
        }
        player = -player
        if !actions(on: board).isEmpty { return nil }
        player = -player
        finished = actions(on: board).isEmpty
        return finished ? nil : -player
    }

    func computer(on board: Board) -> Action? {
        var high = Int.min
        var choice: Action?
        for action in actions(on: board) {
            var end = board
            _ = end.resolve(action, player: player)
            let corners = [0,5,30,35].reduce(0) { $0 + player * end.stones[$1] }
            let value = end.count(player) - end.count(-player) + corners*6 + Int.random(in: 0...2)
            if value > high {
                high = value
                choice = action
            }
        }
        return choice
    }
}
