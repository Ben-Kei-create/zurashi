import SwiftUI

struct Arena: View {
    let board:Board
    let frame:Frame?
    let progress:Double
    let moves:[Int]
    let slides:[Slide]
    var blocked:Slide? = nil
    var guided = false
    var guides = true
    var castCells: [Int] = []
    var selected: Int? = nil
    var explain: (Int?) -> Void = { _ in }
    var release: (Double) -> Void = { _ in }
    var carry = 0.0
    var appearance = MissionAppearance.standard
    var localStyle: LocalMatchStyle? = nil
    @State private var drag = 0.0
    let play:(Action)->Void
    @State private var info: Int?
    @GestureState private var touch: Int? = nil
    @State private var moved = false
    @State private var candidate: Slide?
    @State private var lockNotice = 0
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilityReduceMotion) private var reduced

    private var dimension:Int { board.size + 2 }
    var body:some View {
        Canvas { g,size in
            let scale = size.width / CGFloat(BoardMetrics(size:board.size).canvasSide)
            g.scaleBy(x:scale,y:scale)
            paint(&g)
        }
        .aspectRatio(1,contentMode:.fit)
        .overlay {
            GeometryReader { geo in
                let u = geo.size.width/CGFloat(dimension)
                ForEach(0..<(dimension*dimension),id: \.self) { n in
                    let x = n%dimension, y = n/dimension
                    let i = (y-1)*board.size+x-1
                    if x>0 && x<=board.size && y>0 && y<=board.size {
                        let token = board.token(at:i)
                        Color.clear.contentShape(Rectangle())
                            .background {
                                if castCells.contains(i) {
                                    Circle().stroke(appearance.accentColor,lineWidth:3).padding(2)
                                        .shadow(color:appearance.accentColor,radius:4)
                                } else if guides && moves.contains(i) {
                                    PlacementGuide(onItem:board.items[i] != nil,accent:appearance.accentColor)
                                        .transition(.opacity)
                                }
                            }
                            .animation(guideFade(reduced),value:guides && moves.contains(i))
                            .gesture(input(i, unit:u))
                            .accessibilityElement()
                            .accessibilityLabel(GameText.text("\(y)行\(x)列\(castCells.contains(i) ? "で発動" : moves.contains(i) ? "に置く" : "")、\(token?.rawValue ?? "") \(token?.detail ?? "通常")"))
                            .accessibilityAddTraits(.isButton)
                            .accessibilityHidden(!castCells.contains(i) && !moves.contains(i) && token == nil && !(selected != nil && board.stones[i] != 0))
                            .accessibilityAction { tap(i) }
                            .frame(width:u,height:u).position(x:(CGFloat(x)+0.5)*u,y:(CGFloat(y)+0.5)*u)
                    } else if (x>0 && x<=board.size) || (y>0 && y<=board.size) {
                        let edge = x==0 ? 0 : x==dimension-1 ? 1 : y==0 ? 2 : 3
                        let s = Slide(edge:edge,line:(edge<2 ? y : x)-1)
                        let locked = blocked == s
                        let enabled = (guides || voiceOver) && (slides.contains(s) || locked)
                        ZStack {
                            DirectionGuide(edge:edge,visible:guides,enabled:enabled,
                                           locked:locked,hot:emphasized(s),appearance:appearance)
                                .accessibilityHidden(true)
                            if enabled {
                                Button {
                                    if locked { lockNotice += 1 } else { play(.slide(s)) }
                                } label: { Color.clear.contentShape(Rectangle()) }
                                    .accessibilityLabel(GameText.text(locked ? "ロック中。直前のズラしは逆に戻せません" : "\(s.line+1)番を\(["右","左","下","上"][edge])へ"))
                            }
                        }.frame(width:u,height:u).position(x:(CGFloat(x)+0.5)*u,y:(CGFloat(y)+0.5)*u)
                    }
                }
            }.buttonStyle(.plain)
        }
        .overlay {
            if lockNotice != 0 && blocked != nil && frame == nil {
                HStack(spacing:6) {
                    MenuEmblem(name:"lock.fill").frame(width:24,height:24)
                    Text(GameText.text("直前のズラしは逆に戻せません"))
                }
                    .font(.lubri(16)).foregroundStyle(neon)
                    .padding(12).background(ink,in:Capsule())
                    .overlay { Capsule().stroke(neon,lineWidth:1) }
                    .allowsHitTesting(false)
            }
        }
        .task(id:lockNotice) {
            guard lockNotice != 0 else { return }
            do { try await Task.sleep(for:.seconds(1.7)) } catch { return }
            lockNotice = 0
        }
        .onChange(of:blocked) { lockNotice = 0 }
        .task(id: touch) {
            guard castCells.isEmpty, let i = touch, frame == nil, board.token(at:i) != nil else { return }
            do { try await Task.sleep(for:.milliseconds(320)) } catch { return }
            if touch == i && !moved && !Task.isCancelled { info = i; explain(i) }
        }
        .onChange(of: touch) { _, value in
            if value == nil { info = nil; moved = false; candidate = nil }
        }
        .onChange(of: board) { info = nil; candidate = nil }
    }

    private func tap(_ i: Int) {
        if !castCells.isEmpty {
            if castCells.contains(i) { play(.cast(i)) }
            return
        }
        if moves.contains(i) {
            explain(nil)
            play(.land(i))
        } else if board.token(at:i) != nil && selected != i {
            explain(i)
        } else {
            explain(nil)
        }
    }

    private func input(_ i: Int, unit: CGFloat) -> some Gesture {
        func direction(_ d: CGSize) -> Slide? {
            Slide.swipe(cell:i, dx:Double(d.width), dy:Double(d.height), unit:Double(unit),size:board.size)
        }
        return DragGesture(minimumDistance:0)
            .updating($touch) { _, state, _ in state = i }
            .onChanged { value in
                guard frame == nil, info == nil else { return }
                let d = value.translation
                if max(abs(d.width),abs(d.height)) > 9 { moved = true }
                let distance = max(abs(d.width),abs(d.height))
                drag = min(0.94,Double(distance / max(1,unit)))
                let boost = max(1,unit / max(1,distance))
                candidate = distance > 7 ? direction(CGSize(width:d.width*boost,height:d.height*boost))
                    .flatMap { slides.contains($0) ? $0 : nil } : nil
            }
            .onEnded { value in
                defer { info = nil; moved = false; candidate = nil }
                if info != nil { return }
                guard frame == nil else { return }
                let d = value.translation
                if let slide = direction(d), slides.contains(slide) {
                    if !reduced { release(drag) }
                    play(.slide(slide))
                } else if let blocked, direction(d) == blocked {
                    lockNotice += 1
                } else if !moved && max(abs(d.width),abs(d.height)) <= 9 {
                    tap(i)
                }
            }
    }

    private func emphasized(_ slide: Slide) -> Bool {
        switch frame?.action {
        case .slide(let moving): return moving == slide
        case .trigger(_,let item): return item.sweep == slide.edge
        default: return (touch != nil && candidate == slide) || (guided && slides.contains(slide))
        }
    }

    func paint(_ g:inout GraphicsContext) {
        let t = progress
        let preview = touch != nil && frame == nil && !reduced ? candidate : nil
        let b = frame?.before ?? board
        var slide:Slide?
        if case .slide(let s) = frame?.action { slide = s }
        var sweeping = false
        if case .trigger(_,let kind) = frame?.action, let edge = kind.sweep {
            slide = Slide(edge:edge,line:0)
            sweeping = true
        }
        let side = b.size
        let metrics = BoardMetrics(size:side)
        let span = CGFloat(metrics.gridSide)
        let middle = CGFloat(metrics.canvasSide/2)
        func point(_ i:Int)->CGPoint { CGPoint(x:150+i%side*100,y:150+i/side*100) }
        func box(_ p:CGPoint,_ w:Double,_ h:Double,_ r:Double)->Path {
            Path(roundedRect:CGRect(x:p.x-w/2,y:p.y-h/2,width:w,height:h),cornerRadius:r)
        }
        let mid = CGPoint(x:middle,y:middle)
        let grid = box(mid,metrics.rimRadius*2,metrics.rimRadius*2,metrics.rimCornerRadius)
        g.fill(grid,with:.color(appearance.boardBase(classic:b.classic)))
        g.stroke(grid,with:.color(ivory.opacity(0.55)),lineWidth:3)
        for i in b.stones.indices {
            let p = point(i)
            let cell = b.classic ? box(p,98,98,0) : box(p,96,96,11)
            if b.classic {
                g.fill(cell,with:.color(appearance.cellColor(classic:true)))
                continue
            }
            g.fill(cell,with:.color(appearance.cellColor()))
            g.stroke(cell,with:.color(ivory.opacity(0.24)),lineWidth:2)
        }
        if b.classic {
            for x in [300,700] {
                for y in [300,700] {
                    g.fill(Path(ellipseIn:CGRect(x:x-7,y:y-7,width:14,height:14)),with:.color(ink))
                }
            }
        }
        if let s = candidate, touch != nil, frame == nil {
            let row = s.dx != 0
            let center = point(s.cells(size:side)[2])
            let lane = box(CGPoint(x:row ? middle:center.x,y:row ? center.y:middle),row ? span:98,row ? 98:span,12)
            g.fill(lane,with:.color(neon.opacity(0.20)))
            g.stroke(lane,with:.color(neon),lineWidth:4)
        }
        if sweeping {
            for j in 0..<3 {
                let v = (t*1.5 - Double(j)*0.15)
                if v > 0 && v < 1 {
                    let r = span + 110*v
                    g.stroke(box(mid,r,r,22),with:.color(neon.opacity(1-v)),lineWidth:7)
                }
            }
            g.stroke(grid,with:.color(neon),lineWidth:6+6*sin(.pi*t))
            g.fill(grid,with:.color(neon.opacity(0.15*sin(.pi*t))))
        } else if let s = slide {
            let horizontal = s.dx != 0
            let m = CGFloat(150+s.line*100)
            let center = CGPoint(x:horizontal ? middle:m,y:horizontal ? m:middle)
            let lane = box(center,horizontal ? span+8:98,horizontal ? 98:span+8,6)
            g.fill(lane,with:.color(neon.opacity(0.35*sin(t * .pi))))
            g.stroke(lane,with:.color(neon),lineWidth:4)
            for n in 0..<24 {
                let v = CGFloat((Double(n*113)+t*860).truncatingRemainder(dividingBy:500)-250)
                let z = CGFloat(n*37%92-46)
                let p = CGPoint(x:center.x+v*CGFloat(s.dx)+z*CGFloat(s.dy),y:center.y+v*CGFloat(s.dy)+z*CGFloat(s.dx))
                g.fill(box(p,horizontal ? 104:2,horizontal ? 2:104,1),with:.color(neon.opacity(0.75)))
            }
            burst(&g,point(s.cells(size:side)[0]),t,neon)
            burst(&g,point(s.cells(size:side)[side-1]),t,neon)
        }
        for i in b.stones.indices {
            let p = point(i)
            var stone = b.stones[i], scale = 1.0, squash = 1.0
            var item = b.items[i]
            var lift = 0.0
            if selected == i && frame == nil {
                g.fill(box(p,98,98,18),with:.color(neon.opacity(0.32)))
                g.stroke(box(p,94,94,18),with:.color(ink),lineWidth:9)
                g.stroke(box(p,94,94,18),with:.color(neon),lineWidth:5)
                scale = reduced ? 1 : 1.08
            }
            switch frame?.action {
            case .cast(let j) where i == j:
                burst(&g,p,t,neon)
                scale = 1 + sin(.pi*t)*0.18
                if let frame, frame.before.stones[i] != frame.after.stones[i] {
                    squash = max(0.12,abs(cos(.pi*t)))
                    if t >= 0.5 { stone = frame.after.stones[i] }
                }
            case .spawn(let j) where i == j:
                item = board.items[i]
                stone = board.stones[i]
                scale = 1 - exp(-5.6*t) * cos(3 * .pi*t)
                var spark = g
                spark.translateBy(x:p.x,y:p.y)
                spark.opacity = sin(.pi*t)
                for _ in 0..<8 {
                    spark.rotate(by:.degrees(45))
                    spark.fill(box(CGPoint(x:42+29*t,y:0),19*(1-t),5,2),with:.color(neon))
                }
            case .land(let j) where i == j:
                stone = board.stones[i]
                scale = min(1,t*4)+0.24*sin(t * .pi)
                burst(&g,p,t,ivory)
            case .flip(let ids) where ids.contains(i):
                let timing = FlipTiming(ids.count)
                let u = timing.progress(t,index:ids.firstIndex(of:i)!)
                let rotation = timing.rotation(u)
                lift = timing.height(u)
                squash = max(0.11,abs(cos(rotation * .pi)))
                scale = 1 + 0.15*lift
                if rotation >= 0.5 { stone = board.stones[i] }
                if u > 0.79 && u < 1 {
                    let fade = (u-0.79)/0.21
                    let r = 75+23*fade
                    g.stroke(box(p,r,r,r/2),with:.color(neon.opacity(1-fade)),lineWidth:4)
                    if ids.count >= 3 { burst(&g,p,fade,neon) }
                }
            case .trigger(let j,let kind):
                if i == j {
                    burst(&g,p,t,kind.tint)
                    if kind == .steal {
                        for target in frame?.targets ?? [] {
                            let q = point(target)
                            var ray = Path()
                            ray.move(to:p)
                            ray.addLine(to:CGPoint(x:p.x+(q.x-p.x)*min(1,t*2),y:p.y+(q.y-p.y)*min(1,t*2)))
                            g.stroke(ray,with:.color(kind.tint),lineWidth:9)
                            g.stroke(ray,with:.color(.white),lineWidth:3)
                            g.stroke(box(q,93,93,46),with:.color(kind.tint),lineWidth:6)
                        }
                    }
                }
                if (kind == .erase || kind.pattern == .clear) && frame?.targets.contains(i) == true {
                    burst(&g,p,t,vermilion)
                    scale = t < 0.24 ? 1+t : max(0,1.24-2.7*(t-0.24))
                }
                if (kind == .twin || kind.pattern == .grow || kind.pattern == .claim) && frame?.targets.contains(i) == true && t >= 0.7 { continue }
            default: break
            }
            guard stone != 0 || item != nil else {continue}
            var c = g
            if let s = slide ?? preview, sweeping || s.cells(size:side).contains(i) {
                c.clip(to:box(mid,span,span,0))
                let base = t < 0.12 ? -0.07*t/0.12 : 1-pow(1-(t-0.12)/0.88,3)*1.07+0.09*sin(2 * .pi*t + .pi)*sin(.pi*t)
                let settled = carry > 0 && !sweeping ? 1 - (1-carry)*pow(1-t,3) : base
                let u = preview == nil ? settled : drag
                for d in [u,u-Double(side),u+Double(side)] {
                    let q = CGPoint(x:p.x+Double(s.dx)*100*d,y:p.y+Double(s.dy)*100*d)
                    item?.drawBadge(c, at:q, scale:1, monoWild:appearance.monoWild, legacy:b.oldLinks)
                    if stone != 0 { disc(c,q,stone,1,1) }
                }
            } else {
                item?.drawBadge(c, at:p, scale:scale, monoWild:appearance.monoWild, legacy:b.oldLinks)
                if stone != 0 {
                    if lift > 0 {
                        let shadow = CGRect(x:p.x-35,y:p.y+8,width:70,height:22)
                        c.fill(Path(ellipseIn:shadow),with:.color(ink.opacity(0.48)))
                        c.translateBy(x:0,y:-lift*18)
                        if squash < 0.32 {
                            c.fill(Path(roundedRect:CGRect(x:p.x-6,y:p.y-32,width:12,height:64),cornerRadius:6),with:.color(neon))
                        }
                    }
                    disc(c,p,stone,scale,squash)
                }
            }
        }
        if case .trigger(let j,let kind) = frame?.action,
           kind == .twin || kind.pattern == .grow || kind.pattern == .claim {
            let origin = point(j)
            for i in frame?.targets ?? [] {
                let target = point(i)
                let distance = max(abs(i%side-j%side),abs(i/side-j/side))
                let delay = kind == .secret ? Double(distance-1)*0.08 : 0
                let progress = max(0,(t-delay)/(0.72-delay))
                let u = 1-pow(max(0,1-progress),2)
                if kind == .secret {
                    let pulse = min(1,max(0,(t-delay-0.32)/0.36))
                    let size = 60+36*pulse
                    g.stroke(box(target,size,size,size/2),with:.color(ivory.opacity(sin(.pi*pulse))),lineWidth:6)
                    if t < delay { continue }
                }
                let x = origin.x+(target.x-origin.x)*u
                let y = origin.y+(target.y-origin.y)*u
                var trail = Path()
                trail.move(to:origin)
                trail.addLine(to:CGPoint(x:x,y:y))
                g.stroke(trail,with:.color(kind.tint.opacity(0.7*(1-t))),lineWidth:16)
                let q = CGPoint(x:x,y:y)
                disc(g,q,board.stones[i],0.65+0.35*u+0.18*sin(.pi*t),1)
                g.stroke(box(q,94,94,47),with:.color(neon.opacity(1-t)),lineWidth:5)
            }
        }
    }
    func disc(_ context:GraphicsContext,_ p:CGPoint,_ stone:Int,_ scale:Double,_ squash:Double) {
        var c = context
        c.translateBy(x:p.x,y:p.y)
        c.scaleBy(x:scale*squash,y:scale)
        c.fill(Path(ellipseIn:CGRect(x:-43,y:-14,width:86,height:57)),with:.color(ink.opacity(0.65)))
        if stone == Board.wild { Item.rainbow.drawBadge(c,at:.zero,scale:1.12,monoWild:appearance.monoWild) }
        else {
            let style = localStyle?.appearance(for:stone) ?? appearance
            MissionArt.drawPiece(c,player:stone,appearance:style)
            if stone == 1 && style.piece == "piece.original" {
                c.stroke(Path(ellipseIn:CGRect(x:-40,y:-33,width:80,height:44)),
                         with:.color(ivory.opacity(0.55)),lineWidth:1.8)
            }
        }
    }
    func burst(_ context:inout GraphicsContext,_ p:CGPoint,_ t:Double,_ color:Color) {
        var c = context
        c.translateBy(x:p.x,y:p.y)
        c.opacity = 1-t
        let r = 30+100*sqrt(t)
        c.stroke(Path(ellipseIn:CGRect(x:-r,y:-r,width:r*2,height:r*2)),with:.color(color),lineWidth:8*(1-t))
        for i in 0..<21 {
            c.rotate(by:.degrees(137))
            let x = (70+Double(i*71%125))*sqrt(t)
            c.fill(Path(CGRect(x:x,y:0,width:32*(1-t),height:5)),with:.color(i%3==0 ? .white:color))
        }
    }
}

