import Foundation

// Fixed seeds and uniformly sampled legal actions, independent of item draws.
var wins = 0, draws = 0, early = 0, unfinished = 0
var uses = [Item: Int](), successes = [Item: Int](), earlyEnds = [Item: Int]()
let games = 5000
for seed in 1...games {
    var board = Board(seed: UInt64(seed))
    var choices = DrawStream(value: UInt64(seed) + 999999)
    var turn = TurnState()
    var triggers = [(Item,Int)]()
    for step in 1...200 {
        let moves = turn.actions(on: board)
        guard !moves.isEmpty else { break }
        let action = moves[Int(choices.next() % UInt64(moves.count))]
        let frames = board.resolve(action, player: turn.player)
        var current = Set<Item>()
        for frame in frames {
            if case .trigger(_, let item) = frame.action {
                triggers.append((item, turn.player))
                current.insert(item)
            }
        }
        _ = turn.finish(action, on: board)
        if turn.finished {
            if step <= 10 {
                early += 1
                for item in current { earlyEnds[item, default: 0] += 1 }
            }
            break
        }
    }
    guard turn.finished else { unfinished += 1; continue }
    let result = board.count(1) - board.count(-1)
    if result > 0 { wins += 1 }
    if result == 0 { draws += 1 }
    for (item, player) in triggers {
        uses[item, default: 0] += 1
        if result * player > 0 { successes[item, default: 0] += 1 }
    }
}
print("games", games, "black wins", wins, "draws", draws, "ended by move 10", early, "unfinished", unfinished)
for item in [Item.erase, .steal] {
    print(item.rawValue, "triggers", uses[item,default:0], "winning side", successes[item,default:0], "in early final turn", earlyEnds[item,default:0])
}
