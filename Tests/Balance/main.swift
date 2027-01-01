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
        let moves = turn.matchActions(on: board)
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

// Matched pairs use the same two independent agents with seats reversed.
// Sample the landing first so having more NEXT targets does not bias a decision.
for skills in [false,true] {
    var firstWins = 0, ties = 0, quick = 0, turns = 0, shifts = 0, swings = 0
    let pairs = 1000
    for seed in 1...pairs {
        for swap in [false,true] {
            var board = Board(seed:UInt64(seed))
            var turn = TurnState()
            var agents = [DrawStream(value:UInt64(seed)+100000),DrawStream(value:UInt64(seed)+200000)]
            for step in 1...200 {
                let side = turn.player
                let agent = (side == 1) == swap ? 1 : 0
                let options = turn.actions(on:board)
                var move = options[Int(agents[agent].next() % UInt64(options.count))]
                if case .land(let cell) = move,
                   let landed = board.linkedLanding(cell,player:side)?.last?.after {
                    let targets = landed.ownStones(side)
                    move = .link(cell,targets[Int(agents[agent].next() % UInt64(targets.count))])
                }
                if case .slide = move { shifts += 1 }
                let before = side * board.scoreGap
                let frames = board.resolve(move,player:side,canSpawn:skills)
                precondition(!frames.isEmpty)
                if before < 0 && side * board.scoreGap > 0 { swings += 1 }
                _ = turn.finish(move,on:board)
                if turn.finished {
                    turns += step
                    if step <= 10 { quick += 1 }
                    if board.scoreGap > 0 { firstWins += 1 }
                    if board.scoreGap == 0 { ties += 1 }
                    break
                }
            }
            precondition(turn.finished,"Unfinished pair at seed \(seed)")
        }
    }
    print(skills ? "SHIFT + skills" : "SHIFT only","games",2*pairs,"first wins",firstWins,
          "draws",ties,"early",quick,"moves",turns,"shifts",shifts,"comebacks",swings)
}