// A sharp, clipped arrowhead with three speed marks matching the icon.
private enum ShiftMark {
    enum Style { case control, tile, gold }
    static func draw(_ context: GraphicsContext, edge: Int, style: Style, accent: Color? = nil) {
        var g = context
        let gold = style == .gold
        let button = style == .control
        let color = accent ?? (gold ? neon : vermilion)
        let face = Path(roundedRect:CGRect(x:-36,y:-36,width:72,height:67),cornerRadius:15)
        var depth = g
        depth.translateBy(x:0,y:6)
        depth.fill(face,with:.color(ink))
        depth.stroke(face,with:.color(color.opacity(0.8)),lineWidth:2)
        if gold { g.addFilter(.shadow(color:color.opacity(0.82),radius:6)) }
        g.fill(face,with:.color(button ? cocoa : color))
        g.stroke(face,with:.color(button ? color : ivory),lineWidth:2.5)
        g.translateBy(x:0,y:-2)
        g.rotate(by:.degrees([0,180,90,-90][edge]))
        var mark = Path()
        mark.addLines([CGPoint(x:-15,y:-8),CGPoint(x:1,y:-8),CGPoint(x:-5,y:-23),
                       CGPoint(x:7,y:-23),CGPoint(x:30,y:0),CGPoint(x:6,y:23),
                       CGPoint(x:-6,y:23),CGPoint(x:1,y:8),CGPoint(x:-22,y:8)])
        mark.closeSubpath()
        var shadow = g
        shadow.translateBy(x:1,y:3)
        shadow.fill(mark,with:.color(ink.opacity(0.72)))
        g.fill(mark,with:.color(gold ? ink : ivory))
        for i in 0...2 {
            let y = CGFloat(i-1)*12
            let length: CGFloat = i == 1 ? 9 : 15
            var stripe = Path()
            stripe.addLines([CGPoint(x:-31,y:y+2),CGPoint(x:-26,y:y-2),
                             CGPoint(x:-29+length,y:y-2),CGPoint(x:-31+length,y:y+2)])
            stripe.closeSubpath()
            g.fill(stripe,with:.color(button ? color : ink))
        }
        if gold {
            for x in [CGFloat(-23),CGFloat(23)] {
                g.fill(Path(ellipseIn:CGRect(x:x-3,y:-28,width:6,height:6)),with:.color(.white))
            }
        }
    }
}

