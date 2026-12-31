import Foundation

/// No presentation from timers, loading callbacks, or scene transitions.
struct AdPolicy {
    private(set) var candidate: UInt64?
    private(set) var presenting = false
    private(set) var lastShown: TimeInterval

    init(lastShown: TimeInterval = 0) { self.lastShown = lastShown }

    mutating func savedResult(seed:UInt64, cpuGames:Int, local:Bool, saved:Bool) {
        candidate = saved && !local && cpuGames >= 3 && cpuGames.isMultiple(of:3) ? seed : nil
    }

    func eligible(now:TimeInterval) -> Bool {
        candidate != nil && !presenting && (lastShown == 0 || now - lastShown >= 600)
    }

    enum Decision { case ignore, play, show }
    mutating func rematch(seed:UInt64, now:TimeInterval, active:Bool,
                          permitted:Bool, loadedAt:TimeInterval?) -> Decision {
        guard !presenting && active else { return .ignore }
        defer { candidate = nil }
        guard candidate == seed, permitted, eligible(now:now),
              let loadedAt, now >= loadedAt, now - loadedAt < 3500 else { return .play }
        presenting = true
        return .show
    }

    mutating func shown(now:TimeInterval) { if presenting { lastShown = now } }
    mutating func ended() -> Bool {
        guard presenting else { return false }
        presenting = false
        return true
    }
}
