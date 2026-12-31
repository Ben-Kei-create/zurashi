import SwiftUI

let neon = Color(red:1,green:0.97,blue:0)
let ivory = Color(red:1,green:0.97,blue:0.90)

struct Arena: View {
    let board:Board
    let frame:Frame?
    let progress:Double
    let moves:[Int]
    let slides:[Slide]
    var blocked:Slide? = nil
    var guided = false
    let play:(Action)->Void

    var body:some View {
        Canvas { g,size in
            g.scaleBy(x:size.width/800,y:size.width/800)
            paint(&g)
        }
        .aspectRatio(1,contentMode:.fit)
        .overlay {
            GeometryReader { geo in
                let u = geo.size.width/8
                ForEach(0..<64,id: \.self) { n in
                    let x = n%8, y = n/8
                    let i = (y-1)*6+x-1
                    if x>0 && x<7 && y>0 && y<7 {
                        if moves.contains(i) {
                            Button { play(.land(i)) } label: { Color.clear.contentShape(Rectangle()) }
                                .accessibilityLabel("\(y)行\(x)列に置く、\(board.items[i]?.detail ?? "通常")")
                                .frame(width:u,height:u).position(x:(CGFloat(x)+0.5)*u,y:(CGFloat(y)+0.5)*u)
                        }
                    } else if (x>0 && x<7) || (y>0 && y<7) {
                        let edge = x==0 ? 0 : x==7 ? 1 : y==0 ? 2 : 3
                        let s = Slide(edge:edge,line:(edge<2 ? y : x)-1)
                        Button { play(.slide(s)) } label: { Color.clear.contentShape(Rectangle()) }
                            .accessibilityLabel("\(s.line+1)番を\(["右","左","下","上"][edge])へ")
                            .accessibilityHidden(!slides.contains(s))
                            .disabled(!slides.contains(s))
                            .frame(width:u,height:u).position(x:(CGFloat(x)+0.5)*u,y:(CGFloat(y)+0.5)*u)
                    }
                }
            }.buttonStyle(.plain)
        }
    }
    func paint(_ g:inout GraphicsContext) {
        let t = progress
        let b = frame?.before ?? board
        var slide:Slide?
        if case .slide(let s) = frame?.action { slide = s }
        func point(_ i:Int)->CGPoint { CGPoint(x:150+i%6*100,y:150+i/6*100) }
        func box(_ p:CGPoint,_ w:Double,_ h:Double,_ r:Double)->Path {
            Path(roundedRect:CGRect(x:p.x-w/2,y:p.y-h/2,width:w,height:h),cornerRadius:r)
        }
        func bevel(_ p:CGPoint,_ w:Double,_ h:Double,_ colors:[Color],_ r:Double) {
            let path = box(p,w,h,r)
            g.fill(path,with:.linearGradient(Gradient(colors:colors),startPoint:CGPoint(x:p.x,y:p.y-h/2),endPoint:CGPoint(x:p.x,y:p.y+h/2)))
            g.stroke(path,with:.color(.white.opacity(0.17)),lineWidth:2)
        }
        let mid = CGPoint(x:400,y:400)
        g.stroke(box(mid,607,607,13),with:.color(ivory),lineWidth:10)
        for i in 0..<36 {
            let p = point(i)
            bevel(p,95,95,[Color(white:0.11),Color(white:0.18)],7)
            if moves.contains(i) {
                if b.items[i] != nil {
                    g.stroke(box(p,87,87,14),with:.color(neon),lineWidth:5)
                } else {
                    g.fill(box(p,17,17,9),with:.color(neon))
                }
            }
        }
        for edge in 0..<4 {
            for line in 0..<6 {
                let s = Slide(edge:edge,line:line)
                var p = point(s.cells[0])
                p.x -= CGFloat(s.dx*105)
                p.y -= CGFloat(s.dy*105)
                let hot = s == slide || (guided && slides.contains(s))
                let lit = slides.contains(s)
                let colors = hot ? [neon,neon] : [Color(white:0.31),Color(white:0.16),Color(white:0.09)]
                bevel(p,edge<2 ? 78:89,edge<2 ? 89:78,colors,16)
                var a = g
                a.translateBy(x:p.x,y:p.y)
                a.rotate(by:.degrees([0,180,90,-90][edge]))
                if blocked == s {
                    a.draw(Text(Image(systemName:"lock.fill")).font(.system(size:38,weight:.bold)).foregroundColor(.orange),at:.zero)
                    continue
                }
                var arrow = Path()
                arrow.addLines([CGPoint(x:-24,y:-7),CGPoint(x:2,y:-7),CGPoint(x:2,y:-22),CGPoint(x:26,y:0),CGPoint(x:2,y:22),CGPoint(x:2,y:7),CGPoint(x:-24,y:7)])
                a.fill(arrow,with:.color(hot ? .black : ivory.opacity(lit ? 1 : 0.34)))
            }
        }
        if let s = slide {
            let horizontal = s.dx != 0
            let m = CGFloat(150+s.line*100)
            let center = CGPoint(x:horizontal ? 400:m,y:horizontal ? m:400)
            let lane = box(center,horizontal ? 608:98,horizontal ? 98:608,6)
            g.fill(lane,with:.color(neon.opacity(0.35*sin(t * .pi))))
            g.stroke(lane,with:.color(neon),lineWidth:4)
            for n in 0..<24 {
                let v = CGFloat((Double(n*113)+t*860).truncatingRemainder(dividingBy:500)-250)
                let z = CGFloat(n*37%92-46)
                let p = CGPoint(x:center.x+v*CGFloat(s.dx)+z*CGFloat(s.dy),y:center.y+v*CGFloat(s.dy)+z*CGFloat(s.dx))
                g.fill(box(p,horizontal ? 104:2,horizontal ? 2:104,1),with:.color(neon.opacity(0.75)))
            }
            burst(&g,point(s.cells[0]),t,neon)
            burst(&g,point(s.cells[5]),t,neon)
        }
        for i in 0..<36 {
            let p = point(i)
            var stone = b.stones[i], scale = 1.0, squash = 1.0
            var item = b.items[i]
            switch frame?.action {
            case .spawn(let j) where i == j:
                item = board.items[i]
                scale = min(1,t*3)+0.2*sin(.pi*t)
            case .land(let j) where i == j:
                stone = board.stones[i]
                scale = min(1,t*4)+0.24*sin(t * .pi)
                burst(&g,p,t,ivory)
            case .flip(let ids) where ids.contains(i):
                let u = max(0,min(1,t*1.35-Double(ids.firstIndex(of:i)!)*0.35/Double(ids.count)))
                squash = abs(cos(u * .pi))
                scale = 1+0.25*sin(u * .pi)
                if u>0.5 {stone = board.stones[i]}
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
                if kind == .twin && abs(j-i)==6 {
                    if t > 0.7 {stone = board.stones[i]}
                }
            default: break
            }
            guard stone != 0 || item != nil else {continue}
            var c = g
            if let s = slide, s.cells.contains(i) {
                c.clip(to:box(mid,600,600,0))
                let u = t < 0.12 ? -0.07*t/0.12 : 1-pow(1-(t-0.12)/0.88,3)*1.07+0.09*sin(2 * .pi*t + .pi)*sin(.pi*t)
                for d in [u,u-6,u+6] {
                    let q = CGPoint(x:p.x+Double(s.dx)*100*d,y:p.y+Double(s.dy)*100*d)
                    item?.drawBadge(c, at:q, scale:1)
                    if stone != 0 { disc(c,q,stone,1,1) }
                }
            } else {
                item?.drawBadge(c, at:p, scale:scale)
                if stone != 0 { disc(c,p,stone,scale,squash) }
            }
        }
        if case .trigger(let j,.twin) = frame?.action {
            let origin = point(j)
            let u = 1-pow(max(0,1-t/0.72),2)
            for i in [j-6,j+6] where (0..<36).contains(i) {
                let target = point(i)
                let y = origin.y+(target.y-origin.y)*u
                let trail = box(CGPoint(x:origin.x,y:(origin.y+y)/2),39,abs(y-origin.y),13)
                g.fill(trail,with:.color(neon.opacity(0.6*(1-t))))
                let q = CGPoint(x:origin.x,y:y)
                disc(g,q,board.stones[i],0.65+0.35*u+0.18*sin(.pi*t),1)
                g.stroke(box(q,94,94,47),with:.color(neon.opacity(1-t)),lineWidth:5)
            }
        }
    }
    func disc(_ context:GraphicsContext,_ p:CGPoint,_ stone:Int,_ scale:Double,_ squash:Double) {
        var c = context
        c.translateBy(x:p.x,y:p.y)
        c.scaleBy(x:scale*squash,y:scale)
        let circle = Path(ellipseIn:CGRect(x:-43,y:-43,width:86,height:86))
        c.fill(Path(ellipseIn:CGRect(x:-44,y:-40,width:90,height:90)),with:.color(.black.opacity(0.75)))
        let colors:[Color] = stone==1 ? [Color(white:0.03),.black,Color(white:0.16),.black] : [.white,ivory,Color(red:0.90,green:0.82,blue:0.67),ivory]
        c.fill(circle,with:.radialGradient(Gradient(colors:colors),center:CGPoint(x:-4,y:-6),startRadius:2,endRadius:51))
        c.stroke(circle,with:.color(stone==1 ? Color(white:0.74) : .white),lineWidth:2.6)
        c.rotate(by:.degrees(-37))
        c.fill(Path(ellipseIn:CGRect(x:-17,y:-37,width:34,height:8)),with:.color(.white.opacity(0.93)))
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

extension Item {
    var tint: Color {
        switch self {
        case .lift,.down: return Color(red:0.05,green:0.53,blue:1)
        case .right,.left: return Color(red:0,green:0.72,blue:0.42)
        case .twin: return Color(red:1,green:0.23,blue:0.06)
        case .steal: return Color(red:0.78,green:0.12,blue:1)
        }
    }

    var artwork: Image {
        switch self {
        case .twin: return Image("PowerTwin")
        case .down: return Image("PowerDown")
        case .left: return Image("PowerLeft")
        case .lift: return Image("PowerLift")
        case .right: return Image("PowerRight")
        case .steal: return Image("PowerSteal")
        }
    }

    func drawBadge(_ context: GraphicsContext, at p: CGPoint, scale: CGFloat) {
        let r = 41 * scale
        context.draw(artwork, in: CGRect(x:p.x-r,y:p.y-r,width:2*r,height:2*r))
    }

    var badge: some View {
        artwork.resizable().scaledToFit().accessibilityHidden(true)
    }
}