extension Item {
    var tint: Color {
        switch self {
        case .allUp,.allDown,.allLeft,.allRight,.rainbow,.gameChanger: return neon
        case .erase: return vermilion
        case .lift,.down: return Color(red:0.37,green:0.68,blue:0.96)
        case .right,.left: return Color(red:0.27,green:0.83,blue:0.61)
        case .twin: return vermilion
        case .steal: return Color(red:0.91,green:0.45,blue:0.72)
        default: return pattern == .grow ? .mint : pattern == .claim ? neon : vermilion
        }
    }

    // The original 288 pt tiles supply the printed rim, paper and ink.
    // Keep the entire layout fixed except for the position of the central bar.
    private func drawLineShift(_ context: GraphicsContext) {
        let vertical = self == .lift || self == .down
        let tile = context.resolve(Image(vertical ? "PowerLift" : "PowerRight"))
        var c = context
        c.translateBy(x:-41,y:-41)
        c.scaleBy(x:82.0/288,y:82.0/288)
        c.draw(tile,in:CGRect(x:0,y:0,width:288,height:288))

        // Reuse the unprinted band of paper beyond the original symbol.
        // Overlapping clips prevent seams on small, fractional board cells.
        if vertical {
            for y in stride(from:14,through:154,by:35) {
                var paper = c
                paper.clip(to:Path(CGRect(x:53,y:y,width:182,height:39)))
                paper.draw(tile,in:CGRect(x:0,y:y-189,width:288,height:288))
            }
        } else {
            for x in stride(from:87,through:213,by:63) {
                var paper = c
                paper.clip(to:Path(roundedRect:CGRect(x:x,y:30,width:65,height:176),cornerRadius:x == 213 ? 27 : 0))
                paper.draw(tile,in:CGRect(x:x-18,y:0,width:288,height:288))
            }
        }

        if self == .relay {
            var bolt = c.resolve(Image(systemName:"bolt.fill"))
            bolt.shading = .color(neon)
            c.draw(bolt,in:CGRect(x:102,y:27,width:84,height:107))
            c.draw(Text(GameText.text("NEXT")).font(.lubri(80)).foregroundColor(ivory),at:CGPoint(x:144,y:174))
            return
        }
        // A dot is a capsule with zero extension. Use the same outer diameter,
        // ink weight and cap radius for every orientation.
        let diameter: CGFloat = 60
        let outline: CGFloat = 8
        let length: CGFloat = 122
        let paperCenter = vertical ? CGPoint(x:144,y:94) : CGPoint(x:183,y:118)
        func mark(_ center: CGPoint, bar: Bool = false) {
            let w = bar && !vertical ? length : diameter
            let h = bar && vertical ? length : diameter
            let rect = CGRect(x:center.x-w/2,y:center.y-h/2,width:w,height:h)
            let inner = rect.insetBy(dx:outline,dy:outline)
            c.fill(Path(roundedRect:rect,cornerRadius:diameter/2),with:.color(ink))
            var paper = c
            paper.clip(to:Path(roundedRect:inner,cornerRadius:diameter/2-outline))
            // The unmarked middle of the original bar supplies the ivory grain.
            paper.draw(tile,in:CGRect(x:center.x-paperCenter.x,y:center.y-paperCenter.y,width:288,height:288))
        }
        if vertical {
            for x in [62,226] {
                for y in [57,125,193] { mark(CGPoint(x:x,y:y)) }
            }
            mark(CGPoint(x:144,y:self == .lift ? 81 : 169),bar:true)
        } else {
            for y in [54,190] {
                for x in [64,144,224] { mark(CGPoint(x:x,y:y)) }
            }
            mark(CGPoint(x:self == .left ? 81 : 207,y:122),bar:true)
        }
    }

