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

    private func easyMove(on board:Board, choices:[Action], useSkills:Bool) -> Action? {
        // A targeted NEXT is also a placement. Skills that shift a line
        // automatically are not voluntary slides.
        let placements = choices.filter {
            if case .slide = $0 { return false }
            return true
        }
        let slides = choices.filter {
            if case .slide = $0 { return true }
            return false
        }
        let secondHalf = board.stones.filter { $0 != 0 }.count * 2 >= board.stones.count

        func score(_ action:Action) -> Int {
            var next = board.searchCopy(), future = self
            _ = next.resolve(action,player:player,canSpawn:useSkills,search:true)
            _ = future.finish(action,on:next)
            // Guard against an immediate wipeout while the CPU has few stones.
            // Only inspect the public board, never a future draw.
            if !future.finished, future.player != player, next.count(player) <= 4 {
                let replies = useSkills ? future.matchActions(on:next) : future.actions(on:next)
                for reply in replies {
                    var response = next
                    _ = response.resolve(reply,player:future.player,canSpawn:false,search:true)
                    if !response.stones.contains(player) { return -9000 }
                }
            }
            return next.value(for:player,terminal:future.finished,mobility:false)
        }

        // With no placement the rules still require a shift, even early on.
        var candidates = Array((placements.isEmpty ? slides : placements).shuffled().prefix(3))
        if secondHalf && !placements.isEmpty && Int.random(in:0..<5) == 0 {
            candidates += slides.shuffled().prefix(2)
        }
        return candidates.map { ($0,score($0)) }.max { $0.1 < $1.1 }?.0
    }

    func computer(on board: Board, level: Level = .normal, useSkills: Bool = false) -> Action? {
        let choices = useSkills ? matchActions(on:board) : actions(on:board)
        if level == .easy { return easyMove(on:board,choices:choices,useSkills:useSkills) }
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

// Mini-games own their position, but use the same legal moves, CPU, skill
// resolution, passes and terminal conditions as a standard 6x6 match.
struct MiniMatch {
    enum Mode:String,CaseIterable {
        case auto, shift, rhythm, survival, tap
        var solo:Bool { self != .survival && self != .tap }
        var title:String {
            switch self {
            case .auto: return "オートズラし"
            case .shift: return "ズラし無限"
            case .rhythm: return "交互ズラし"
            case .survival: return "ズラしサバイバル"
            case .tap: return "ズラしタップ"
            }
        }
        var rule:String {
            switch self {
            case .auto: return "タップで黒を置くと、自動で列がズレる"
            case .shift: return "ズラしだけ。黒は自動でスキルを優先して置く"
            case .rhythm: return "黒を置く → ズラす、を交互に繰り返す"
            case .survival: return "石を置けるのは3回。ズラした回数が得点"
            case .tap: return "毎手5秒。石を置いた回数が得点。ズラし禁止"
            }
        }
    }
    private(set) var energy = 16
    private(set) var steps = 0
    private(set) var combo = 0
    private(set) var round = 1
    private var previous:Slide?
    var cost:Int { min(4,1+steps/12) }
    var shifting:Bool { mode == .shift || (mode == .rhythm && steps%2 == 1) }

    private mutating func soloMove(_ action:Action) -> Moment? {
        switch action {
        case .slide(let slide):
            guard slides.contains(slide) else { return nil }
            previous = slide
        case .land(let i):
            guard moves.contains(i), board.linkedLanding(i,player:1) == nil else { return nil }
        case .link(let i,_):
            guard moves.contains(i), turn.accepts(action,on:board) else { return nil }
        default: return nil
        }
        var frames = board.resolve(action,player:1)
        if mode == .auto {
            let options = board.movableSlides(excludingInverseOf:previous)
            if !options.isEmpty {
                let slide = options[Int(board.rng.value % UInt64(options.count))]
                previous = slide
                frames += board.resolve(.slide(slide),player:1)
            }
        }
        // A solo shift also deals a white stone. Prefer a position that
        // creates a legal black placement, so the next tap has a target.
        if previous != nil && (shifting || mode == .auto) {
            let empty = board.stones.indices.filter { board.token(at:$0) == nil && board.stones[$0] == 0 }
            let useful = empty.filter { cell in
                var copy = board
                copy.stones[cell] = -1
                return !copy.moves(1).isEmpty
            }
            let pool = useful.isEmpty ? empty : useful
            if !pool.isEmpty {
                let before = board
                let cell = pool[Int(board.rng.value % UInt64(pool.count))]
                board.stones[cell] = -1
                frames.append(Frame(before:before,after:board,action:.spawn(cell),targets:[]))
            }
        }
        if mode == .shift {
            let cells = board.moves(1)
            if let cell = cells.first(where:{ board.items[$0] != nil }) ?? cells.first {
                var move = Action.land(cell)
                if let end = board.linkedLanding(cell,player:1)?.last?.after,
                   let target = board.nextTargets(at:cell,landed:end,player:1).first {
                    move = .link(cell,target)
                }
                frames += board.resolve(move,player:1)
            }
        }
        var flips = 0
        for frame in frames {
            if case .flip(let cells) = frame.action { flips += cells.count }
        }
        combo = flips == 0 ? 0 : min(8,combo+1)
        score += flips*10*combo
        energy = min(20,max(0,energy-cost+2*flips))
        steps += 1
        if energy > 0 && (!board.hasBothColors || !board.stones.contains(0) || (moves.isEmpty && slides.isEmpty)) {
            round += 1
            board = Board(seed:board.rng.next())
            previous = nil
        }
        return Moment(player:1,frames:frames,after:turn)
    }

    let mode:Mode
    private(set) var board:Board
    private(set) var turn = TurnState()
    private(set) var placements = 3
    private(set) var score = 0
    static let window = 5.0
    private(set) var remaining = window

    init(_ mode:Mode, seed:UInt64 = .random(in:1...UInt64.max)) {
        self.mode = mode
        board = Board(seed:seed)
    }

    var moves:[Int] {
        if mode.solo { return !shifting && energy > 0 ? board.moves(1) : [] }
        guard !turn.finished, remaining > 0, turn.player == 1,
              mode == .tap || placements > 0 else { return [] }
        return board.moves(1)
    }
    var slides:[Slide] {
        if mode.solo { return shifting && energy > 0 ? board.movableSlides(excludingInverseOf:previous) : [] }
        return mode == .survival && turn.player == 1 ? turn.slides(on:board) : []
    }
    var over:Bool {
        if mode.solo { return energy <= 0 }
        return turn.finished || remaining <= 0 || (turn.player == 1 && moves.isEmpty && slides.isEmpty)
    }
    mutating func advance(_ seconds:Double) {
        guard mode == .tap, turn.player == 1, !turn.finished else { return }
        remaining = max(0,remaining - max(0,seconds))
    }
    mutating func play(_ action:Action) -> Moment? {
        guard !over else { return nil }
        if mode.solo { return soloMove(action) }
        let human = turn.player == 1
        if human {
            switch action {
            case .slide(let slide): guard slides.contains(slide) else { return nil }
            case .land(let cell), .link(let cell,_): guard moves.contains(cell) else { return nil }
            default: return nil
            }
        }
        guard turn.matchActions(on:board).contains(action),
              let move = turn.preview(action,on:board), let end = move.frames.last?.after else { return nil }
        if human {
            if mode == .tap {
                score += 1
                remaining = Self.window
            } else if case .slide = action {
                score += 1
            } else {
                placements -= 1
            }
        }
        board = end
        turn = move.after
        return move
    }
}

enum GameLanguage: String, CaseIterable, Codable {
    case ja, en, zh = "zh-Hans", ko, fr, es, de
    static let storageKey = "zurashi.language"
    static var systemDefault: Self {
        let first = Locale.preferredLanguages.first ?? "en"
        return allCases.first { first.lowercased().hasPrefix($0 == .zh ? "zh" : $0.rawValue) } ?? .en
    }
    static var current: Self {
        UserDefaults.standard.string(forKey:storageKey).flatMap(Self.init(rawValue:)) ?? systemDefault
    }
    var locale: Locale { Locale(identifier:rawValue) }
    var nativeName: String {
        switch self {
        case .ja: return "日本語"
        case .en: return "English"
        case .zh: return "简体中文"
        case .ko: return "한국어"
        case .fr: return "Français"
        case .es: return "Español"
        case .de: return "Deutsch"
        }
    }
    var column: Int { Self.allCases.firstIndex(of:self) ?? 0 }
}

/// Display-only localization; raw values, save keys and game logic remain unchanged.
enum GameText {
    private struct Template {
        let regex: NSRegularExpression
        let captureKeys: [String]
        let values: [String]
    }
    private static let rows: [[String]] = catalogue.split(separator:"\n").map {
        $0.split(separator:"|",omittingEmptySubsequences:false).map(String.init)
    }.filter { $0.count == 7 }
    private static let exact = Dictionary(uniqueKeysWithValues: rows.filter { !$0[0].contains("{0}") }.map { ($0[0],$0) })
    private static let templates: [Template] = rows.filter { $0[0].contains("{0}") }
        .sorted { $0[0].count > $1[0].count }.compactMap { row in
            let source = row[0]
            let pattern = try! NSRegularExpression(pattern: "\\{[0-9]+\\}")
            var previous = source.startIndex
            var parts = "^"
            var keys = [String]()
            for match in pattern.matches(in:source,range:NSRange(source.startIndex...,in:source)) {
                guard let range = Range(match.range,in:source) else { continue }
                parts += NSRegularExpression.escapedPattern(for:String(source[previous..<range.lowerBound]))
                parts += "(.+?)"
                keys.append(String(source[range]))
                previous = range.upperBound
            }
            parts += NSRegularExpression.escapedPattern(for:String(source[previous...])) + "$"
            guard let regex = try? NSRegularExpression(pattern:parts,options:[.dotMatchesLineSeparators]) else { return nil }
            return Template(regex:regex,captureKeys:keys,values:row)
        }
    static var supportedEntryCount: Int { rows.count }
    static func text(_ source: String, language: GameLanguage = .current) -> String {
        translate(source,language:language,depth:0)
    }
    private static func translate(_ source: String, language: GameLanguage, depth: Int) -> String {
        guard language != .ja, !source.isEmpty, depth < 5, source.unicodeScalars.contains(where:{ (0x3000...0x30FF).contains(Int($0.value)) || (0x3400...0x9FFF).contains(Int($0.value)) || (0xFF00...0xFFEF).contains(Int($0.value)) }) else { return source }
        let column = language.column
        if let values = exact[source] { return values[column] }
        if source.hasSuffix(" NEXT") {
            return translate(String(source.dropLast(5)),language:language,depth:depth+1) + " NEXT"
        }
        if source.hasPrefix("CPU・") {
            return "CPU · " + translate(String(source.dropFirst(4)),language:language,depth:depth+1)
        }
        for entry in templates {
            guard let match = entry.regex.firstMatch(in:source,range:NSRange(source.startIndex...,in:source)) else { continue }
            var translated = entry.values[column]
            for (index,key) in entry.captureKeys.enumerated() {
                guard let range = Range(match.range(at:index+1),in:source) else { continue }
                let value = translate(String(source[range]),language:language,depth:depth+1)
                translated = translated.replacingOccurrences(of:key,with:value)
            }
            return translated
        }
        // A few display-only labels are assembled from already catalogued terms.
        for separator in ["\n","・","  /  ","   /   ","  "] where source.contains(separator) {
            let components = source.components(separatedBy:separator)
            let translated = components.map { translate($0,language:language,depth:depth+1) }
            if components != translated { return translated.joined(separator:separator == "・" ? " · " : separator) }
        }
        return source
    }
    private static let catalogue = #"""
言語|Language|语言|언어|Langue|Idioma|Sprache
設定|Settings|设置|설정|Paramètres|Ajustes|Einstellungen
スタート|Start|开始|시작|Jouer|Empezar|Start
つづきから|Continue|继续|계속하기|Continuer|Continuar|Fortsetzen
タイトルへ|Home|返回首页|타이틀로|Accueil|Inicio|Startseite
タイトルに戻る|Back to home|返回首页|타이틀로 돌아가기|Retour à l’accueil|Volver al inicio|Zur Startseite
閉じる|Close|关闭|닫기|Fermer|Cerrar|Schließen
戻る|Back|返回|뒤로|Retour|Atrás|Zurück
キャンセル|Cancel|取消|취소|Annuler|Cancelar|Abbrechen
遊び方|How to play|玩法|플레이 방법|Comment jouer|Cómo jugar|Spielanleitung
ミッション|Missions|任务|미션|Missions|Misiones|Missionen
ミニゲーム|Mini-games|小游戏|미니게임|Mini-jeux|Minijuegos|Minispiele
スキル一覧|Skills|技能列表|스킬 목록|Compétences|Habilidades|Fähigkeiten
タップ / 左右スワイプ|Tap / Swipe left or right|点击 / 左右滑动|탭 / 좌우 스와이프|Toucher / Balayer|Toca / Desliza|Tippen / Wischen
CPU対戦|Vs CPU|人机对战|CPU 대전|Contre IA|Contra CPU|Gegen CPU
ふたり対戦|Two players|双人对战|2인 대전|Deux joueurs|Dos jugadores|Zwei Spieler
CPU vs CPU 観戦|Watch CPU vs CPU|观看电脑对战|CPU 대전 관전|Observer deux IA|Ver CPU vs CPU|CPU-Duell ansehen
CPU観戦|Watch CPU|观看电脑|CPU 관전|Observer l’IA|Ver CPU|CPU zuschauen
ふたり|Two players|双人|2인|Deux joueurs|Dos jugadores|Zwei Spieler
遊び方・ミッション・戦績|Guide · Missions · Stats|玩法 · 任务 · 战绩|방법 · 미션 · 전적|Guide · Missions · Stats|Guía · Misiones · Datos|Anleitung · Missionen · Statistik
盤面|Board|棋盘|보드|Plateau|Tablero|Spielfeld
CPU戦で6×6に勝つと8×8解放|Win on 6×6 vs CPU to unlock 8×8|在人机6×6获胜后解锁8×8|CPU 6×6 승리로 8×8 해금|Gagnez en 6×6 contre l’IA pour débloquer 8×8|Gana en 6×6 contra CPU para desbloquear 8×8|Gewinne 6×6 gegen CPU für 8×8
シークレット・クラシック|Secret Classic|隐藏经典|시크릿 클래식|Classique secret|Clásico secreto|Geheimer Klassiker
クラシックのルール|Classic rules|经典规则|클래식 규칙|Règles classiques|Reglas clásicas|Klassische Regeln
ズラしあり|With shifts|允许移动|밀기 있음|Avec décalage|Con desplazamientos|Mit Verschieben
ズラしなし|No shifts|不移动|밀기 없음|Sans décalage|Sin desplazamientos|Ohne Verschieben
8×8・スキルなし・列の移動あり|8×8 · No skills · Shifts enabled|8×8 · 无技能 · 可移动行列|8×8 · 스킬 없음 · 밀기 가능|8×8 · Sans compétences · Avec décalage|8×8 · Sin habilidades · Con desplazamiento|8×8 · Keine Fähigkeiten · Verschieben
8×8・スキルなし・石を置くだけ|8×8 · No skills · Place pieces only|8×8 · 无技能 · 仅落子|8×8 · 스킬 없음 · 돌 놓기만|8×8 · Sans compétences · Pose seule|8×8 · Sin habilidades · Solo colocar|8×8 · Keine Fähigkeiten · Nur setzen
アシスト|Assist|辅助|어시스트|Assistance|Ayuda|Assistenz
アシストあり|Assist on|开启辅助|어시스트 켜기|Assistance active|Ayuda activada|Assistenz an
アシストなし|Assist off|关闭辅助|어시스트 끄기|Assistance inactive|Ayuda desactivada|Assistenz aus
置けるマスを表示|Show legal squares|显示可落子位置|놓을 수 있는 칸 표시|Afficher les cases valides|Mostrar casillas válidas|Gültige Felder zeigen
矢印と置けるマスを表示|Show arrows and legal squares|显示箭头和可落子位置|화살표와 놓을 칸 표시|Afficher flèches et cases valides|Mostrar flechas y casillas válidas|Pfeile und gültige Felder zeigen
盤面を広げて操作|Use a larger board|扩大棋盘操作|넓은 보드로 플레이|Agrandir le plateau|Ampliar el tablero|Größeres Spielfeld
先手の色|First player|先手颜色|선공 색상|Premier joueur|Primer jugador|Startfarbe
あなたの色|Your color|你的颜色|내 색상|Votre couleur|Tu color|Deine Farbe
黒から|Black first|黑方先手|흑 선공|Noir commence|Negras primero|Schwarz beginnt
白から|White first|白方先手|백 선공|Blanc commence|Blancas primero|Weiß beginnt
白・後手|White · Second|白方 · 后手|백 · 후공|Blanc · Second|Blancas · Segundo|Weiß · Zweiter
黒・先手|Black · First|黑方 · 先手|흑 · 선공|Noir · Premier|Negras · Primero|Schwarz · Erster
CPUの強さ|CPU difficulty|电脑难度|CPU 난이도|Difficulté IA|Dificultad CPU|CPU-Stärke
やさしい|Easy|简单|쉬움|Facile|Fácil|Einfach
ふつう|Normal|普通|보통|Normal|Normal|Normal
強い|Hard|困难|어려움|Difficile|Difícil|Schwer
ウルトラ|Ultra|超难|울트라|Ultra|Ultra|Ultra
チャーム|Charms|护符|참|Talismans|Amuletos|Talismane
モード選択に戻る|Back to modes|返回模式选择|모드 선택으로|Retour aux modes|Volver a modos|Zur Moduswahl
対戦スタイル|Match style|对战方式|대전 방식|Style de partie|Estilo de partida|Duellart
隣で対戦|Side by side|并排对战|나란히 대전|Côte à côte|Lado a lado|Nebeneinander
向かい合って対戦|Face to face|面对面对战|마주 보고 대전|Face à face|Cara a cara|Gegenüber
処理中|Resolving|处理中|처리 중|Résolution|Procesando|Wird verarbeitet
あなたの手番|Your turn|你的回合|내 차례|À vous|Tu turno|Du bist dran
相手の手番|Opponent’s turn|对手回合|상대 차례|Tour adverse|Turno rival|Gegner am Zug
クラシック|Classic|经典|클래식|Classique|Clásico|Klassisch
1手戻る|Undo|悔棋|한 수 되돌리기|Annuler le coup|Deshacer|Zug zurück
置くと2回に回復|Place a piece to restore two shifts|落子后恢复两次移动|돌을 놓으면 2회 회복|Poser un pion rétablit deux décalages|Coloca una ficha para recuperar dos movimientos|Setzen stellt zwei Verschiebungen wieder her
両者共通|Shared|双方共用|양쪽 공통|Partagé|Compartido|Gemeinsam
黒の手番|Black’s turn|黑方回合|흑 차례|Tour des noirs|Turno de negras|Schwarz am Zug
白の手番|White’s turn|白方回合|백 차례|Tour des blancs|Turno de blancas|Weiß am Zug
黒|Black|黑|흑|Noir|Negro|Schwarz
白|White|白|백|Blanc|Blanco|Weiß
あなた|You|你|나|Vous|Tú|Du
再開|Resume|继续|재개|Reprendre|Reanudar|Fortsetzen
一時停止|Pause|暂停|일시정지|Pause|Pausa|Pause
観戦を再開|Resume watching|继续观看|관전 재개|Reprendre l’observation|Reanudar observación|Zuschauen fortsetzen
観戦を一時停止|Pause watching|暂停观看|관전 일시정지|Suspendre l’observation|Pausar observación|Zuschauen pausieren
観戦速度|Watch speed|观看速度|관전 속도|Vitesse d’observation|Velocidad de observación|Zuschautempo
標準|Normal|标准|기본|Normal|Normal|Normal
2倍|2×|2倍|2배|2×|2×|2×
1倍|1×|1倍|1배|1×|1×|1×
0.5倍|0.5×|0.5倍|0.5배|0,5×|0,5×|0,5×
発動先を選択|Select a target|选择发动目标|발동 대상 선택|Choisir une cible|Elige un objetivo|Ziel wählen
タップで説明|Tap for details|点击查看说明|탭하여 설명 보기|Toucher pour les détails|Toca para ver detalles|Tippen für Details
未出現|Unseen|未出现|미출현|Non apparu|No visto|Ungesehen
未発見|Undiscovered|未发现|미발견|Non découvert|Sin descubrir|Unentdeckt
起動アニメーション|Intro animation|启动动画|시작 애니메이션|Animation de lancement|Animación de inicio|Startanimation
BGM音量|Music volume|音乐音量|음악 볼륨|Volume musique|Volumen de música|Musiklautstärke
効果音|Sound effects|音效|효과음|Effets sonores|Efectos sonoros|Soundeffekte
効果音量|Effects volume|音效音量|효과음 볼륨|Volume des effets|Volumen de efectos|Effektlautstärke
振動|Haptics|振动|진동|Vibrations|Vibración|Vibration
最初から|Restart|重新开始|처음부터|Recommencer|Reiniciar|Neu starten
実績|Achievements|成就|업적|Succès|Logros|Erfolge
称号コレクション|Titles|称号收藏|칭호 컬렉션|Titres|Títulos|Titel
戦績|Stats|战绩|전적|Statistiques|Estadísticas|Statistik
リプレイ|Replay|回放|리플레이|Replay|Repetición|Wiederholung
対局が終わるとここに記録されます|Finished matches appear here|结束的对局将在此记录|완료한 대국이 여기에 기록됩니다|Les parties terminées s’affichent ici|Las partidas terminadas aparecen aquí|Beendete Partien erscheinen hier
この対局を最初からやり直しますか？|Restart this match?|重新开始本局？|이 대국을 다시 시작할까요?|Recommencer cette partie ?|¿Reiniciar esta partida?|Diese Partie neu starten?
同じモード・盤面・先手で新しい対局を始めます。戦績・図鑑・設定は残ります。|Start a new match with the same mode, board and first player. Stats, collection and settings are kept.|以相同模式、棋盘和先手重新开始。战绩、图鉴和设置保留。|같은 모드, 보드, 선공으로 새 대국을 시작합니다. 전적과 도감, 설정은 유지됩니다.|Nouvelle partie avec le même mode, plateau et premier joueur. Statistiques, collection et réglages sont conservés.|Nueva partida con el mismo modo, tablero y primer jugador. Se conservan estadísticas, colección y ajustes.|Neue Partie mit gleichem Modus, Feld und Startspieler. Statistik, Sammlung und Einstellungen bleiben.
最初から始める|Start over|重新开始|다시 시작|Recommencer|Empezar de nuevo|Neu beginnen
この手を保存できませんでした。|Could not save this move.|无法保存此步。|이번 수를 저장하지 못했습니다.|Impossible d’enregistrer ce coup.|No se pudo guardar esta jugada.|Dieser Zug konnte nicht gespeichert werden.
全クリア|All cleared|全部完成|모두 클리어|Tout terminé|Todo completado|Alles geschafft
カスタマイズ|Customize|自定义|커스터마이즈|Personnaliser|Personalizar|Anpassen
ミッション・ロード|Mission road|任务之路|미션 로드|Parcours de missions|Ruta de misiones|Missionspfad
ミッション一覧|All missions|任务列表|미션 목록|Toutes les missions|Todas las misiones|Alle Missionen
前のミッションをクリアすると解放|Clear the previous mission to unlock|完成上一任务后解锁|이전 미션 클리어 시 해금|Terminez la mission précédente|Completa la misión anterior|Vorherige Mission abschließen
チャームを装備|Equip charms|装备护符|참 장착|Équiper des talismans|Equipar amuletos|Talismane ausrüsten
対局プレビュー|Match preview|对局预览|대국 미리보기|Aperçu de partie|Vista previa|Partievorschau
選択と同時に反映|Changes apply instantly|选择后立即生效|선택 즉시 반영|Modifications instantanées|Cambios instantáneos|Änderungen sofort sichtbar
シークレット|Secret|隐藏|시크릿|Secret|Secreto|Geheim
使用中|In use|使用中|사용 중|Actif|En uso|Aktiv
解放済み|Unlocked|已解锁|해금 완료|Débloqué|Desbloqueado|Freigeschaltet
装備中|Equipped|已装备|장착 중|Équipé|Equipado|Ausgerüstet
タップで外す|Tap to remove|点击卸下|탭하여 해제|Toucher pour retirer|Toca para quitar|Tippen zum Ablegen
空き枠|Empty slot|空槽|빈 슬롯|Emplacement libre|Ranura vacía|Freier Platz
共有スキル出現率|Shared skill odds|共享技能出现率|공유 스킬 출현율|Probabilités des compétences|Probabilidad de habilidades|Fähigkeitschancen
標準の出現率|Base odds|基础出现率|기본 출현율|Probabilités de base|Probabilidad base|Grundchance
白黒駒出現|Black/white piece spawn|黑白棋子出现|흑백 돌 출현|Apparition de pions noirs/blancs|Aparición de fichas blancas/negras|Schwarz/Weiß-Erscheinen
枠が満杯|Slots full|槽位已满|슬롯이 가득 참|Emplacements pleins|Ranuras llenas|Plätze voll
装備する|Equip|装备|장착|Équiper|Equipar|Ausrüsten
自力で逆転|Turn it around|独立逆转|스스로 역전|Renverser la partie|Remonta|Selbst wenden
操作ガイド|Controls|操作指南|조작 가이드|Commandes|Controles|Steuerung
カスタマイズで使う|Use in customization|在自定义中使用|커스터마이즈에서 사용|Utiliser en personnalisation|Usar en personalización|In Anpassung verwenden
ヒント|Hint|提示|힌트|Indice|Pista|Hinweis
ヒントあり|With hints|有提示|힌트 있음|Avec indices|Con pistas|Mit Hinweisen
ヒントなし|No hints|无提示|힌트 없음|Sans indices|Sin pistas|Ohne Hinweise
もう一度|Try again|再试一次|다시 하기|Réessayer|Reintentar|Erneut versuchen
共有|Share|分享|공유|Partager|Compartir|Teilen
次のミッション|Next mission|下一任务|다음 미션|Mission suivante|Siguiente misión|Nächste Mission
オープニングをスキップ|Skip intro|跳过开场|오프닝 건너뛰기|Passer l’intro|Saltar intro|Intro überspringen
駒の設定|Piece settings|棋子设置|돌 설정|Réglage des pions|Ajustes de fichas|Steineinstellungen
反転速度|Flip speed|翻转速度|뒤집기 속도|Vitesse de retournement|Velocidad de giro|Wendegeschwindigkeit
高速|Fast|高速|빠름|Rapide|Rápido|Schnell
反転を試す|Test flip|试用翻转|뒤집기 테스트|Tester le retournement|Probar giro|Wenden testen
出現済みだけ表示|Show seen only|仅显示已出现|출현한 것만|Afficher les apparues|Mostrar vistas|Nur gesehene
習得済みだけ表示|Show mastered only|仅显示已掌握|습득한 것만|Afficher les maîtrisées|Mostrar dominadas|Nur gemeisterte
習得済み|Mastered|已掌握|습득 완료|Maîtrisé|Dominado|Gemeistert
出現済み|Seen|已出现|출현 완료|Apparu|Visto|Gesehen
NEXT 未出現|NEXT unseen|NEXT 未出现|NEXT 미출현|NEXT non apparu|NEXT no visto|NEXT ungesehen
通常版あり|Base version available|有普通版|일반판 있음|Version normale disponible|Versión normal disponible|Basisversion verfügbar
NEXT版あり|NEXT version available|有NEXT版|NEXT판 있음|Version NEXT disponible|Versión NEXT disponible|NEXT-Version verfügbar
通常へ|Base|普通版|일반으로|Normal|Normal|Basis
NEXTへ|NEXT|NEXT|NEXT|NEXT|NEXT|NEXT
前のスキル|Previous skill|上一技能|이전 스킬|Compétence précédente|Habilidad anterior|Vorherige Fähigkeit
次のスキル|Next skill|下一技能|다음 스킬|Compétence suivante|Siguiente habilidad|Nächste Fähigkeit
最初から再生|Replay from start|从头播放|처음부터 재생|Rejouer du début|Repetir desde inicio|Von Anfang abspielen
前へ|Previous|上一步|이전|Précédent|Anterior|Zurück
次へ|Next|下一步|다음|Suivant|Siguiente|Weiter
遊び方を閉じる|Close guide|关闭指南|플레이 방법 닫기|Fermer le guide|Cerrar guía|Anleitung schließen
NEXT予告|Upcoming NEXT|NEXT预告|NEXT 예고|NEXT à venir|Próximo NEXT|Nächstes NEXT
ズラしサバイバル|Shift Survival|移动生存|밀기 서바이벌|Survie décalage|Supervivencia|Schiebe-Überleben
ズラしタップ|Shift Tap|移动点击|밀기 탭|Décalage tactile|Toque móvil|Schiebe-Tap
空き|Empty|空位|빈칸|Vide|Vacío|Leer
光った駒|Glowing piece|发光棋子|빛나는 돌|Pion lumineux|Ficha luminosa|Leuchtender Stein
残り時間|Time left|剩余时间|남은 시간|Temps restant|Tiempo restante|Restzeit
終了|End|结束|종료|Terminé|Fin|Ende
時間切れ|Time up|时间到|시간 초과|Temps écoulé|Tiempo agotado|Zeit abgelaufen
ミスタップ|Wrong tap|误触|잘못 누름|Erreur de touche|Toque erróneo|Fehltipp
引き分け|Draw|平局|무승부|Égalité|Empate|Unentschieden
黒の勝ち|Black wins|黑方获胜|흑 승리|Les noirs gagnent|Ganan negras|Schwarz gewinnt
白の勝ち|White wins|白方获胜|백 승리|Les blancs gagnent|Ganan blancas|Weiß gewinnt
勝利！|Victory!|胜利！|승리!|Victoire !|¡Victoria!|Sieg!
完全勝利！|Perfect victory!|完胜！|완승!|Victoire parfaite !|¡Victoria perfecta!|Perfekter Sieg!
逆転勝利！|Comeback victory!|逆转获胜！|역전승!|Victoire renversante !|¡Victoria remontando!|Comeback-Sieg!
手番交代|Turn change|回合交替|차례 변경|Changement de tour|Cambio de turno|Zugwechsel
CPU 思考中|CPU thinking|电脑思考中|CPU 생각 중|IA réfléchit|CPU pensando|CPU denkt
観戦一時停止中|Watching paused|观看已暂停|관전 일시정지 중|Observation en pause|Observación pausada|Zuschauen pausiert
進行中の対局は終了します|The current match will end|当前对局将结束|진행 중인 대국이 종료됩니다|La partie en cours se terminera|La partida actual terminará|Die laufende Partie endet
モードを選択します|Choose a mode|选择模式|모드를 선택하세요|Choisissez un mode|Elige un modo|Modus auswählen
対局データ|Match data|对局数据|대국 데이터|Données de partie|Datos de partida|Partiedaten
再生速度|Playback speed|播放速度|재생 속도|Vitesse de lecture|Velocidad de reproducción|Wiedergabetempo
スキップ|Skip|跳过|건너뛰기|Passer|Saltar|Überspringen
対局へ|Play match|开始对局|대국으로|Jouer|Jugar|Zur Partie
前の手|Previous move|上一步|이전 수|Coup précédent|Jugada anterior|Vorheriger Zug
次の手|Next move|下一步|다음 수|Coup suivant|Siguiente jugada|Nächster Zug
再生中|Playing|播放中|재생 중|Lecture|Reproduciendo|Wiedergabe
再生終了|Playback ended|播放结束|재생 종료|Lecture terminée|Reproducción finalizada|Wiedergabe beendet
もう一局|Rematch|再来一局|한 판 더|Revanche|Revancha|Revanche
メニュー|Menu|菜单|메뉴|Menu|Menú|Menü
結果画像|Result image|结果图片|결과 이미지|Image du résultat|Imagen del resultado|Ergebnisbild
点差の推移|Score gap over time|分差走势|점수 차이 추이|Évolution de l’écart|Evolución de diferencia|Punktedifferenz
出現|Seen|出现|출현|Apparition|Aparición|Erscheinen
習得|Mastered|掌握|습득|Maîtrise|Dominio|Meisterung
通常|Base|普通|일반|Normal|Normal|Basis
大逆転|Comeback|大逆转|대역전|Remontée|Remontada|Aufholjagd
全手を再生|Replay all moves|播放所有步|모든 수 재생|Rejouer tous les coups|Repetir todas las jugadas|Alle Züge abspielen
対局|Match|对局|대국|Partie|Partida|Partie
ズラーシ|ZURASHI|ZURASHI|ZURASHI|ZURASHI|ZURASHI|ZURASHI
上|Up|上|위|Haut|Arriba|Oben
下|Down|下|아래|Bas|Abajo|Unten
左|Left|左|왼쪽|Gauche|Izquierda|Links
右|Right|右|오른쪽|Droite|Derecha|Rechts
アクセントカラー|Accent color|强调色|강조 색상|Couleur d’accent|Color de acento|Akzentfarbe
駒の側面|Piece edge|棋子侧面|돌 측면|Tranche du pion|Borde de ficha|Steinrand
表面の色|Face color|表面颜色|표면 색상|Couleur de face|Color de cara|Oberflächenfarbe
表面の柄|Face pattern|表面图案|표면 무늬|Motif de face|Patrón de cara|Oberflächenmuster
矢印|Arrows|箭头|화살표|Flèches|Flechas|Pfeile
背景|Background|背景|배경|Arrière-plan|Fondo|Hintergrund
無地|Plain|纯色|무늬 없음|Uni|Liso|Einfarbig
シークレット背景|Secret backgrounds|隐藏背景|시크릿 배경|Fonds secrets|Fondos secretos|Geheime Hintergründe
シークレット駒|Secret pieces|隐藏棋子|시크릿 돌|Pions secrets|Fichas secretas|Geheime Steine
シークレットチャーム|Secret charms|隐藏护符|시크릿 참|Talismans secrets|Amuletos secretos|Geheime Talismane
列移動|Line shift|行列移动|줄 이동|Décalage de ligne|Desplazar línea|Reihe verschieben
全体移動|Board shift|全盘移动|전체 이동|Décalage du plateau|Desplazar tablero|Feld verschieben
制圧|Capture|占领|제압|Capture|Captura|Erobern
消去|Erase|消除|제거|Effacement|Borrado|Entfernen
希少スキル|Rare skill|稀有技能|희귀 스킬|Compétence rare|Habilidad rara|Seltene Fähigkeit
着手|Place|落子|착수|Pose|Colocar|Setzen
黒先手|Black first|黑方先手|흑 선공|Noir commence|Negras primero|Schwarz beginnt
白先手|White first|白方先手|백 선공|Blanc commence|Blancas primero|Weiß beginnt
未対局|No matches|尚未对局|대국 없음|Aucune partie|Sin partidas|Keine Partien
クラシック・ズラしあり|Classic · Shifts|经典 · 可移动|클래식 · 밀기 있음|Classique · Avec décalage|Clásico · Con desplazamiento|Klassisch · Mit Verschieben
クラシック・ズラしなし|Classic · No shifts|经典 · 不移动|클래식 · 밀기 없음|Classique · Sans décalage|Clásico · Sin desplazamiento|Klassisch · Ohne Verschieben
解放|Unlock|解锁|해금|Déblocage|Desbloqueo|Freischalten
横にズラそう|Shift horizontally|横向移动|가로로 밀기|Décaler horizontalement|Desplaza horizontalmente|Waagerecht verschieben
縦にズラそう|Shift vertically|纵向移动|세로로 밀기|Décaler verticalement|Desplaza verticalmente|Senkrecht verschieben
スキルのないマスに置こう|Place on a square without a skill|落在无技能的格子|스킬 없는 칸에 놓기|Poser hors compétence|Coloca en casilla sin habilidad|Auf Feld ohne Fähigkeit setzen
スキルに置こう|Place on a skill|落在技能上|스킬에 놓기|Poser sur une compétence|Coloca sobre habilidad|Auf Fähigkeit setzen
黒の石が0枚|Black has no pieces|黑方棋子为零|흑 돌이 0개|Aucun pion noir|Sin fichas negras|Keine schwarzen Steine
白の石が0枚|White has no pieces|白方棋子为零|백 돌이 0개|Aucun pion blanc|Sin fichas blancas|Keine weißen Steine
両者とも打てる手なし|Neither player can move|双方均无合法步|양쪽 모두 수 없음|Aucun coup possible|Ningún jugador puede mover|Kein Spieler kann ziehen
盤面がすべて埋まりました|The board is full|棋盘已满|보드가 가득 찼습니다|Le plateau est plein|Tablero lleno|Das Feld ist voll
分身|Clone|分身|분신|Clone|Clon|Doppelgänger
逆転|Reversal|逆转|역전|Renversement|Inversión|Umkehr
全体・上|Board up|全盘上移|전체·위|Plateau haut|Tablero arriba|Feld hoch
全体・下|Board down|全盘下移|전체·아래|Plateau bas|Tablero abajo|Feld runter
全体・左|Board left|全盘左移|전체·왼쪽|Plateau gauche|Tablero izquierda|Feld links
全体・右|Board right|全盘右移|전체·오른쪽|Plateau droite|Tablero derecha|Feld rechts
虹駒|Rainbow|彩虹棋|무지개 돌|Arc-en-ciel|Arcoíris|Regenbogen
黒駒|Black piece|黑棋|흑돌|Pion noir|Ficha negra|Schwarzer Stein
白駒|White piece|白棋|백돌|Pion blanc|Ficha blanca|Weißer Stein
斜め分身|Diagonal clone|斜向分身|대각선 분신|Clone diagonal|Clon diagonal|Diagonalklon
横分身|Row clone|横向分身|가로 분신|Clone horizontal|Clon horizontal|Reihenklon
縦分身|Column clone|纵向分身|세로 분신|Clone vertical|Clon vertical|Spaltenklon
桂馬|Knight|马步|나이트|Cavalier|Caballo|Springer
四隅|Four corners|四角|네 모서리|Quatre coins|Cuatro esquinas|Vier Ecken
飛び石|Leap|跳棋|도약|Saut|Salto|Sprung
八方分身|Omni-clone|八方分身|팔방 분신|Omniclone|Omniclon|Allseitenklon
十字制圧|Cross capture|十字占领|십자 제압|Capture en croix|Captura cruzada|Kreuzeroberung
斜め制圧|Diagonal capture|斜向占领|대각선 제압|Capture diagonale|Captura diagonal|Diagonal erobern
横一閃|Row slash|横闪|가로 일섬|Frappe horizontale|Tajo horizontal|Reihenschlag
縦一閃|Column slash|纵闪|세로 일섬|Frappe verticale|Tajo vertical|Spaltenschlag
昇り斬り|Rising slash|升斩|올려베기|Frappe ascendante|Tajo ascendente|Aufwärtsschlag
下り斬り|Falling slash|落斩|내려베기|Frappe descendante|Tajo descendente|Abwärtsschlag
外周制圧|Border capture|外圈占领|외곽 제압|Capture du bord|Captura del borde|Randeroberung
八方制圧|Omni-capture|八方占领|팔방 제압|Omnicapture|Omnicaptura|Allseiteneroberung
十字消去|Cross erase|十字消除|십자 제거|Effacement en croix|Borrado en cruz|Kreuzlöschen
斜め消去|Diagonal erase|斜向消除|대각선 제거|Effacement diagonal|Borrado diagonal|Diagonal löschen
横消去|Row erase|横行消除|가로 제거|Effacement de ligne|Borrado de fila|Reihe löschen
縦消去|Column erase|纵列消除|세로 제거|Effacement de colonne|Borrado de columna|Spalte löschen
鏡分身|Mirror clone|镜像分身|거울 분신|Clone miroir|Clon espejo|Spiegelklon
飛び斜め|Diagonal leap|斜向跃迁|대각선 도약|Saut diagonal|Salto diagonal|Diagonalsprung
桂馬消去|Knight erase|马步消除|나이트 제거|Effacement cavalier|Borrado caballo|Springer löschen
中央制圧|Center capture|中央占领|중앙 제압|Capture centrale|Captura central|Mitte erobern
四隅制圧|Corner capture|四角占领|모서리 제압|Capture des coins|Captura de esquinas|Ecken erobern
双斜一閃|Double diagonal|双斜闪|쌍대각 일섬|Double diagonale|Doble diagonal|Doppeldiagonale
十字一閃|Cross slash|十字闪|십자 일섬|Frappe en croix|Tajo cruzado|Kreuzschlag
八方天翔|Heaven’s sweep|八方天翔|팔방천상|Balayage céleste|Barrido celestial|Himmelsstreich
天衣無縫|Divine weave|天衣无缝|천의무봉|Tissage divin|Trama divina|Himmelsgewebe
ゲームチェンジャー|Game changer|逆局者|게임 체인저|Coup décisif|Cambio de juego|Spielwende
消去する相手の石を1つ選択|Choose one opposing piece to erase|选择一枚要消除的敌棋|제거할 상대 돌 하나 선택|Choisissez un pion adverse à effacer|Elige una ficha rival para borrar|Wähle einen gegnerischen Stein zum Löschen
反転する相手の石を1つ選択|Choose one opposing piece to flip|选择一枚要翻转的敌棋|뒤집을 상대 돌 하나 선택|Choisissez un pion adverse à retourner|Elige una ficha rival para voltear|Wähle einen gegnerischen Stein zum Wenden
自分の石を1つ選択|Choose one of your pieces|选择一枚己方棋子|내 돌 하나 선택|Choisissez un de vos pions|Elige una de tus fichas|Wähle einen eigenen Stein
相手の石をランダムに最大3枚消す|Erase up to three random opposing pieces|随机消除最多三枚敌棋|상대 돌을 무작위로 최대 3개 제거|Efface jusqu’à trois pions adverses au hasard|Borra hasta tres fichas rivales al azar|Löscht bis zu drei zufällige gegnerische Steine
両色の挟む端に使える。得点・生存には含まない|Can bracket either color; counts for neither score nor survival|可作为双方夹棋端点，不计分也不计存活|양쪽 색의 포위 끝에 사용 가능. 점수와 생존에는 제외|Peut encadrer les deux couleurs, sans compter pour le score ni la survie|Sirve de extremo para ambos colores; no cuenta para puntos ni supervivencia|Kann beide Farben einschließen; zählt weder für Punkte noch Überleben
上下左右の空きマスに自分の石を作る|Create your pieces in adjacent orthogonal empty squares|在上下左右空格生成己方棋子|상하좌우 빈칸에 내 돌 생성|Crée vos pions sur les cases orthogonales libres|Crea fichas propias en casillas ortogonales vacías|Erzeugt eigene Steine auf freien Nachbarfeldern
縦一列を下に1マス動かす|Shift a column down one square|将一列向下移动一格|한 열을 아래로 한 칸 이동|Décale une colonne d’une case vers le bas|Desplaza una columna una casilla abajo|Verschiebt eine Spalte ein Feld nach unten
横一列を左に1マス動かす|Shift a row left one square|将一行向左移动一格|한 행을 왼쪽으로 한 칸 이동|Décale une ligne d’une case à gauche|Desplaza una fila una casilla a la izquierda|Verschiebt eine Reihe ein Feld nach links
縦一列を上に1マス動かす|Shift a column up one square|将一列向上移动一格|한 열을 위로 한 칸 이동|Décale une colonne d’une case vers le haut|Desplaza una columna una casilla arriba|Verschiebt eine Spalte ein Feld nach oben
横一列を右に1マス動かす|Shift a row right one square|将一行向右移动一格|한 행을 오른쪽으로 한 칸 이동|Décale une ligne d’une case à droite|Desplaza una fila una casilla a la derecha|Verschiebt eine Reihe ein Feld nach rechts
盤の中心を挟んで反対側のマスが空きなら自分の石を作る|Clone to the opposite square across the board center if empty|中心对称格为空时生成己方棋子|보드 중심 대칭 칸이 비어 있으면 내 돌 생성|Clone sur la case opposée au centre si libre|Clona en la casilla simétrica al centro si está vacía|Klont auf das gegenüberliegende freie Feld
斜め4方向の2マス先の空きに自分の石を作る|Create your pieces two squares away diagonally if empty|在四个斜向两格远的空格生成己棋|대각선 4방향 두 칸 떨어진 빈칸에 내 돌 생성|Crée vos pions à deux cases en diagonale si libres|Crea fichas propias a dos casillas diagonales vacías|Erzeugt eigene Steine zwei freie Diagonalfelder entfernt
縦横に2マスと1マス離れた地点の相手の石を消す|Erase opposing pieces a knight’s move away|消除马步位置的敌棋|나이트 이동 위치의 상대 돌 제거|Efface les pions adverses à portée de cavalier|Borra fichas rivales a salto de caballo|Löscht gegnerische Steine im Springerschritt
盤の中央4マスを自分の石にする|Turn the four central squares into your pieces|将中央四格变为己方棋子|중앙 4칸을 내 돌로 변경|Transforme les quatre cases centrales en vos pions|Convierte las cuatro casillas centrales en fichas propias|Macht die vier mittleren Felder zu eigenen Steinen
盤の四隅を自分の石にする|Turn all four corners into your pieces|将四角变为己棋|네 모서리를 내 돌로 변경|Transforme les quatre coins en vos pions|Convierte las cuatro esquinas en fichas propias|Macht alle vier Ecken zu eigenen Steinen
斜め4方向を盤の端まで自分の石にする|Claim all four diagonals to the edges|占领四个斜向直至边缘|대각선 4방향으로 끝까지 내 돌로 변경|Capture les quatre diagonales jusqu’aux bords|Captura las cuatro diagonales hasta los bordes|Erobert alle vier Diagonalen bis zum Rand
上下左右を盤の端まで自分の石にする|Claim all four orthogonal rays to the edges|占领上下左右直至边缘|상하좌우 끝까지 내 돌로 변경|Capture les quatre axes jusqu’aux bords|Captura los cuatro ejes hasta los bordes|Erobert alle vier geraden Richtungen bis zum Rand
縦横の列をランダムに10回ズラす|Randomly shift rows or columns ten times|随机移动行列十次|행과 열을 무작위로 10회 이동|Décale dix fois des lignes ou colonnes au hasard|Desplaza filas o columnas diez veces al azar|Verschiebt zehnmal zufällige Reihen oder Spalten
縦横斜めの端まで相手の石を奪い、空きにも自分の石を置く|Capture opponents and fill empties in all eight directions to the edges|沿八个方向夺取敌棋并填满空格|8방향 끝까지 상대 돌을 빼앗고 빈칸도 채움|Capture les adversaires et remplit les cases libres dans les huit directions|Captura rivales y llena huecos en ocho direcciones|Erobert gegnerische und füllt freie Felder in acht Richtungen
縦・横・斜めの8方向を盤の端まで自分の石にする|Claim all eight rays to the board edges|八个方向占领至边缘|8방향 끝까지 내 돌로 변경|Capture les huit directions jusqu’aux bords|Captura las ocho direcciones hasta los bordes|Erobert alle acht Richtungen bis zum Rand
斜め4方向の隣の空きに自分の石を作る|Create your pieces in adjacent diagonal empty squares|在四个斜向相邻空格生成己棋|대각선 네 방향 빈칸에 내 돌 생성|Crée vos pions sur les cases diagonales adjacentes libres|Crea fichas propias en huecos diagonales adyacentes|Erzeugt eigene Steine auf freien diagonalen Nachbarfeldern
左右の隣の空きに自分の石を作る|Clone into empty squares to the left and right|在左右相邻空格生成己棋|좌우 빈칸에 내 돌 생성|Clone sur les cases libres à gauche et à droite|Clona en huecos a izquierda y derecha|Klont auf freie Felder links und rechts
上下の隣の空きに自分の石を作る|Clone into empty squares above and below|在上下相邻空格生成己棋|상하 빈칸에 내 돌 생성|Clone sur les cases libres en haut et en bas|Clona en huecos arriba y abajo|Klont auf freie Felder oben und unten
縦横に2マスと1マス離れた地点の空きに自分の石を作る|Clone to empty squares a knight’s move away|在马步空格生成己棋|나이트 이동 위치의 빈칸에 내 돌 생성|Clone sur les cases libres à portée de cavalier|Clona en huecos a salto de caballo|Klont auf freie Felder im Springerschritt
盤の四隅の空きに自分の石を作る|Clone into empty corners|在空的四角生成己棋|빈 모서리에 내 돌 생성|Clone dans les coins libres|Clona en esquinas vacías|Klont auf freie Ecken
上下左右の2マス先の空きに自分の石を作る|Clone two squares away orthogonally if empty|在四个直向两格远的空格生成己棋|상하좌우 두 칸 떨어진 빈칸에 내 돌 생성|Clone à deux cases orthogonales si libres|Clona a dos casillas ortogonales vacías|Klont zwei freie orthogonale Felder entfernt
周囲8マスの空きに自分の石を作る|Clone into all eight surrounding empty squares|在周围八格的空位生成己棋|주변 8칸의 빈칸에 내 돌 생성|Clone sur les huit cases voisines libres|Clona en las ocho casillas vecinas vacías|Klont auf alle acht freien Nachbarfelder
上下左右の隣を自分の石にする|Claim adjacent orthogonal squares|占领上下左右相邻格|상하좌우 이웃 칸을 내 돌로 변경|Capture les cases orthogonales voisines|Captura casillas ortogonales adyacentes|Erobert gerade Nachbarfelder
斜め4方向の隣を自分の石にする|Claim adjacent diagonal squares|占领斜向相邻格|대각선 이웃 칸을 내 돌로 변경|Capture les cases diagonales voisines|Captura casillas diagonales adyacentes|Erobert diagonale Nachbarfelder
横一列を自分の石にする|Claim the entire row|占领整行|한 행을 내 돌로 변경|Capture toute la ligne|Captura toda la fila|Erobert die ganze Reihe
縦一列を自分の石にする|Claim the entire column|占领整列|한 열을 내 돌로 변경|Capture toute la colonne|Captura toda la columna|Erobert die ganze Spalte
右上と左下に伸びる斜め一列を自分の石にする|Claim the rising diagonal|占领右上至左下的斜线|오른쪽 위와 왼쪽 아래 대각선을 내 돌로 변경|Capture la diagonale montante|Captura la diagonal ascendente|Erobert die steigende Diagonale
左上と右下に伸びる斜め一列を自分の石にする|Claim the falling diagonal|占领左上至右下的斜线|왼쪽 위와 오른쪽 아래 대각선을 내 돌로 변경|Capture la diagonale descendante|Captura la diagonal descendente|Erobert die fallende Diagonale
盤の外周を自分の石にする|Claim the entire border|占领整个外圈|보드 외곽을 내 돌로 변경|Capture tout le pourtour|Captura todo el borde|Erobert den gesamten Rand
周囲8マスを自分の石にする|Claim all eight surrounding squares|占领周围八格|주변 8칸을 내 돌로 변경|Capture les huit cases voisines|Captura las ocho casillas vecinas|Erobert alle acht Nachbarfelder
上下左右の隣の相手の石を消す|Erase opposing pieces in adjacent orthogonal squares|消除上下左右相邻敌棋|상하좌우 이웃 상대 돌 제거|Efface les pions adverses orthogonaux voisins|Borra rivales en casillas ortogonales adyacentes|Löscht gegnerische Steine auf geraden Nachbarfeldern
斜め4方向の隣の相手の石を消す|Erase opposing pieces in adjacent diagonal squares|消除四个斜向相邻敌棋|대각선 이웃 상대 돌 제거|Efface les pions adverses diagonaux voisins|Borra rivales en casillas diagonales adyacentes|Löscht gegnerische Steine auf diagonalen Nachbarfeldern
横一列の相手の石を消す|Erase opposing pieces in the row|消除整行敌棋|한 행의 상대 돌 제거|Efface les pions adverses de la ligne|Borra rivales de la fila|Löscht gegnerische Steine der Reihe
縦一列の相手の石を消す|Erase opposing pieces in the column|消除整列敌棋|한 열의 상대 돌 제거|Efface les pions adverses de la colonne|Borra rivales de la columna|Löscht gegnerische Steine der Spalte
近い相手の石を最大3枚裏返す|Flip up to three nearby opposing pieces|翻转最多三枚附近敌棋|가까운 상대 돌 최대 3개 뒤집기|Retourne jusqu’à trois pions adverses proches|Voltea hasta tres fichas rivales cercanas|Wendet bis zu drei nahe gegnerische Steine
相手の石を1枚指定して消し、さらにランダムで最大2枚消す|Erase one selected opponent and up to two random opposing pieces|消除指定敌棋，再随机消除最多两枚|선택한 상대 돌 하나와 무작위로 최대 두 개 제거|Efface un pion adverse choisi puis jusqu’à deux au hasard|Borra una ficha rival elegida y hasta dos al azar|Löscht einen gewählten und bis zu zwei zufällige Gegnersteine
置いた後、自分の石を選んで発動。|After placing, choose your piece to activate. |落子后选择己棋发动。|돌을 놓고 내 돌을 선택하여 발동. |Après la pose, choisissez votre pion. |Tras colocar, elige tu ficha para activar. |Wähle nach dem Setzen einen eigenen Stein. 
相手の石1枚を自分の色に変え、そこから挟んで反転。その後|Convert one opponent’s piece, flip from it, then: |将一枚敌棋变为己色并夹翻，然后：|상대 돌 하나를 내 색으로 바꾸고 뒤집은 후: |Convertissez un pion adverse, retournez ses prises, puis : |Convierte una ficha rival, voltea desde ella y después: |Wandle einen Gegnerstein um, wende von dort, dann: 
ここに置き、自分の石を選んで右下のスキルを発動。虹駒とNEXTは対象外|Place here, then choose your piece to activate the lower-right skill. Rainbow and NEXT are excluded.|落子后选择己棋发动右下技能。彩虹棋及NEXT除外。|여기에 놓고 내 돌을 선택해 오른쪽 아래 스킬 발동. 무지개 돌과 NEXT 제외.|Posez ici, puis choisissez votre pion pour activer la compétence en bas à droite. Arc-en-ciel et NEXT exclus.|Coloca aquí y elige tu ficha para activar la habilidad inferior derecha. No incluye arcoíris ni NEXT.|Setze hier, wähle dann einen eigenen Stein für die Fähigkeit unten rechts. Regenbogen und NEXT ausgeschlossen.
盤面全体を{0}に1マス動かす|Shift the whole board one square {0}|将全盘向{0}移动一格|보드 전체를 {0}로 한 칸 이동|Décale tout le plateau d’une case : {0}|Desplaza todo el tablero una casilla: {0}|Verschiebt das ganze Feld um ein Feld: {0}
ズラした列の空きに{0}の駒が直接出現。得点に加わるが、出現時は反転しない。|A {0} piece appears in an empty shifted square. Counts for score but does not flip on spawn.|{0}棋直接出现在移动行列的空格，计分但不会翻转。|이동한 줄의 빈칸에 {0} 돌이 출현. 점수에 포함되지만 출현 시 뒤집지 않음.|Un pion {0} apparaît dans une case libre décalée. Compte au score mais ne retourne rien à son apparition.|Aparece una ficha {0} en un hueco desplazado. Cuenta para el puntaje pero no voltea al aparecer.|Ein {0}-Stein erscheint auf einem freien verschobenen Feld. Zählt für Punkte, wendet aber beim Erscheinen nicht.
観戦|Watch|观战|관전|Observer|Observar|Zuschauen
発見|Discovered|发现|발견|Découvert|Descubierto|Entdeckt
プレゼントあり|Gift available|有奖励|선물 있음|Cadeau disponible|Regalo disponible|Geschenk verfügbar
#{0}でプレゼント|Gift at #{0}|第#{0}关有奖励|#{0}에서 선물|Cadeau au #{0}|Regalo en #{0}|Geschenk bei #{0}
ミッション #{0} に挑戦|Play mission #{0}|挑战任务 #{0}|미션 #{0} 도전|Jouer mission #{0}|Jugar misión #{0}|Mission #{0} spielen
ミッション #{0}|Mission #{0}|任务 #{0}|미션 #{0}|Mission #{0}|Misión #{0}|Mission #{0}
{0} / {1} クリア|{0} / {1} cleared|已完成 {0} / {1}|{0} / {1} 클리어|{0} / {1} terminées|{0} / {1} completadas|{0} / {1} geschafft
チャーム  {0}/3|Charms  {0}/3|护符  {0}/3|참  {0}/3|Talismans  {0}/3|Amuletos  {0}/3|Talismane  {0}/3
ズラし 残り{0}回|Shifts left: {0}|剩余移动 {0} 次|남은 밀기 {0}회|Décalages restants : {0}|Desplazamientos: {0}|Verschiebungen: {0}
ズラし残り {0}回|Shifts left: {0}|剩余移动 {0} 次|남은 밀기 {0}회|Décalages restants : {0}|Desplazamientos: {0}|Verschiebungen: {0}
両者共通の連続ズラし残り{0}回|Shared shifts left: {0}|双方共享剩余移动 {0} 次|공유 연속 밀기 {0}회 남음|Décalages partagés : {0}|Desplazamientos compartidos: {0}|Gemeinsame Verschiebungen: {0}
残り{0}マス|{0} empty squares|剩余 {0} 格|빈칸 {0}개|{0} cases libres|{0} casillas libres|{0} freie Felder
残り{0}マス（スキル含む）|{0} empty squares (incl. skills)|剩余 {0} 格（含技能）|빈칸 {0}개 (스킬 포함)|{0} cases libres (compétences incluses)|{0} casillas libres (incluye habilidades)|{0} freie Felder (inkl. Fähigkeiten)
{0}手|{0} moves|{0} 步|{0}수|{0} coups|{0} jugadas|{0} Züge
{0}局|{0} matches|{0} 局|{0}국|{0} parties|{0} partidas|{0} Partien
{0}種|{0} types|{0} 种|{0}종|{0} types|{0} tipos|{0} Arten
黒 {0}  白 {1}|Black {0}  White {1}|黑 {0}  白 {1}|흑 {0}  백 {1}|Noir {0}  Blanc {1}|Negro {0}  Blanco {1}|Schwarz {0}  Weiß {1}
黒 {0} 対 白 {1}|Black {0} vs White {1}|黑 {0} 对 白 {1}|흑 {0} 대 백 {1}|Noir {0} contre Blanc {1}|Negro {0} contra Blanco {1}|Schwarz {0} gegen Weiß {1}
黒  {0}     VS     {1}  白|Black  {0}  VS  {1}  White|黑  {0}  VS  {1}  白|흑  {0}  VS  {1}  백|Noir  {0}  VS  {1}  Blanc|Negro  {0}  VS  {1}  Blanco|Schwarz  {0}  VS  {1}  Weiß
黒  {0}    VS    {1}  白|Black  {0}  VS  {1}  White|黑  {0}  VS  {1}  白|흑  {0}  VS  {1}  백|Noir  {0}  VS  {1}  Blanc|Negro  {0}  VS  {1}  Blanco|Schwarz  {0}  VS  {1}  Weiß
{0}行{1}列|Row {0}, column {1}|第{0}行第{1}列|{0}행 {1}열|Ligne {0}, colonne {1}|Fila {0}, columna {1}|Reihe {0}, Spalte {1}
基本出現率  {0}|Base odds  {0}|基础出现率  {0}|기본 출현율  {0}|Probabilité de base  {0}|Probabilidad base  {0}|Grundchance  {0}
黒 {0}|Black {0}|黑 {0}|흑 {0}|Noir {0}|Negro {0}|Schwarz {0}
白 {0}|White {0}|白 {0}|백 {0}|Blanc {0}|Blanco {0}|Weiß {0}
{0}のカスタマイズ|Customize {0}|自定义{0}|{0} 커스터마이즈|Personnaliser {0}|Personalizar {0}|{0} anpassen
{0}のカスタム|Customize {0}|自定义{0}|{0} 커스텀|Personnaliser {0}|Personalizar {0}|{0} anpassen
{0}を外す|Remove {0}|卸下{0}|{0} 해제|Retirer {0}|Quitar {0}|{0} ablegen
カスタム解放！ {0}|New customization! {0}|自定义已解锁！{0}|커스텀 해금! {0}|Nouvelle personnalisation ! {0}|¡Nueva personalización! {0}|Neue Anpassung! {0}
習得済み {0}種|{0} mastered|已掌握 {0} 种|{0}종 습득|{0} maîtrisées|{0} dominadas|{0} gemeistert
ゴールは石の数|The goal: most pieces|目标：棋子数量|목표는 돌 개수|Objectif : le plus de pions|Objetivo: más fichas|Ziel: die meisten Steine
黒と白が交互に手を進め、最後に自分の色の石が多い方が勝ち。CPU戦では黒が先手、ふたり対戦では先手の色を選べます。|Black and white take turns. Whoever has more pieces at the end wins. In CPU play black starts; in two-player mode choose who starts.|黑白轮流行动，结束时棋子多的一方获胜。人机对战黑方先行，双人对战可选先手。|흑과 백이 번갈아 두고 마지막에 돌이 많은 쪽이 승리합니다. CPU전은 흑 선공, 2인전은 선공 선택 가능.|Noir et blanc jouent à tour de rôle. Le plus de pions gagne. Contre l’IA, noir commence ; à deux, choisissez.|Negras y blancas alternan. Gana quien tenga más fichas al final. Contra CPU empiezan negras; entre dos, elige.|Schwarz und Weiß wechseln sich ab. Mehr Steine am Ende gewinnen. Gegen CPU beginnt Schwarz; zu zweit frei wählbar.
挟んで裏返す|Bracket and flip|夹住并翻转|끼워 뒤집기|Encadrer et retourner|Encierra y voltea|Einschließen und wenden
縦・横・斜めで相手の石を挟める空きマスに置きます。一度に複数の方向を挟んで裏返すこともできます。|Place in an empty square that brackets opposing pieces vertically, horizontally or diagonally. You can flip in several directions at once.|在能纵向、横向或斜向夹住敌棋的空格落子。可同时翻转多个方向。|세로, 가로, 대각선으로 상대 돌을 끼울 수 있는 빈칸에 놓습니다. 여러 방향을 동시에 뒤집을 수 있습니다.|Posez sur une case libre pour encadrer l’adversaire verticalement, horizontalement ou en diagonale. Plusieurs directions à la fois sont possibles.|Coloca en una casilla libre que encierre rivales vertical, horizontal o diagonalmente. Puedes voltear varias direcciones a la vez.|Setze auf ein freies Feld, das gegnerische Steine senkrecht, waagerecht oder diagonal einschließt. Mehrere Richtungen sind möglich.
行をズラす|Shift a row|移动横行|행 밀기|Décaler une ligne|Desplaza una fila|Reihe verschieben
左右にスワイプ、または矢印をタップすると横一列が1マス移動。移動した自分の石を起点に相手を挟むと裏返ります。|Swipe sideways or tap an arrow to shift a row one square. Opposing pieces bracketed from your moved pieces flip.|左右滑动或点击箭头，整行移动一格。以移动后的己棋为起点夹住敌棋即可翻转。|좌우 스와이프 또는 화살표 탭으로 한 행을 한 칸 이동합니다. 이동한 내 돌로 상대 돌을 끼우면 뒤집힙니다.|Balayez latéralement ou touchez une flèche pour décaler une ligne d’une case. Les pions encadrés depuis vos pions déplacés se retournent.|Desliza lateralmente o toca una flecha para mover una fila una casilla. Voltea rivales encerrados desde fichas desplazadas.|Wische seitlich oder tippe auf einen Pfeil, um eine Reihe um ein Feld zu verschieben. Eingeschlossene Gegnersteine werden gewendet.
列と盤の端|Columns and edges|纵列与边缘|열과 보드 끝|Colonnes et bords|Columnas y bordes|Spalten und Ränder
上下にもズラせます。石もスキルも端を越えると反対側へ戻ります。ただし、挟む判定は盤の端で止まります。|You can shift vertically too. Pieces and skills wrap around edges, but bracketing stops at the board edge.|也可上下移动。棋子和技能越过边缘后回到另一侧，但夹棋判定在边缘停止。|상하로도 밀 수 있습니다. 돌과 스킬은 끝을 넘어 반대편으로 돌아오지만 끼우기는 끝에서 멈춥니다.|Décalez aussi verticalement. Pions et compétences réapparaissent de l’autre côté, mais l’encadrement s’arrête au bord.|También puedes desplazar en vertical. Fichas y habilidades reaparecen al otro lado, pero el encierro se detiene en el borde.|Auch senkrecht verschieben. Steine und Fähigkeiten springen zum anderen Rand; Einschließen endet am Rand.
残り2回とロック|Two shifts and lock|两次移动与锁定|남은 2회와 잠금|Deux décalages et verrou|Dos desplazamientos y bloqueo|Zwei Verschiebungen und Sperre
ズラしは両者合わせて連続2回まで。直前の移動を逆に戻す手は禁止。石を置けば残り2回に回復し、双方とも置けない場合は動かせる列があれば1回追加されます。|Both players share two consecutive shifts. You cannot immediately reverse the last shift. Placing restores two shifts; if neither can place, an available shift is added.|双方共享连续两次移动，禁止立即逆转上一步。落子恢复两次移动，若双方都不能落子但仍可移动，则追加一次。|양쪽이 연속 2회 밀기를 공유합니다. 직전 이동을 되돌릴 수 없습니다. 돌을 놓으면 2회 회복하며 양쪽 모두 놓을 수 없고 이동 가능하면 1회 추가됩니다.|Deux décalages consécutifs partagés. Impossible d’inverser immédiatement le dernier. Une pose rétablit deux décalages ; si aucune pose n’est possible, un décalage disponible est ajouté.|Dos desplazamientos consecutivos compartidos. No se puede invertir el anterior. Colocar restaura dos; si nadie puede colocar, se añade un desplazamiento disponible.|Zwei gemeinsame Verschiebungen in Folge. Die vorige darf nicht sofort umgekehrt werden. Setzen stellt zwei wieder her; wenn keiner setzen kann, wird eine mögliche Verschiebung ergänzt.
スキルが出現|Skills appear|技能出现|스킬 출현|Les compétences apparaissent|Aparecen habilidades|Fähigkeiten erscheinen
空きがある列を手動でズラすと、その列の空きからランダムにスキルが出現。右下のNEXTは手番ごとの出現予告。チャーム装備者とCPUでは予告が変わることがあります。|Manually shift a line with empty squares to spawn a random skill there. NEXT previews the upcoming spawn for each turn. A player with charms and the CPU may see different previews.|手动移动有空格的行列，会在空格随机出现技能。右下NEXT预告当前回合的出现内容。装备护符的玩家和电脑预告可能不同。|빈칸이 있는 줄을 직접 밀면 그 줄에 스킬이 무작위로 출현합니다. 오른쪽 아래 NEXT는 차례별 예고이며 참 장착자와 CPU의 예고가 다를 수 있습니다.|Décalez une ligne avec des cases libres pour y faire apparaître une compétence aléatoire. NEXT annonce la prochaine apparition par tour ; talismans et IA peuvent différer.|Desplaza una línea con huecos para generar una habilidad al azar. NEXT anuncia la próxima aparición por turno. Amuletos y CPU pueden tener previsiones distintas.|Verschiebe eine Reihe mit freien Feldern, um dort eine zufällige Fähigkeit zu erzeugen. NEXT zeigt die nächste Erscheinung pro Zug; Talismane und CPU können sich unterscheiden.
スキルを発動|Activate a skill|发动技能|스킬 발동|Activer une compétence|Activa una habilidad|Fähigkeit aktivieren
合法手としてスキルに石を置くと効果が発動。置けないスキルはタップ、置けるスキルは長押しで説明を確認できます。|Place legally on a skill to activate it. Tap an unavailable skill or hold a playable skill to read its details.|合法落子于技能格即发动。无法落子的技能点击查看，能落子的技能长按查看说明。|스킬에 합법적으로 돌을 놓으면 발동합니다. 놓을 수 없는 스킬은 탭, 가능한 스킬은 길게 눌러 설명을 봅니다.|Posez légalement sur une compétence pour l’activer. Touchez une compétence inaccessible, ou maintenez une jouable pour lire ses détails.|Coloca legalmente sobre una habilidad para activarla. Toca una no disponible o mantén pulsada una jugable para leer detalles.|Setze regelkonform auf eine Fähigkeit. Tippe auf eine nicht verfügbare oder halte eine spielbare Fähigkeit für Details.
つながる連鎖|Chain reactions|连锁反应|연쇄 반응|Réactions en chaîne|Reacciones en cadena|Kettenreaktionen
分身や移動などで別のスキルが発動すると連鎖。自動ズラしは残り回数を消費しません。自分の手で発動すれば図鑑で習得になります。|Clones or shifts that activate another skill create a chain. Automatic shifts cost no shared shifts. Activate a skill yourself to master it.|分身或移动触发其他技能时形成连锁。自动移动不消耗次数。自己发动技能即可在图鉴中掌握。|분신이나 이동으로 다른 스킬을 발동하면 연쇄됩니다. 자동 밀기는 횟수를 소비하지 않습니다. 직접 발동하면 도감에서 습득합니다.|Clones ou décalages déclenchant d’autres compétences créent une chaîne. Les décalages automatiques sont gratuits. Activez vous-même pour maîtriser.|Clones o desplazamientos que activan otras habilidades crean cadenas. Los movimientos automáticos no consumen turnos de desplazamiento. Activa tú para dominar.|Klone oder Verschiebungen, die weitere Fähigkeiten auslösen, bilden eine Kette. Automatische Verschiebungen kosten nichts. Selbst auslösen bedeutet meistern.
NEXT版を使う|Use NEXT skills|使用NEXT版|NEXT판 사용|Utiliser NEXT|Usa NEXT|NEXT verwenden
金色のN付きカードに置いて反転した後、光る石を1つ選びます。位置に関係するスキルは自分の石、全体移動などは相手の石を選びます。NEXT版の基本出現率は全種類合わせて5％。駒の効果によって増減します。|Place on a gold N card, flip, then choose a glowing piece. For position-based skills select your own; for board shifts and similar skills select an opponent’s. Base NEXT odds total 5%; charms can modify them.|在金色N牌落子翻转后选择一枚发光棋子。位置相关技能选己棋，全盘移动等选敌棋。NEXT基础总出现率为5%，护符可调整。|금색 N 카드에 놓고 뒤집은 후 빛나는 돌을 선택합니다. 위치 관련 스킬은 내 돌, 전체 이동 등은 상대 돌을 선택합니다. NEXT 기본 총 출현율은 5%이며 참으로 조정됩니다.|Posez sur une carte N dorée, retournez puis choisissez un pion lumineux. Votre pion pour les compétences de position, celui de l’adversaire pour les décalages globaux. NEXT : 5 % au total, modulables par talismans.|Coloca en una carta N dorada, voltea y elige una ficha luminosa. Propia para habilidades de posición, rival para desplazamientos globales. Probabilidad NEXT total: 5%, modificable por amuletos.|Setze auf eine goldene N-Karte, wende und wähle einen leuchtenden Stein. Eigener für ortsbezogene Fähigkeiten, gegnerischer für Feldverschiebungen. NEXT insgesamt 5 %, Talismane ändern dies.
虹駒は特別|Rainbow pieces|特殊彩虹棋|특별한 무지개 돌|Pions arc-en-ciel|Fichas arcoíris|Regenbogensteine
虹駒は4％で出現。どちらの色でも挟む端に使えますが、裏返し・消去・得点の対象外です。自分の通常石が0枚なら負けです。|Rainbow pieces spawn at 4%. Either color can use them as a bracket endpoint. They cannot be flipped, erased or scored. Having no regular pieces means defeat.|彩虹棋出现率4%。双方均可作为夹棋端点，但不可翻转、消除或计分。普通己棋为零则败。|무지개 돌 출현율은 4%입니다. 양쪽 모두 끼우는 끝으로 사용 가능하지만 뒤집기, 제거, 점수에서 제외됩니다. 일반 돌이 0개면 패배합니다.|Les pions arc-en-ciel apparaissent à 4 %. Les deux couleurs peuvent les utiliser pour encadrer. Ni retournables, ni effaçables, ni comptés. Sans pion normal, vous perdez.|Las fichas arcoíris aparecen al 4%. Ambos colores pueden usarlas para encerrar. No se voltean, borran ni puntúan. Sin fichas normales, pierdes.|Regenbogensteine erscheinen zu 4 %. Beide Farben können sie einschließen lassen. Sie werden nicht gewendet, gelöscht oder gewertet. Ohne normale Steine verlierst du.
盤サイズとアシスト|Board size and assist|棋盘大小与辅助|보드 크기와 어시스트|Taille et assistance|Tamaño y ayuda|Feldgröße und Assistenz
新規対局は6×6と8×8。アシストありは置けるマスと矢印を表示し、なしは盤を広げて操作できます。CPU戦で6×6に勝つと8×8が解放されます。|Play on 6×6 or 8×8. Assist shows legal squares and arrows; disabling it expands the board. Win on 6×6 vs CPU to unlock 8×8.|新对局提供6×6和8×8。辅助显示合法格和箭头，关闭后扩大棋盘。人机6×6获胜后解锁8×8。|새 대국은 6×6과 8×8입니다. 어시스트는 놓을 칸과 화살표를 표시하고 끄면 보드가 넓어집니다. CPU 6×6 승리로 8×8 해금.|Jouez en 6×6 ou 8×8. L’assistance affiche cases et flèches ; désactivée, le plateau grandit. Gagnez en 6×6 contre l’IA pour débloquer 8×8.|Juega en 6×6 u 8×8. La ayuda muestra casillas válidas y flechas; desactivarla amplía el tablero. Gana 6×6 contra CPU para desbloquear 8×8.|Spiele 6×6 oder 8×8. Assistenz zeigt gültige Felder und Pfeile; ohne sie ist das Feld größer. Gewinne 6×6 gegen CPU für 8×8.
パスと決着|Passing and the end|跳过与结束|패스와 종료|Passe et fin|Pases y final|Passen und Ende
置くこともズラすこともできなければ自動パス。盤が埋まる、双方とも動けない、または片方の石が0枚になった時点で決着です。|If you can neither place nor shift, you automatically pass. The game ends when the board is full, neither can move, or one side has zero pieces.|无法落子或移动时自动跳过。棋盘填满、双方无法行动或一方棋子为零时结束。|놓기와 밀기 모두 불가능하면 자동 패스합니다. 보드가 가득 차거나 양쪽 모두 움직일 수 없거나 한쪽 돌이 0개면 종료합니다.|Sans pose ni décalage possible, vous passez automatiquement. Fin si le plateau est plein, aucun joueur ne peut jouer, ou un camp n’a plus de pions.|Si no puedes colocar ni desplazar, pasas automáticamente. Termina si el tablero se llena, nadie puede mover o un lado no tiene fichas.|Wenn weder Setzen noch Verschieben möglich ist, passt du automatisch. Ende bei vollem Feld, keinem möglichen Zug oder null Steinen einer Seite.
朱金|Vermilion Gold|朱金|주금|Or vermillon|Oro bermellón|Zinnobergold
版画駒|Woodblock|版画棋|판화 돌|Gravure|Grabado|Holzschnitt
墨・生成り|Ink & Ivory|墨与本白|먹·아이보리|Encre et ivoire|Tinta y marfil|Tusche & Elfenbein
木目|Woodgrain|木纹|나뭇결|Veines du bois|Veta de madera|Holzmaserung
虹色|Rainbow|彩虹色|무지개|Arc-en-ciel|Arcoíris|Regenbogen
氷青|Ice blue|冰蓝|아이스 블루|Bleu glacier|Azul hielo|Eisblau
黒曜石|Obsidian|黑曜石|흑요석|Obsidienne|Obsidiana|Obsidian
深緑|Forest green|深绿|딥 그린|Vert forêt|Verde bosque|Waldgrün
シェブロン|Chevron|山形纹|셰브론|Chevron|Chevron|Chevron
濃藍・淡藍|Deep & pale indigo|深蓝与浅蓝|진한 쪽빛·연한 쪽빛|Indigo foncé et pâle|Índigo oscuro y claro|Dunkel- & Hellindigo
白黒|Monochrome|黑白|흑백|Monochrome|Monocromo|Monochrom
日輪|Sun disc|日轮|태양륜|Disque solaire|Disco solar|Sonnenscheibe
桜|Sakura|樱花|벚꽃|Sakura|Sakura|Sakura
紅・薄紅|Crimson & blush|绯红与浅红|진홍·연홍|Carmin et rose|Carmesí y rosa|Karmin & Rosa
陶器|Ceramic|陶瓷|도자기|Céramique|Cerámica|Keramik
青海波|Seigaiha|青海波|청해파|Seigaiha|Seigaiha|Seigaiha
藍|Indigo|靛蓝|쪽빛|Indigo|Índigo|Indigo
深緑・白緑|Forest & mint|墨绿与薄绿|진녹·민트|Forêt et menthe|Bosque y menta|Waldgrün & Minze
ライン|Lines|线纹|라인|Lignes|Líneas|Linien
市松|Checker|市松纹|체커|Damier|Damas|Schachmuster
雷神|Raijin|雷神|뇌신|Raijin|Raijin|Raijin
翡翠|Jade|翡翠|비취|Jade|Jade|Jade
風神|Fūjin|风神|풍신|Fūjin|Fūjin|Fūjin
金属|Metal|金属|금속|Métal|Metal|Metall
焦茶・黄金|Umber & gold|深褐与黄金|고동·황금|Brun et or|Marrón y oro|Braun & Gold
石畳|Cobblestone|石板路|돌길|Pavés|Adoquines|Pflasterstein
風巻|Wind swirl|风卷|바람 소용돌이|Tourbillon|Remolino|Windwirbel
ネオン|Neon|霓虹|네온|Néon|Neón|Neon
富士紋|Fuji crest|富士纹|후지 문양|Emblème Fuji|Emblema Fuji|Fuji-Wappen
龍鱗|Dragon scales|龙鳞|용비늘|Écailles de dragon|Escamas de dragón|Drachenschuppen
紫紺・藤|Violet & wisteria|紫绀与藤紫|자주·등나무|Violet et glycine|Violeta y glicinia|Violett & Glyzinie
紫水晶|Amethyst|紫水晶|자수정|Améthyste|Amatista|Amethyst
月紋|Moon crest|月纹|달 문양|Emblème lunaire|Emblema lunar|Mondwappen
寄木|Marquetry|寄木|쪽모이|Marqueterie|Marquetería|Intarsie
砂岩|Sandstone|砂岩|사암|Grès|Arenisca|Sandstein
ダイヤ|Diamond|钻石|다이아|Diamant|Diamante|Diamant
月蝕|Lunar eclipse|月食|월식|Éclipse lunaire|Eclipse lunar|Mondfinsternis
夕映え|Sunset glow|晚霞|노을|Lueur du crépuscule|Resplandor del ocaso|Abendglühen
水晶|Crystal|水晶|수정|Cristal|Cristal|Kristall
深夜|Midnight|深夜|한밤|Minuit|Medianoche|Mitternacht
トライアングル|Triangle|三角纹|트라이앵글|Triangle|Triángulo|Dreieck
墨色|Ink black|墨色|먹색|Noir d’encre|Negro tinta|Tuschschwarz
墨流|Ink flow|墨流|먹의 흐름|Flux d’encre|Flujo de tinta|Tuschefluss
藍波|Indigo wave|蓝波|쪽빛 파도|Vague indigo|Ola índigo|Indigowelle
錆金|Patina gold|锈金|녹슨 금|Or patiné|Oro patinado|Patinagold
翠竹|Green bamboo|翠竹|푸른 대나무|Bambou vert|Bambú verde|Grüner Bambus
夜桜|Night sakura|夜樱|밤 벚꽃|Sakura nocturne|Sakura nocturna|Nacht-Sakura
鉄紋|Iron crest|铁纹|철 문양|Emblème de fer|Emblema de hierro|Eisenwappen
砂紋|Sand ripples|砂纹|모래 물결|Ondulations de sable|Ondas de arena|Sandwellen
紫霞|Violet mist|紫霞|보랏빛 안개|Brume violette|Niebla violeta|Violetter Nebel
紅蓮|Crimson lotus|红莲|홍련|Lotus écarlate|Loto carmesí|Roter Lotus
雪夜|Snowy night|雪夜|눈 내린 밤|Nuit enneigée|Noche nevada|Schneenacht
雷霆|Thunderbolt|雷霆|천둥|Foudre|Rayo|Donnerschlag
富嶽|Mount Fuji|富岳|후지산|Mont Fuji|Monte Fuji|Fujiberg
日蝕|Solar eclipse|日食|일식|Éclipse solaire|Eclipse solar|Sonnenfinsternis
若葉紋|Fresh leaf|嫩叶纹|새잎 문양|Jeune feuille|Hoja joven|Junges Blatt
風車|Windmill|风车|풍차|Moulin|Molino|Windrad
朱印|Red seal|朱印|주인|Sceau rouge|Sello rojo|Rotes Siegel
黒曜の欠片|Obsidian shard|黑曜碎片|흑요석 조각|Fragment d’obsidienne|Esquirla de obsidiana|Obsidiansplitter
連札|Link talisman|连札|연결 부적|Talisman de lien|Talismán de enlace|Verbindungstalisman
彩珠|Color bead|彩珠|채색 구슬|Perle colorée|Cuenta de color|Farbperle
風切|Wind cutter|破风|바람 가르기|Tranche-vent|Cortaviento|Windschneider
星砂|Star sand|星砂|별 모래|Sable d’étoile|Arena estelar|Sternensand
白黒鈴|Twin bells|黑白铃|흑백 방울|Cloches jumelles|Campanas gemelas|Zwillingsglocken
分身札|Clone talisman|分身札|분신 부적|Talisman clone|Talismán clon|Klon-Talisman
風雷の紐|Storm cord|风雷之绳|풍뢰 끈|Cordon d’orage|Cordón de tormenta|Sturmschnur
墨刃|Ink blade|墨刃|먹 칼날|Lame d’encre|Hoja de tinta|Tuscheklinge
印籠|Inrō|印笼|인롱|Inrō|Inrō|Inrō
双門|Twin gates|双门|쌍문|Portes jumelles|Puertas gemelas|Zwillingstore
渦紋|Vortex crest|涡纹|소용돌이 문양|Emblème vortex|Emblema vórtice|Wirbelwappen
玉響|Jewel echo|玉响|옥의 울림|Écho de jade|Eco de joya|Juwelenecho
千鳥|Chidori|千鸟|치도리|Chidori|Chidori|Chidori
双珠|Twin beads|双珠|쌍구슬|Perles jumelles|Cuentas gemelas|Zwillingsperlen
龍紋|Dragon crest|龙纹|용 문양|Emblème dragon|Emblema dragón|Drachenwappen
方陣|Square formation|方阵|방진|Formation carrée|Formación cuadrada|Quadratformation
天雷|Sky thunder|天雷|천뢰|Tonnerre céleste|Trueno celeste|Himmelsdonner
神風|Divine wind|神风|신풍|Vent divin|Viento divino|Götterwind
龍王|Dragon king|龙王|용왕|Roi dragon|Rey dragón|Drachenkönig
星喰|Star eater|噬星|별 포식자|Dévoreur d’étoiles|Devorador de estrellas|Sternenfresser
月の双生|Moon twins|月之双生|달의 쌍둥이|Jumeaux lunaires|Gemelos lunares|Mondzwillinge
CPU同士の対局を観戦中|Watching a CPU match|正在观看电脑对决|CPU끼리 대국 관전 중|Observation d’une partie IA|Viendo una partida CPU|CPU-Partie ansehen
相手の石を挟めるマスをタップ|Tap a square that brackets opposing pieces|点击可夹住敌棋的格子|상대 돌을 끼울 수 있는 칸 탭|Touchez une case qui encadre l’adversaire|Toca una casilla que encierre rivales|Tippe auf ein Feld, das Gegner einschließt
黒が先手です|Black starts|黑方先手|흑 선공입니다|Noir commence|Empiezan negras|Schwarz beginnt
白が先手です|White starts|白方先手|백 선공입니다|Blanc commence|Empiezan blancas|Weiß beginnt
金枠のNに置くと、発動する石を選べます|Place on a gold N to choose the target piece|在金框N落子可选择发动棋子|금색 N에 놓으면 발동할 돌을 선택합니다|Posez sur un N doré pour choisir le pion cible|Coloca en N dorada para elegir la ficha objetivo|Setze auf goldenes N zum Zielwählen
右下が虹駒・NEXTのときは連携なし|No link if the preview is Rainbow or NEXT|右下预告为彩虹或NEXT时无联动|오른쪽 아래가 무지개 또는 NEXT면 연계 없음|Pas de liaison si l’aperçu est arc-en-ciel ou NEXT|Sin enlace si la previsión es arcoíris o NEXT|Keine Verknüpfung bei Regenbogen oder NEXT
盤上のNEXTに置いて、光る石を選択|Place on NEXT, then select a glowing piece|落在NEXT后选择发光棋子|NEXT에 놓고 빛나는 돌 선택|Posez sur NEXT puis choisissez un pion lumineux|Coloca en NEXT y elige una ficha luminosa|Setze auf NEXT, dann einen leuchtenden Stein wählen
稲妻マークに置くと、自分の石でNEXT発動|Place on the lightning mark to activate NEXT with your piece|落在闪电标记上以己棋发动NEXT|번개 표식에 놓고 내 돌로 NEXT 발동|Posez sur l’éclair pour activer NEXT avec votre pion|Coloca en el rayo para activar NEXT con tu ficha|Setze auf Blitz, um NEXT mit eigenem Stein zu aktivieren
石を置くと、また2回ズラせます|Place a piece to restore two shifts|落子后再次获得两次移动|돌을 놓으면 다시 2회 밀 수 있습니다|Posez un pion pour retrouver deux décalages|Coloca una ficha para recuperar dos movimientos|Setzen stellt zwei Verschiebungen wieder her
虹駒は得点外。通常の石が0枚で負け|Rainbow pieces do not score. Zero normal pieces means defeat.|彩虹棋不计分，普通己棋为零则败|무지개 돌은 점수 제외. 일반 돌 0개면 패배|Arc-en-ciel hors score. Aucun pion normal = défaite.|Arcoíris no puntúa. Sin fichas normales, pierdes.|Regenbogen zählt nicht. Null normale Steine bedeutet Niederlage.
置けないスキルはタップ、置けるものは長押し|Tap unavailable skills; hold playable skills|不能落子的技能点击，能落子的长按|놓을 수 없는 스킬은 탭, 가능한 스킬은 길게 누르기|Toucher compétence inaccessible, maintenir compétence jouable|Toca habilidades no disponibles; mantén las jugables|Nicht verfügbare Fähigkeiten tippen, spielbare halten
光るマスに置くか、矢印でズラす|Place on a glowing square or shift with arrows|在发光格落子或使用箭头移动|빛나는 칸에 놓거나 화살표로 밀기|Posez sur une case lumineuse ou décalez avec les flèches|Coloca en casilla luminosa o desplaza con flechas|Auf leuchtendes Feld setzen oder mit Pfeilen verschieben
タップで置く・スワイプでズラす|Tap to place · Swipe to shift|点击落子 · 滑动移动|탭으로 놓기 · 스와이프로 밀기|Toucher pour poser · Balayer pour décaler|Toca para colocar · Desliza para mover|Tippen zum Setzen · Wischen zum Verschieben
最新の保存を読み込めず、前回の保存から復元しました。|Latest save could not be loaded. Restored the previous save.|无法读取最新存档，已恢复上次存档。|최근 저장을 읽지 못해 이전 저장을 복원했습니다.|Dernière sauvegarde illisible. Précédente restaurée.|No se pudo cargar el último guardado. Se restauró el anterior.|Letzter Spielstand nicht lesbar. Vorheriger wiederhergestellt.
保存を読み込めませんでした。元のデータを別に保管し、新しい対局を開始します。|Save could not be loaded. Original data is retained separately; starting a new match.|无法读取存档。原始数据另行保留，开始新对局。|저장을 읽지 못했습니다. 원본 데이터를 따로 보관하고 새 대국을 시작합니다.|Sauvegarde illisible. Données originales conservées à part ; nouvelle partie.|No se pudo cargar. Se conserva el original por separado y se inicia una nueva partida.|Spielstand nicht lesbar. Original separat gesichert; neue Partie beginnt.
観戦した対局は戦績・図鑑・習得に加算されません。|Watched matches do not count toward stats, collection or mastery.|观战对局不计入战绩、图鉴或掌握。|관전 대국은 전적, 도감, 습득에 반영되지 않습니다.|Les parties observées ne comptent pas pour les statistiques, la collection ou la maîtrise.|Las partidas observadas no cuentan para estadísticas, colección ni dominio.|Beobachtete Partien zählen nicht für Statistik, Sammlung oder Meisterung.
それぞれ外見を選べます。出現率は標準です。|Each player can choose their appearance. Spawn odds are standard.|双方可选择外观，出现率为标准值。|각자 외형을 선택할 수 있습니다. 출현율은 기본입니다.|Chaque joueur choisit son apparence. Probabilités standard.|Cada jugador elige apariencia. Probabilidades estándar.|Jeder wählt sein Aussehen. Standardchancen.
ミッションクリア、または通常対局でスキルの出現・習得を増やすと外見が解放されます。|Unlock appearances by clearing missions or discovering and mastering skills in regular play.|完成任务或在普通对局发现、掌握技能，可解锁外观。|미션 클리어 또는 일반 대국에서 스킬 출현·습득을 늘리면 외형 해금.|Débloquez des apparences avec les missions ou en découvrant et maîtrisant des compétences en partie normale.|Desbloquea apariencias con misiones o descubriendo y dominando habilidades en partidas normales.|Schalte Aussehen durch Missionen oder Entdecken und Meistern im normalen Spiel frei.
次の1P対局で自分のズラしに反映されます。|Applies to your shifts in the next 1P match.|将在下一场单人对局中影响己方移动。|다음 1P 대국에서 내 밀기에 반영됩니다.|S’applique à vos décalages lors de la prochaine partie solo.|Se aplica a tus desplazamientos en la siguiente partida 1P.|Gilt für deine Verschiebungen in der nächsten Einzelpartie.
通常対局の戦績・図鑑には影響しません|Does not affect regular match stats or collection|不影响普通对局战绩与图鉴|일반 대국 전적과 도감에는 영향 없음|Sans effet sur les statistiques ou la collection normales|No afecta estadísticas ni colección normales|Kein Einfluss auf normale Statistik oder Sammlung
前のミッションをクリアしてください|Clear the previous mission first|请先完成上一任务|이전 미션을 먼저 클리어하세요|Terminez d’abord la mission précédente|Completa primero la misión anterior|Schließe zuerst die vorherige Mission ab
自分の手でスキルを発動すると、ここに並びます。|Skills you activate yourself appear here.|自己发动的技能显示在这里。|직접 발동한 스킬이 여기에 표시됩니다.|Vos compétences activées apparaissent ici.|Las habilidades que activas aparecen aquí.|Selbst ausgelöste Fähigkeiten erscheinen hier.
対局でスキルが出現すると、ここに並びます。|Skills that appear in matches are listed here.|对局中出现的技能显示在这里。|대국에서 출현한 스킬이 여기에 표시됩니다.|Les compétences apparues en partie s’affichent ici.|Las habilidades que aparecen en partidas se listan aquí.|In Partien erschienene Fähigkeiten werden hier angezeigt.
カード右上で通常版とNEXT版を切り替え|Switch between base and NEXT at the card’s upper right|在卡片右上切换普通版与NEXT版|카드 오른쪽 위에서 일반판과 NEXT판 전환|Alternez version normale et NEXT en haut à droite|Cambia entre normal y NEXT arriba a la derecha|Oben rechts zwischen Basis und NEXT wechseln
通常版に切り替え|Switch to base|切换普通版|일반판으로 전환|Passer à la version normale|Cambiar a versión normal|Zur Basis wechseln
NEXT版に切り替え|Switch to NEXT|切换NEXT版|NEXT판으로 전환|Passer à NEXT|Cambiar a NEXT|Zu NEXT wechseln
左右にスワイプしてページを切り替え|Swipe left or right to change pages|左右滑动切换页面|좌우 스와이프로 페이지 전환|Balayez pour changer de page|Desliza para cambiar de página|Wischen zum Seitenwechsel
クラシックはスキルなしで、ズラしあり／なしの2種類。|Classic has no skills and two variants: with or without shifts.|经典模式无技能，有移动与无移动两种。|클래식은 스킬 없이 밀기 있음·없음 두 종류입니다.|Classique sans compétences, avec ou sans décalage.|Clásico sin habilidades, con o sin desplazamientos.|Klassisch ohne Fähigkeiten, mit oder ohne Verschiebungen.
オートズラし|Auto Shift|自动移动|자동 밀기|Décalage auto|Desplazamiento automático|Auto-Schub
ズラし無限|Infinite Shift|无限移动|무한 밀기|Décalage infini|Desplazamiento infinito|Endlos schieben
交互ズラし|Alternate Shift|交替移动|교대 밀기|Alternance|Alternancia|Im Wechsel
タップで黒を置くと、自動で列がズレる|Tap to place black. A line shifts automatically.|点击放黑子后自动移动一行或一列|흑을 놓으면 줄이 자동으로 이동|Posez un noir, une ligne bouge automatiquement|Coloca una negra y una línea se mueve sola|Schwarz setzen, dann verschiebt sich eine Linie
ズラしだけ。黒は自動でスキルを優先して置く|Only shift. Black auto-plays, favoring skills.|只需移动，黑子自动优先落在技能上|밀기만 하세요. 흑은 스킬 우선 자동 배치|Décalez seulement. Les noirs visent les pouvoirs.|Solo desplaza. Las negras priorizan habilidades.|Nur schieben. Schwarz bevorzugt Fähigkeiten.
黒を置く → ズラす、を交互に繰り返す|Alternate placing black and shifting|交替放黑子和移动|흑 놓기와 밀기를 번갈아 진행|Alternez pose et décalage|Alterna colocar y desplazar|Abwechselnd setzen und schieben
黒を置く → 自動ズラし|Place black → auto shift|放黑子 → 自动移动|흑 놓기 → 자동 밀기|Pose → décalage auto|Coloca → movimiento automático|Setzen → Auto-Schub
列をズラす|Shift a line|移动一列|줄 밀기|Décaler|Desplaza|Schieben
黒を置く|Place black|放黑子|흑 놓기|Poser un noir|Coloca una negra|Schwarz setzen
黒を操作。反転1枚で＋2回復、連続反転で最大8倍。12手ごとに消費が増え、残量ゼロで終了。詰まったら得点を引き継いで次の盤へ。|Play black. +2 per flip, up to ×8 for streaks. Cost rises every 12 moves. Keep your score across boards until energy runs out.|执黑。每翻一子恢复2，连击最高8倍。每12手消耗增加，换盘保留分数，能量耗尽结束。|흑으로 플레이. 반전마다 +2, 연속 최대 8배. 12수마다 비용 증가. 점수는 유지되고 에너지가 없으면 종료.|Noirs. +2 par retournement, séries ×8 max. Coût accru tous les 12 coups. Score conservé entre plateaux jusqu’à épuisement.|Negras. +2 por volteo, rachas hasta ×8. El coste sube cada 12 jugadas. Conserva puntos entre tableros hasta agotar la energía.|Schwarz. +2 pro Wendung, Serien bis ×8. Kosten steigen alle 12 Züge. Punkte bleiben bis zum Energieende erhalten.
黒でCPUに挑戦|Play black vs CPU|执黑对战电脑|흑으로 CPU에 도전|Noirs contre CPU|Negras contra CPU|Schwarz gegen CPU
通常の6×6盤。黒の手だけに制限があります。|Standard 6×6 board. Only black has limits.|标准6×6棋盘，仅限制黑方。|기본 6×6 보드에서 흑만 제한됩니다.|Plateau 6×6. Seuls les noirs sont limités.|Tablero 6×6. Solo se limitan las negras.|6×6-Brett. Nur Schwarz ist eingeschränkt.
石を置けるのは3回。ズラした回数が得点|Place up to 3 times. Each shift scores.|最多落子3次，每次移动得1分|놓기는 3번까지. 밀 때마다 득점|3 poses maximum. Chaque décalage rapporte un point.|Máximo 3 fichas. Cada movimiento de fila suma.|Maximal 3 Steine setzen. Jeder Schub zählt.
毎手5秒。石を置いた回数が得点。ズラし禁止|5s per turn. Score per placement. No shifts.|每手5秒，落子得分，禁止移动|한 수에 5초. 놓을 때마다 득점. 밀기 금지|5 s par tour. Un point par pose. Pas de décalage.|5 s por turno. Un punto por ficha. Sin desplazar.|5 s pro Zug. Jeder gesetzte Stein zählt. Kein Schieben.
置ける回数|Placements left|剩余落子次数|남은 놓기|Poses restantes|Fichas restantes|Setzen übrig
制限内で打てる手がありません|No allowed moves left|没有符合规则的走法|가능한 수가 없습니다|Aucun coup autorisé|No quedan jugadas válidas|Kein erlaubter Zug übrig
盤がいっぱいになりました。|The board is full.|棋盘已满。|보드가 가득 찼습니다.|Le plateau est plein.|El tablero está lleno.|Das Feld ist voll.
列や行をスワイプしてズラそう|Swipe rows or columns to shift|滑动行列进行移动|행과 열을 스와이프로 밀기|Balayez les lignes ou colonnes|Desliza filas o columnas|Reihen oder Spalten wischen
1スワイプで1個追加。縦横3個以上で消去。手数が伸びるほど種類が増えます。点線が次の出現位置です。|One piece per swipe. Match three or more in a row or column to remove them. More types appear as moves increase. Dotted outline marks the next spawn.|每滑动一次增加一枚棋子，横竖三个以上即可消除。步数越多种类越多，虚线标记下个出现位置。|스와이프당 돌 하나 추가. 가로·세로 3개 이상 제거. 수가 늘수록 종류가 증가합니다. 점선은 다음 출현 위치입니다.|Un pion par balayage. Alignez trois pions ou plus. Plus de types avec les coups. Les pointillés indiquent la prochaine apparition.|Una ficha por deslizamiento. Junta tres o más en línea. Más tipos con más jugadas. El contorno punteado indica la próxima aparición.|Ein Stein pro Wischen. Drei oder mehr in Reihe oder Spalte entfernen. Mehr Typen mit mehr Zügen. Gestrichelte Linie zeigt das nächste Feld.
盤が自動でズレる。光る星の駒だけをタップ！|The board shifts automatically. Tap only the glowing star!|棋盘自动移动，只点击发光星形棋子！|보드가 자동으로 밀립니다. 빛나는 별 돌만 탭!|Le plateau bouge seul. Touchez uniquement l’étoile lumineuse !|El tablero se mueve solo. ¡Toca solo la estrella luminosa!|Das Feld verschiebt sich automatisch. Tippe nur auf den leuchtenden Stern!
光った星の駒をタップ|Tap the glowing star piece|点击发光星形棋子|빛나는 별 돌 탭|Touchez l’étoile lumineuse|Toca la estrella luminosa|Leuchtenden Stern antippen
成功すると駒が増え、ズレる速さも上がります。ミスタップか時間切れで終了。|Each success adds pieces and increases shift speed. A wrong tap or timeout ends the game.|成功后棋子增加且移动加速，误触或超时结束。|성공할수록 돌과 이동 속도가 증가합니다. 오탭 또는 시간 초과 시 종료.|Chaque succès ajoute des pions et accélère le décalage. Erreur ou délai expiré : fin.|Cada acierto añade fichas y aumenta la velocidad. Error o tiempo agotado: fin.|Jeder Treffer fügt Steine hinzu und erhöht das Tempo. Fehltipp oder Zeitablauf beendet das Spiel.
広告とプライバシー|Ads & Privacy|广告与隐私|광고 및 개인정보|Publicité et confidentialité|Anuncios y privacidad|Werbung & Datenschutz
購入を復元|Restore purchases|恢复购买|구매 복원|Restaurer les achats|Restaurar compras|Käufe wiederherstellen
プライバシー設定|Privacy settings|隐私设置|개인정보 설정|Paramètres de confidentialité|Privacidad|Datenschutzeinstellungen
広告の同意設定を確認|Review ad consent|检查广告同意设置|광고 동의 설정 확인|Vérifier le consentement publicitaire|Revisar consentimiento de anuncios|Werbeeinwilligung prüfen
広告解除済み|Ads removed|已移除广告|광고 제거됨|Publicités supprimées|Anuncios eliminados|Werbung entfernt
シェア|Share|分享|공유|Partager|Compartir|Teilen
説明を左に表示。もう一度タップで閉じる|Details appear on the left. Tap again to close.|在左侧显示说明，再点关闭。|왼쪽에 설명 표시. 다시 탭하여 닫기.|Détails à gauche. Touchez à nouveau pour fermer.|Detalles a la izquierda. Toca otra vez para cerrar.|Details links. Erneut tippen zum Schließen.
または |or |或|또는 |ou |o |oder 
＋%は基本率に対する増加。白黒駒は合計の追加確率（色は半々）。同系統は合算・上限+160%、白黒駒は15%。増えた分は他の種類から差し引きます。CPUのズラしは標準率。盤上に出たアイテムは両者が使えます。クラシック・ミッション・2P・観戦は対象外。|+% increases base odds. Black/white pieces use an added total probability split evenly. Same-family bonuses combine, capped at +160%; pieces at 15%. Increases reduce other probabilities. CPU uses standard odds. Both players can use spawned items. Not applied to Classic, missions, 2P or watching.|+%为基础概率增幅。黑白棋使用额外总概率，各色各半。同类加成叠加，上限+160%，黑白棋15%。增加部分从其他类型扣除。电脑使用标准概率。出现的道具双方可用。经典、任务、双人和观战不适用。|+%는 기본 확률 대비 증가량입니다. 흑백 돌은 추가 확률 합계이며 색은 절반씩입니다. 같은 계통은 합산해 +160%, 흑백 돌은 15% 상한입니다. 증가량은 다른 종류에서 차감합니다. CPU는 기본 확률이며 나온 아이템은 양쪽이 사용합니다. 클래식, 미션, 2P, 관전 제외.|+% augmente la probabilité de base. Pions noirs/blancs : probabilité ajoutée, couleurs à parts égales. Bonus cumulés par famille, maximum +160 %, pions 15 %. Les autres probabilités diminuent. IA standard. Objets utilisables par les deux joueurs. Hors Classique, missions, 2P et observation.|+% aumenta la probabilidad base. Fichas blancas/negras: probabilidad extra total, mitad cada color. Bonos de familia se suman hasta +160%; fichas 15%. El aumento reduce otras probabilidades. CPU estándar. Ambos usan los objetos aparecidos. No aplica a Clásico, misiones, 2P ni observación.|+% erhöht die Grundchance. Schwarz/Weiß-Steine: zusätzliche Gesamtchance, beide Farben halbiert. Boni gleicher Familie bis +160 %, Steine 15 %. Erhöhung reduziert andere Chancen. CPU-Standardchance. Beide nutzen erschienene Gegenstände. Nicht für Klassisch, Missionen, 2P oder Zuschauen.
黒が白を上回れば成功。もう一度！|Beat white with black. Try again!|黑方超过白方即成功，再试一次！|흑이 백을 앞서면 성공. 다시 도전!|Noir doit dépasser blanc. Réessayez !|Supera a blancas con negras. ¡Reintenta!|Schwarz muss Weiß überholen. Erneut versuchen!
黒の番。どの列をズラせば逆転できる？|Black’s turn. Which line can turn the game around?|黑方回合，移动哪一行列才能逆转？|흑 차례. 어느 줄을 밀면 역전할 수 있을까요?|Tour des noirs. Quelle ligne décaler pour remonter ?|Turno de negras. ¿Qué línea permite remontar?|Schwarz am Zug. Welche Reihe bringt die Wende?
黒で1手。白より多くしよう|One move as black. Finish ahead of white.|黑方一步，超越白方。|흑으로 한 수. 백보다 많게 만들기.|Un coup noir pour dépasser blanc.|Una jugada de negras para superar blancas.|Ein schwarzer Zug: Weiß überholen.
初陣|First battle|初阵|첫 출전|Premier combat|Primer combate|Erste Schlacht
CPU戦で初勝利|First CPU win|首次人机胜利|CPU전 첫 승리|Première victoire IA|Primera victoria CPU|Erster CPU-Sieg
十番勝負|Ten victories|十番胜负|열 번 승부|Dix victoires|Diez victorias|Zehn Siege
CPU戦で10勝|Win 10 CPU matches|人机获胜10次|CPU전 10승|10 victoires contre IA|10 victorias contra CPU|10 CPU-Siege
連鎖職人|Chain artisan|连锁工匠|연쇄 장인|Artisan des chaînes|Artesano de cadenas|Kettenmeister
CPU戦で自分が3連鎖|Make a 3-chain vs CPU|人机对战完成3连锁|CPU전에서 3연쇄|Chaîne de 3 contre IA|Cadena de 3 contra CPU|3er-Kette gegen CPU
読みの達人|Strategist|预判达人|읽기의 달인|Stratège|Estratega|Stratege
強いCPUに勝利|Defeat hard CPU|击败困难电脑|어려운 CPU 승리|Battre l’IA difficile|Vence CPU difícil|Schwere CPU besiegen
逆転の芽|Sprout of reversal|逆转之芽|역전의 싹|Germe de remontée|Brote de remontada|Wendekeim
ミッションを1問クリア|Clear one mission|完成一项任务|미션 하나 클리어|Terminer une mission|Completa una misión|Eine Mission abschließen
逆転王|Comeback king|逆转王|역전왕|Roi des remontées|Rey de remontadas|König der Wende
ミッション#12クリア|Clear mission #12|完成任务#12|미션 #12 클리어|Terminer mission #12|Completa misión #12|Mission #12 abschließen
獲得した称号を選ぶと対局結果に表示されます|Choose an earned title to display in results.|选择已获得的称号显示于结果。|획득한 칭호를 선택하면 결과에 표시됩니다.|Choisissez un titre gagné pour les résultats.|Elige un título ganado para los resultados.|Wähle einen erworbenen Titel für Ergebnisse.
タップで通常版へ|Tap for base|点击切换普通版|탭하여 일반판으로|Toucher pour la version normale|Toca para versión normal|Tippen für Basis
タップでNEXT版へ|Tap for NEXT|点击切换NEXT版|탭하여 NEXT판으로|Toucher pour NEXT|Toca para NEXT|Tippen für NEXT
通常版に切り替えます|Switch to base version|切换至普通版|일반판으로 전환합니다|Passe à la version normale|Cambia a versión normal|Wechselt zur Basisversion
NEXT版に切り替えます|Switch to NEXT version|切换至NEXT版|NEXT판으로 전환합니다|Passe à NEXT|Cambia a NEXT|Wechselt zur NEXT-Version
左右にスワイプして出現済みのスキルを表示|Swipe to browse discovered skills|左右滑动浏览已出现技能|좌우 스와이프로 출현 스킬 보기|Balayez pour parcourir les compétences découvertes|Desliza para explorar habilidades descubiertas|Wischen für entdeckte Fähigkeiten
黒が挟んで反転|Black brackets and flips|黑方夹住并翻转|흑이 끼워 뒤집기|Noir encadre et retourne|Negras encierran y voltean|Schwarz schließt ein und wendet
発動後|After activation|发动后|발동 후|Après activation|Tras activar|Nach Aktivierung
赤・三角|Red · Triangle|红 · 三角|빨강 · 삼각형|Rouge · Triangle|Rojo · Triángulo|Rot · Dreieck
青・丸|Blue · Circle|蓝 · 圆|파랑 · 원|Bleu · Cercle|Azul · Círculo|Blau · Kreis
黄・ひし形|Yellow · Diamond|黄 · 菱形|노랑 · 마름모|Jaune · Losange|Amarillo · Rombo|Gelb · Raute
緑・十字|Green · Cross|绿 · 十字|초록 · 십자|Vert · Croix|Verde · Cruz|Grün · Kreuz
紫・四角|Purple · Square|紫 · 方形|보라 · 사각형|Violet · Carré|Morado · Cuadrado|Violett · Quadrat
桃・ハート|Pink · Heart|粉 · 心形|분홍 · 하트|Rose · Cœur|Rosa · Corazón|Rosa · Herz
水色・六角形|Sky blue · Hexagon|浅蓝 · 六边形|하늘 · 육각형|Bleu ciel · Hexagone|Celeste · Hexágono|Hellblau · Sechseck
白・星|White · Star|白 · 星形|흰색 · 별|Blanc · Étoile|Blanco · Estrella|Weiß · Stern
盤面。上下左右にスワイプ|Board. Swipe in any direction.|棋盘。上下左右滑动。|보드. 상하좌우 스와이프.|Plateau. Balayez dans les quatre directions.|Tablero. Desliza en cualquier dirección.|Spielfeld. In alle Richtungen wischen.
両者とも置けないため、ズラしを1回追加|Neither can place; one shift added|双方无法落子，增加一次移动|양쪽 모두 놓을 수 없어 밀기 1회 추가|Aucune pose possible, un décalage ajouté|Nadie puede colocar, se añade un desplazamiento|Keiner kann setzen, eine Verschiebung hinzugefügt
置けません。最後の1回をズラそう|Cannot place. Use the last shift.|无法落子，使用最后一次移动。|놓을 수 없습니다. 마지막 밀기를 사용하세요.|Pose impossible. Utilisez le dernier décalage.|No puedes colocar. Usa el último desplazamiento.|Setzen unmöglich. Letzte Verschiebung nutzen.
置けません。列をズラそう|Cannot place. Shift a line.|无法落子，请移动行列。|놓을 수 없습니다. 줄을 밀어 보세요.|Pose impossible. Décalez une ligne.|No puedes colocar. Desplaza una línea.|Setzen unmöglich. Reihe verschieben.
石を置くとズラしが復活|Placing restores shifts|落子恢复移动次数|돌을 놓으면 밀기 회복|Poser rétablit les décalages|Colocar restaura desplazamientos|Setzen stellt Verschiebungen wieder her
あなたは白・後手|You are white · Second|你是白方 · 后手|당신은 백 · 후공|Vous êtes blanc · Second|Eres blancas · Segundo|Du bist Weiß · Zweiter
あなたは黒・先手|You are black · First|你是黑方 · 先手|당신은 흑 · 선공|Vous êtes noir · Premier|Eres negras · Primero|Du bist Schwarz · Erster
連鎖成功！|Chain!|连锁成功！|연쇄 성공!|Chaîne !|¡Cadena!|Kette!
スキル発動|Skill activated|技能发动|스킬 발동|Compétence activée|Habilidad activada|Fähigkeit aktiviert
逆転成功！|Comeback!|逆转成功！|역전 성공!|Remontée !|¡Remontada!|Wende!
白の応手|White responds|白方应对|백 응수|Blanc répond|Responden blancas|Weiß antwortet
逆転レッスン|Comeback lesson|逆转课程|역전 레슨|Leçon de remontée|Lección de remontada|Wendelektion
ズラす練習へ|Practice shifting|练习移动|밀기 연습으로|S’entraîner au décalage|Practica desplazamientos|Verschieben üben
直前の列を逆向きには戻せません|You cannot immediately reverse the last shift|不能立即反向移动上一行列|직전 이동을 반대로 되돌릴 수 없습니다|Impossible d’inverser le dernier décalage|No se puede invertir el último movimiento|Letzte Verschiebung nicht umkehrbar
同じ色で挟むと相手の石が裏返ります|Bracketing with your color flips opposing pieces|同色夹住敌棋即可翻转|같은 색으로 끼우면 상대 돌이 뒤집힙니다|Encadrer avec votre couleur retourne l’adversaire|Encerrar con tu color voltea rivales|Einschließen mit eigener Farbe wendet Gegner
ズラしは両者で連続2回。置くと復活！|Two shared shifts in a row. Place to restore!|双方连续共享两次移动，落子恢复！|양쪽 연속 2회 밀기. 놓으면 회복!|Deux décalages partagés. Posez pour les rétablir !|Dos desplazamientos compartidos. ¡Coloca para restaurar!|Zwei gemeinsame Verschiebungen. Setzen stellt sie wieder her!
着手前|Before move|落子前|착수 전|Avant le coup|Antes de jugar|Vor dem Zug
一手再生|Play one move|播放一步|한 수 재생|Rejouer un coup|Reproducir una jugada|Einen Zug abspielen
続きへ|Continue|继续|계속|Continuer|Continuar|Fortfahren
連続再生|Play continuously|连续播放|연속 재생|Lecture continue|Reproducción continua|Durchgehend abspielen
練習を閉じる|Close practice|关闭练习|연습 닫기|Fermer l’exercice|Cerrar práctica|Übung schließen
白も一列ズラします|White shifts a line too|白方也移动一行列|백도 한 줄 밀기|Blanc décale aussi une ligne|Blancas desplazan una línea|Weiß verschiebt auch eine Reihe
連携専用|Link only|仅联动|연계 전용|Liaison uniquement|Solo enlace|Nur Verknüpfung
盤面に出るか、連携で発動すると判明します|Revealed when it appears or activates in a link|出现在棋盘或联动发动后揭晓|보드에 출현하거나 연계 발동하면 공개|Révélée à l’apparition ou à l’activation liée|Se revela al aparecer o activarse enlazada|Enthüllt bei Erscheinung oder verknüpfter Aktivierung
タップで閉じる|Tap to close|点击关闭|탭하여 닫기|Toucher pour fermer|Toca para cerrar|Tippen zum Schließen
観戦結果は戦績・図鑑に加算されません|Watched results do not count toward stats or collection|观战结果不计入战绩与图鉴|관전 결과는 전적·도감에 반영되지 않습니다|Les résultats observés ne comptent pas pour statistiques ou collection|Los resultados observados no cuentan para estadísticas ni colección|Beobachtete Ergebnisse zählen nicht zur Statistik oder Sammlung
次は白が先手|White starts next|下局白方先手|다음은 백 선공|Blanc commence ensuite|Blancas empiezan después|Weiß beginnt als Nächstes
次は黒が先手|Black starts next|下局黑方先手|다음은 흑 선공|Noir commence ensuite|Negras empiezan después|Schwarz beginnt als Nächstes
{0}個消去！|{0} cleared!|消除 {0} 个！|{0}개 제거!|{0} effacés !|¡{0} eliminadas!|{0} entfernt!
{0}の連鎖  黒 {1}  白 {2}|{0} chain · Black {1} · White {2}|{0}连锁 · 黑 {1} · 白 {2}|{0} 연쇄 · 흑 {1} · 백 {2}|Chaîne {0} · Noir {1} · Blanc {2}|Cadena {0} · Negro {1} · Blanco {2}|{0}-Kette · Schwarz {1} · Weiß {2}
{0}  黒 {1} − {2} 白|{0}  Black {1} − {2} White|{0} 黑 {1} − {2} 白|{0} 흑 {1} − {2} 백|{0} Noir {1} − {2} Blanc|{0} Negro {1} − {2} Blanco|{0} Schwarz {1} − {2} Weiß
点差 {0}|Gap {0}|分差 {0}|점수 차 {0}|Écart {0}|Diferencia {0}|Abstand {0}
{0}最高 {1} COMBO|{0} best {1} COMBO|{0}最高 {1} COMBO|{0} 최고 {1} COMBO|{0} max {1} COMBO|{0} máximo {1} COMBO|{0} max {1} COMBO
黒 最大＋{0}|Black max +{0}|黑最大 +{0}|흑 최대 +{0}|Noir max +{0}|Negro máx +{0}|Schwarz max +{0}
白 最大＋{0}|White max +{0}|白最大 +{0}|백 최대 +{0}|Blanc max +{0}|Blanco máx +{0}|Weiß max +{0}
虹駒{0}枚は得点外|{0} rainbow pieces do not score|{0}枚彩虹棋不计分|무지개 돌 {0}개 점수 제외|{0} pions arc-en-ciel hors score|{0} fichas arcoíris no puntúan|{0} Regenbogensteine zählen nicht
{0}CPUの強さ|{0} CPU difficulty|{0}方电脑难度|{0} CPU 난이도|Difficulté IA {0}|Dificultad CPU {0}|{0} CPU-Stärke
{0}は置けないためパス|{0} passes (cannot place)|{0}无法落子，跳过|{0} 놓을 수 없어 패스|{0} passe (pose impossible)|{0} pasa (sin casillas)|{0} passt (kein Setzen)
{0}は置けず、ズラせないためパス|{0} passes (cannot place or shift)|{0}无法落子或移动，跳过|{0} 놓거나 밀 수 없어 패스|{0} passe (pose et décalage impossibles)|{0} pasa (sin colocar ni mover)|{0} passt (weder Setzen noch Verschieben)
購入を確認できません。購入の復元をお試しください。|Could not verify purchase. Try restoring purchases.|无法确认购买，请尝试恢复。|구매 확인 실패. 구매 복원을 시도하세요.|Achat non vérifié. Essayez de restaurer.|No se pudo verificar. Intenta restaurar.|Kauf nicht bestätigt. Wiederherstellung versuchen.
購入の承認を待っています。|Waiting for purchase approval.|等待购买批准。|구매 승인 대기 중입니다.|En attente d’approbation.|Esperando aprobación.|Warte auf Kaufgenehmigung.
購入を完了できませんでした。|Purchase could not be completed.|无法完成购买。|구매를 완료하지 못했습니다.|Achat impossible.|No se pudo completar la compra.|Kauf nicht abgeschlossen.
広告解除を復元しました。|Ad removal restored.|已恢复广告移除。|광고 제거를 복원했습니다.|Suppression des publicités restaurée.|Eliminación de anuncios restaurada.|Werbeentfernung wiederhergestellt.
復元できる購入はありませんでした。|No purchases to restore.|没有可恢复的购买。|복원할 구매가 없습니다.|Aucun achat à restaurer.|No hay compras que restaurar.|Keine Käufe zur Wiederherstellung.
購入を復元できませんでした。|Could not restore purchases.|无法恢复购买。|구매 복원에 실패했습니다.|Impossible de restaurer les achats.|No se pudieron restaurar compras.|Käufe konnten nicht wiederhergestellt werden.
通信状況をご確認のうえ、もう一度お試しください。|Check your connection and try again.|请检查网络连接后重试。|연결을 확인하고 다시 시도하세요.|Vérifiez votre connexion puis réessayez.|Comprueba la conexión e inténtalo de nuevo.|Verbindung prüfen und erneut versuchen.
現在、追加の同意手続きはありません。|No additional consent is required now.|当前无需额外同意。|추가 동의 절차가 없습니다.|Aucun consentement supplémentaire requis.|No se requiere consentimiento adicional.|Keine weitere Einwilligung erforderlich.
プライバシー設定を開けませんでした。|Could not open privacy settings.|无法打开隐私设置。|개인정보 설정을 열지 못했습니다.|Impossible d’ouvrir les paramètres de confidentialité.|No se pudo abrir privacidad.|Datenschutzeinstellungen konnten nicht geöffnet werden.
テスト版・広告と購入はテスト用です|Test version · Ads and purchases are for testing|测试版 · 广告与购买仅用于测试|테스트 버전 · 광고 및 구매는 테스트용|Version test · Publicités et achats de test|Versión de prueba · Anuncios y compras de prueba|Testversion · Werbung und Käufe nur zu Testzwecken
購入状況の確認が完了するまで、広告表示と新規購入を停止します。|Ads and new purchases are paused until purchase status is verified.|购买状态确认前暂停广告及新购买。|구매 상태 확인 전까지 광고 및 신규 구매를 중지합니다.|Publicités et nouveaux achats suspendus jusqu’à vérification.|Anuncios y nuevas compras pausados hasta verificar.|Werbung und neue Käufe pausieren bis zur Kaufprüfung.
広告解除の価格を再取得|Reload ad removal price|重新获取移除广告价格|광고 제거 가격 다시 조회|Recharger le prix sans publicité|Recargar precio sin anuncios|Preis für Werbeentfernung neu laden
広告を解除・買い切り {0}|Remove ads · One-time purchase {0}|移除广告 · 一次性购买 {0}|광고 제거 · 일회 구매 {0}|Supprimer publicités · Achat unique {0}|Quitar anuncios · Compra única {0}|Werbung entfernen · Einmalkauf {0}
CPU戦の再戦時に限り、3局ごとに最大1回、10分以上あけて広告が表示されます。|Ads appear only on CPU rematches, at most once every three matches and at least ten minutes apart.|仅人机再战时显示广告，每三局最多一次，间隔至少十分钟。|CPU 재대전에서만 3판당 최대 1회, 10분 이상 간격으로 광고가 표시됩니다.|Publicités uniquement en revanche contre IA, au plus une fois toutes les trois parties et espacées de dix minutes.|Anuncios solo al repetir contra CPU, máximo cada tres partidas y con diez minutos de intervalo.|Werbung nur bei CPU-Revanche, höchstens alle drei Partien und mindestens zehn Minuten Abstand.
Googleによるデータの使用|Google’s use of data|Google 数据使用|Google의 데이터 사용|Utilisation des données par Google|Uso de datos de Google|Datennutzung durch Google
または {0}|or {0}|或 {0}|또는 {0}|ou {0}|o {0}|oder {0}
"""#
}

#if DEBUG
// Development builds only. Release, TestFlight and App Store builds never
// compile this block, so there is nothing to hide before submission.
extension Archive {
    mutating func unlockEverything() {
        discovered = Set(Item.allCases.filter(\.isCollectible))
        mastered = discovered
        nextDiscoveries = Set(Item.allCases.filter(\.isPayload))
        nextMastered = nextDiscoveries
        highestSize = 8
        if classicSeed == nil { classicSeed = 1 }
        // Opens Ultra without inventing wins in the player's record.
        if stats[Level.ultra.rawValue] == nil { stats[Level.ultra.rawValue] = Stats() }
    }
}
extension MissionProgress {
    mutating func unlockEverything() {
        clearedCount = MissionCatalog.count
        highestAppeared = 100
        highestMastered = 100
    }
}
#endif
