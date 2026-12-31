import Foundation

var rule = AdPolicy()
func finishGame(_ n:Int, local:Bool = false, saved:Bool = true) {
    rule.savedResult(seed:UInt64(n),cpuGames:n,local:local,saved:saved)
}
func tap(_ n:Int, _ t:Double, active:Bool = true, permitted:Bool = true,
         loaded:Double? = nil) -> AdPolicy.Decision {
    rule.rematch(seed:UInt64(n),now:t,active:active,permitted:permitted,loadedAt:loaded)
}
for n in 1...2 {
    finishGame(n)
    assert(tap(n,1000,loaded:990) == .play)
}
finishGame(3)
assert(tap(3,1000,active:false,loaded:990) == .ignore)
assert(tap(3,1000,loaded:990) == .show)
assert(tap(3,1001,loaded:990) == .ignore)
rule.shown(now:1001)
assert(rule.ended())
assert(!rule.ended())
assert(tap(3,1800,loaded:1780) == .play)
rule = AdPolicy(lastShown:rule.lastShown)
finishGame(6)
assert(tap(6,1600,loaded:1590) == .play)
finishGame(9)
assert(tap(9,1601,loaded:1590) == .show)
assert(rule.ended()) // presentation failed before showing
assert(rule.lastShown == 1001)
finishGame(12,local:true)
assert(tap(12,2000,loaded:1990) == .play)
finishGame(15,saved:false)
assert(tap(15,2000,loaded:1990) == .play)
finishGame(18)
assert(tap(18,2000,permitted:false,loaded:1990) == .play)
finishGame(21)
assert(tap(21,2000) == .play)
finishGame(24)
assert(tap(24,6000,loaded:2000) == .play)
finishGame(27)
assert(tap(28,6000,loaded:5999) == .play)
for n in 1...60 {
    let time = Double(n)*700 + 7000
    finishGame(n)
    let decision = tap(n,time,loaded:time-5)
    assert(decision == (n % 3 == 0 ? .show : .play))
    if decision == .show { rule.shown(now:time); assert(rule.ended()) }
}
print("Rematch ad policy OK")