    var artwork: Image {
        switch self {
        case .gameChanger: return Image(systemName:"hurricane")
        case .relay: return Image("PowerRight")
        case .rainbow,.whiteDrop: return piece(-1)
        case .blackDrop: return piece(1)
        case .twin: return Image("PowerTwin")
        case .steal: return Image("PowerSteal")
        case .lift: return Image("PowerLift")
        case .left: return Image("PowerLeft")
        case .right: return Image("PowerRight")
        case .down: return Image("PowerDown")
        case .allDown: return Image("SkillAllDown")
        case .allLeft: return Image("SkillAllLeft")
        case .allRight: return Image("SkillAllRight")
        case .allUp: return Image("SkillAllUp")
        case .bishop: return Image("SkillBishop")
        case .blast: return Image("SkillBlast")
        case .border: return Image("SkillBorder")
        case .colBlast: return Image("SkillColBlast")
        case .column: return Image("SkillColumn")
        case .corners: return Image("SkillCorners")
        case .cross: return Image("SkillCross")
        case .diagonal: return Image("SkillDiagonal")
        case .erase: return Image("SkillErase")
        case .falling: return Image("SkillFalling")
        case .fortress: return Image("SkillFortress")
        case .halo: return Image("SkillHalo")
        case .heart: return Image("SkillHeart")
        case .knight: return Image("SkillKnight")
        case .knightBlast: return Image("SkillKnightBlast")
        case .leap: return Image("SkillLeap")
        case .mirror: return Image("SkillMirror")
        case .nova: return Image("SkillNova")
        case .pairX: return Image("SkillPairX")
        case .pairY: return Image("SkillPairY")
        case .ring: return Image("SkillRing")
        case .rising: return Image("SkillRising")
        case .rook: return Image("SkillRook")
        case .row: return Image("SkillRow")
        case .rowBlast: return Image("SkillRowBlast")
        case .saltire: return Image("SkillSaltire")
        case .secret: return Image("SkillSecret")
        case .skipX: return Image("SkillSkipX")
        case .xBlast: return Image("SkillXBlast")
        default: return baseItem.artwork
        }
    }

