import Foundation
var draws=0, matches=0, relay=0, casts=0, mirror=0, pairs=0, games=0
var decisions=DrawStream(value:291)
for n in 1...10000 {
    var b=Board(seed:UInt64(n)), turn=TurnState()
    var hit=false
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
    if hit {matches+=1}
    games+=1
}
print("games,spawns,nextCards,casts,gamesWithCast,mirrorNext,mirrorCasts")
print(games,draws,relay,casts,matches,pairs,mirror,separator:",")
