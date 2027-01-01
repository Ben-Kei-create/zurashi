import Foundation

// Shared board-space measurements keep drawing, crop and effects aligned.
struct BoardMetrics {
    let size: Int
    var canvasSide: Double { Double(size + 2) * 100 }
    var gridSide: Double { Double(size) * 100 }
    var rimRadius: Double { gridSide / 2 + 5 }
    var rimCornerRadius: Double { 22 }
    var expandedScale: Double { Double(size + 2) / (Double(size) + 0.28) }
    func displayRadius(width: Double, expanded: Bool) -> Double {
        rimRadius * width / canvasSide * (expanded ? expandedScale : 1)
    }
}

struct Slide: Equatable, Codable {
    let edge: Int, line: Int
    static func swipe(cell: Int, dx: Double, dy: Double, unit: Double, size:Int = 6) -> Slide? {
        let x = abs(dx), y = abs(dy)
        guard (0..<(size*size)).contains(cell), max(x,y) >= max(16, unit * 0.42) else { return nil }
        if x > y * 1.25 { return Slide(edge: dx > 0 ? 0 : 1, line: cell / size) }
        if y > x * 1.25 { return Slide(edge: dy > 0 ? 2 : 3, line: cell % size) }
        return nil
    }
    var dx: Int { [1,-1,0,0][edge] }
    var dy: Int { [0,0,1,-1][edge] }
    var cells: [Int] { cells(size:6) }
    func cells(size:Int) -> [Int] {
        (0..<size).map { i in
            let n = edge % 2 == 0 ? i : size-1-i
            return edge < 2 ? line*size+n : n*size+line
        }
    }
}

enum Item: String, CaseIterable, Codable {
    case relay = "NEXT"
    case twin = "分身", lift = "上", down = "下", left = "左", right = "右", steal = "逆転"

    case allUp = "全体・上", allDown = "全体・下", allLeft = "全体・左", allRight = "全体・右"
    case erase = "−3", rainbow = "虹駒"
    case blackDrop = "黒駒", whiteDrop = "白駒"

    case diagonal = "斜め分身"
    case pairX = "横分身"
    case pairY = "縦分身"
    case knight = "桂馬"
    case corners = "四隅"
    case leap = "飛び石"
    case ring = "八方分身"
    case cross = "十字制圧"
    case saltire = "斜め制圧"
    case row = "横一閃"
    case column = "縦一閃"
    case rising = "昇り斬り"
    case falling = "下り斬り"
    case border = "外周制圧"
    case halo = "八方制圧"
    case blast = "十字消去"
    case xBlast = "斜め消去"
    case rowBlast = "横消去"
    case colBlast = "縦消去"

    case mirror = "鏡分身"
    case skipX = "飛び斜め"
    case knightBlast = "桂馬消去"
    case heart = "中央制圧"
    case fortress = "四隅制圧"
    case bishop = "双斜一閃"
    case rook = "十字一閃"
    case nova = "八方天翔"
    case secret = "天衣無縫"
    case gameChanger = "ゲームチェンジャー"

    case nextTwin = "分身 NEXT"
    case nextLift = "上 NEXT"
    case nextDown = "下 NEXT"
    case nextLeft = "左 NEXT"
    case nextRight = "右 NEXT"
    case nextSteal = "逆転 NEXT"
    case nextAllUp = "全体・上 NEXT"
    case nextAllDown = "全体・下 NEXT"
    case nextAllLeft = "全体・左 NEXT"
    case nextAllRight = "全体・右 NEXT"
    case nextErase = "−3 NEXT"
    case nextDiagonal = "斜め分身 NEXT"
    case nextPairX = "横分身 NEXT"
    case nextPairY = "縦分身 NEXT"
    case nextKnight = "桂馬 NEXT"
    case nextCorners = "四隅 NEXT"
    case nextLeap = "飛び石 NEXT"
    case nextRing = "八方分身 NEXT"
    case nextCross = "十字制圧 NEXT"
    case nextSaltire = "斜め制圧 NEXT"
    case nextRow = "横一閃 NEXT"
    case nextColumn = "縦一閃 NEXT"
    case nextRising = "昇り斬り NEXT"
    case nextFalling = "下り斬り NEXT"
    case nextBorder = "外周制圧 NEXT"
    case nextHalo = "八方制圧 NEXT"
    case nextBlast = "十字消去 NEXT"
    case nextXBlast = "斜め消去 NEXT"
    case nextRowBlast = "横消去 NEXT"
    case nextColBlast = "縦消去 NEXT"
    case nextMirror = "鏡分身 NEXT"
    case nextSkipX = "飛び斜め NEXT"
    case nextKnightBlast = "桂馬消去 NEXT"
    case nextHeart = "中央制圧 NEXT"
    case nextFortress = "四隅制圧 NEXT"
    case nextBishop = "双斜一閃 NEXT"
    case nextRook = "十字一閃 NEXT"
    case nextNova = "八方天翔 NEXT"
    case nextSecret = "天衣無縫 NEXT"

    var baseItem: Item {
        switch self {
        case .nextTwin: return .twin
        case .nextLift: return .lift
        case .nextDown: return .down
        case .nextLeft: return .left
        case .nextRight: return .right
        case .nextSteal: return .steal
        case .nextAllUp: return .allUp
        case .nextAllDown: return .allDown
        case .nextAllLeft: return .allLeft
        case .nextAllRight: return .allRight
        case .nextErase: return .erase
        case .nextDiagonal: return .diagonal
        case .nextPairX: return .pairX
        case .nextPairY: return .pairY
        case .nextKnight: return .knight
        case .nextCorners: return .corners
        case .nextLeap: return .leap
        case .nextRing: return .ring
        case .nextCross: return .cross
        case .nextSaltire: return .saltire
        case .nextRow: return .row
        case .nextColumn: return .column
        case .nextRising: return .rising
        case .nextFalling: return .falling
        case .nextBorder: return .border
        case .nextHalo: return .halo
        case .nextBlast: return .blast
        case .nextXBlast: return .xBlast
        case .nextRowBlast: return .rowBlast
        case .nextColBlast: return .colBlast
        case .nextMirror: return .mirror
        case .nextSkipX: return .skipX
        case .nextKnightBlast: return .knightBlast
        case .nextHeart: return .heart
        case .nextFortress: return .fortress
        case .nextBishop: return .bishop
        case .nextRook: return .rook
        case .nextNova: return .nova
        case .nextSecret: return .secret
        default: return self
        }
    }
    var isNext: Bool { baseItem != self }
    // These effects ignore their origin, so choosing an allied stone cannot
    // change their result. Direct NEXT versions instead target an opponent.
    var nextTargetsEnemy: Bool {
        switch baseItem {
        case .allUp,.allDown,.allLeft,.allRight,.erase,.corners,.border,.heart,.fortress:
            return true
        default: return false
        }
    }
    var selectionPrompt: String {
        if isNext && nextTargetsEnemy {
            return baseItem == .erase ? "消去する相手の石を1つ選択" : "反転する相手の石を1つ選択"
        }
        return "自分の石を1つ選択"
    }
    var nextVariant: Item { Item(rawValue:rawValue + " NEXT") ?? self }
    // A detail tap may only open a genuinely discovered counterpart.
    func availableCounterpart(known: Set<Item>, linked: Set<Item>) -> Item? {
        let base = baseItem
        guard base.isPayload else { return nil }
        if isNext { return known.contains(base) ? base : nil }
        return linked.contains(base) ? base.nextVariant : nil
    }
    var number: Int { self == .gameChanger ? 79 : (Item.catalog.firstIndex(of:baseItem) ?? 0) + 1 + (isNext ? Item.catalog.count : 0) }

    enum Pattern { case grow, claim, clear }
    var pattern: Pattern? {
        switch self {
        case .mirror, .skipX: return .grow
        case .knightBlast: return .clear
        case .heart, .fortress, .bishop, .rook, .nova, .secret: return .claim
        case .diagonal, .pairX, .pairY, .knight, .corners, .leap, .ring: return .grow
        case .cross, .saltire, .row, .column, .rising, .falling, .border, .halo: return .claim
        case .blast, .xBlast, .rowBlast, .colBlast: return .clear
        default: return nil
        }
    }
    var glyph: String {
        switch self {
        case .mirror: return "鏡"
        case .skipX: return "飛"
        case .knightBlast: return "桂"
        case .heart: return "中"
        case .fortress: return "隅"
        case .bishop: return "角"
        case .rook: return "車"
        case .nova: return "天"
        case .secret: return "極"
        case .diagonal: return "斜"
        case .pairX: return "横"
        case .pairY: return "縦"
        case .knight: return "桂"
        case .corners: return "隅"
        case .leap: return "跳"
        case .ring: return "八"
        case .cross: return "＋"
        case .saltire: return "×"
        case .row: return "一"
        case .column: return "｜"
        case .rising: return "／"
        case .falling: return "＼"
        case .border: return "囲"
        case .halo: return "王"
        case .blast: return "＋"
        case .xBlast: return "×"
        case .rowBlast: return "一"
        case .colBlast: return "｜"
        default: return ""
        }
    }

    func area(from i: Int, size:Int = 6) -> [Int] {
        (0..<(size*size)).filter { j in
            guard j != i else { return false }
            let x = j%size, y = j/size
            let dx = abs(x - i%size), dy = abs(y - i/size)
            switch self {
            case .mirror: return j == size*size-1-i
            case .skipX: return dx == 2 && dy == 2
            case .knightBlast: return dx * dy == 2
            case .heart: return (size/2-1...size/2).contains(x) && (size/2-1...size/2).contains(y)
            case .fortress: return (x == 0 || x == size-1) && (y == 0 || y == size-1)
            case .bishop: return dx == dy
            case .rook: return dx == 0 || dy == 0
            case .nova, .secret: return dx == 0 || dy == 0 || dx == dy
            case .diagonal: return dx == 1 && dy == 1
            case .pairX: return dx == 1 && dy == 0
            case .pairY: return dy == 1 && dx == 0
            case .knight: return dx * dy == 2
            case .corners: return (x == 0 || x == size-1) && (y == 0 || y == size-1)
            case .leap: return dx+dy == 2 && dx*dy == 0
            case .ring: return max(dx,dy) == 1
            case .cross: return dx+dy == 1
            case .saltire: return dx == 1 && dy == 1
            case .row: return dy == 0
            case .column: return dx == 0
            case .rising: return x+y == i%size+i/size
            case .falling: return x-y == i%size-i/size
            case .border: return x == 0 || x == size-1 || y == 0 || y == size-1
            case .halo: return max(dx,dy) == 1
            case .blast: return dx+dy == 1
            case .xBlast: return dx == 1 && dy == 1
            case .rowBlast: return dy == 0
            case .colBlast: return dx == 0
            default: return false
            }
        }
    }

    // Keep the original order and weights for deterministic replay of saved moves.
    private static let previousOdds: [(item: Item, weight: Int)] = [
        (.twin,1200),(.lift,800),(.down,800),(.left,800),(.right,800),(.steal,600),
        (.allUp,100),(.allDown,100),(.allLeft,100),(.allRight,100),(.erase,400),
        (.diagonal,450),
        (.pairX,450),
        (.pairY,450),
        (.knight,220),
        (.corners,90),
        (.leap,240),
        (.ring,50),
        (.cross,300),
        (.saltire,300),
        (.row,170),
        (.column,170),
        (.rising,130),
        (.falling,130),
        (.border,10),
        (.halo,5),
        (.blast,160),
        (.xBlast,160),
        (.rowBlast,160),
        (.colBlast,155),
        (.rainbow,400)
    ]
    // One ticket = 0.001% of successful spawns. Preserve existing book numbers.
    static let ticketCount = 100_000
    private static let odds38: [(item: Item, weight: Int)] = [
        (.twin,12000),(.lift,9500),(.down,9500),(.left,9500),(.right,9500),(.steal,3000),
        (.allUp,500),(.allDown,500),(.allLeft,500),(.allRight,500),(.erase,2300),
        (.diagonal,6500),(.pairX,8000),(.pairY,8000),(.knight,700),(.corners,180),
        (.leap,2400),(.ring,75),(.cross,1250),(.saltire,1250),(.row,400),(.column,400),
        (.rising,650),(.falling,650),(.border,8),(.halo,32),(.blast,1250),(.xBlast,1250),
        (.rowBlast,650),(.colBlast,650),
        (.mirror,2100),(.skipX,1300),(.knightBlast,750),(.heart,150),(.fortress,70),
        (.bishop,20),(.rook,10),(.nova,5),
        (.rainbow,4000)
    ]
    // Transfer one ticket from twin. Keep 1–38 in their original book order.
    private static let originalOdds: [(item: Item, weight: Int)] = odds38.map { slot in
        (slot.item, slot.weight - (slot.item == .twin ? 1 : 0))
    } + [(Item.secret, 1)]
    // Keep the rare tickets (including No.39) and rainbow intact.
    private static let priorOdds: [(item: Item, weight: Int)] = [(Item.relay,5000)] + originalOdds.map { slot in
        let common: [Item] = [.twin,.lift,.down,.left,.right]
        return (slot.item,slot.weight - (common.contains(slot.item) ? 1000 : 0))
    }
    // Split one ticket from ordinary twin without moving other skills or NEXT weights.
    static let odds: [(item:Item,weight:Int)] = {
        var table = priorOdds
        let index = table.firstIndex { $0.item == .twin }!
        table[index].weight -= 1
        table.insert((.gameChanger,1),at:index+1)
        return table
    }()
    var isCollectible: Bool { self == .gameChanger || isPayload }
    var isPayload: Bool { self != .gameChanger && self != .rainbow && self != .relay && dropColor == nil && !isNext }
    var dropColor: Int? { self == .blackDrop ? 1 : self == .whiteDrop ? -1 : nil }
    static func visibleCatalog(known:Set<Item>) -> [Item] {
        rankedCatalog.filter { $0 != .secret || known.contains(.secret) } + (known.contains(.gameChanger) ? [.gameChanger] : [])
    }
    static let catalog = odds.map { $0.item }.filter { $0.isPayload }
    // Sort only the library. Never reorder the replay ticket table.
    private static let rankedCatalog = odds.filter { $0.item.isPayload }
        .sorted { $0.weight > $1.weight }.map { $0.item }
    var linksNext: Bool { self == .relay || isNext }
    var oldLink: Bool { self == .knight || self == .leap || self == .mirror }
    static func ticket(_ number: Int) -> Item {
        ticket(number, in:odds)
    }
    private static func ticket(_ number:Int, in table:[(item:Item, weight:Int)]) -> Item {
        var rest = number
        for slot in table {
            if rest < slot.weight { return slot.item }
            rest -= slot.weight
        }
        preconditionFailure("Invalid item ticket")
    }

    var sweep: Int? {
        switch self {
        case .allRight: return 0
        case .allLeft: return 1
        case .allDown: return 2
        case .allUp: return 3
        default: return nil
        }
    }

    // Reuse the old relay bucket, drawing its payload from the remaining
    // ordinary weights. Higher digits keep the preview on the same RNG step.
    private static let payloadOdds = priorOdds.filter { $0.item.isPayload }
    private static let payloadCount = payloadOdds.reduce(0) { $0 + $1.weight }
    static func directTicket(_ value: UInt64) -> Item {
        let token = ticket(Int(value % UInt64(ticketCount)))
        guard token == .relay else { return token }
        let index = Int(value / UInt64(ticketCount) % UInt64(payloadCount))
        return ticket(index,in:payloadOdds).nextVariant
    }