    func drawBadge(_ context: GraphicsContext, at p: CGPoint, scale: CGFloat, monoWild: Bool = false, legacy:Bool = false) {
        var c = context
        c.translateBy(x:p.x,y:p.y)
        c.scaleBy(x:scale,y:scale)
        let box = CGRect(x:-41,y:-41,width:82,height:82)
        if self == .gameChanger {
            let rim = Path(roundedRect:box.insetBy(dx:3,dy:3),cornerRadius:17)
            c.fill(rim,with:.linearGradient(Gradient(colors:[.purple,ink,.indigo]),startPoint:CGPoint(x:-35,y:-40),endPoint:CGPoint(x:35,y:40)))
            c.stroke(rim,with:.color(neon),lineWidth:4)
            var swirl = c.resolve(artwork)
            swirl.shading = .color(ivory)
            c.draw(swirl,in:CGRect(x:-34,y:-33,width:66,height:66))
            c.fill(Path(ellipseIn:CGRect(x:-20,y:-20,width:40,height:40)),with:.color(ink))
            c.draw(Text(GameText.text("10")).font(.system(size:28,weight:.black,design:.rounded)).foregroundColor(neon),at:.zero)
            return
        }
        if isNext {
            // Filter only the printed tile, keeping its texture and original silhouette.
            c.drawLayer { layer in
                layer.addFilter(.saturation(0))
                layer.addFilter(.contrast(1.55))
                baseItem.drawBadge(layer,at:.zero,scale:1)
            }
            let gold = Color(red:1,green:0.81,blue:0.34)
            let rim = Path(roundedRect:CGRect(x:-38,y:-38,width:76,height:67),cornerRadius:15)
            c.stroke(rim,with:.color(.black),lineWidth:5)
            c.stroke(rim,with:.color(gold),lineWidth:3)
            let seal = Path(ellipseIn:CGRect(x:11,y:11,width:30,height:30))
            c.fill(seal,with:.color(.black))
            c.stroke(seal,with:.color(gold),lineWidth:2)
            var letter = Path()
            letter.move(to:CGPoint(x:20,y:33))
            letter.addLine(to:CGPoint(x:20,y:19))
            letter.addLine(to:CGPoint(x:32,y:33))
            letter.addLine(to:CGPoint(x:32,y:19))
            c.stroke(letter,with:.color(gold),style:StrokeStyle(lineWidth:4,lineCap:.round,lineJoin:.round))
            return
        }
        if self == .rainbow {
            c.draw(artwork,in:CGRect(x:-41,y:-35,width:82,height:70))
            let face = Path(ellipseIn:CGRect(x:-35.7,y:-29.8,width:71.4,height:39.8))
            if !monoWild {
                let colors: [Color] = [.pink,.orange,.yellow,.mint,.cyan,.indigo,.purple]
                c.fill(face,with:.linearGradient(Gradient(colors:colors),
                    startPoint:CGPoint(x:-30,y:-24),endPoint:CGPoint(x:30,y:6)))
                c.fill(face,with:.linearGradient(Gradient(colors:[.white.opacity(0.42),.clear]),
                    startPoint:CGPoint(x:0,y:-30),endPoint:.zero))
                return
            }
            c.fill(face,with:.color(.white))
            c.clip(to:face)
            var wave = Path()
            wave.move(to:CGPoint(x:0,y:-30))
            wave.addCurve(to:CGPoint(x:0,y:10),control1:CGPoint(x:52,y:-18),control2:CGPoint(x:-52,y:-2))
            wave.addLine(to:CGPoint(x:-40,y:10))
            wave.addLine(to:CGPoint(x:-40,y:-30))
            wave.closeSubpath()
            c.fill(wave,with:.color(.black))
            c.fill(Path(ellipseIn:CGRect(x:-6,y:-24,width:12,height:8)),with:.color(.white))
            c.fill(Path(ellipseIn:CGRect(x:-6,y:-4,width:12,height:8)),with:.color(.black))
            return
        }
        switch self {
        case .relay, .lift, .down, .left, .right: drawLineShift(c)
        default: c.draw(artwork,in:box)
        }
        if legacy && oldLink {
            let center = CGPoint(x:26,y:-26)
            c.fill(Path(ellipseIn:CGRect(x:8,y:-44,width:36,height:36)),with:.color(ink))
            var bolt = c.resolve(Image(systemName:"bolt.fill"))
            bolt.shading = .color(neon)
            c.draw(bolt,in:CGRect(x:center.x-10,y:center.y-13,width:20,height:26))
        }
    }

