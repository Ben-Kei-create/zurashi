import Foundation
var draws=0, matches=0, relay=0, casts=0, mirror=0, pairs=0, games=0
var gamesWithNext = 0
var decisions=DrawStream(value:291)
for n in 1...10000 {
    var b=Board(seed:UInt64(n)), turn=TurnState()
    var hit=false, dealt=false
    while !turn.finished {
        let legal=turn.actions(on:b)
        if legal.isEmpty {break}
        var action=legal[Int(decisions.next()%UInt64(legal.count))]
        if case .land(let i)=action, let end=b.linkedLanding(i,player:turn.player)?.last?.after {
            let targets=end.ownStones(turn.player)
            action = .link(i,targets[Int(decisions.next()%UInt64(targets.count))])
        }
        let frames=b.resolve(action,player:turn.player)
        for f in frames {
            switch f.action {
            case .spawn(let cell):
                draws+=1
                if f.after.items[cell]?.isNext == true {
                    dealt=true
                    relay+=1
                    if f.after.items[cell] == .nextMirror {pairs+=1}
                }
            case .cast:
                casts+=1
                if f.castSkill == .mirror {mirror+=1}
                hit=true
            default: break
            }
        }
        _ = turn.finish(action,on:b)
    }
    if dealt {gamesWithNext+=1}
    if hit {matches+=1}
    games+=1
}
print("games,spawns,nextCards,casts,gamesWithCast,mirrorNext,mirrorCasts")
print(games,draws,relay,casts,matches,pairs,mirror,separator:",")

print("games with at least one NEXT deal",gamesWithNext)

// A preview persists until a successful spawn. Count only fresh deals.
var stream = DrawStream(value:0xA551)
var histogram = Array(repeating:0,count:11)
for _ in 0..<100_000 {
    var hits = 0
    for _ in 0..<10 {
        _ = stream.next() // vacant cell
        if Item.draw(using:&stream).isNext { hits += 1 }
    }
    histogram[hits] += 1
}
print("NEXT hits per ten fresh deals (0...10)",histogram)
print("five or more",histogram[5...].reduce(0,+))
precondition((0..<Item.ticketCount).filter { Item.directTicket(UInt64($0)).isNext }.count == 5000)