    static func draw(using rng: inout DrawStream, classic:Bool = false, legacy:Bool = false, previous:Bool = false, beforeSecret:Bool = false, oldLinks:Bool = false, direct:Bool = true, legacyDeals:Bool = false, skillOdds:SkillOdds? = nil) -> Item {
        let value = rng.next()
        if !classic && !legacy {
            if previous { return ticket(Int(value % 10000), in:previousOdds) }
            if direct && !beforeSecret && !oldLinks {
                if !legacyDeals, let profile = skillOdds, !profile.isStandard {
                    let weights = profile.table
                    let total = UInt64(weights.reduce(0) { $0 + $1.weight })
                    let token = ticket(Int(value % total),in:weights)
                    if token != .relay { return token }
                    // The NEXT bucket uses the original payload mix, independently of its frequency.
                    return ticket(Int(value / total % UInt64(payloadCount)),in:payloadOdds).nextVariant
                }
                let item = directTicket(value)
                return legacyDeals && item == .gameChanger ? .twin : item
            }
            return ticket(Int(value % UInt64(ticketCount)), in:beforeSecret ? odds38 : oldLinks ? originalOdds : priorOdds)
        }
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

    fileprivate var legacyCast: Bool {
        switch self {
        case .twin, .pairX, .pairY, .diagonal, .leap, .mirror, .steal: return true
        default: return false
        }
    }
    var detail: String {
        switch self {
        case .allUp,.allDown,.allLeft,.allRight: return "盤面全体を" + String(rawValue.suffix(1)) + "に1マス動かす"
        case .relay: return "ここに置き、自分の石を選んで右下のスキルを発動。虹駒とNEXTは対象外"
        case .erase: return "相手の石をランダムに最大3枚消す"
        case .rainbow: return "両色の挟む端に使える。得点・生存には含まない"
        case .blackDrop,.whiteDrop: return "ズラした列の空きに" + (self == .blackDrop ? "黒" : "白") + "の駒が直接出現。得点に加わるが、出現時は反転しない。"
        case .twin: return "上下左右の空きマスに自分の石を作る"
        case .down: return "縦一列を下に1マス動かす"
        case .left: return "横一列を左に1マス動かす"
        case .lift: return "縦一列を上に1マス動かす"
        case .right: return "横一列を右に1マス動かす"
        case .mirror: return "盤の中心を挟んで反対側のマスが空きなら自分の石を作る"
        case .skipX: return "斜め4方向の2マス先の空きに自分の石を作る"
        case .knightBlast: return "縦横に2マスと1マス離れた地点の相手の石を消す"
        case .heart: return "盤の中央4マスを自分の石にする"
        case .fortress: return "盤の四隅を自分の石にする"
        case .bishop: return "斜め4方向を盤の端まで自分の石にする"
        case .rook: return "上下左右を盤の端まで自分の石にする"
        case .gameChanger: return "縦横の列をランダムに10回ズラす"
        case .secret: return "縦横斜めの端まで相手の石を奪い、空きにも自分の石を置く"
        case .nova: return "縦・横・斜めの8方向を盤の端まで自分の石にする"
        case .diagonal: return "斜め4方向の隣の空きに自分の石を作る"
        case .pairX: return "左右の隣の空きに自分の石を作る"
        case .pairY: return "上下の隣の空きに自分の石を作る"
        case .knight: return "縦横に2マスと1マス離れた地点の空きに自分の石を作る"
        case .corners: return "盤の四隅の空きに自分の石を作る"
        case .leap: return "上下左右の2マス先の空きに自分の石を作る"
        case .ring: return "周囲8マスの空きに自分の石を作る"
        case .cross: return "上下左右の隣を自分の石にする"
        case .saltire: return "斜め4方向の隣を自分の石にする"
        case .row: return "横一列を自分の石にする"
        case .column: return "縦一列を自分の石にする"
        case .rising: return "右上と左下に伸びる斜め一列を自分の石にする"
        case .falling: return "左上と右下に伸びる斜め一列を自分の石にする"
        case .border: return "盤の外周を自分の石にする"
        case .halo: return "周囲8マスを自分の石にする"
        case .blast: return "上下左右の隣の相手の石を消す"
        case .xBlast: return "斜め4方向の隣の相手の石を消す"
        case .rowBlast: return "横一列の相手の石を消す"
        case .colBlast: return "縦一列の相手の石を消す"
        case .steal: return "近い相手の石を最大3枚裏返す"
        default: 
            if isNext && nextTargetsEnemy {
                if baseItem == .erase { return "相手の石を1枚指定して消し、さらにランダムで最大2枚消す" }
                return "相手の石1枚を自分の色に変え、そこから挟んで反転。その後" + baseItem.detail
            }
            return "置いた後、自分の石を選んで発動。"+baseItem.detail
        }
    }
}
enum Action: Equatable, Codable {
    case link(Int,Int), cast(Int), slide(Slide), land(Int), flip([Int]), trigger(Int,Item), spawn(Int)
}
struct Frame {
    let before: Board, after: Board, action: Action
    let targets: [Int]
    var castSkill: Item? = nil
    var swipeNumber: Int? = nil
}
// Each bucket is exclusive. The rare bucket intentionally contains the
// lowest-frequency powerful skills, including the two one-ticket secrets.
enum SkillFamily: String, CaseIterable, Codable {
    case growth, shift, sweep, claim, removal, next, rainbow, rare, stone
    var title: String {
        switch self {
        case .growth: return "分身"
        case .shift: return "列移動"
        case .sweep: return "全体移動"
        case .claim: return "制圧"
        case .removal: return "消去"
        case .next: return "NEXT"
        case .rainbow: return "虹駒"
        case .rare: return "希少スキル"
        case .stone: return "白黒駒出現"
        }
    }
    static func of(_ item:Item) -> Self {
        switch item {
        case .gameChanger,.secret,.corners,.ring,.border,.halo,.heart,.fortress,.bishop,.rook,.nova: return .rare
        case .relay: return .next
        case .rainbow: return .rainbow
        case .blackDrop,.whiteDrop: return .stone
        case .allUp,.allDown,.allLeft,.allRight: return .sweep
        case .lift,.down,.left,.right: return .shift
        case .erase,.blast,.xBlast,.rowBlast,.colBlast,.knightBlast: return .removal
        case .twin,.diagonal,.pairX,.pairY,.knight,.leap,.mirror,.skipX: return .growth
        default: return item.isNext ? .next : .claim
        }
    }
}

struct SkillBonus: Equatable {
    let family: SkillFamily
    let percent: Int
    var label: String { "\(family.title) +\(percent)%" }
}

// The selected odds are frozen when a match starts. Storing the numerical
// modifiers (not cosmetic IDs) preserves existing save and replay semantics.
struct SkillOdds: Codable, Equatable {
    private var bonuses: [String:Int] = [:]
    private var dropPercent: Int?
    private var secondBonuses: [String:Int]?
    private var secondDropPercent: Int?
    init(_ effects:[SkillBonus] = [],stoneDrops:Int = 0) {
        dropPercent = stoneDrops > 0 ? stoneDrops : nil
        for effect in effects {
            bonuses[effect.family.rawValue,default:0] += effect.percent
        }
    }
    var effects: [SkillBonus] {
        SkillFamily.allCases.compactMap { family in
            let percent = min(160,max(0,bonuses[family.rawValue] ?? 0))
            return percent == 0 ? nil : SkillBonus(family:family,percent:percent)
        }
    }
    var stoneDrops: Int { min(15,max(0,dropPercent ?? 0)) }
    var isStandard: Bool {
        effects.isEmpty && stoneDrops == 0 && (secondBonuses?.values.allSatisfy { $0 == 0 } ?? true) && (secondDropPercent ?? 0) == 0
    }
    var labels: [String] { effects.map(\.label) + (stoneDrops > 0 ? ["白黒駒出現 \(stoneDrops)%"] : []) }
    static func shared(_ black:Self,_ white:Self) -> Self {
        var combined = black
        combined.secondBonuses = white.bonuses
        combined.secondDropPercent = white.dropPercent
        return combined
    }
    // Increase the chosen group's real probability by its stated relative %
    // (e.g. NEXT 5% +50% = 7.5%). Fund increases by reducing only the
    // other buckets proportionally. Keep 100x resolution for one-ticket items.
    private var individualTable: [(item:Item,weight:Int)] {
        let changes = Dictionary(uniqueKeysWithValues:effects.map { ($0.family,$0.percent) })
        guard !changes.isEmpty || stoneDrops > 0 else { return Item.odds.map { ($0.item,$0.weight*100) } }
        let total = Item.ticketCount * 100
        let dropWeight = total * stoneDrops / 100
        let source = Item.odds.map { ($0.item,$0.weight,changes[SkillFamily.of($0.item)] ?? 0) }
        let boosted = source.reduce(0) { $0 + ($1.2 > 0 ? $1.1 * (100 + $1.2) : 0) }
        let neutral = source.reduce(0) { $0 + ($1.2 == 0 ? $1.1 : 0) }
        // Invalid/out-of-range saved loadouts must never starve ordinary deals.
        guard neutral > 0, total - boosted - dropWeight >= neutral else { return Item.odds.map { ($0.item,$0.weight*100) } }
        let remainder = total - boosted - dropWeight
        var previous = 0
        var cumulative = 0
        var result: [(item:Item,weight:Int)] = source.map { item,weight,boost in
            if boost > 0 { return (item,weight * (100 + boost)) }
            cumulative += weight
            let next = cumulative * remainder / neutral
            let assigned = next - previous
            previous = next
            return (item,assigned)
        }
        if dropWeight > 0 { result += [(.blackDrop,dropWeight/2),(.whiteDrop,dropWeight/2)] }
        return result
    }
    var table: [(item:Item,weight:Int)] {
        if isStandard { return Item.odds }
        let first = individualTable
        guard let secondBonuses else { return first }
        var second = Self()
        second.bonuses = secondBonuses
        second.dropPercent = secondDropPercent
        let other = second.individualTable
        // Equal contribution from each player keeps the shared pool symmetric.
        let keys = Item.odds.map(\.item) + [.blackDrop,.whiteDrop]
        let lhs = Dictionary(uniqueKeysWithValues:first.map { ($0.item,$0.weight) })
        let rhs = Dictionary(uniqueKeysWithValues:other.map { ($0.item,$0.weight) })
        return keys.compactMap { item in
            let weight = lhs[item,default:0] + rhs[item,default:0]
            return weight > 0 ? (item,weight) : nil
        }
    }
    func probability(_ family:SkillFamily) -> Double {
        let weights = table
        let all = weights.reduce(0) { $0 + $1.weight }
        let matching = weights.reduce(0) { $0 + (SkillFamily.of($1.item) == family ? $1.weight : 0) }
        return Double(matching) * 100 / Double(all)
    }
    func rateLabel(_ family:SkillFamily) -> String {
        String(format:"%.2f%% → %.2f%%",Self().probability(family),probability(family))
    }
}

struct Board: Codable, Equatable {
    var rng: DrawStream
    var skillOdds: SkillOdds? = nil
    var charmOwner:Int? = nil
    func drawOdds(for player:Int) -> SkillOdds? {
        !classic && (charmOwner == nil || charmOwner == player) ? skillOdds : nil
    }
    // Random removal must not reroll the shared NEXT slot.
    private var removalStream: DrawStream?
    var classic = false
    var classicShift: Bool? = nil
    var allowsShift: Bool { !classic || classicShift == true }
    var directNext = true
    var oldLinks = false
    func isLink(_ cell:Int) -> Bool {
        guard let item = items[cell] else { return false }
        return oldLinks ? item.oldLink : item.linksNext
    }
    var nextSkill: Item { nextSkill(for:1) }
    func nextSkill(for player:Int) -> Item {
        var copy = rng
        _ = copy.next() // position draw, also consumed when casting directly
        return Item.draw(using:&copy,oldLinks:oldLinks,direct:directNext,skillOdds:drawOdds(for:player))
    }
    private func legacyTargets(_ player:Int) -> [Int] {
        let skill = nextSkill(for:player)
        guard skill.legacyCast, hasBothColors else { return [] }
        return stones.indices.filter { i in
            guard stones[i] == player else { return false }
            if skill == .steal { return true }
            let shape: Item = skill == .twin ? .cross : skill
            return shape.area(from:i,size:size).contains { stones[$0] == 0 }
        }
    }