    var badge: some View { ItemBadge(item:self,monoWild:false) }
    func badge(appearance:MissionAppearance) -> some View {
        ItemBadge(item:self,monoWild:appearance.monoWild)
    }
}

private struct ItemBadge: View {
    let item: Item
    let monoWild: Bool
    var body: some View {
        Canvas { context,size in
            item.drawBadge(context,at:CGPoint(x:size.width/2,y:size.height/2),scale:min(size.width,size.height)/92,monoWild:monoWild)
        }.accessibilityHidden(true)
    }
}
// Only the visual guides fade. Input availability follows the current turn immediately.
func guideFade(_ reduced: Bool) -> Animation {
    .easeInOut(duration:reduced ? 0.09 : 0.24)
}

private struct PlacementGuide: View {
    let onItem: Bool
    var accent: Color = neon
    var body: some View {
        Canvas { g,size in
            g.scaleBy(x:size.width/100,y:size.height/100)
            if onItem {
                let outline = Path(roundedRect:CGRect(x:6.5,y:6.5,width:87,height:87),cornerRadius:14)
                g.stroke(outline,with:.color(accent),lineWidth:5)
            } else {
                g.stroke(Path(ellipseIn:CGRect(x:32.5,y:32.5,width:35,height:35)),
                         with:.color(accent.opacity(0.65)),lineWidth:2)
                g.fill(Path(ellipseIn:CGRect(x:41.5,y:41.5,width:17,height:17)),with:.color(accent))
            }
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}

private struct DirectionGuide: View {
    let edge: Int
    let visible: Bool
    let enabled: Bool
    let locked: Bool
    let hot: Bool
    var appearance = MissionAppearance.standard
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        ZStack {
            if locked {
                MenuEmblem(name:"lock.fill")
                    .foregroundStyle(neon).scaleEffect(0.54)
                    .transition(.opacity)
            } else {
                Canvas { g,size in
                    g.translateBy(x:size.width/2,y:size.height/2)
                    g.scaleBy(x:size.width/100,y:size.height/100)
                    if appearance.arrow == "arrow.original" {
                        ShiftMark.draw(g,edge:edge,style:hot ? .gold : .control,
                                       accent:appearance.color == "color.original" ? nil : appearance.accentColor)
                    } else {
                        MissionArt.drawArrow(g,edge:edge,appearance:appearance,hot:hot)
                    }
                }
                .id(hot)
                .transition(.opacity)
                .opacity(enabled || hot ? 1 : 0.13)
            }
        }
        .opacity(visible ? 1 : 0)
        .scaleEffect(visible || reduced ? 1 : 0.48)
        .animation(reduced ? nil : (visible ? .spring(duration:0.32,bounce:0.24).delay(0.10) : .easeOut(duration:0.10)),value:visible)
        .animation(guideFade(reduced),value:enabled)
        .animation(guideFade(reduced),value:locked)
        .animation(guideFade(reduced),value:hot)
    }
}