    let size: Int
    var stones: [Int]
    var items: [Int:Item] = [:]
    init(seed: UInt64 = UInt64.random(in: 1...UInt64.max), size:Int = 6) {
        precondition((6...8).contains(size))
        self.size = size
        rng = DrawStream(value:seed)
        stones = Array(repeating:0,count:size*size)
        // On an odd board, use the upper-left of the four central 2×2 squares.
        let start = (size/2-1)*(size+1)
        stones[start] = -1
        stones[start+size+1] = -1
        stones[start+1] = 1
        stones[start+size] = 1
    }
    static let wild = 2
    func token(at i:Int) -> Item? { stones[i] == Self.wild ? .rainbow : items[i] }
    func dealToken(at i:Int) -> Item? {
        token(at:i) ?? (stones[i] == 1 ? .blackDrop : stones[i] == -1 ? .whiteDrop : nil)
    }
    var hasBothColors: Bool { stones.contains(1) && stones.contains(-1) }
    func count(_ player:Int) -> Int { stones.filter{$0 == player}.count }
    func captures(_ i:Int,_ player:Int) -> [Int] {
        var result = [Int]()
        for dx in -1...1 {
            for dy in -1...1 where dx != 0 || dy != 0 {
                var x = i%size+dx, y = i/size+dy, ray = [Int]()
                while (0..<size).contains(x) && (0..<size).contains(y) {
                    let j = y*size+x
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
    func movableSlides(excludingInverseOf last:Slide?) -> [Slide] {
        (0..<(size*4)).map { Slide(edge:$0/size,line:$0%size) }.filter { slide in
            let inverse = Slide(edge:slide.edge ^ 1,line:slide.line)
            return last != inverse && allows(slide)
        }
    }

    func allows(_ s:Slide) -> Bool {
        let line = s.cells(size:size)
        let first = line[0]
        return line.contains { stones[$0] != stones[first] || items[$0] != items[first] }
    }

    // Only a legal placement can start a link. Clones and chained effects cannot.
    func linkedLanding(_ cell:Int, player:Int) -> [Frame]? {
        guard isLink(cell), items[cell]?.isNext == true || nextSkill(for:player).isPayload,
              canPlace(cell,player:player) else { return nil }
        var copy = self
        let frames = copy.resolve(.land(cell),player:player)
        guard copy.hasBothColors else { return nil }
        return frames
    }
    func ownStones(_ player:Int) -> [Int] { stones.indices.filter { stones[$0] == player } }
    // Use the origin token, not the live preview, to determine who can be
    // selected after the initial placement has finished.
    func nextTargets(at cell:Int,landed:Board,player:Int,legacy:Bool = false) -> [Int] {
        guard !legacy, let token = items[cell], token.isNext, token.nextTargetsEnemy else {
            return landed.ownStones(player)
        }
        return landed.ownStones(-player)
    }

    // Sample removals independently of both private streams, even after an earlier −3.
    func searchCopy() -> Board {
        var copy = self
        copy.removalStream = DrawStream(value:1)
        return copy
    }

    // Rotate stones and items together. Only landing and cloning can cover an item.
    mutating func resolve(_ first:Action, player:Int, legacySpawn:Bool = false, classicItems:Bool = false, legacyTwin:Bool = false, legacyDraw:Bool = false, previousOdds:Bool = false, beforeSecret:Bool = false, legacyRules:Bool = false, historicalCast:Bool = false, canSpawn:Bool = true, search:Bool = false, legacyDeals:Bool = false, legacyEnemyNext:Bool = false) -> [Frame] {
        if case .land(let i) = first, !canPlace(i, player: player) { return [] }
        var frames = [Frame]()
        var queue = [first]
        var selected: Item?
        var linked = false
        var enemyCast = false
        var forcedRemoval: Int?
        if case .link(let cell,let target) = first {
            guard let landing = linkedLanding(cell,player:player), let end = landing.last?.after,
                  nextTargets(at:cell,landed:end,player:player,legacy:legacyEnemyNext).contains(target) else { return [] }
            if let token = items[cell], token.isNext {
                selected = token.baseItem
                enemyCast = !legacyEnemyNext && token.nextTargetsEnemy
            }
            self = end
            frames = landing
            queue = [.cast(target)]
            linked = true
        }
        // Finish each slide (including captures and the deal) before choosing the next.
        // Direction draws never advance the visible NEXT slot.
        var remaining = 0
        var previous: Slide?
        var directions = DrawStream(value:search ? 1 : rng.value ^ 0xD72A6E51)
        while !queue.isEmpty || remaining > 0 {
            var swipeNumber: Int?
            if queue.isEmpty {
                let options = movableSlides(excludingInverseOf:previous)
                guard !options.isEmpty else { break }
                let slide = options[Int(directions.next() % UInt64(options.count))]
                previous = slide
                swipeNumber = 10 - (remaining-1)%10
                remaining -= 1
                queue.append(.slide(slide))
            }
            let action = queue.removeFirst()
            let old = self
            var castSkill: Item?
            var hits = [Int]()
            var targets = [Int]()
            switch action {
            case .link: return [] // expanded above
            case .cast(let i):
                if let selected {
                    castSkill = selected
                    if enemyCast {
                        if selected == .erase { forcedRemoval = i }
                        else {
                            // Treat the converted stone like a new placement: capture
                            // from it before resolving the ordinary global effect.
                            stones[i] = player
                            targets = [i]
                            hits = [i]
                        }
                    }
                    queue.append(.trigger(i,selected))
                    break
                }
                guard linked || (historicalCast && legacyTargets(player).contains(i)) else { return [] }
                _ = rng.next()
                let skill = Item.draw(using:&rng,oldLinks:oldLinks,direct:directNext,skillOdds:drawOdds(for:player))
                queue.append(.trigger(i,skill))
            case .slide(let s):
                let line = s.cells(size:size)
                for (n,i) in line.enumerated() {
                    let source = line[(n+size-1)%size]
                    stones[i] = old.stones[source]
                    items[i] = old.items[source]
                    if stones[i] != 0 { hits.append(i) }
                }
                if !legacyRules && !frames.isEmpty {
                    queue = queue.map { event in
                        guard case .trigger(let origin,let pending) = event,
                              let index = line.firstIndex(of:origin) else { return event }
                        return .trigger(line[(index+1)%size],pending)
                    }
                }
                if !classic && canSpawn && (frames.isEmpty || (swipeNumber != nil && !search)) {
                    let vacant = line.filter { stones[$0] == 0 && items[$0] == nil }
                    if legacySpawn {
                        if vacant.contains(line[0]) { queue.append(.spawn(line[0])) }
                    } else if !vacant.isEmpty {
                        // Consume the position draw to keep the public NEXT aligned.
                        // Search uses a representative vacancy, never the hidden draw.
                        let draw = rng.next()
                        let index = search ? vacant.count / 2 : Int(draw % UInt64(vacant.count))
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
                let token = Item.draw(using:&rng,classic:classicItems || legacySpawn,legacy:legacyDraw,previous:previousOdds,beforeSecret:beforeSecret,oldLinks:oldLinks,direct:directNext,legacyDeals:legacyDeals,skillOdds:drawOdds(for:player))
                if token == .rainbow { stones[i] = Self.wild }
                else if let color = token.dropColor { stones[i] = color }
                else { items[i] = token }
            case .trigger(let i,let item):
                switch item {
                case .gameChanger:
                    remaining += 10
                case .allRight,.allLeft,.allUp,.allDown:
                    guard let edge = item.sweep else { continue }
                    for axis in 0..<size {
                        let cells = Slide(edge:edge,line:axis).cells(size:size)
                        for (n,dest) in cells.enumerated() {
                            let source = cells[(n+size-1)%size]
                            stones[dest] = old.stones[source]
                            items[dest] = old.items[source]
                            if stones[dest] != 0 { hits.append(dest) }
                        }
                    }
                    // A second effect from the same clone travels with the board.
                    let direction = Slide(edge:edge,line:0)
                    queue = queue.map { event in
                        guard case .trigger(let origin,let pending) = event else { return event }
                        let x = (origin%size + direction.dx + size) % size
                        let y = (origin/size + direction.dy + size) % size
                        return .trigger(y*size+x,pending)
                    }
                case .erase:
                    var enemies = stones.indices.filter { stones[$0] == -player }
                    if let forced = forcedRemoval, let index = enemies.firstIndex(of:forced) {
                        enemies.remove(at:index)
                        targets.append(forced)
                        stones[forced] = 0
                    }
                    forcedRemoval = nil
                    var removals = legacyRules ? rng : (removalStream ?? DrawStream(value:rng.value ^ 0x517cc1b727220a95))
                    while targets.count < 3 && !enemies.isEmpty {
                        let j = enemies.remove(at:Int(removals.next() % UInt64(enemies.count)))
                        targets.append(j)
                        stones[j] = 0
                    }
                    if legacyRules { rng = removals } else { removalStream = removals }
                case .rainbow:
                    stones[i] = Self.wild
                case .down:
                    queue.insert(.slide(Slide(edge:2,line:i%size)),at:0)
                case .left:
                    queue.insert(.slide(Slide(edge:1,line:i/size)),at:0)
                case .lift:
                    queue.insert(.slide(Slide(edge:3,line:i%size)),at:0)
                case .right:
                    queue.insert(.slide(Slide(edge:0,line:i/size)),at:0)
                case .steal:
                    func distance(_ j: Int) -> Int {
                        let x = j%size-i%size, y = j/size-i/size
                        return x*x + y*y
                    }
                    let enemies = stones.indices.filter { stones[$0] == -player }
                    targets = Array(enemies.sorted { (distance($0),$0) < (distance($1),$1) }.prefix(3))
                    if !targets.isEmpty { queue.insert(.flip(targets), at:0) }
                case .twin:
                    if legacyTwin {
                        hits = [i-size,i+size].filter { stones.indices.contains($0) && stones[$0] != Self.wild }
                    } else {
                        hits = [i-size,i+size,i-1,i+1].filter { j in
                            stones.indices.contains(j) && stones[j] == 0 &&
                            (j/size == i/size || j%size == i%size)
                        }
                        if hits.isEmpty { continue }
                    }
                    targets = hits
                    for j in hits { stones[j] = player }
                default:
                    guard let mode = item.pattern else { continue }
                    for j in item.area(from:i,size:size) where stones[j] != Self.wild {
                        if mode == .clear {
                            if stones[j] == -player { targets.append(j); stones[j] = 0 }
                        } else if stones[j] == 0 || (mode == .claim && stones[j] == -player) {
                            hits.append(j)
                            targets.append(j)
                            stones[j] = player
                        }
                    }
                }
            }
            var flips = Set<Int>()
            for i in hits {
                if let item = items.removeValue(forKey:i) {
                    stones[i] = player
                    if !item.linksNext { queue.append(.trigger(i,item)) }
                }
                if stones[i] == player || stones[i] == Self.wild { flips.formUnion(captures(i,player)) }
            }
            if !flips.isEmpty { queue.insert(.flip(flips.sorted()),at:0) }
            frames.append(Frame(before:old,after:self,action:action,targets:targets,castSkill:castSkill,swipeNumber:swipeNumber))
        }
        return frames
    }
}

struct TurnState: Codable {
    init(whiteFirst: Bool = false) { player = whiteFirst ? -1 : 1 }

    func guidance(on board: Board) -> String? {
        if finished { return board.endReason }
        if !board.allowsShift { return nil }
        if bonusShift { return "両者とも置けないため、ズラしを1回追加" }
        let empty = board.stones.filter { $0 == 0 }.count
        let left = Self.limit - streak
        let slots = board.items.isEmpty ? "残り\(empty)マス" : "残り\(empty)マス（スキル含む）"
        if board.moves(player).isEmpty && !slides(on:board).isEmpty {
            let prefix = empty <= 5 ? slots + "\n" : ""
            return prefix + (left == 1 ? "置けません。最後の1回をズラそう" : "置けません。列をズラそう")
        }
        if empty <= 5 {
            return slots + (left == 0 ? "\n石を置くとズラしが復活" : "\nズラしは両者で残り\(left)回")
        }
        return nil
    }

    private(set) var player = 1
    private(set) var streak = 0
    private(set) var last: Slide?
    private(set) var finished = false
    private(set) var bonusShift = false
    static let limit = 2

    func slides(on board: Board) -> [Slide] {
        guard board.allowsShift, !finished, (board.hasBothColors || replayLegacyTurn), streak < Self.limit, board.stones.contains(0) else { return [] }
        return board.movableSlides(excludingInverseOf:last)
    }

    func actions(on board: Board) -> [Action] {
        guard !finished else { return [] }
        return board.moves(player).map(Action.land) + slides(on: board).map(Action.slide)
    }

    func matchActions(on board:Board) -> [Action] {
        actions(on:board).flatMap { action -> [Action] in
            guard case .land(let cell) = action,
                  let end = board.linkedLanding(cell,player:player)?.last?.after else { return [action] }
            return board.nextTargets(at:cell,landed:end,player:player).map { .link(cell,$0) }
        }
    }
    func accepts(_ action:Action, on board:Board,legacyEnemyNext:Bool = false) -> Bool {
        guard !finished else { return false }
        if case .link(let cell,let target) = action {
            guard let landed = board.linkedLanding(cell,player:player)?.last?.after else { return false }
            return board.nextTargets(at:cell,landed:landed,player:player,legacy:legacyEnemyNext).contains(target)
        }
        return actions(on:board).contains(action)
    }
    func preview(_ action:Action, on board:Board) -> Moment? {
        guard accepts(action,on:board) else {return nil}
        var end = board, state = self
        let frames = end.resolve(action,player:player)
        _ = state.finish(action,on:end)
        return Moment(player:player,frames:frames,after:state)
    }

    // Only the chosen action counts. Automatic item effects belong to that turn.
    // A recorded continuation proves this historical turn used the old survival rule.
    private var replayLegacyTurn = false
    mutating func finish(_ action: Action, on board: Board, hasRecordedNext: Bool = false, allowBonus:Bool = true) -> Int? {
        bonusShift = false
        replayLegacyTurn = hasRecordedNext && board.stones.contains(Board.wild)
        defer { replayLegacyTurn = false }
        switch action {
        case .slide(let s):
            last = s
            streak += 1
        case .cast: break // Only a placement restores the shared shift limit.
        case .land, .link:
            last = nil
            streak = 0
        default: preconditionFailure("Expected a player action")
        }
        // Elimination takes priority over passes and any remaining shifts.
        guard board.hasBothColors || replayLegacyTurn else {
            finished = true
            return nil
        }
        if board.allowsShift && allowBonus && streak >= Self.limit && board.stones.contains(0),
           board.moves(1).isEmpty && board.moves(-1).isEmpty,
           !board.movableSlides(excludingInverseOf:last).isEmpty {
            streak = Self.limit - 1
            bonusShift = true
        }
        player = -player
        if !actions(on: board).isEmpty { return nil }
        player = -player
        finished = actions(on: board).isEmpty
        return finished ? nil : -player
    }

    func computer(on board: Board, level: Level = .normal, useSkills: Bool = false) -> Action? {
        let choices = useSkills ? matchActions(on:board) : actions(on:board)
        if level == .easy {
            // Still choose freely most turns; occasionally choose the most
            // promising of three legal moves using only the public preview.
            if Int.random(in:0..<3) != 0 { return choices.randomElement() }
            let candidates = choices.shuffled().prefix(3)
            return candidates.max { lhs,rhs in
                func score(_ action:Action) -> Int {
                    var copy = board.searchCopy(), future = self
                    _ = copy.resolve(action,player:player,canSpawn:useSkills,search:true)
                    _ = future.finish(action,on:copy)
                    return copy.value(for:player,terminal:future.finished,mobility:false)
                }
                return score(lhs) < score(rhs)
            }
        }
        var top = Int.min
        var choice: Action?
        for action in choices {
            var next = board.searchCopy()
            let frames = next.resolve(action,player:player,canSpawn:useSkills,search:true)
            var future = self
            _ = future.finish(action, on: next)
            var score = next.value(for: player, terminal: future.finished)
            if !future.finished {
                score += future.player == player ? 20 : 0
                if level == .hard || level == .ultra {
                    var worst = future.player == player ? Int.min : Int.max
                    let spent: Bool
                    switch action {
                    case .link: spent = !next.directNext || next.oldLinks
                    default: spent = frames.contains { if case .spawn = $0.action { return true }; return false }
                    }
                    let replies = useSkills && !spent ? future.matchActions(on:next) : future.actions(on:next)
                    for reply in replies {
                        var response = next
                        _ = response.resolve(reply, player: future.player, canSpawn:false)
                        var afterReply = future
                        _ = afterReply.finish(reply,on:response)
                        let value = response.value(for: player, terminal:afterReply.finished, mobility:false)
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
    case easy = "やさしい", normal = "ふつう", hard = "強い", ultra = "ウルトラ", local = "ふたり"
    var legacySize: Int { self == .ultra ? 7 : 6 }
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
        guard winner != 0, !isCPU(winner) else { return nil }
        let gap = history.compactMap { $0.frames.last?.after }.map { $0.count(-winner) - $0.count(winner) }.max() ?? 0
        if gap >= 10 { return "大逆転勝利！  \(gap)点差から逆転" }
        if end.count(-winner) == 0 { return "完全勝利！" }
        return gap > 0 ? "逆転勝利！" : "勝利！"
    }
}

enum Lesson {
    static var board: Board {
        // No collectible spoilers in the lesson.
        var b = Board(seed: 2)
        b.stones = Array(repeating:0,count:36)
        for i in [15,22] { b.stones[i] = 1 }
        for i in [14,21,33,34] { b.stones[i] = -1 }
        return b
    }
    static let sequence: [Action] = [.slide(Slide(edge:0,line:2)),.slide(Slide(edge:1,line:5)),.land(14)]
}

struct SkillDiscovery: Codable, Hashable, Identifiable {
    let item: Item
    let nextMode: Bool
    let turn: Int
    var id: String { (nextMode ? "next-" : "normal-") + item.rawValue }
    var title: String { nextMode ? item.nextVariant.rawValue : item.rawValue }
}

struct SpectatorMatch: Codable, Equatable {
    let black:Level
    let white:Level
    func difficulty(for player:Int) -> Level {
        let level = player == 1 ? black : white
        return level == .local ? .normal : level
    }
}
struct Record: Codable {
    // Older records have no reliable first-discovery attribution.
    private(set) var discoveries: [SkillDiscovery]?
    private(set) var masteries: [SkillDiscovery]?
    mutating func append(_ action: Action, discoveries newlyFound: [SkillDiscovery], masteries newlyMastered: [SkillDiscovery]) {
        moves.append(action)
        if !newlyFound.isEmpty { discoveries = (discoveries ?? []) + newlyFound }
        if !newlyMastered.isEmpty { masteries = (masteries ?? []) + newlyMastered }
    }

    // Records without targetedNext preserve the original relay and preview stream.
    private var targetedNext: Bool?
    private var standaloneNext: Bool?
    // Saves from before board selection encoded the size in their difficulty.
    private var chosenSize:Int?
    private var classicMode:Bool?
    private var classicShiftMode:Bool?
    private(set) var skillOdds:SkillOdds?
    // Legacy odds without an owner remain shared for their historical replay.
    private(set) var charmOwner:Int?
    private(set) var localStyle:LocalMatchStyle?
    private(set) var spectator:SpectatorMatch?
    var isSpectating:Bool { spectator != nil }
    var modeLabel:String { isSpectating ? "CPU観戦" : level == .local ? "ふたり対戦" : "CPU・" + level.rawValue }
    var localLayout:LocalLayout { localStyle?.layout ?? .sideBySide }
    var classic:Bool { classicMode == true }
    var classicShift:Bool { classic && classicShiftMode == true }
    var boardSize:Int { chosenSize ?? level.legacySize }
    var sizeLabel:String { classic ? (classicShift ? "クラシック・ズラしあり" : "クラシック・ズラしなし") : "\(boardSize)×\(boardSize)" }
    var initialBoard: Board {
        var b = Board(seed:seed,size:boardSize)
        b.classic = classic
        b.skillOdds = classic ? nil : skillOdds
        b.charmOwner = charmOwner
        b.classicShift = classicShift ? true : nil
        b.oldLinks = standaloneNext != true
        b.directNext = b.oldLinks || targetedNext == true
        return b
    }
    // A missing choice is a pre-selection game. Local scores stay black-relative.
    private var humanWhite: Bool?
    var playsWhite: Bool { level != .local && humanWhite == true }
    var humanSide: Int { playsWhite ? -1 : 1 }
    func isCPU(_ side:Int) -> Bool { isSpectating || (level != .local && side != humanSide) }
    func cpuDifficulty(for side:Int) -> Level { spectator?.difficulty(for:side) ?? level }
    func resultGap(_ board:Board) -> Int { board.scoreGap * humanSide }
    var sideLabel: String {
        if let spectator { return "黒・\(spectator.black.rawValue) / 白・\(spectator.white.rawValue)" }
        if level == .local { return startsWhite ? "白先手" : "黒先手" }
        return playsWhite ? "あなたは白・後手" : "あなたは黒・先手"
    }
    func personalBest(in history:[Moment]) -> Int {
        level.highlight(in:history,human:humanSide)?.combo ?? 0
    }
    func peakIndex(in history:[Moment]) -> Int? {
        level.replayPeakIndex(in:history,human:humanSide)
    }
    private var whiteFirst: Bool?
    var startsWhite: Bool { level == .local && whiteFirst == true }
    var initialTurn: TurnState { TurnState(whiteFirst:startsWhite) }
    var rematchStartsWhite: Bool { level == .local && !startsWhite }
    var completedAt: Date?
    let seed: UInt64
    let level: Level
    var moves: [Action] = []
    var pendingLanding: Int?
    // Missing in older archives. Only the pre-upgrade prefix uses edge spawning.
    var edgeSpawnCount: Int?
    var classicItemCount: Int?
    var legacyTwinCount: Int?
    var oldDrawCount: Int?
    var previousOddsCount: Int?
    var beforeSecretCount: Int?
    var beforeNextCount: Int?
    var beforeChangerCount: Int?
    var beforeEnemyNextCount: Int?
    mutating func migrate() {
        if beforeEnemyNextCount == nil { beforeEnemyNextCount = moves.count }
        if beforeChangerCount == nil { beforeChangerCount = moves.count }
        if beforeNextCount == nil { beforeNextCount = moves.count }
        if beforeSecretCount == nil { beforeSecretCount = moves.count }
        if previousOddsCount == nil { previousOddsCount = moves.count }
        if oldDrawCount == nil { oldDrawCount = moves.count }
        if legacyTwinCount == nil { legacyTwinCount = moves.count }
        if classicItemCount == nil { classicItemCount = moves.count }
        if edgeSpawnCount == nil { edgeSpawnCount = moves.count }
    }
    init(_ level:Level, seed:UInt64 = .random(in:1...UInt64.max), whiteFirst:Bool = false, humanWhite:Bool = false, size:Int? = nil, classic:Bool = false, classicShift:Bool = false, skillOdds:SkillOdds? = nil, localStyle:LocalMatchStyle? = nil, spectator:SpectatorMatch? = nil) {
        self.spectator = level == .local ? spectator : nil
        self.localStyle = level == .local && spectator == nil ? localStyle : nil
        // New 2P and spectator matches never apply charms. Historical records
        // still decode their already-frozen odds for an exact replay.
        let chosenOdds = classic || level == .local || skillOdds?.isStandard != false ? nil : skillOdds
        self.skillOdds = chosenOdds
        self.charmOwner = chosenOdds == nil ? nil : (humanWhite ? -1:1)
        classicMode = classic ? true : nil
        classicShiftMode = classic && classicShift ? true : nil
        chosenSize = classic ? 8 : (size ?? (level == .ultra ? 8 : 6))
        targetedNext = true
        standaloneNext = true
        self.humanWhite = level != .local && humanWhite ? true : nil
        self.whiteFirst = level == .local && whiteFirst ? true : nil
        beforeEnemyNextCount = 0
        beforeChangerCount = 0
        beforeNextCount = 0
        beforeSecretCount = 0
        previousOddsCount = 0
        oldDrawCount = 0
        legacyTwinCount = 0
        classicItemCount = 0
        edgeSpawnCount = 0
        self.level = level
        self.seed = seed
    }
    var safeToReplay: Bool {
        let size = boardSize
        guard (6...8).contains(size), !classic || size == 8 else { return false }
        let bounds = [edgeSpawnCount,classicItemCount,legacyTwinCount,oldDrawCount,previousOddsCount,beforeSecretCount,beforeNextCount,beforeChangerCount,beforeEnemyNextCount]
        guard bounds.compactMap({ $0 }).allSatisfy({ (0...moves.count).contains($0) }) else { return false }
        return moves.allSatisfy { action in
            switch action {
            case .link(let cell,let target): return (0..<(size*size)).contains(cell) && (0..<(size*size)).contains(target)
            case .land(let i), .cast(let i): return (0..<(size*size)).contains(i)
            case .slide(let s): return (0..<4).contains(s.edge) && (0..<size).contains(s.line)
            default: return false
            }
        }
    }
    // One human decision in CPU play, one move in local play. Pending NEXT
    // selection first cancels without consuming a committed move.
    func undoCut() -> Int? {
        guard !isSpectating,completedAt == nil else { return nil }
        if pendingLanding != nil { return moves.count }
        guard let history = checkedTimeline(),let last = history.last,!last.after.finished else { return nil }
        if level == .local { return moves.count-1 }
        return history.lastIndex { !isCPU($0.player) }
    }
    mutating func truncate(to count:Int) {
        guard (0...moves.count).contains(count) else { return }
        moves = Array(moves.prefix(count))
        pendingLanding = nil
        discoveries = discoveries?.filter { $0.turn <= count }
        masteries = masteries?.filter { $0.turn <= count }
        edgeSpawnCount = edgeSpawnCount.map { min($0,count) }
        classicItemCount = classicItemCount.map { min($0,count) }
        legacyTwinCount = legacyTwinCount.map { min($0,count) }
        oldDrawCount = oldDrawCount.map { min($0,count) }
        previousOddsCount = previousOddsCount.map { min($0,count) }
        beforeSecretCount = beforeSecretCount.map { min($0,count) }
        beforeNextCount = beforeNextCount.map { min($0,count) }
        beforeChangerCount = beforeChangerCount.map { min($0,count) }
        beforeEnemyNextCount = beforeEnemyNextCount.map { min($0,count) }
    }
    func timeline() -> [Moment] {
        checkedTimeline(validating:false) ?? []
    }

    func checkedTimeline(validating:Bool = true) -> [Moment]? {
        guard safeToReplay else { return nil }
        var board = initialBoard, state = initialTurn
        var result = [Moment]()
        for (index, action) in moves.enumerated() {
            let oldEnemyNext = index < (beforeEnemyNextCount ?? moves.count)
            // Contemporary records cannot bypass locks, skip NEXT targeting or continue after a win.
            // Historical replays use the rules encoded by their migration offsets.
            if validating && targetedNext == true {
                guard state.accepts(action,on:board,legacyEnemyNext:oldEnemyNext) else { return nil }
                if case .land(let cell) = action, board.linkedLanding(cell,player:state.player) != nil { return nil }
            }
            let player = state.player
            let legacy = index < (beforeChangerCount ?? moves.count)
            let frames = board.resolve(action,player:player,legacySpawn:index < (edgeSpawnCount ?? moves.count),classicItems:index < (classicItemCount ?? moves.count),legacyTwin:index < (legacyTwinCount ?? moves.count),legacyDraw:index < (oldDrawCount ?? moves.count),
                                       previousOdds:index < (previousOddsCount ?? moves.count),
                                       beforeSecret:index < (beforeSecretCount ?? moves.count),
                                       legacyRules:index < (beforeNextCount ?? moves.count),historicalCast:true,legacyDeals:legacy,legacyEnemyNext:oldEnemyNext)
            guard !frames.isEmpty else { return nil }
            _ = state.finish(action,on:board,hasRecordedNext:targetedNext != true && index + 1 < moves.count,allowBonus:!legacy)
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
    var comebackCaption: String? {
        guard let start = frames.first?.before, let end = frames.last?.after else { return nil }
        let deficit = -player * start.scoreGap
        let lead = player * end.scoreGap
        guard deficit > 0, lead > 0 else { return nil }
        let side = player == 1 ? "黒" : "白"
        return "\(side)が逆転！ \(deficit)枚差から\(lead)枚リード"
    }
    var combo: Int { frames.filter { if case .trigger = $0.action { return true }; return false }.count }
    var gain: Int {
        guard let a = frames.first?.before, let b = frames.last?.after else { return 0 }
        return b.count(player)-a.count(player)+a.count(-player)-b.count(-player)
    }
}

extension Level {
    func credits(_ player: Int, human:Int = 1) -> Bool { self == .local || player == human }

    // Keep combo records independent from the choice of replay.
    func replayPeakIndex(in history: [Moment], human:Int = 1) -> Int? {
        let eligible = history.indices.filter { credits(history[$0].player,human:human) }
        let reversals = eligible.filter { history[$0].comebackCaption != nil }
        if let best = reversals.max(by: { a,b in
            (history[a].gain,history[a].combo) < (history[b].gain,history[b].combo)
        }) { return best }
        return eligible.max { a,b in
            (history[a].combo,history[a].gain) < (history[b].combo,history[b].gain)
        }
    }

    func replayPeak(in history: [Moment]) -> Moment? {
        replayPeakIndex(in:history).map { history[$0] }
    }

    func highlight(in history: [Moment], human:Int = 1) -> Moment? {
        history.filter { credits($0.player,human:human) }.max {
            ($0.combo, $0.gain) < ($1.combo, $1.gain)
        }
    }
}

struct Stats: Codable {
    var wins = 0, losses = 0, draws = 0, best = 0
}

struct Archive: Codable {
    static let replayLimit = 3
    static func restore(_ data:Data) -> Archive? {
        guard let archive = try? JSONDecoder().decode(Self.self,from:data) else { return nil }
        for record in [archive.active] + archive.recent {
            guard let history = record.checkedTimeline() else { return nil }
            if let cell = record.pendingLanding {
                let state = history.last?.after ?? record.initialTurn
                let board = history.last?.frames.last?.after ?? record.initialBoard
                guard !state.finished, board.linkedLanding(cell,player:state.player) != nil else { return nil }
            }
        }
        return archive
    }

    var ultraUnlocked:Bool { (stats[Level.hard.rawValue]?.wins ?? 0) > 0 || stats[Level.ultra.rawValue] != nil }
    var cpuLevels: [Level] { [.easy,.normal,.hard] + (ultraUnlocked ? [.ultra] : []) }
    var historyLevels: [Level] { cpuLevels + [.local] }
    private(set) var classicSeed:UInt64?
    var classicUnlocked:Bool { classicSeed != nil }
    private(set) var ultraSeed:UInt64?
    var unlockMessage:String? {
        var names = [String]()
        if let size = unlockedThisMatch { names.append("\(size)×\(size)") }
        if ultraSeed == active.seed { names.append("ウルトラ") }
        if classicSeed == active.seed { names.append("シークレット・クラシック") }
        return names.isEmpty ? nil : names.joined(separator:"・") + " 解放"
    }
    private var highestSize:Int?
    var maxSize:Int {
        if let highestSize { return highestSize >= 7 ? 8 : 6 }
        if (stats[Level.ultra.rawValue]?.wins ?? 0) > 0 { return 8 }
        return cpuLevels.contains { (stats[$0.rawValue]?.wins ?? 0) > 0 } ? 8 : 6
    }
    private(set) var unlockedBySeed: UInt64?
    var unlockedThisMatch:Int? { unlockedBySeed == active.seed ? maxSize : nil }
    var active = Record(.normal)
    var stats: [String:Stats] = [:]
    var recent: [Record] = []

    var discovered: Set<Item>?
    var collection: Set<Item> { discovered ?? [] }
    private var nextDiscoveries: Set<Item>?
    var nextCollection: Set<Item> { nextDiscoveries ?? [] }
    var bookProgress: String {
        let visible = Item.visibleCatalog(known:collection).count + Item.visibleCatalog(known:nextCollection).count
        return "\(collection.count + nextCollection.count) / \(visible)"
    }

    // Historical collections are discoveries only; mastery is proven by a human's
    // actual resolved activation. A NEXT cast is not also a normal activation.
    private var mastered: Set<Item>?
    private var nextMastered: Set<Item>?
    var mastery: Set<Item> { mastered ?? [] }
    var nextMastery: Set<Item> { nextMastered ?? [] }
    var needsSkillMigration: Bool { mastered == nil || nextMastered == nil }
    var masteryProgress: String { "\(mastery.count + nextMastery.count)" }

    private mutating func reveal(_ item: Item, next: Bool, turn: Int) -> SkillDiscovery? {
        let base = item.baseItem
        if next {
            guard base.isPayload, !nextCollection.contains(base) else { return nil }
            nextDiscoveries = nextCollection.union([base])
        } else {
            guard base.isCollectible, !collection.contains(base) else { return nil }
            discovered = collection.union([base])
        }
        return SkillDiscovery(item:base,nextMode:next,turn:turn)
    }

    private mutating func learn(_ item: Item, next: Bool, turn: Int) -> SkillDiscovery? {
        let base = item.baseItem
        if next {
            guard base.isPayload, !nextMastery.contains(base) else { return nil }
            nextMastered = nextMastery.union([base])
        } else {
            guard base.isCollectible, !mastery.contains(base) else { return nil }
            mastered = mastery.union([base])
        }
        return SkillDiscovery(item:base,nextMode:next,turn:turn)
    }

    // Both sides may reveal a card by seeing it appear. Only a person's own
    // live match turn (either player in local play) can master an activation.
    private mutating func progress(_ frames: [Frame], turn: Int, human: Bool, includeActivations: Bool) -> (found: [SkillDiscovery], learned: [SkillDiscovery]) {
        var found = [SkillDiscovery](), learned = [SkillDiscovery]()
        var pendingCast: (cell: Int, item: Item, next: Bool)?
        for frame in frames {
            let item: Item
            let next: Bool
            let activation: Bool
            switch frame.action {
            case .spawn(let cell):
                guard let token = frame.after.items[cell] else { continue }
                item = token.baseItem
                next = token.isNext
                activation = false
            case .cast(let cell):
                item = frame.castSkill ?? frame.before.nextSkill
                next = !frame.before.oldLinks
                activation = false
                pendingCast = (cell, item, next)
            case .trigger(let cell,let token):
                guard includeActivations else { continue }
                item = token.baseItem
                if let cast = pendingCast, cast.cell == cell, cast.item == item {
                    next = cast.next
                    pendingCast = nil
                } else { next = false }
                activation = true
            default: continue
            }
            if let entry = reveal(item,next:next,turn:turn) { found.append(entry) }
            if activation && human, let entry = learn(item,next:next,turn:turn) { learned.append(entry) }
        }
        return (found,learned)
    }

    @discardableResult
    mutating func recordMove(_ action: Action, frames: [Frame], player: Int = 1) -> SkillDiscovery? {
        if active.isSpectating {
            active.append(action,discoveries:[],masteries:[])
            return nil
        }
        let human = !active.isCPU(player)
        let events = progress(frames,turn:active.moves.count+1,human:human,includeActivations:true)
        active.append(action,discoveries:events.found,masteries:events.learned)
        return events.found.first
    }

    // Legacy test/helper: register appearances and NEXT casts, never mastery.
    @discardableResult
    mutating func registerSpawns(_ frames: [Frame]) -> Item? {
        progress(frames,turn:0,human:false,includeActivations:false).found.first?.item
    }

    var personalBests: Bool? = true

    mutating func prepare() {
        active.migrate()
        // Recover discoveries and personal bests from the full legacy history first.
        defer { recent = Array(recent.prefix(Self.replayLimit)) }
        if discovered == nil || needsSkillMigration {
            if discovered == nil { discovered = [] }
            if mastered == nil { mastered = [] }
            if nextMastered == nil { nextMastered = [] }
            for record in recent + [active] where !record.isSpectating {
                for (index,moment) in record.timeline().enumerated() {
                    _ = progress(moment.frames,turn:index+1,human:!record.isCPU(moment.player),includeActivations:true)
                }
            }
        }
        guard personalBests != true else { return }
        for level in Level.allCases where level != .local {
            guard var row = stats[level.rawValue] else { continue }
            row.best = recent.filter { $0.level == level }
                .map { $0.personalBest(in:$0.timeline()) }.max() ?? 0
            stats[level.rawValue] = row
        }
        personalBests = true
    }

    // Restore board, random stream and turn through the retained canonical
    // replay. Rewind only first-seen/mastered entries from the removed suffix.
    @discardableResult mutating func undoActive() -> Bool {
        guard let cut = active.undoCut() else { return false }
        let removedFinds = (active.discoveries ?? []).filter { $0.turn > cut }
        let removedMasteries = (active.masteries ?? []).filter { $0.turn > cut }
        var candidate = active
        candidate.truncate(to:cut)
        guard candidate.checkedTimeline() != nil else { return false }
        for entry in removedFinds {
            if entry.nextMode { nextDiscoveries = nextCollection.subtracting([entry.item]) }
            else { discovered = collection.subtracting([entry.item]) }
        }
        for entry in removedMasteries {
            if entry.nextMode { nextMastered = nextMastery.subtracting([entry.item]) }
            else { mastered = mastery.subtracting([entry.item]) }
        }
        active = candidate
        return true
    }
    mutating func complete(_ board:Board, best:Int, at date:Date? = Date()) {
        guard active.completedAt == nil, recent.first?.seed != active.seed else { return }
        active.completedAt = date
        // Observing CPU games never changes player progression, records or unlocks.
        if active.isSpectating { return }
        let key = active.level.rawValue
        var row = stats[key] ?? Stats()
        let diff = active.resultGap(board)
        if diff > 0 && !active.classic {
            if active.level == .hard && !ultraUnlocked { ultraSeed = active.seed }
            if active.level == .ultra && active.boardSize == 8 && !classicUnlocked { classicSeed = active.seed }
        }
        let priorSize = maxSize
        highestSize = priorSize // Freeze legacy progression before adding size-independent stats.
        if !active.classic && active.level != .local && diff > 0 && active.boardSize == 6 && priorSize < 8 {
            highestSize = 8
            unlockedBySeed = active.seed
        }
        if diff > 0 { row.wins += 1 }
        else if diff < 0 { row.losses += 1 }
        else { row.draws += 1 }
        row.best = max(row.best,best)
        stats[key] = row
        recent.insert(active,at:0)
        recent = Array(recent.prefix(Self.replayLimit))
    }
}

struct Comeback {
    let board: Board
    let solution: Action

    static let shiftPractice = build(seed:93,plain:true)

    static func build(seed: UInt64, plain: Bool = false) -> Comeback? {
        var stream = DrawStream(value: seed)
        func take(_ limit: Int) -> Int { Int(stream.next() % UInt64(limit)) }
        var cells = Array(0..<36)
        func pick() -> Int { cells.remove(at: take(cells.count)) }
        var b = Board(seed: seed)
        b.stones = Array(repeating:0, count:36)
        let black = 4 + take(6)
        let white = black + 3 + take(11)
        for _ in 0..<black { b.stones[pick()] = 1 }
        for _ in 0..<white { b.stones[pick()] = -1 }
        let pool: [Item] = [.twin,.steal,.left,.right,.allUp,.allDown,.lift,.down]
        if take(4) == 0 { b.stones[pick()] = Board.wild }
        for _ in 0..<(1 + take(3)) { b.items[pick()] = pool[take(pool.count)] }
        if plain { b.items.removeAll() }
        let turn = TurnState()
        var answer: Action?
        for move in turn.actions(on:b) {
            var end = b
            _ = end.resolve(move,player:1)
            if end.count(1) > end.count(-1) {
                guard answer == nil else { return nil }
                answer = move
            }
        }
        guard let answer else { return nil }
        return Comeback(board:b, solution:answer)
    }
}

extension Comeback {
    // Pre-screened seeds. Keep the order stable to preserve saved progress.
    static let stages: [UInt64] = [59, 30, 23, 357, 199, 106, 226, 5092, 183, 19, 139, 11717]
    static let daily: [UInt64] = [
        2, 7, 12, 13, 24, 31, 36, 58, 60, 70, 76, 78, 88, 93, 100, 102,
        107, 110, 111, 10013, 123, 130, 141, 144, 147, 151, 157, 165, 166, 177, 10042, 181,
        187, 188, 194, 204, 216, 232, 233, 234, 242, 244, 245, 255, 256, 258, 259, 262,
        264, 270, 279, 284, 287, 10048, 292, 296, 297, 301, 314, 317, 321, 323, 328, 333,
        342, 348, 363, 364, 370, 371, 387, 405, 409, 412, 414, 418, 420, 421, 433, 442,
        443, 454, 457, 465, 473, 477, 480, 10051, 485, 488, 498, 504, 506, 508, 514, 523,
        10054, 530, 532, 542, 543, 548, 549, 551, 10064, 553, 559, 569, 570, 572, 586, 592,
        596, 608, 612, 616, 619, 620, 621, 636, 637, 639, 641, 643, 644, 647, 660, 665,
        678, 681, 683, 688, 691, 693, 698, 699, 705, 707, 709, 716, 717, 10067, 719, 722,
        728, 730, 736, 740, 741, 745, 746, 751, 755, 759, 765, 769, 772, 774, 785, 788,
        790, 798, 805, 810, 811, 812, 813, 814, 828, 839, 845, 848, 856, 858, 861, 864,
        868, 869, 870, 871, 873, 874, 883, 884, 885, 893, 896, 900, 904, 912, 915, 919,
        923, 925, 927, 928, 10071, 939, 943, 946, 955, 958, 969, 972, 979, 981, 982, 997,
        998, 999, 1002, 1004, 1017, 1020, 1025, 1034, 1054, 1055, 1058, 1059, 1067, 1068, 1079, 1085,
        1089, 1091, 1100, 1102, 1124, 1127, 1129, 1131, 1132, 1136, 1138, 1149, 1150, 1154, 1158, 1161,
        1165, 1167, 1177, 1178, 1189, 1191, 1196, 1218, 1221, 1225, 1226, 1228, 1235, 1240, 1244, 1246,
        1249, 1258, 1260, 10075, 1266, 1268, 1272, 1276, 1277, 1281, 1284, 1288, 1294, 1305, 1310, 1312,
        1313, 1323, 1325, 1337, 1342, 1349, 1354, 1364, 1374, 1378, 1381, 1384, 1388, 1390, 1393, 1395,
        1407, 1412, 1414, 1415, 1423, 1438, 1440, 1441, 1443, 1446, 1447, 1450, 1458, 1464, 1475, 1481,
        1482, 1483, 1487, 1492, 1494, 1496, 1505, 1510, 1514, 1520, 1522, 1524, 1533, 1534, 1537, 1541,
        1551, 1552, 1562, 1568, 1574, 1575, 1581, 1585, 1587, 1591, 1593, 1599, 1603, 10088, 1622, 1632,
        1635, 1638, 1645, 1648, 1664, 1669, 1670, 1673, 1683, 1689, 1710, 1718, 1720, 1721, 1735, 1742,
        1743, 1750, 1753, 1755, 1756, 1762, 1782, 1789, 1791, 1795, 1800, 1801, 1821, 10090, 1830, 1837,
        1842, 1843, 1855, 1861, 1866, 1868, 1869, 1871, 1878, 1880, 1888, 1897, 1898, 1900, 1905, 1906,
        1911, 1916, 1923, 1926, 1938, 1957, 1962, 1963, 1964, 1970, 1974, 1980, 1999, 2008, 2016, 2021,
        2025, 2030, 2040, 2044, 2053, 2055, 2060, 2061, 2064, 2071, 2074, 2077, 2081, 2082, 2085, 2089,
        2096, 2114, 2117, 2120, 2122, 2128, 2131, 2136, 2139, 2144, 2147, 2153, 2160, 2163, 2164, 2165,
        2168, 2181, 2182, 2185, 2187, 2190, 2192, 2194, 2198, 2199, 2202, 2209, 2215, 2223, 2227, 2230,
        2232, 2238, 2246, 2253, 2254, 2256, 2259, 2276, 2278, 2284, 2287, 2296, 2308, 2310, 2312, 2316,
        2317, 2319, 2330, 2331, 2333, 2338, 2345, 2349, 2351, 2355, 2376, 2377, 2385, 2387, 2391, 2401,
        2403, 2410, 2411, 2412, 2419, 2420, 2431, 2438, 2452, 2467, 2478, 2482, 2483, 2496, 2503, 2505,
        2507, 2516, 2520, 2531, 2532, 2533, 2545, 2550, 2551, 2555, 2556, 2563, 10092, 2568, 2570, 2572,
        2577, 2580, 2581, 2585, 2591, 2593, 2606, 2609, 2614, 2623, 2632, 2637, 2638, 2640, 2642, 2643,
        2645, 2646, 2648, 2652, 2673, 10096, 2693, 2695, 2699, 2705, 2714, 2722, 2730, 2732, 2734, 2735,
        2740, 2745, 2746, 2749, 2752, 2759, 2761, 2765, 2769, 2770, 2774, 2775, 2778, 2786, 2793, 2796,
        2797, 2798, 2804, 2805, 2811, 2826, 2829, 2830, 2831, 2836, 2840, 2842, 2845, 2846, 2849, 2850,
        2852, 2855, 2861, 2867, 2869, 2870, 2872, 2875, 2878, 2879, 2880, 2888, 2893, 2897, 2900, 2901,
        2910, 2914, 2915, 2916, 2917, 2921, 2928, 2931, 2932, 2943, 2946, 2950, 10116, 10119, 2956, 2958,
        2960, 2964, 2968, 2970, 2985, 10126, 3009, 3015, 3028, 3034, 3038, 3041, 3044, 3045, 3057, 3058,
        3062, 3063, 10129, 3079, 3088, 3092, 3096, 10148, 3100, 10149, 3112, 3117, 3120, 3121, 3128, 3133,
        3137, 3141, 3145, 3154, 3159, 3160, 3162, 3177, 3183, 3184, 3191, 3196, 3201, 3203, 3206, 3211,
        3212, 3214, 3218, 3222, 10163, 3227, 3236, 3237, 3248, 3250, 3255, 3272, 3279, 3283, 3289, 3291,
        3306, 3321, 3322, 3339, 3349, 3354, 3355, 3362, 3363, 3366, 3371, 3373, 3374, 3376, 3378, 3381,
        3382, 3405, 3411, 3414, 3417, 3435, 3436, 3441, 3443, 3445, 3446, 3451, 3478, 3487, 3500, 3501,
        3507, 3527, 3529, 3532, 3540, 3541, 3544, 3545, 3550, 3551, 3553, 3554, 3563, 3565, 3578, 3581,
        3587, 3592, 3594, 3599, 3606, 3609, 10188, 3613, 3616, 3621, 3629, 3633, 3639, 10190, 3642, 3655,
        3661, 3667, 3669, 3676, 3685, 3696, 3697, 3700, 3701, 3703, 3705, 3715, 10192, 3728, 3732, 3740,
        3744, 3763, 3764, 3775, 3778, 3783, 3785, 3786, 3787, 3799, 3800, 3802, 3806, 3811, 3813, 3819,
        3824, 3829, 3830, 3834, 3836, 3837, 3850, 3852, 3863, 3879, 3886, 3894, 3896, 3902, 3904, 3909,
        3912, 3913, 3919, 3925, 3927, 3936, 3938, 3939, 3945, 3948, 3954, 3955, 3962, 3970, 3983, 3987,
        4006, 4007, 4015, 4016, 4018, 4020, 4025, 10195, 4032, 4035, 4043, 4048, 4050, 4054, 4058, 4061,
        4066, 4070, 4076, 10206, 4084, 4092, 4096, 4100, 4104, 4105, 4107, 4108, 4113, 4114, 4119, 4121,
        4124, 4129, 4130, 4136, 4148, 4161, 4162, 4163, 4166, 4168, 4170, 4172, 4174, 4178, 4180, 4181,
        4182, 4183, 4190, 4193, 4194, 4197, 4204, 4206, 4216, 4218, 4219, 4225, 4227, 4233, 4234, 4236,
        4241, 4244, 4245, 4246, 4251, 4252, 4260, 4261, 4263, 4273, 4275, 4277, 4293, 4297, 4304, 4306,
        4311, 4313, 4315, 4316, 4327, 4331, 4344, 4345, 4355, 4359, 4361, 4368, 4369, 4370, 4371, 4392,
        4397, 4400, 4401, 4402, 4408, 4411, 4426, 4434, 4443, 4446, 4455, 4461, 4462, 4471, 4472, 4473,
        4474, 4475, 4488, 4496, 4503, 4514, 4526, 4529, 4531, 4533, 4536, 4540, 4543, 4546, 4547, 4550,
        4556, 4558, 4560, 4562, 4566, 4568, 4571, 4591, 4595, 4601, 4605, 4608, 4609, 4614, 4621, 4625,
        4629, 10225, 4638, 4643, 4647, 4658, 4659, 4663, 4664, 4673, 4696, 4700, 4701, 4713, 4719, 4730,
        4731, 4738, 4745, 4748, 4757, 4764, 4767, 4768, 4773, 4774, 4782, 4793, 4794, 4799, 4804, 4814,
        10228, 4824, 10231, 4826, 4829, 4836, 4846, 4854, 4861, 4862, 4866, 4875, 4880, 4881, 4882, 4889,
        4891, 10245, 4913, 4917, 4921, 4928, 4930, 4932, 4939, 4950, 4953, 4956, 4957, 4964, 4976, 4982,
        4983, 4987, 4992, 5002, 5010, 5025, 5028, 5038, 5039, 5045, 5072, 5079, 5087, 5091, 5095, 5096,
        5114, 5119, 5149, 5150, 5158, 5167, 5168, 5170, 10250, 5173, 5177, 5182, 5183, 5185, 5191, 5196,
        5197, 5201, 5203, 5207, 5220, 5229, 5237, 5241, 5244, 5247, 5248, 5249, 5251, 5254, 5259, 5268,
        5269, 5272, 5277, 5280, 5290, 5293, 5296, 5303, 10255, 5313, 5314, 5315, 5330, 5337, 5338, 5341,
        5342, 5347, 5359, 5361, 10264, 5371, 5373, 5375, 5378, 5379, 5389, 5394, 5396, 5398, 5399, 5400,
        5401, 5402, 5403, 5404, 10266, 5408, 5414,
    ]

    static func day(_ date: Date, zone: TimeZone = .current) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar.ordinality(of: .day, in: .era, for: date)!
    }

    static func seed(day: Int) -> UInt64 { daily[day % daily.count] }

    var hint: String {
        switch solution {
        case .slide(let slide): return slide.edge < 2 ? "横にズラそう" : "縦にズラそう"
        case .land(let i): return board.items[i] == nil ? "スキルのないマスに置こう" : "スキルに置こう"
        default: return ""
        }
    }
}

struct ChallengeProgress: Codable {
    var cleared = 0
    var lastDay = 0
    var streak = 0
    mutating func record(day: Int?, stage: Int?) {
        if let stage, Comeback.stages.indices.contains(stage) { cleared |= 1 << stage }
        if let day, day > lastDay {
            streak = day == lastDay + 1 ? streak + 1 : 1
            lastDay = day
        }
    }
}

// One clock for the canvas, landing sounds and final impact.
struct FlipTiming {
    let count: Int
    init(_ count: Int) { self.count = max(1,count) }
    private let single = 0.54
    private let contact = 0.79
    private var spread: Double { min(0.45,Double(count-1)*0.075) }
    var duration: Double { single + spread }
    // Preserve the same normalized motion and impact times in either mode.
    func seconds(fast: Bool) -> Double {
        fast ? (count >= 4 ? 0.43 : 0.29) : duration
    }
    private func delay(_ index: Int) -> Double {
        spread * Double(index) / Double(max(1,count-1))
    }
    func progress(_ time: Double, index: Int) -> Double {
        min(1,max(0,(time*duration-delay(index))/single))
    }
    func height(_ u: Double) -> Double {
        guard u > 0 && u < 1 else { return 0 }
        if u < contact {
            let v = u/contact
            return 4*v*(1-v)
        }
        return 0.09*sin(.pi*(u-contact)/(1-contact))
    }
    func rotation(_ u: Double) -> Double {
        let v = min(1,max(0,u/contact))
        return v*v*(3-2*v)
    }
    var contacts: [Double] {
        let taps = min(7,count)
        return (0..<taps).map { n in
            let index = n*(count-1)/max(1,taps-1)
            return (delay(index)+single*contact)/duration
        }
    }
}

extension Item {
    var pairPercent: String {
        let rate = Double(Self.payloadOdds.first { $0.item == self }?.weight ?? 0) / Double(Self.payloadCount)
        let relay = Double(Self.odds.first { $0.item == .relay }!.weight) / Double(Self.ticketCount)
        return String(format:"%.6f",rate * relay * 100)
            .replacingOccurrences(of:"0+$",with:"",options:.regularExpression)
            .replacingOccurrences(of:"\\.$",with:"",options:.regularExpression) + "%"
    }
    var percent: String {
        if isNext { return baseItem.pairPercent }
        let weight = Self.odds.first { $0.item == self }?.weight ?? 0
        return String(format:weight % 10 == 0 ? "%.2f%%" : "%.3f%%", Double(weight)*100/Double(Self.ticketCount))
    }
    // Two compositions per skill. B = black, W = white, . = vacant, * = skill.
    // Resolve the move through the normal engine, without searching on the device.
    var demonstrations: [[Frame]] {
        layouts.compactMap { layout -> [Frame]? in
            let cells = Array(layout)
            guard cells.count == 36, let cell = cells.firstIndex(of:"*") else { return nil }
            // Seed 13 previews a rainbow, so linked skills show only their base effect.
            var board = Board(seed:13)
            board.stones = cells.map { $0 == "B" ? 1 : $0 == "W" ? -1 : 0 }
            board.items = [cell:self]
            let frames = board.resolve(.land(cell),player:1)
            return frames.isEmpty ? nil : frames
        }
    }

    // * is the NEXT variant, T is an existing black stone selected after placement.
    var nextDemonstrations: [[Frame]] {
        guard isPayload else { return [] }
        let (seed,positions) = nextLayouts
        return positions.compactMap { position -> [Frame]? in
            let cells = Array(position)
            guard cells.count == 36, let cell = cells.firstIndex(of:"*"),
                  let target = cells.firstIndex(of:"T") else { return nil }
            var board = Board(seed:seed)
            board.stones = cells.map { $0 == "W" ? -1 : ($0 == "B" || $0 == "T" ? 1 : 0) }
            board.items = [cell:nextVariant]
            if nextTargetsEnemy {
                guard let landed = board.linkedLanding(cell,player:1)?.last?.after else { return nil }
                // Retain the handcrafted composition, now choose the opponent
                // whose legal target results in the strongest illustrative effect.
                return board.nextTargets(at:cell,landed:landed,player:1).compactMap { candidate -> [Frame]? in
                    var copy = board
                    let frames = copy.resolve(.link(cell,candidate),player:1)
                    return frames.isEmpty ? nil : frames
                }.max { ($0.last?.after.scoreGap ?? Int.min) < ($1.last?.after.scoreGap ?? Int.min) }
            }
            let frames = board.resolve(.link(cell,target),player:1)
            return frames.isEmpty ? nil : frames
        }
    }
    private var nextLayouts: (UInt64,[String]) {
        switch self {
        case .twin: return (7, [".B.B...WWWWW...W*WB.T.W.W..WWWW..BB.", "WBW.W*.B.WWWWBW.WBB..T.WWB..WWWBWWWW"])
        case .lift: return (1, ["B.W.WT.W..WBWWW*B..W.WBW....WW.BWWW.", ".*WWWW.WBW.T.WWWWWWBWWWBWW.WWBWWBWBW"])
        case .down: return (33, ["W...TWB....WWB.WW.WWW.WWWWBWB.*.WW..", ".W*WWWB.WWWBWWWWWWWWBWWW.WTBWBBBWBW."])
        case .left: return (8, ["...WW.B...B.WWBWB.W.WB..WWWWWB.TWW.*", "WBWWWWWWWW*BBWBWWBWWBWWBBWBWW.WWTWWB"])
        case .right: return (5, ["BBWW*W.WWWW..WWW..T..B.W.....WW.WBWW", ".BW.BWBWWW..WWW.WWWWWBBBWWWWWW*.T.W."])
        case .steal: return (24, ["WWWW.B.W.B.BWWBTB..W.WB.W.WW.WWWB*.W", "B.BWWTBWWB..BBWBWBWWBWBWWWW.WW.WWB*W"])
        case .allUp: return (414, [".B.BWT..WW.*WB.WW.BW.B.WWW.W..BWWW.W", "W.BBW*WWWBWT..B.WB.WWWWWWBWWWW..B.WW"])
        case .allDown: return (544, [".BWW..BWWWWWWBBWW*W.WWW.TWW..WWBWWBW", "WWW.WW.BWTB.BWWWWBWBWWWBWWW.WWB*W..W"])
        case .allLeft: return (21, ["WTWWWB..BWWW..W...WWBW.WWBWWWBBW.*WB", "WWW.WB.WB.WWW*WWWWWWWWBTBWWBBWW.BWWB"])
        case .allRight: return (78, [".B.W.BWWW..WWWB*WW.WB.WWW.T..WW...WB", "W*WBWBWWBWWBBWBWW.WWWW.T.W.B.W...WWW"])
        case .erase: return (151, ["..WWBWB.BW..BWBB.WW.W.TB.*WWWWBWBWBW", "BTWBWWBBWW.BB.WBBWWWWBWWBWWWW..WWB*W"])
        case .diagonal: return (2, [".W..BB..WWB..W.W.WWTWWB..W.W.WWW*BWB", "BBB.BWW*.WWB.W..WW.T.WW..W.WW.WBW.WW"])
        case .pairX: return (31, [".WBWWWWWWWBWBWW.W.WWWW.*B..T.BBWW.BW", "BWW.T...WWWWWWWWWWWWWB*W.BBBWWW..BBB"])
        case .pairY: return (9, ["W..B.WWWW....WBWWT.*WWW...WB.B...BWW", "W.WB...*WWB.TWWWWW.WWWWBWWWW.WBWWWBB"])
        case .knight: return (6, ["...W.W.......BBT....WW..W..*...WWWW.", ".BB.BWWWWWWW.WWW..*WTB.WW.WW.B..BW.W"])
        case .corners: return (63, [".W....WWWWWWWWWWWWW.BWW*W...W.T.WWW.", "..BWW..B..W.WWB.TWW*BW..WWBWWB.WWWW."])
        case .leap: return (3, ["...*..B.WWW.BW.W.BWT...WBWWWWW..WWW.", "WBW.WWW..WWW...TWW.WWW*BBBW.WWB.WBBW"])
        case .ring: return (583, ["W...WWB.....WB..T..BW.W..W.W*W.WWW..", "WWW.WBW.T.W.W.*WBB.WWBWB.WWWW.WBW.BW"])
        case .cross: return (60, ["..BWWWW..WWW.T.WW*..WWWBWWBWW...BBWB", "BBWWWW.W.WTWWW*BWWBB.WBBWWWW.W.B.WWW"])
        case .saltire: return (247, [".WW.W..WTWW...WW.*..WWW..WWBWWBWBB..", "WWBWWBBWTWWW.WWW.WWWW.W*WBWWWWWW..B."])
        case .row: return (507, ["WW.WB.B..W..WW*BWB.WWWWWW.WW..T....W", "WWW*.WWBWWWWBBBWBWBWBWWWWWWWWB.WTWWW"])
        case .column: return (580, ["..WWWBW.W.WWWWW..W..WW.W.WBW*B.T.W..", "BBWW.WBWW*WWWWWWT..WWWWB.WWWW.WBWWWW"])
        case .rising: return (41, ["WWBWW.WBW..W..WW*WW...WW.WBWWWTW.WB.", "WWBWWWWWBBWWWBWT..WWWWW....W.*WBWWBW"])
        case .falling: return (171, [".B*WWB..WWW.W.WWWW.W..WWW..W.WBWW..T", "WW.WBWWTW.WWWWWWWBWWWWWWB*.W.WWBWWWW"])
        case .border: return (4936, ["W..W..W..WW.W.W*..W.WW...T..WWWWW.W.", "W.TWWWWBWWBW.WW.*.W.WWWWWW.W.WWWBWWB"])
        case .halo: return (2219, [".W..WWWWWW*WWT..W.W.WWBBW.W.BWW.W..B", "WWWWBBWWB.WBWWWWWWWTWWWW.WWWWWWWWWB*"])
        case .blast: return (301, [".WBW..WWW.B.WTWWWBWW..WB.WB*WB..WB.B", "BBWW.*BWBBWWWTWBWWBWBWB.W.WWBBW.WW.W"])
        case .xBlast: return (38, [".B.BB...W*.BW.W...BBWWWWW.WT..W.WBWW", ".WWWB.B.TWW*.WBW.WWW.WWWWWBBWBW..BWW"])
        case .rowBlast: return (95, ["WW...W.BW...WTBWWW.WW.W.WBW..BBB*.W.", "WBBWB*BWWBWBWWWTWW.W...WWWB.BBBW.WWB"])
        case .colBlast: return (225, ["..BWWWBW...W*.B..W.B.BWW...WBTBW.WWW", "WB..WWWWBWWWW.BW.BW.BBBBTWWWWWW.*B.W"])
        case .mirror: return (19, ["...W.W.W.WW...WWWW.W*WBWBB.WB..TWWWW", "BW.BW.WWWWW..B*BWWWBWWBWTWWW.BWWBWW."])
        case .skipX: return (149, ["W..W...W*..WWBW..WW.T.W.....W..WWW..", "BWBBWW.WBWWWWW..*WWBTBWWBWBW.W.WWW.."])
        case .knightBlast: return (409, [".BW.WW.W..W.W..TW*.....WBBW.W..WWB.W", "WWBWWWWBBW..BWTW*WWBBBWWBWWW.WWWBWW."])
        case .heart: return (539, ["W.TWW*..WWW...WWWB..W..WW.BWWW.W.WBW", "BWBB.BWW.WW.TWWWWBWWWWWWWWBWB*BWWW.W"])
        case .fortress: return (32, [".W.WWWW.B.WBWW.*WTWW..W.WBWWWB.WWWWW", ".WWWW.WWWWWWWB.B.WWWW*WBBBTWWWW.WWWW"])
        case .bishop: return (3909, [".W..WW.WW..W*WBTWWW.BWWWWW.WWW..WW.W", "WWBB.WWWBW.WWWTWWW..WW*WWWWBWB.BBBWW"])
        case .rook: return (14035, ["W.W.W.WWW..T.WWWW.W.BWW.W.BW*W..B.WW", "TW.WWWWWBW.W..WW.WWW*WWWWBBWWWW.WWWB"])
        case .nova: return (8021, ["W.WB.WWWW.W...TW..BWWW.*W.W..W..B.WB", "WWW...W.W.WWWWTWWWWW.*.WW.WW.BWWWBWW"])
        case .secret: return (106911, ["W..WW..W.W.B.WWTW.WW...*WW..W.W.WBBB", "WWW.WW.WBWBWWW.W*..TW.W.WWWWBWWWWWWW"])
        default: return (0,[])
        }
    }

    private var layouts: [String] {
        switch self {
        case .twin: return ["WWB...BWWW.BBWW.*.B.....WB..W.WW..WB", "WBWWWWWWWBB.BWBW.BWWWWBWBW.WWWB.*.BB"]
        case .lift: return [".B...WW.WWBBW*WBWWW..W....W.W.B.B...", "..WBWWBBWWWBW.WWWWWWWWW*BWBW.WB.BW.."]
        case .down: return [".WB.*.B..WB..WB.WW.BWW....WWB.WBWW..", "W.WWBW.WWWWBW.WWWWW*B.WWB.WWWBWBWWBB"]
        case .left: return ["...B..WWWW..WBW.B*..WWW..WWB.WB.WBW.", "*BBW.BWWWWWWBWWWWWWBWWBWWWBW....BBW."]
        case .right: return ["B.W...W..BBBW...BWWB.WBBWWWWWWW.*..B", "BWB.W.WWWWWBW.WWWBWBWWWWW*WBWBWBB.W."]
        case .steal: return ["....BB...BW.W..W*W..BW..WW.WB.W.WWBW", ".WBWBBWWWWBBWWWWWW.BBWWW.WBB.*W.B.WW"]
        case .allUp: return ["*..WWW.WWWB...B.W.BWWB...WW..WWB....", ".WBWWBWW.WWBWBW.WWWWW.WW.WB.BWBW*WBW"]
        case .allDown: return ["WW.W.B...WWW.W.W.WWWBWWB......*WWB..", "W..WWWWWBWWBWWW.WB*...WBWBWWWWBBWWBW"]
        case .allLeft: return [".W..W.....B.W.WW....WBWWBW*.B..BWWWB", "B.WBWWBWWBW.W.WWBWWWWBWWBW.B.WW.BW*W"]
        case .allRight: return ["*WB.W..WWW.BWBWB.WWWB..B....WWW....W", "WBWWWWBWBWW.WWW..BW.BWWWBW.WWWW.BWB*"]
        case .erase: return [".BW*W.BW..WB.WBB.....W.B..WWWW...W.B", ".BW.W.B..WWBWBWBBBWBW.WWWB*WWBWWWWBW"]
        case .diagonal: return [".W...W..W.WB.BB.WW.W.WBB.*W.BB.W...W", "W.W..B.W*WWB..WWWBWWWWWW.W.BWWWBWBBW"]
        case .pairX: return ["..B.W.WWWWW.BBW...BWWW...*......WWWW", "BW.B.W.WWWBWW.*..WBWWW.BWWWWWWWBWWBW"]
        case .pairY: return [".W.B..B..WBBBW..W...W*B.WW....WWWWW.", "BWBB.WB.W.WWWWWBBW.W.WBW*WBWWW.WWWBB"]
        case .knight: return ["BW..BBWW.....W..W.W.W*.WW.WWW.W..B.W", "WBB..BWB..W.WWWWWWWWWB*WB.WWWBWWB.W."]
        case .corners: return [".WWWW...W.WWW.WBBWW..W.B.WB.W..W.*B.", "B*B.W.WWWBWWB.WBWBW.BWWWWWWWWW.W.WW."]
        case .leap: return ["BBW.WW.W..B....*...WWBW..BW..WW.BWW.", "WWWBWWWWWBBW.B*W..WWWWWBBW.BW.B.B.WW"]
        case .ring: return ["WW.B..W..WBW.W.*..BB.....W.WWW.WW.BB", "BWWW.WWBW.W.WWWW*WBBWW..W.WWWWWB.WBB"]
        case .cross: return [".B.W..W..WBWBWWWW.W.W*W.B.WWBW.BW...", ".WWWWWB.WBBWWWW..WW*.WBBBWWWBWW.BWBW"]
        case .saltire: return ["WWB....BWWW.WWW..WW*WW......W.B.W..B", "..BBBWWB.WWWBWWWWWWWWW*WBW.WW.WW.WWB"]
        case .row: return ["WWBWBWB.W.W.W..W*...W..WWW..WWB...WB", "BBWWBBBWWWWBWWWWWWWW.W.*WBW.W.W.WWWW"]
        case .column: return ["W..W*.B..WWW..WWW..B.WW.......BWWW.W", "BWWWWWWWBW.*WW..WW.BWBWWWWBWWWWW.BW."]
        case .rising: return ["W.W.B..WBW.WW..WWWBW*..W.W..WW....WB", "WBWWWWWB.W*W.WWWWB.W.WWWW.WWWBWWWBBB"]
        case .falling: return [".W.W...WWWWW.B.WB.W..*W.W.W..B.BWWWW", "W.WWBWWW.W..WBWBWWWWB.WBBBWWWWWW.WW*"]
        case .border: return ["W....W..BBW..BWBB..W.WWWW*.BWW.W..W.", "WWWWBWW..W.WWBWWBWWW.WWWWB..*W.WWWBW"]
        case .halo: return [".BWWBWW.WWW..WWWWW...*W....W..B..B.W", "BWWBW.W.BWBWWWWWWBWBWW.W..BW*WW.WWWW"]
        case .blast: return ["WB...W.WB...BWWB.WWWW.W..W*W....W..B", "BWW.W.W*WWWWWWWBB.B.BBWBBBWWB...WWWB"]
        case .xBlast: return ["...W..W.WW..W*WB..W.BW.WB..W.W.B.B.B", "B.BWWWW.WBBWB.WWWB.BW*BWWBWWWWW.WBW."]
        case .rowBlast: return ["W*WWWWWWB.BB.B.WWB.W.BW.....WWWW.B.B", "BW.BWBWW..BWWWW*WWWBW.BBWW.BW.BWBWWB"]
        case .colBlast: return ["W.WBW*.BBW.W.WW.BW.BBWBW..BWBWW...WW", ".WWWWWWBWWBW.WWB.WBWW.BBWWWW.BB.*WWB"]
        case .mirror: return ["..W.B..*.BWWWWB.WW.W..WW.BWW.B...B..", "WWWBBW.WWWWBBWWBB.WWWWWWWW.WB*.WB.B."]
        case .skipX: return ["WBWBW...WBW..B.BW..BW*.W.WW.W...WWB.", "WW..WW.WWBWWWWB.BWBW*.B.WBWWWWBWWW.B"]
        case .knightBlast: return ["BWBW.WWW.WWBWB*BWWWW..WWWWBBW.B.BW..", "BWBBWBWWWBW..WWBBWB..*.WW.BWWWWBWWWW"]
        case .heart: return ["B.WB...W.WB...W.WW.W..*.BW..W.BW.WWW", "WWWBWBBWWWW.WW.W.BB..WWW.WWWW.*WBWBB"]
        case .fortress: return ["WW*...W.WWWW..BW.WBWWWWW.WW.WW.BWW..", ".WWBB.WWWW.WWWWBWWWBW.WWW*B..WWWWWWW"]
        case .bishop: return ["...W.....B.W..WW..WWB*W..B.WWW.WWWWW", "WWWBBWWWWBWBWWW.WWWB*WBWWW.WBWWW.B.W"]
        case .rook: return ["...*....WWB.WBW.W.WWW.WWBWW..WWW..W.", "W.*WWWWWWWWWBWWW.W.WWBBWW..BBWWBW.WW"]
        case .nova: return [".WWW..W.BB.WW.W.W..W*....WWWW..W.WWW", ".W.WWWWWWWWWWBWWWWWW.*WWWBWWBWWBWWWW"]
        case .gameChanger: return ["WWB...BWWW.BBWW.*.B.....WB..W.WW..WB", ".WB.*.B..WB..WB.WW.BWW....WWB.WBWW.."]
        case .secret: return ["....BWB.WWWWW.*W.....WWWW....WW.WW..", "WWWWW..BWW.WW.W*..WW.WWWWWB.BBWWWWWW"]
        default: return []
        }
    }
}

extension Comeback {
    static func playable(seed: UInt64, known: Set<Item>) -> Comeback? {
        guard let full = build(seed:seed) else { return nil }
        if full.board.items.values.allSatisfy({ known.contains($0) }) { return full }
        if let same = build(seed:seed,plain:true) { return same }
        let gap = full.board.count(-1) - full.board.count(1)
        if stages.contains(seed) {
            let alternatives: [UInt64] = [59,24,2,58,36,100,77,141,47,12,139]
            return build(seed:alternatives[gap-3],plain:true)
        }
        for offset in 0..<64 {
            if let alt = build(seed:20000+seed*64+UInt64(offset),plain:true) { return alt }
        }
        return build(seed:59,plain:true)
    }
}

extension Board {
    // Only used after TurnState has adjudicated the game.
    var endReason: String {
        if count(1) == 0 { return "黒の石が0枚" }
        if count(-1) == 0 { return "白の石が0枚" }
        return stones.contains(0) ? "両者とも打てる手なし" : "盤面がすべて埋まりました"
    }
    var scoreGap: Int { count(1) - count(-1) }
    var resultLine: String {
        let result = scoreGap == 0 ? "引き分け" : scoreGap > 0 ? "黒の勝ち" : "白の勝ち"
        return "\(result)  黒 \(count(1)) − \(count(-1)) 白"
    }
}

extension Moment {
    var replaySummary: String {
        if let comebackCaption { return comebackCaption }
        guard let end = frames.last?.after else { return moveLabel }
        let score = "黒 \(end.count(1))  白 \(end.count(-1))"
        return combo > 0 ? "\(combo) COMBO  ·  " + score : score
    }

    var moveLabel: String {
        let size = frames.first?.before.size ?? 6
        func cell(_ n:Int) -> String { "\(n/size+1)行\(n%size+1)列" }
        let side = player == 1 ? "黒" : "白"
        let move: String
        switch frames.first?.action {
        case .land(let i):
            move = cell(i) + (frames.contains { if case .cast = $0.action { return true }; return false } ? "・NEXT連携" : "に置く")
        case .slide(let slide):
            let axis = slide.edge < 2 ? "行目" : "列目"
            let direction = ["右","左","下","上"][slide.edge]
            move = "\(slide.line+1)\(axis)を\(direction)へ"
        case .cast(let i): move = cell(i) + "で発動"
        default: move = "着手"
        }
        return side + "  " + move
    }
}

extension Stats {
    var played: Int { wins + losses + draws }
    var rateLabel: String {
        guard played > 0 else { return "未対局" }
        return String(format:"勝率 %.1f%%",100 * Double(wins) / Double(played))
    }
}

// Evaluate the complete move, including the placement before a NEXT selection.
struct TurnAccent {
    let headline: String
    let detail: String
    let comeback: Bool

    init?(_ move: Moment) {
        guard let start = move.frames.first?.before, let end = move.frames.last?.after else { return nil }
        let deficit = -move.player * start.scoreGap
        let lead = move.player * end.scoreGap
        let side = move.player == 1 ? "黒" : "白"
        let linked = move.frames.contains { if case .cast = $0.action { return true }; return false }
        let chain = move.combo
        let reversal = deficit > 0 && lead > 0 && (deficit >= 4 || chain >= 2 || linked)
        guard reversal || chain >= 2 else { return nil }
        comeback = reversal
        if reversal {
            headline = side + "が逆転！"
            detail = "\(deficit)枚差から\(lead)枚リード"
        } else {
            headline = "\(chain) COMBO"
            detail = "\(side)の連鎖  黒 \(end.count(1))  白 \(end.count(-1))"
        }
    }
}


// An actual NEXT turn can be shown in two parts without simulating any
// invented positions. The middle board is the same one used for live targeting.
struct GuideNextSelection {
    let landing:[Frame]
    let activation:[Frame]
    let candidates:[Int]
    let selected:Int
}
extension Moment {
    var guideNextSelection:GuideNextSelection? {
        guard let index = frames.firstIndex(where:{ if case .cast = $0.action { return true }; return false }),
              index > 0, let first = frames.first,
              case .land(let cell) = first.action,
              case .cast(let selected) = frames[index].action,
              first.before.items[cell]?.isNext == true else { return nil }
        let candidates = first.before.nextTargets(at:cell,landed:frames[index].before,player:player)
        guard candidates.contains(selected) else { return nil }
        return GuideNextSelection(landing:Array(frames[..<index]),activation:Array(frames[index...]),candidates:candidates,selected:selected)
    }
}

struct RuleGuidePage {
    let title: String
    let explanation: String
    let moments: [Moment]
    var opening: Board { moments.first?.frames.first?.before ?? Board(seed:1) }

    // These are isolated, deterministic demonstrations, not recorded games.
    private static func play(_ initial: Board, _ actions: [Action], spawn: Bool = false) -> [Moment] {
        var board = initial, state = TurnState()
        var moments: [Moment] = []
        for action in actions {
            guard state.accepts(action,on:board) else { break }
            let player = state.player
            let frames = board.resolve(action,player:player,canSpawn:spawn)
            guard !frames.isEmpty else { break }
            _ = state.finish(action,on:board)
            moments.append(Moment(player:player,frames:frames,after:state))
        }
        return moments
    }
    private static func sample(_ frames: [Frame]) -> [Moment] {
        guard let first = frames.first, let end = frames.last?.after else { return [] }
        var state = TurnState()
        _ = state.finish(first.action,on:end)
        return [Moment(player:1,frames:frames,after:state)]
    }

    static let pages: [RuleGuidePage] = {
        let opening = Board(seed:1)
        var directions = Board(seed:1)
        directions.stones = Array(repeating:0,count:36)
        for cell in [16,26,28] { directions.stones[cell] = 1 }
        for cell in [15,20,21] { directions.stones[cell] = -1 }
        var wrap = opening
        wrap.stones[32] = 1
        let slideA = Action.slide(Slide(edge:0,line:2))
        let slideB = Action.slide(Slide(edge:0,line:3))
        let two = play(opening,[slideA,slideB])
        let drop = two.last?.frames.last?.after.moves(1).first
        let limitDemo = drop.map { play(opening,[slideA,slideB,.land($0)]) } ?? two

        // Show an ordinary, non-secret draw with a fixed seed.
        let seed = (1...1000).first { Board(seed:UInt64($0)).nextSkill == .twin } ?? 1
        let spawn = Board(seed:UInt64(seed))
        var chain = opening
        chain.items = [8:.twin,2:.lift,27:.twin,33:.lift]
        var rainbow = opening
        rainbow.stones = Array(repeating:0,count:36)
        rainbow.stones[16] = Board.wild
        rainbow.stones[15] = -1
        rainbow.stones[20] = 1
        rainbow.stones[21] = -1
        var end = opening
        end.stones = Array(repeating:1,count:36)
        end.stones[0] = 0
        end.stones[1] = -1
        let eight = Board(seed:1,size:8)
        return [
            RuleGuidePage(title:"ゴールは石の数",explanation:"黒と白が交互に手を進め、最後に自分の色の石が多い方が勝ち。CPU戦では黒が先手、ふたり対戦では先手の色を選べます。",moments:play(opening,[.land(8)])),
            RuleGuidePage(title:"挟んで裏返す",explanation:"縦・横・斜めで相手の石を挟める空きマスに置きます。一度に複数の方向を挟んで裏返すこともできます。",moments:play(directions,[.land(14)])),
            RuleGuidePage(title:"行をズラす",explanation:"左右にスワイプ、または矢印をタップすると横一列が1マス移動。移動した自分の石を起点に相手を挟むと裏返ります。",moments:play(opening,[slideA])),
            RuleGuidePage(title:"列と盤の端",explanation:"上下にもズラせます。石もスキルも端を越えると反対側へ戻ります。ただし、挟む判定は盤の端で止まります。",moments:play(wrap,[.slide(Slide(edge:2,line:2))])),
            RuleGuidePage(title:"残り2回とロック",explanation:"ズラしは両者合わせて連続2回まで。直前の移動を逆に戻す手は禁止。石を置けば残り2回に回復し、双方とも置けない場合は動かせる列があれば1回追加されます。",moments:limitDemo),
            RuleGuidePage(title:"スキルが出現",explanation:"空きがある列を手動でズラすと、その列の空きからランダムにスキルが出現。右下のNEXTは手番ごとの出現予告。チャーム装備者とCPUでは予告が変わることがあります。",moments:play(spawn,[slideA],spawn:true)),
            RuleGuidePage(title:"スキルを発動",explanation:"合法手としてスキルに石を置くと効果が発動。置けないスキルはタップ、置けるスキルは長押しで説明を確認できます。",moments:sample(Item.twin.demonstrations.first ?? [])),
            RuleGuidePage(title:"つながる連鎖",explanation:"分身や移動などで別のスキルが発動すると連鎖。自動ズラしは残り回数を消費しません。自分の手で発動すれば図鑑で習得になります。",moments:play(chain,[.land(8)])),
            RuleGuidePage(title:"NEXT版を使う",explanation:"金色のN付きカードに置いて反転した後、光る石を1つ選びます。位置に関係するスキルは自分の石、全体移動などは相手の石を選びます。NEXT版の基本出現率は全種類合わせて5％。駒の効果によって増減します。",moments:sample(Item.twin.nextDemonstrations.first ?? []) + sample(Item.allRight.nextDemonstrations.first ?? [])),
            RuleGuidePage(title:"虹駒は特別",explanation:"虹駒は4％で出現。どちらの色でも挟む端に使えますが、裏返し・消去・得点の対象外です。自分の通常石が0枚なら負けです。",moments:play(rainbow,[.land(14)])),
            RuleGuidePage(title:"盤サイズとアシスト",explanation:"新規対局は6×6と8×8。アシストありは置けるマスと矢印を表示し、なしは盤を広げて操作できます。CPU戦で6×6に勝つと8×8が解放されます。",moments:play(eight,[.land(19)])),
            RuleGuidePage(title:"パスと決着",explanation:"置くこともズラすこともできなければ自動パス。盤が埋まる、双方とも動けない、または片方の石が0枚になった時点で決着です。",moments:play(end,[.land(0)]))
        ]
    }()
}

// Stable, numbered missions. Preserve the former twelve reversal seeds first,
// then the pre-screened daily catalog; no date-dependent changing of puzzles.
enum MissionCatalog {
    static let seeds: [UInt64] = {
        var seen = Set<UInt64>()
        return (Comeback.stages + Comeback.daily).filter { seen.insert($0).inserted }
    }()
    static var count: Int { seeds.count }
    static func puzzle(_ index:Int) -> Comeback? {
        guard seeds.indices.contains(index) else { return nil }
        // The fixed catalog uses only ordinary training skills, never rare secrets.
        return Comeback.build(seed:seeds[index])
    }
}

enum MissionCategory: String, CaseIterable, Codable {
    case color, piece, faceColor, facePattern, board, arrow, rainbow, background
    var title: String {
        switch self {
        case .color: return "アクセントカラー"
        case .piece: return "駒の側面"
        case .faceColor: return "表面の色"
        case .facePattern: return "表面の柄"
        case .board: return "盤面"
        case .arrow: return "矢印"
        case .rainbow: return "虹駒"
        case .background: return "背景"
        }
    }
}
struct SkillUnlockRequirement:Equatable {
    enum Metric:String { case appeared, mastered }
    let metric:Metric
    let count:Int
    var label:String { (metric == .appeared ? "出現":"習得") + "\(count)種" }
}
struct MissionReward: Identifiable, Equatable {
    let id: String
    let category: MissionCategory
    let name: String
    let required: Int
    var isSecret: Bool { id.contains(".secret.") }
    func displayName(unlocked:Bool) -> String {
        isSecret && !unlocked ? (category == .background ? "シークレット背景" : "シークレット駒") : name
    }
    static func displayCatalog(_ category:MissionCategory) -> [Self] {
        let group = catalog.filter { $0.category == category }
        return group.filter { !$0.isSecret } + group.filter(\.isSecret)
    }
    static let catalog: [Self] = ([
        Self(id:"color.original",category:.color,name:"朱金",required:0),
        .init(id:"piece.original",category:.piece,name:"版画駒",required:0),
        .init(id:"face.original",category:.faceColor,name:"墨・生成り",required:0),
        .init(id:"facePattern.none",category:.facePattern,name:"無地",required:0),
        .init(id:"board.original",category:.board,name:"木目",required:0),
        .init(id:"arrow.original",category:.arrow,name:"ズラーシ",required:0),
        .init(id:"rainbow.original",category:.rainbow,name:"虹色",required:0),
        .init(id:"color.ice",category:.color,name:"氷青",required:1),
        .init(id:"piece.obsidian",category:.piece,name:"黒曜石",required:2),
        .init(id:"board.forest",category:.board,name:"深緑",required:3),
        .init(id:"arrow.chevron",category:.arrow,name:"シェブロン",required:4),
        .init(id:"face.indigo",category:.faceColor,name:"濃藍・淡藍",required:5),
        .init(id:"rainbow.mono",category:.rainbow,name:"白黒",required:6),
        .init(id:"facePattern.sun",category:.facePattern,name:"日輪",required:7),
        .init(id:"color.sakura",category:.color,name:"桜",required:8),
        .init(id:"face.wine",category:.faceColor,name:"紅・薄紅",required:10),
        .init(id:"piece.ceramic",category:.piece,name:"陶器",required:12),
        .init(id:"facePattern.waves",category:.facePattern,name:"青海波",required:14),
        .init(id:"board.indigo",category:.board,name:"藍",required:16),
        .init(id:"face.jade",category:.faceColor,name:"深緑・白緑",required:18),
        .init(id:"arrow.line",category:.arrow,name:"ライン",required:20),
        .init(id:"facePattern.checker",category:.facePattern,name:"市松",required:24),
        .init(id:"piece.secret.raijin",category:.piece,name:"雷神",required:25),
        .init(id:"color.jade",category:.color,name:"翡翠",required:30),
        .init(id:"piece.secret.fujin",category:.piece,name:"風神",required:35),
        .init(id:"piece.metal",category:.piece,name:"金属",required:40),
        .init(id:"face.gold",category:.faceColor,name:"焦茶・黄金",required:45),
        .init(id:"board.slate",category:.board,name:"石畳",required:50),
        .init(id:"facePattern.swirl",category:.facePattern,name:"風巻",required:55),
        .init(id:"arrow.neon",category:.arrow,name:"ネオン",required:60),
        .init(id:"facePattern.fuji",category:.facePattern,name:"富士紋",required:70),
        .init(id:"piece.secret.ryurin",category:.piece,name:"龍鱗",required:75),
        .init(id:"face.plum",category:.faceColor,name:"紫紺・藤",required:90),
        .init(id:"color.amethyst",category:.color,name:"紫水晶",required:100),
        .init(id:"facePattern.moon",category:.facePattern,name:"月紋",required:110),
        .init(id:"piece.secret.fuji",category:.piece,name:"Fuji",required:125),
        .init(id:"piece.wood",category:.piece,name:"寄木",required:150),
        .init(id:"board.sand",category:.board,name:"砂岩",required:200),
        .init(id:"arrow.diamond",category:.arrow,name:"ダイヤ",required:250),
        .init(id:"piece.secret.gesshoku",category:.piece,name:"月蝕",required:300),
        .init(id:"color.sunset",category:.color,name:"夕映え",required:400),
        .init(id:"piece.crystal",category:.piece,name:"水晶",required:600),
        .init(id:"board.midnight",category:.board,name:"深夜",required:800),
        .init(id:"arrow.triangle",category:.arrow,name:"トライアングル",required:1000),
        .init(id:"background.original",category:.background,name:"墨色",required:0),
        .init(id:"background.inkflow",category:.background,name:"墨流",required:2),
        .init(id:"background.bluewave",category:.background,name:"藍波",required:6),
        .init(id:"background.goldrust",category:.background,name:"錆金",required:11),
        .init(id:"background.bamboo",category:.background,name:"翠竹",required:21),
        .init(id:"background.sakura",category:.background,name:"夜桜",required:31),
        .init(id:"background.steel",category:.background,name:"鉄紋",required:51),
        .init(id:"background.sand",category:.background,name:"砂紋",required:81),
        .init(id:"background.violet",category:.background,name:"紫霞",required:121),
        .init(id:"background.flame",category:.background,name:"紅蓮",required:180),
        .init(id:"background.snow",category:.background,name:"雪夜",required:280),
        .init(id:"background.secret.thunder",category:.background,name:"雷霆",required:500),
        .init(id:"background.secret.fuji",category:.background,name:"富嶽",required:750),
        .init(id:"background.secret.eclipse",category:.background,name:"日蝕",required:1050),
    ] as [Self]).sorted { ($0.required,$0.id) < ($1.required,$1.id) }
    static func unlocked(after count:Int) -> [Self] { catalog.filter { $0.required <= count } }
    private static let skills:[String:SkillUnlockRequirement] = {
        let regular = catalog.filter { $0.required > 0 && !$0.isSecret }
        let secret = catalog.filter(\.isSecret)
        let ordinary = regular.enumerated().map { (i,reward) in
            (reward.id,SkillUnlockRequirement(metric:.appeared,count:1+i*3/2))
        }
        let hidden = secret.enumerated().map { (i,reward) in
            (reward.id,SkillUnlockRequirement(metric:.mastered,count:(i+1)*5))
        }
        return Dictionary(uniqueKeysWithValues:ordinary+hidden)
    }()
    var skillRequirement:SkillUnlockRequirement? { Self.skills[id] }
}

struct MissionAppearance: Codable, Equatable {
    var color = "color.original"
    var piece = "piece.original"
    var faceColor = "face.original"
    var facePattern = "facePattern.none"
    var board = "board.original"
    var arrow = "arrow.original"
    var rainbow = "rainbow.original"
    var monoWild: Bool { rainbow == "rainbow.mono" }
    // Optional to keep old saved appearances decodable.
    private var customBackground:String?
    var background:String { customBackground ?? "background.original" }
    static let standard = Self()
    func value(_ category:MissionCategory) -> String {
        switch category {
        case .color: return color
        case .piece: return piece
        case .faceColor: return faceColor
        case .facePattern: return facePattern
        case .board: return board
        case .arrow: return arrow
        case .rainbow: return rainbow
        case .background: return background
        }
    }
    mutating func apply(_ reward: MissionReward) {
        switch reward.category {
        case .color: color = reward.id
        case .piece: piece = reward.id
        case .faceColor: faceColor = reward.id
        case .facePattern: facePattern = reward.id
        case .board: board = reward.id
        case .arrow: arrow = reward.id
        case .rainbow: rainbow = reward.id
        case .background: customBackground = reward.id == "background.original" ? nil : reward.id
        }
    }
}
enum LocalPlayer: String, CaseIterable, Codable, Identifiable {
    case black, white
    var id:String { rawValue }
    var title:String { self == .black ? "黒" : "白" }
    var color:Int { self == .black ? 1 : -1 }
}
enum LocalLayout: String, CaseIterable, Codable {
    case sideBySide, faceToFace
    var title:String { self == .sideBySide ? "隣で対戦" : "向かい合って対戦" }
}
struct LocalMatchStyle: Codable, Equatable {
    let layout:LocalLayout
    let black:MissionAppearance
    let white:MissionAppearance
    func appearance(for player:Int) -> MissionAppearance { player == 1 ? black : white }
}
// Charms are loadout effects, separate from every cosmetic. A stone charm
// adds an absolute white/black draw percentage; other charms boost a bucket
// relative to its original occurrence rate.
struct CharmReward: Identifiable, Equatable {
    let id:String
    let name:String
    let family:SkillFamily
    let percent:Int
    let required:Int
    let art:Int
    var isSecret:Bool { id.hasPrefix("charm.secret.") }
    var effectLabel:String {
        family == .stone ? "白黒駒出現 +\(percent)pt" : SkillBonus(family:family,percent:percent).label
    }
    func displayName(unlocked:Bool) -> String { isSecret && !unlocked ? "シークレットチャーム" : name }
    static let catalog:[Self] = [
        .init(id:"charm.leaf",name:"若葉紋",family:.growth,percent:8,required:1,art:0),
        .init(id:"charm.windmill",name:"風車",family:.shift,percent:8,required:3,art:1),
        .init(id:"charm.vermilion",name:"朱印",family:.claim,percent:10,required:5,art:2),
        .init(id:"charm.obsidian",name:"黒曜の欠片",family:.removal,percent:12,required:8,art:3),
        .init(id:"charm.relay",name:"連札",family:.next,percent:15,required:10,art:4),
        .init(id:"charm.rainbow",name:"彩珠",family:.rainbow,percent:15,required:12,art:5),
        .init(id:"charm.wind",name:"風切",family:.sweep,percent:20,required:15,art:6),
        .init(id:"charm.star",name:"星砂",family:.rare,percent:30,required:18,art:7),
        .init(id:"charm.bell",name:"白黒鈴",family:.stone,percent:3,required:22,art:8),
        .init(id:"charm.clone",name:"分身札",family:.growth,percent:14,required:30,art:9),
        .init(id:"charm.cord",name:"風雷の紐",family:.shift,percent:14,required:38,art:10),
        .init(id:"charm.blade",name:"墨刃",family:.removal,percent:25,required:48,art:11),
        .init(id:"charm.seal",name:"印籠",family:.claim,percent:25,required:60,art:12),
        .init(id:"charm.gate",name:"双門",family:.next,percent:30,required:72,art:13),
        .init(id:"charm.spiral",name:"渦紋",family:.sweep,percent:35,required:90,art:14),
        .init(id:"charm.bead",name:"玉響",family:.rainbow,percent:35,required:110,art:15),
        .init(id:"charm.plover",name:"千鳥",family:.rare,percent:60,required:140,art:16),
        .init(id:"charm.twin",name:"双珠",family:.stone,percent:6,required:170,art:17),
        .init(id:"charm.dragon",name:"龍紋",family:.growth,percent:18,required:210,art:18),
        .init(id:"charm.square",name:"方陣",family:.shift,percent:18,required:260,art:19),
        .init(id:"charm.secret.thunder",name:"天雷",family:.claim,percent:40,required:350,art:20),
        .init(id:"charm.secret.wind",name:"神風",family:.sweep,percent:70,required:450,art:21),
        .init(id:"charm.secret.dragon",name:"龍王",family:.next,percent:60,required:550,art:22),
        .init(id:"charm.secret.star",name:"星喰",family:.rare,percent:120,required:700,art:23),
        .init(id:"charm.secret.moon",name:"月の双生",family:.stone,percent:10,required:900,art:24),
    ]
    static func odds(_ charms:[Self]) -> SkillOdds {
        let unique = charms.reduce(into:[Self]()) { list,charm in
            if catalog.contains(charm), !list.contains(charm), list.count < 3 { list.append(charm) }
        }
        return SkillOdds(unique.filter { $0.family != .stone }.map { SkillBonus(family:$0.family,percent:$0.percent) },
                         stoneDrops:unique.filter { $0.family == .stone }.reduce(0) { $0 + $1.percent })
    }
}

struct MissionUnlock: Identifiable {
    let id:String
    let name:String
    let hiddenName:String
    let category:String
    let required:Int
    func displayName(unlocked:Bool) -> String { unlocked ? name:hiddenName }
    static let catalog:[Self] = {
        let appearance = MissionReward.catalog.filter { $0.required > 0 }.map {
            Self(id:$0.id,name:$0.name,hiddenName:$0.displayName(unlocked:false),category:$0.category.title,required:$0.required)
        }
        let charms = CharmReward.catalog.map {
            Self(id:$0.id,name:$0.name,hiddenName:$0.displayName(unlocked:false),category:"チャーム",required:$0.required)
        }
        return (appearance+charms).sorted { ($0.required,$0.id) < ($1.required,$1.id) }
    }()
}

struct MissionProgress: Codable, Equatable {
    private(set) var clearedCount = 0
    private var selected: [String:String] = [:]
    private var localSelected: [String:[String:String]]?
    private var equippedCharmIDs:[String]?
    // Monotonic unique-skill milestones: previously earned cosmetics never disappear.
    private var highestAppeared:Int?
    private var highestMastered:Int?
    var appearedForRewards:Int { highestAppeared ?? 0 }
    var masteredForRewards:Int { highestMastered ?? 0 }
    var count: Int { min(MissionCatalog.count,max(0,clearedCount)) }
    var nextIndex: Int? { count < MissionCatalog.count ? count : nil }
    func isCleared(_ index:Int) -> Bool { index >= 0 && index < count }
    func canPlay(_ index:Int) -> Bool { MissionCatalog.seeds.indices.contains(index) && index <= count }
    @discardableResult
    mutating func recordClear(_ index:Int) -> [MissionReward] {
        guard index == nextIndex else { return [] }
        let before = Set(MissionReward.catalog.filter { isUnlocked($0) }.map(\.id))
        clearedCount = count + 1
        return MissionReward.catalog.filter { isUnlocked($0) && !before.contains($0.id) }
    }
    func isUnlocked(_ reward:MissionReward) -> Bool {
        guard MissionReward.catalog.contains(reward) else { return false }
        if count >= reward.required { return true }
        guard let target = reward.skillRequirement else { return false }
        return (target.metric == .mastered ? masteredForRewards : appearedForRewards) >= target.count
    }
    @discardableResult mutating func recordSkillProgress(appeared:Int,mastered:Int) -> [MissionReward] {
        let before = Set(MissionReward.catalog.filter { isUnlocked($0) }.map(\.id))
        highestAppeared = max(appearedForRewards,min(100,max(0,appeared)))
        highestMastered = max(masteredForRewards,min(100,max(0,mastered)))
        return MissionReward.catalog.filter { isUnlocked($0) && !before.contains($0.id) }
    }
    func isUnlocked(_ unlock:MissionUnlock) -> Bool {
        if let reward = MissionReward.catalog.first(where:{$0.id==unlock.id}) { return isUnlocked(reward) }
        if let charm = CharmReward.catalog.first(where:{$0.id==unlock.id}) { return isUnlocked(charm) }
        return false
    }
    @discardableResult
    mutating func select(_ reward:MissionReward,for side:LocalPlayer? = nil) -> Bool {
        guard isUnlocked(reward) else { return false }
        if let side {
            var all = localSelected ?? [:]
            var choices = all[side.rawValue] ?? [:]
            choices[reward.category.rawValue] = reward.id
            all[side.rawValue] = choices
            localSelected = all
        } else { selected[reward.category.rawValue] = reward.id }
        return true
    }
    var equippedCharms:[CharmReward] {
        var result = [CharmReward]()
        for id in equippedCharmIDs ?? [] {
            if let charm = CharmReward.catalog.first(where:{$0.id==id}), isUnlocked(charm),
               !result.contains(charm), result.count < 3 { result.append(charm) }
        }
        return result
    }
    var charmOdds:SkillOdds { CharmReward.odds(equippedCharms) }
    func isUnlocked(_ charm:CharmReward) -> Bool { CharmReward.catalog.contains(charm) && count >= charm.required }
    @discardableResult mutating func toggleCharm(_ charm:CharmReward) -> Bool {
        guard isUnlocked(charm) else { return false }
        var chosen = equippedCharms
        if let index = chosen.firstIndex(of:charm) { chosen.remove(at:index) }
        else {
            guard chosen.count < 3 else { return false }
            chosen.append(charm)
        }
        equippedCharmIDs = chosen.map(\.id)
        return true
    }
    var appearance: MissionAppearance { appearance(for:nil) }
    func appearance(for side:LocalPlayer?) -> MissionAppearance {
        let choices = side.map { localSelected?[$0.rawValue] ?? [:] } ?? selected
        var result = MissionAppearance.standard
        for reward in MissionReward.catalog where isUnlocked(reward) && choices[reward.category.rawValue] == reward.id {
            result.apply(reward)
        }
        return result
    }
    // Prior numbered clear flags migrate only as a contiguous prefix;
    // date streaks do not count toward sequential mission completion.
    static func load(_ data:Data, legacy:Data = Data()) -> Self {
        if let saved = try? JSONDecoder().decode(Self.self,from:data) { return saved }
        var result = Self()
        if let old = try? JSONDecoder().decode(ChallengeProgress.self,from:legacy) {
            for index in Comeback.stages.indices {
                guard old.cleared & (1 << index) != 0 else { break }
                result.clearedCount += 1
            }
        }
        return result
    }
}

// Mini arcade games have independent boards, scores and random streams.
// They never mutate the main match, mission or skill archive.
struct ArcadeTile: Equatable, Identifiable {
    let id: Int
    let kind: Int
}
enum ArcadeGrid {
    static let size = 6
    static let count = size * size
    static func rotate(_ tiles: inout [ArcadeTile?], by slide: Slide) {
        guard tiles.count == count, (0..<4).contains(slide.edge), (0..<size).contains(slide.line) else { return }
        let line = slide.cells(size:size)
        let old = tiles
        for (n,cell) in line.enumerated() { tiles[cell] = old[line[(n+size-1)%size]] }
    }
    // Both axes are checked before removing anything. Runs never wrap.
    static func matches(_ tiles:[ArcadeTile?]) -> Set<Int> {
        guard tiles.count == count else { return [] }
        var result = Set<Int>()
        for edge in [0,2] {
            for axis in 0..<size {
                let cells = Slide(edge:edge,line:axis).cells(size:size)
                var run = [Int]()
                var kind: Int?
                for cell in cells {
                    let current = tiles[cell]?.kind
                    if current == nil || current != kind {
                        if run.count >= 3 { result.formUnion(run) }
                        run = []
                    }
                    if current != nil { run.append(cell) }
                    kind = current
                }
                if run.count >= 3 { result.formUnion(run) }
            }
        }
        return result
    }
}

struct SwipeSurvival {
    private var rng: DrawStream
    private var nextID = 0
    private(set) var tiles = Array<ArcadeTile?>(repeating:nil,count:ArcadeGrid.count)
    private(set) var score = 0
    private(set) var cleared = 0
    private(set) var lastCleared = Set<Int>()
    private(set) var nextKind = 0
    private(set) var nextCell: Int?
    private(set) var over = false
    // Start approachable; widen the palette as the player survives.
    static func kinds(at score:Int) -> Int {
        switch score {
        case ..<8: return 3
        case ..<20: return 4
        case ..<40: return 5
        case ..<70: return 6
        case ..<120: return 7
        default: return 8
        }
    }
    var kindCount: Int { Self.kinds(at:score) }
    init(seed: UInt64 = .random(in:1...UInt64.max)) {
        rng = DrawStream(value:seed)
        for (i,cell) in [5,14,21,30].enumerated() {
            tiles[cell] = ArcadeTile(id:nextID,kind:i%3)
            nextID += 1
        }
        prepareNext()
    }
    private mutating func prepareNext() {
        let empty = tiles.indices.filter { tiles[$0] == nil }
        guard !empty.isEmpty else { over = true; nextCell = nil; return }
        nextKind = Int(rng.next() % UInt64(kindCount))
        nextCell = empty[Int(rng.next() % UInt64(empty.count))]
    }
    @discardableResult
    mutating func swipe(_ slide:Slide) -> Bool {
        guard !over,(0..<4).contains(slide.edge),(0..<ArcadeGrid.size).contains(slide.line),
              let requested = nextCell else { return false }
        ArcadeGrid.rotate(&tiles,by:slide)
        let empty = tiles.indices.filter { tiles[$0] == nil }
        guard !empty.isEmpty else { over = true; return false }
        // The announced cell is used unless a shifted tile occupies it.
        // In that case choose the closest empty cell with a stable tie-break.
        func distance(_ cell:Int) -> Int {
            abs(cell%6-requested%6)+abs(cell/6-requested/6)
        }
        guard let cell = empty.min(by:{ (distance($0),$0) < (distance($1),$1) }) else { return false }
        tiles[cell] = ArcadeTile(id:nextID,kind:nextKind)
        nextID += 1
        score += 1
        lastCleared = ArcadeGrid.matches(tiles)
        cleared += lastCleared.count
        for cell in lastCleared { tiles[cell] = nil }
        prepareNext()
        return true
    }
}

struct TapRush {
    private var rng: DrawStream
    private var nextID = 0
    private(set) var tiles = Array<ArcadeTile?>(repeating:nil,count:ArcadeGrid.count)
    private(set) var target = 14
    private(set) var score = 0
    private(set) var remaining = 2.5
    private(set) var over = false
    private(set) var failure: String?
    private var shiftTimer = 0.95
    var window: Double { max(0.85,2.5 - Double(score)*0.045) }
    var interval: Double { max(0.32,0.95 - Double(score)*0.018) }
    init(seed: UInt64 = .random(in:1...UInt64.max)) {
        rng = DrawStream(value:seed)
        for cell in [5,10,14,21,30] {
            let kind = Int(rng.next()%4)
            tiles[cell] = ArcadeTile(id:nextID,kind:kind)
            nextID += 1
        }
    }
    private mutating func shift() {
        guard let id = tiles[target]?.id else { return }
        let edge = Int(rng.next()%4)
        let line = edge < 2 ? target/6 : target%6
        ArcadeGrid.rotate(&tiles,by:Slide(edge:edge,line:line))
        if let moved = tiles.firstIndex(where:{$0?.id == id}) { target = moved }
    }
    mutating func advance(_ elapsed:Double) {
        guard !over,elapsed.isFinite,elapsed >= 0 else { return }
        remaining = max(0,remaining-elapsed)
        if remaining == 0 { over = true; failure = "時間切れ"; return }
        shiftTimer -= elapsed
        while shiftTimer <= 0 {
            shift()
            shiftTimer += interval
        }
    }
    @discardableResult
    mutating func hit(_ index:Int) -> Bool {
        guard !over else { return false }
        guard index == target else { over = true; failure = "ミスタップ"; return false }
        score += 1
        let empty = tiles.indices.filter { tiles[$0] == nil }
        if let cell = empty.isEmpty ? nil : empty[Int(rng.next()%UInt64(empty.count))] {
            let kind = Int(rng.next()%4)
            tiles[cell] = ArcadeTile(id:nextID,kind:kind)
            nextID += 1
        }
        let alternatives = tiles.indices.filter { $0 != target && tiles[$0] != nil }
        if !alternatives.isEmpty { target = alternatives[Int(rng.next()%UInt64(alternatives.count))] }
        remaining = window
        shiftTimer = interval
        return true
    }
}
