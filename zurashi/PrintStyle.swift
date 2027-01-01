import SwiftUI

let ink = Color(red:0.138,green:0.079,blue:0.077)
let vermilion = Color(red:1,green:0.343,blue:0.19)
let ivory = Color(red:1,green:0.913,blue:0.79)
let neon = Color(red:1,green:0.755,blue:0.28)
let cocoa = Color(red:0.235,green:0.146,blue:0.132)

func piece(_ color:Int) -> Image {
    Image(color == 1 ? "InkBlack" : "InkWhite")
}

struct Paper:View {
    var body:some View {
        Canvas { c, size in
            let rect = CGRect(origin:.zero,size:size)
            c.fill(Path(rect),with:.radialGradient(Gradient(colors:[cocoa,ink]),center:CGPoint(x:size.width/2,y:size.height*0.42),startRadius:0,endRadius:size.width*0.97))
            for corner in 0...1 {
                var a = c
                if corner == 1 {
                    a.translateBy(x:size.width,y:size.height)
                    a.rotate(by:.degrees(180))
                }
                let unit = size.width/100
                var dots = Path()
                for row in 0..<27 {
                    for column in 0..<(49-row) {
                        let r = unit * max(0,0.75-Double(column+row)*0.015)
                        dots.addEllipse(in:CGRect(x:Double(column)*unit*1.8,y:Double(row)*unit*1.8,width:r*2,height:r*2))
                    }
                }
                a.fill(dots,with:.color(vermilion.opacity(0.12)))
            }
        }.ignoresSafeArea().allowsHitTesting(false)
    }
}

struct Wordmark:View {
    var activeGlitch = false
    var body:some View {
        GeometryReader { geo in
            let w = geo.size.width
            HStack(spacing:w*0.04) {
                ZStack {
                    ForEach(0..<3,id:\.self) { n in
                        piece(-1).resizable().scaledToFit().frame(width:w*0.134)
                            .offset(x:CGFloat(1-n)*w*0.056,y:CGFloat(n-1)*w*0.049)
                    }
                }.frame(width:w*0.247)
                WordmarkLetters(activeGlitch:activeGlitch)
            }.frame(width:w,height:geo.size.height)
        }.aspectRatio(4.55,contentMode:.fit).accessibilityLabel(GameText.text("ズラーシ"))
    }
}

// Subtle intermittent logo-only motion. No continuous animation or layout
// changes; pause when the game is covered, backgrounded or Reduce Motion is on.
private struct WordmarkLetters:View {
    let activeGlitch: Bool
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.scenePhase) private var scenePhase
    @State private var glitchPhase = 0
    private var running: Bool { activeGlitch && !reduced && scenePhase == .active }

    var body:some View {
        ivory.mask {
            Image("TitleMark").resizable().scaledToFit()
                .saturation(0).contrast(2).luminanceToAlpha()
        }
        .offset(x: glitchPhase == 1 ? 1.8 : glitchPhase == 2 ? -1.2 : 0)
        .opacity(glitchPhase == 1 ? 0.82 : glitchPhase == 2 ? 0.96 : 1)
        .task(id:running) {
            glitchPhase = 0
            guard running else { return }
            defer { glitchPhase = 0 }
            do {
                while !Task.isCancelled {
                    try await Task.sleep(for:.seconds(Double.random(in:14...26)))
                    try Task.checkCancellation()
                    glitchPhase = 1
                    try await Task.sleep(for:.milliseconds(85))
                    try Task.checkCancellation()
                    glitchPhase = 2
                    try await Task.sleep(for:.milliseconds(85))
                    try Task.checkCancellation()
                    glitchPhase = 0
                }
            } catch { return }
        }
    }
}

struct TriangleMarker:Shape {
    func path(in rect:CGRect)->Path {
        var path = Path()
        path.move(to:.zero)
        path.addLine(to:CGPoint(x:rect.maxX,y:0))
        path.addLine(to:CGPoint(x:rect.midX,y:rect.maxY))
        path.closeSubpath()
        return path
    }
}

// Cosmetic-only rendering. The logical stone values and board coordinates
// never depend on the selected appearance.
extension MissionAppearance {
    var accentColor: SwiftUI.Color {
        switch color {
        case "color.ice": return Color(red:0.44,green:0.86,blue:1)
        case "color.sakura": return Color(red:1,green:0.63,blue:0.78)
        case "color.jade": return Color(red:0.44,green:0.96,blue:0.73)
        case "color.amethyst": return Color(red:0.79,green:0.66,blue:1)
        case "color.sunset": return Color(red:1,green:0.59,blue:0.40)
        default: return neon
        }
    }
    func cellColor(classic:Bool = false) -> SwiftUI.Color {
        switch board {
        case "board.forest": return Color(red:0.12,green:0.34,blue:0.26)
        case "board.indigo": return Color(red:0.18,green:0.25,blue:0.42)
        case "board.slate": return Color(red:0.29,green:0.32,blue:0.36)
        case "board.sand": return Color(red:0.42,green:0.32,blue:0.24)
        case "board.midnight": return Color(red:0.10,green:0.14,blue:0.22)
        default: return classic ? Color(red:0.035,green:0.43,blue:0.29) : Color(red:0.335,green:0.225,blue:0.193)
        }
    }
    func boardBase(classic:Bool = false) -> SwiftUI.Color {
        board == "board.original" ? ink : cellColor(classic:classic).opacity(0.48)
    }
}

enum MissionArt {
    static func drawPiece(_ context:GraphicsContext, player:Int, appearance:MissionAppearance) {
        let material: String?
        switch appearance.piece {
        case "piece.obsidian": material = "Obsidian"
        case "piece.metal": material = "Metal"
        case "piece.ceramic": material = "Ceramic"
        case "piece.wood": material = "Wood"
        case "piece.crystal": material = "Crystal"
        case "piece.secret.raijin": material = "Raijin"
        case "piece.secret.fujin": material = "Fujin"
        case "piece.secret.ryurin": material = "Ryurin"
        case "piece.secret.fuji": material = "Fuji"
        case "piece.secret.gesshoku": material = "Gesshoku"
        default: material = nil
        }
        let sprite = CGRect(x:-46,y:-39,width:92,height:78)
        if let material {
            let side = player == 1 ? "Black" : "White"
            context.draw(Image("Mission" + material + side),in:sprite)
        } else {
            context.draw(piece(player),in:sprite)
        }
        // Preserve the original unmodified artwork for the default selection.
        // Custom side skins use the original paper/ink face as an opaque,
        // independently clipped layer, so their baked examples cannot impose
        // a crest. In particular Fuji + 無地 has no mountain on top.
        if material == nil && appearance.faceColor == "face.original" && appearance.facePattern == "facePattern.none" { return }
        let bounds = material == nil
            ? CGRect(x:-40.6,y:-33.65,width:82.4,height:45.4)
            : CGRect(x:-40.5,y:-33.9,width:81,height:45.2)
        let face = Path(ellipseIn:bounds)
        var layer = context
        layer.clip(to:face)
        if material != nil {
            // Slight overscan keeps the original rim out of the face mask.
            layer.fill(face,with:.color(player == 1 ? ink : ivory))
            layer.draw(piece(player),in:CGRect(x:-50,y:-42.1,width:100,height:84.8))
        }
        if let tone = faceTone(player:player,id:appearance.faceColor) {
            // Transparent ink wash lets the original handmade paper texture
            // remain visible under every paired dark/light colorway.
            layer.fill(face,with:.color(tone.opacity(0.86)))
        }
        if let stamp = faceStamp(player:player,id:appearance.facePattern) {
            layer.draw(Image(stamp),in:sprite)
        }
    }

    private static func faceTone(player:Int,id:String) -> Color? {
        let dark = player == 1
        switch id {
        case "face.indigo": return dark ? Color(red:0.035,green:0.11,blue:0.23) : Color(red:0.76,green:0.89,blue:0.97)
        case "face.wine": return dark ? Color(red:0.26,green:0.045,blue:0.09) : Color(red:0.99,green:0.82,blue:0.82)
        case "face.jade": return dark ? Color(red:0.035,green:0.20,blue:0.15) : Color(red:0.82,green:0.93,blue:0.78)
        case "face.gold": return dark ? Color(red:0.24,green:0.13,blue:0.045) : Color(red:0.99,green:0.87,blue:0.53)
        case "face.plum": return dark ? Color(red:0.12,green:0.065,blue:0.25) : Color(red:0.89,green:0.82,blue:0.98)
        default: return nil
        }
    }

    private static func faceStamp(player:Int,id:String) -> String? {
        let design: String
        switch id {
        case "facePattern.sun": design = "Sun"
        case "facePattern.waves": design = "Waves"
        case "facePattern.checker": design = "Checker"
        case "facePattern.swirl": design = "Swirl"
        case "facePattern.fuji": design = "Fuji"
        case "facePattern.moon": design = "Moon"
        default: return nil // No pattern: never draw an overlay.
        }
        return "MissionFace" + design + (player == 1 ? "Black" : "White")
    }

    static func drawArrow(_ context:GraphicsContext, edge:Int, appearance:MissionAppearance, hot:Bool = false) {
        var g = context
        let accent = appearance.accentColor
        let form = appearance.arrow
        let plate: Path
        if form == "arrow.neon" {
            plate = Path(ellipseIn:CGRect(x:-36,y:-36,width:72,height:72))
        } else if form == "arrow.diamond" {
            var diamond = Path()
            diamond.addLines([CGPoint(x:0,y:-42),CGPoint(x:42,y:0),CGPoint(x:0,y:42),CGPoint(x:-42,y:0)])
            diamond.closeSubpath()
            plate = diamond
        } else {
            plate = Path(roundedRect:CGRect(x:-36,y:-36,width:72,height:72),cornerRadius:form == "arrow.line" ? 8 : 16)
        }
        g.fill(plate,with:.color(hot ? accent : ink))
        g.stroke(plate,with:.color(accent),lineWidth:hot ? 3.5 : 2.5)
        g.rotate(by:.degrees([0,180,90,-90][edge]))
        let stroke = hot ? ink : ivory
        if form == "arrow.chevron" {
            for offset in [-10.0,8.0] {
                var path = Path()
                path.move(to:CGPoint(x:offset-9,y:-17))
                path.addLine(to:CGPoint(x:offset+8,y:0))
                path.addLine(to:CGPoint(x:offset-9,y:17))
                g.stroke(path,with:.color(stroke),style:StrokeStyle(lineWidth:6,lineCap:.round,lineJoin:.round))
            }
        } else if form == "arrow.triangle" {
            var path = Path()
            path.addLines([CGPoint(x:-14,y:-21),CGPoint(x:25,y:0),CGPoint(x:-14,y:21)])
            path.closeSubpath()
            g.fill(path,with:.color(stroke))
        } else {
            var path = Path()
            path.move(to:CGPoint(x:-23,y:0)); path.addLine(to:CGPoint(x:21,y:0))
            path.move(to:CGPoint(x:4,y:-17)); path.addLine(to:CGPoint(x:21,y:0)); path.addLine(to:CGPoint(x:4,y:17))
            if form == "arrow.neon" && !hot {
                g.addFilter(.shadow(color:accent,radius:5))
            }
            g.stroke(path,with:.color(form == "arrow.neon" && !hot ? accent : stroke),
                     style:StrokeStyle(lineWidth:form == "arrow.line" ? 4 : 6,lineCap:.round,lineJoin:.round))
        }
    }
}

struct MissionPiece: View {
    let player: Int
    let appearance: MissionAppearance
    var body: some View {
        Canvas { c,size in
            var g = c
            let scale = min(size.width/92,size.height/78)
            g.translateBy(x:size.width/2,y:size.height/2)
            g.scaleBy(x:scale,y:scale)
            MissionArt.drawPiece(g,player:player,appearance:appearance)
        }.aspectRatio(92.0/78.0,contentMode:.fit).accessibilityHidden(true)
    }
}


// A menu control is a printed game piece, not a glossy system pill.
// The same shape, ink and side rim are used for primary actions and selectors.
@Observable final class MenuPageDirection {
    var backwards = false
}
struct MenuPageSlide:AnimatableModifier {
    let direction:MenuPageDirection
    let entering:Bool
    var fraction:CGFloat
    var animatableData:CGFloat {
        get { fraction }
        set { fraction = newValue }
    }
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            // Forward: incoming page +width, outgoing page -width.
            // Back: incoming page -width, outgoing page +width.
            let sign:CGFloat = direction.backwards == entering ? -1:1
            content.frame(width:geometry.size.width,height:geometry.size.height)
                .offset(x:fraction*sign*geometry.size.width)
        }
    }
}
enum MenuMotion {
    // A single gesture: start flipping, render the first frame, then glide
    // the page in the same interval rather than waiting for the flip to end.
    static let page = 0.42
    static let handoff = 0.018
    static let selectionFlip = 0.26
}
private struct PrintedPressFeedback: ButtonStyle {
    @Binding var pressing:Bool
    func makeBody(configuration:Configuration) -> some View {
        configuration.label.onChange(of:configuration.isPressed) { _,isPressed in
            pressing = isPressed
        }
    }
}
struct PrintedFlipButton<Content:View>: View {
    @Binding var groupBusy:Bool
    var face:Color = ivory
    var lightFace:Bool = true
    var accent:Color = vermilion
    var height:CGFloat = 52
    var compact:Bool = false
    var selected:Bool = false
    var effects:Effects? = nil
    var navigates = false
    var selectsImmediately = false
    let action:() -> Void
    @ViewBuilder let content:() -> Content
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.isEnabled) private var enabled
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("haptic") private var haptic = true
    @State private var start:Date?
    @State private var turned = false
    @State private var pressing = false
    @State private var pressWasSelected = false
    @State private var departureStarted = false
    @State private var axisIsVertical = false
    @State private var direction = 1.0
    @State private var task:Task<Void,Never>?
    @State private var feedback = 0
    private var duration:Double { navigates ? MenuMotion.page : MenuMotion.selectionFlip }

    var body:some View {
        Button { activate(swiping:false,direction:1) } label: {
            TimelineView(.animation(paused:start == nil || reduced)) { clock in
                let raw = start.map { min(1,max(0,clock.date.timeIntervalSince($0)/duration)) } ?? (turned ? 1:0)
                let eased = raw*raw*(3-2*raw)
                let angle = reduced ? 0 : eased*180
                let reverse = angle >= 90
                tile(active:pressing || start != nil || turned || departureStarted)
                    .rotation3DEffect(.degrees(direction*(reverse ? angle-180 : angle)),
                        axis:(x:axisIsVertical ? 0.0:1.0,y:axisIsVertical ? 1.0:0.0,z:0.0),perspective:0.6)
                    .scaleEffect(reduced ? 1 : 1-0.035*sin(raw*Double.pi))
            }.contentShape(Rectangle())
        }.buttonStyle(PrintedPressFeedback(pressing:$pressing))
            .simultaneousGesture(DragGesture(minimumDistance:18)
                .onEnded { value in
                    let x = value.translation.width, y = value.translation.height
                    guard abs(x) >= 36,abs(x) > abs(y)*1.5 else { return }
                    activate(swiping:true,direction:x > 0 ? 1 : -1)
                })
            .accessibilityHint(GameText.text("タップまたは左右にスワイプ"))
            .sensoryFeedback(.impact(weight:.light),trigger:feedback)
            .opacity(enabled ? 1:0.55)
            .onDisappear { cancel(preserveVisual:navigates && departureStarted) }
            .onChange(of:scenePhase) { _,phase in
                if phase != .active { cancel() }
            }
    }
    private func tile(active:Bool) -> some View {
        let radius:CGFloat = compact ? 12:18
        let shape = RoundedRectangle(cornerRadius:radius)
        // A single pressed gold face from contact to the end of rotation.
        // Never flash an unrelated white face half way through.
        let wasSelected = start != nil || turned || departureStarted ? pressWasSelected : selected
        let pressedColor = wasSelected ? Color(red:0.96,green:0.65,blue:0.20) : neon
        let color = active ? pressedColor : face
        let textColor = active || lightFace ? ink : ivory
        return ZStack {
            shape.fill(accent)
                .overlay { shape.stroke(ink,lineWidth:2) }
                .offset(y:4)
            shape.fill(color)
                .overlay {
                    Canvas { ctx,size in
                        // Restrained ink stipple at the two ends, matching Paper.
                        var marks = Path()
                        for row in 0..<5 {
                            for column in 0..<8 {
                                let radius = max(0.3,1.35-Double(column+row)*0.085)
                                let x = 5+Double(column)*3.2
                                let y = 6+Double(row)*3.2
                                marks.addEllipse(in:CGRect(x:x,y:y,width:radius*2,height:radius*2))
                                marks.addEllipse(in:CGRect(x:size.width-x-radius*2,y:size.height-y-radius*2,width:radius*2,height:radius*2))
                            }
                        }
                        ctx.fill(marks,with:.color(textColor.opacity(0.19)))
                    }.clipShape(shape).allowsHitTesting(false)
                }
                .overlay { shape.stroke(ink,lineWidth:1.5) }
                .overlay { shape.inset(by:3).strokeBorder(selected ? accent : textColor.opacity(0.22),lineWidth:selected ? 1.5:0.8) }
            content().foregroundStyle(textColor)
                .padding(.horizontal,compact ? 9:16)
                .padding(.vertical,6)
                .frame(maxWidth:.infinity)
        }.frame(height:height)
            .padding(.bottom,5)
            .fixedSize(horizontal:false,vertical:true)
            .shadow(color:.black.opacity(0.22),radius:2,x:0,y:2)
    }
    private func activate(swiping:Bool,direction:Double) {
        guard enabled,!groupBusy,task == nil else { return }
        if haptic { feedback += 1 }
        effects?.menuFlip()
        if reduced { if navigates { effects?.menuSwipe() }; action(); return }
        groupBusy = true
        pressWasSelected = selected
        axisIsVertical = swiping
        self.direction = direction
        start = Date()
        // A selector's old highlight clears on the press itself, not after the spin.
        if selectsImmediately && !navigates { action() }
        task = Task { @MainActor in
            if navigates {
                // Allow the first flip frame to be committed before changing the
                // route. The outgoing TimelineView keeps turning during removal.
                do { try await Task.sleep(for:.seconds(MenuMotion.handoff)) }
                catch { return }
                guard !Task.isCancelled else { return }
                departureStarted = true
                effects?.menuSwipe()
                action()
                do { try await Task.sleep(for:.seconds(duration - MenuMotion.handoff)) }
                catch { return }
                guard !Task.isCancelled else { return }
                start = nil
                turned = true
                do { try await Task.sleep(for:.milliseconds(45)) } catch { return }
                guard !Task.isCancelled else { return }
                turned = false
                departureStarted = false
            } else {
                do { try await Task.sleep(for:.seconds(duration)) }
                catch { return }
                guard !Task.isCancelled else { return }
                start = nil
                if !selectsImmediately { action() }
            }
            task = nil
            groupBusy = false
        }
    }
    private func cancel(preserveVisual:Bool = false) {
        guard task != nil else { return }
        task?.cancel()
        task = nil
        // SwiftUI may signal disappearance while the removal transition is
        // still visible. Keep its timestamp; progress then clamps to the
        // turned face, never jumps to the front midway across the screen.
        if !preserveVisual {
            start = nil
            turned = false
            departureStarted = false
        }
        groupBusy = false
    }
}


// Original, compact ink-stamp pictograms for the title and game UI. All use
// the same thick strokes, vermilion offset and crisp pale/ink contrasts as
// the actual stones. They scale natively; no platform symbol artwork.
struct MenuEmblem: View {
    let name:String
    var body:some View {
        Canvas { context,size in
            var g = context
            let scale = min(size.width,size.height)/48
            g.translateBy(x:(size.width-48*scale)/2,y:(size.height-48*scale)/2)
            g.scaleBy(x:scale,y:scale)
            func poly(_ points:[CGPoint]) -> Path {
                var path = Path()
                path.addLines(points)
                path.closeSubpath()
                return path
            }
            func path(_ coords:[CGFloat]) -> Path {
                var points = [CGPoint]()
                for i in stride(from:0,to:coords.count-1,by:2) {
                    points.append(CGPoint(x:coords[i],y:coords[i+1]))
                }
                return poly(points)
            }
            func stroke(_ coords:[CGFloat],width:CGFloat = 4,accent:Bool = false) {
                var a = Path()
                if coords.count >= 2 { a.move(to:CGPoint(x:coords[0],y:coords[1])) }
                for i in stride(from:2,to:coords.count-1,by:2) {
                    a.addLine(to:CGPoint(x:coords[i],y:coords[i+1]))
                }
                g.stroke(a,with:accent ? .color(vermilion):.foreground,
                         style:StrokeStyle(lineWidth:width,lineCap:.round,lineJoin:.round))
            }
            func stamp(_ shape:Path) {
                var rim = g
                rim.translateBy(x:1.4,y:2)
                rim.fill(shape,with:.color(vermilion))
                g.fill(shape,with:.foreground)
            }
            func disk(_ x:CGFloat,_ y:CGFloat,_ player:Int,_ scale:CGFloat = 0.30) {
                var stone = g
                stone.translateBy(x:x,y:y)
                stone.scaleBy(x:scale,y:scale)
                MissionArt.drawPiece(stone,player:player,appearance:.standard)
            }

            switch name {
            case "play.fill","play.circle.fill":
                stamp(path([14,7,40,24,14,41]))
                if name == "play.circle.fill" {
                    g.stroke(Path(ellipseIn:CGRect(x:3,y:3,width:42,height:42)),with:.foreground,lineWidth:3)
                }
            case "graduationcap.fill","book.closed.fill":
                // Open manual: two bound leaves, placement mark and sliding arrow.
                stroke([24,13,10,6,4,8,4,34,11,32,24,40,37,32,44,34,44,8,38,6,24,13,24,40],width:3.5)
                stroke([10,16,17,19],width:3)
                stroke([10,23,18,26],width:3)
                g.fill(Path(ellipseIn:CGRect(x:29,y:15,width:10,height:6)),with:.color(vermilion))
                stroke([29,27,39,27,35,23],width:3,accent:true)
                stroke([32,39,41,36],width:2,accent:true)
            case "flag.checkered","flag.fill":
                stroke([9,43,9,5],width:5)
                stamp(path([13,7,41,10,35,20,41,29,13,27]))
                for i in 0..<3 {
                    let x = CGFloat(16+i*7)
                    g.fill(Path(CGRect(x:x,y:CGFloat(i%2)*7+11,width:7,height:7)),with:.color(ivory))
                }
                stroke([4,43,17,43],width:4,accent:true)
            case "gamecontroller.fill":
                let tile = RoundedRectangle(cornerRadius:5).path(in:CGRect(x:4,y:4,width:40,height:40))
                g.stroke(tile,with:.foreground,lineWidth:3.5)
                stroke([24,5,24,43],width:2)
                stroke([5,24,43,24],width:2)
                disk(14,14,1,0.20)
                disk(34,14,-1,0.20)
                disk(34,34,1,0.20)
                g.fill(Path(ellipseIn:CGRect(x:10,y:30,width:8,height:8)),with:.color(vermilion))
            case "square.grid.2x2.fill":
                let rear = RoundedRectangle(cornerRadius:4).path(in:CGRect(x:5,y:5,width:28,height:34))
                g.stroke(rear,with:.color(vermilion),lineWidth:4)
                let front = RoundedRectangle(cornerRadius:4).path(in:CGRect(x:14,y:10,width:29,height:34))
                stamp(front)
                g.fill(path([30,15,22,28,28,28,24,39,36,24,29,24]),with:.color(neon))
            case "gearshape.fill":
                var points = [CGPoint]()
                for n in 0..<40 {
                    let radius:CGFloat = n%4 == 0 || n%4 == 3 ? 17.5:22
                    let angle = Double(n)*Double.pi/20 - Double.pi/2
                    points.append(CGPoint(x:24+radius*cos(angle),y:24+radius*sin(angle)))
                }
                var cog = poly(points)
                cog.addEllipse(in:CGRect(x:16,y:16,width:16,height:16))
                var rim = g
                rim.translateBy(x:1,y:2)
                rim.fill(cog,with:.color(vermilion),style:FillStyle(eoFill:true))
                g.fill(cog,with:.foreground,style:FillStyle(eoFill:true))
                g.stroke(Path(ellipseIn:CGRect(x:16,y:16,width:16,height:16)),with:.color(vermilion),lineWidth:2)
            case "person.fill":
                disk(24,24,1,0.43)
                stroke([8,39,40,39],width:3,accent:true)
            case "person.2.fill":
                disk(17,17,-1,0.31)
                disk(31,30,1,0.31)
            case "house.fill":
                stamp(path([3,21,24,3,45,21,40,21,40,43,8,43,8,21]))
                g.fill(Path(CGRect(x:20,y:28,width:10,height:15)),with:.color(vermilion))
            case "arrow.clockwise","arrow.counterclockwise":
                if name == "arrow.counterclockwise" { g.translateBy(x:48,y:0); g.scaleBy(x:-1,y:1) }
                var ring = Path()
                ring.addArc(center:CGPoint(x:24,y:25),radius:16,startAngle:.degrees(-60),endAngle:.degrees(245),clockwise:false)
                g.stroke(ring,with:.foreground,style:StrokeStyle(lineWidth:5,lineCap:.round))
                stamp(path([27,3,45,7,39,24]))
            case "paintpalette.fill":
                disk(16,18,1,0.29)
                disk(31,29,-1,0.29)
                stroke([28,6,41,12,34,19],width:3,accent:true)
            case "circle.lefthalf.filled":
                disk(16,25,1,0.28)
                disk(33,25,-1,0.28)
            case "lock.fill":
                var arc = Path()
                arc.addArc(center:CGPoint(x:24,y:19),radius:10,startAngle:.degrees(180),endAngle:.degrees(0),clockwise:false)
                g.stroke(arc,with:.foreground,lineWidth:4)
                stamp(RoundedRectangle(cornerRadius:4).path(in:CGRect(x:10,y:19,width:28,height:22)))
                g.fill(Path(ellipseIn:CGRect(x:21,y:25,width:6,height:6)),with:.color(neon))
            case "arrow.up.and.down.and.arrow.left.and.right","arrow.up.and.down.and.arrow.left.and.arrow.right":
                stroke([7,24,41,24,35,18],width:4)
                stroke([7,24,13,30],width:4)
                stroke([24,7,24,41,18,35],width:4)
                stroke([24,7,30,13],width:4)
            case "hand.draw.fill":
                disk(24,16,1,0.27)
                stroke([24,24,24,41,13,33],width:4)
                stroke([24,41,35,33],width:4,accent:true)
            case "chevron.left":
                stroke([32,6,14,24,32,42],width:6)
            case "chevron.right":
                stroke([16,6,34,24,16,42],width:6)
            default:
                // A conspicuous board-style warning mark for game notices.
                stamp(path([24,3,46,43,2,43]))
                stroke([24,15,24,28],width:4,accent:true)
                g.fill(Path(ellipseIn:CGRect(x:21,y:33,width:6,height:6)),with:.color(neon))
            }
        }.aspectRatio(1,contentMode:.fit).accessibilityHidden(true)
    }
}

// Keeps consequential prompts in the game world rather than system popovers.
struct PrintedDialog: View {
    let title:String
    let message:String
    var symbol = "warning"
    let primary:String
    var cancel:String? = nil
    var destructive = false
    var effects:Effects? = nil
    let confirm:()->Void
    var dismiss:()->Void = {}
    @State private var flipping = false

    var body:some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea()
                .accessibilityHidden(true)
            VStack(spacing:14) {
                MenuEmblem(name:symbol).frame(width:50,height:50)
                    .foregroundStyle(neon)
                Text(GameText.text(title)).font(.lubri(23)).foregroundStyle(ivory)
                    .multilineTextAlignment(.center).fixedSize(horizontal:false,vertical:true)
                Rectangle().fill(vermilion).frame(height:2)
                Text(GameText.text(message)).font(.lubri(17)).foregroundStyle(ivory.opacity(0.88))
                    .multilineTextAlignment(.center).lineSpacing(3).fixedSize(horizontal:false,vertical:true)
                PrintedFlipButton(groupBusy:$flipping,face:destructive ? vermilion : neon,
                                  lightFace:true,height:46,effects:effects,action:confirm) {
                    Text(GameText.text(primary)).font(.lubri(19)).lineLimit(1).minimumScaleFactor(0.75)
                }.accessibilityLabel(Text(GameText.text(primary)))
                if let cancel {
                    PrintedFlipButton(groupBusy:$flipping,face:cocoa,lightFace:false,height:42,
                                      compact:true,effects:effects,action:dismiss) {
                        Text(GameText.text(cancel)).font(.lubri(17))
                    }.accessibilityLabel(Text(GameText.text(cancel)))
                }
            }.padding(19).frame(maxWidth:310)
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius:19).fill(vermilion).offset(y:5)
                        RoundedRectangle(cornerRadius:19).fill(ink)
                        Paper().clipShape(RoundedRectangle(cornerRadius:19))
                        RoundedRectangle(cornerRadius:19).stroke(neon,lineWidth:1.5)
                        RoundedRectangle(cornerRadius:16).stroke(ivory.opacity(0.17),lineWidth:1).padding(4)
                    }
                }
                .shadow(color:.black.opacity(0.65),radius:14,x:0,y:7)
                .padding(.horizontal,20)
                .accessibilityElement(children:.contain)
        }.frame(maxWidth:.infinity,maxHeight:.infinity)
    }
}


// Original print-style battle wallpapers. Their silhouettes live around
// the rim; the middle stays dark so the real board and text remain legible.
struct BattleBackdrop:View {
    let id:String
    var body:some View {
        if id == "background.original" {
            Paper()
        } else {
            Canvas { context,size in
                guard size.width > 0,size.height > 0 else { return }
                var g = context
                g.scaleBy(x:size.width/390,y:size.height/844)
                WallpaperInk.paint(&g,id:id)
            }.accessibilityHidden(true).allowsHitTesting(false)
        }
    }
}

private enum WallpaperInk {
    private struct Palette {
        let dark:UInt32
        let mid:UInt32
        let accent:UInt32
        let detail:UInt32
        let motif:Int
    }
    private static func color(_ n:UInt32) -> Color {
        Color(red:Double((n>>16)&255)/255,green:Double((n>>8)&255)/255,blue:Double(n&255)/255)
    }
    private static func palette(_ id:String) -> Palette {
        switch id {
        case "background.inkflow": return Palette(dark:0x180E0D,mid:0x321814,accent:0xF44A26,detail:0xEFC68D,motif:0)
        case "background.bluewave": return Palette(dark:0x080F21,mid:0x183451,accent:0x5086B7,detail:0xC7E6EC,motif:1)
        case "background.goldrust": return Palette(dark:0x18130B,mid:0x302318,accent:0xD99233,detail:0xF0D39A,motif:2)
        case "background.bamboo": return Palette(dark:0x091914,mid:0x18362A,accent:0x618F5D,detail:0xB9C79B,motif:3)
        case "background.sakura": return Palette(dark:0x201019,mid:0x40232E,accent:0xC06F80,detail:0xF1C2AD,motif:4)
        case "background.steel": return Palette(dark:0x101318,mid:0x252A32,accent:0x80929C,detail:0xCDD4CB,motif:5)
        case "background.sand": return Palette(dark:0x211914,mid:0x3D2E21,accent:0xAD8050,detail:0xE9CDA2,motif:6)
        case "background.violet": return Palette(dark:0x180F24,mid:0x32213F,accent:0x9464A7,detail:0xD5BBE0,motif:7)
        case "background.flame": return Palette(dark:0x1D0A0B,mid:0x3F1812,accent:0xD94328,detail:0xF9A342,motif:8)
        case "background.snow": return Palette(dark:0x0C1A25,mid:0x1D3743,accent:0x78ADB9,detail:0xDCE9E5,motif:9)
        case "background.secret.thunder": return Palette(dark:0x140E0C,mid:0x362019,accent:0xF6C14E,detail:0xE9552D,motif:10)
        case "background.secret.fuji": return Palette(dark:0x10172A,mid:0x24334B,accent:0xCF462D,detail:0xEBDCCB,motif:11)
        default: return Palette(dark:0x090911,mid:0x23182F,accent:0x9A75C4,detail:0xE7C574,motif:12)
        }
    }
    static func paint(_ g:inout GraphicsContext,id:String) {
        let style = palette(id)
        let dark = color(style.dark), mid = color(style.mid), accent = color(style.accent), pale = color(style.detail)
        let rect = CGRect(x:0,y:0,width:390,height:844)
        g.fill(Path(rect),with:.radialGradient(Gradient(colors:[mid,dark]),center:CGPoint(x:195,y:398),startRadius:0,endRadius:490))
        func polygon(_ points:[CGPoint]) -> Path {
            var p = Path()
            p.addLines(points); p.closeSubpath()
            return p
        }
        func coords(_ values:[CGFloat]) -> Path {
            polygon(stride(from:0,to:values.count-1,by:2).map { CGPoint(x:values[$0],y:values[$0+1]) })
        }
        func line(_ values:[CGFloat],_ inkColor:Color,_ width:CGFloat = 2) {
            var p = Path()
            p.move(to:CGPoint(x:values[0],y:values[1]))
            for i in stride(from:2,to:values.count-1,by:2) { p.addLine(to:CGPoint(x:values[i],y:values[i+1])) }
            g.stroke(p,with:.color(inkColor),style:StrokeStyle(lineWidth:width,lineCap:.round,lineJoin:.round))
        }
        func disk(_ x:CGFloat,_ y:CGFloat,_ radius:CGFloat,_ fill:Color) {
            g.fill(Path(ellipseIn:CGRect(x:x-radius,y:y-radius,width:radius*2,height:radius*2)),with:.color(fill))
        }
        // Fine, deterministic ink grain, denser at the borders. No animation or
        // randomness at render time; the exact same art appears in the swatches.
        var seed = UInt64(style.motif+193)
        var grain = Path()
        for _ in 0..<1050 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let x = Double((seed>>24)%3900)/10
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let y = Double((seed>>25)%8440)/10
            let edge = min(x,390-x,y*0.48,(844-y)*0.48)
            let radius = edge < 66 ? 0.9+Double(seed%13)/10 : 0.3
            grain.addEllipse(in:CGRect(x:x,y:y,width:radius*2,height:radius*2))
        }
        g.fill(grain,with:.color(pale.opacity(0.11)))
        // Shared torn ink border: asymmetrical corner strokes keep the ZURASHI
        // print identity even when every central motif is different.
        for corner in 0..<2 {
            var a = g
            if corner == 1 { a.translateBy(x:390,y:844); a.rotate(by:.degrees(180)) }
            a.fill(coords([-20,0,220,0,158,17,177,15,102,50,139,37,-20,160]),with:.color(accent.opacity(0.22)))
            a.fill(coords([-15,0,151,0,91,14,125,11,35,54,65,44,-15,101]),with:.color(accent.opacity(0.55)))
            a.fill(coords([-15,22,94,0,72,13,-15,53]),with:.color(pale.opacity(0.23)))
        }

        switch style.motif {
        case 0: // hand-torn vermilion brush
            for n in 0..<8 {
                let y = CGFloat(n*9)
                g.fill(coords([-14,72+y,120-y,7,210-y,0,45,78+y,-14,105+y]),with:.color(accent.opacity(0.12+Double(n%3)*0.10)))
            }
            line([0,811,98,749,168,739,390,645],pale.opacity(0.35),3)
        case 1: // indigo seigaiha
            for part in 0..<2 {
                var a = g
                if part == 1 { a.translateBy(x:390,y:844); a.rotate(by:.degrees(180)) }
                for row in 0..<5 {
                    for column in 0..<7 {
                        let x = CGFloat(column*58 + (row%2)*29-18)
                        let y = CGFloat(28+row*23)
                        for radius in [CGFloat(29),22,15,8] {
                            var arc = Path()
                            arc.addArc(center:CGPoint(x:x,y:y),radius:radius,startAngle:.degrees(180),endAngle:.degrees(360),clockwise:false)
                            a.stroke(arc,with:.color(accent.opacity(0.38)),lineWidth:2)
                        }
                    }
                }
            }
        case 2: // stamped sun and gold engraving
            disk(323,79,43,accent.opacity(0.72))
            g.stroke(Path(ellipseIn:CGRect(x:276,y:32,width:94,height:94)),with:.color(pale.opacity(0.45)),lineWidth:2)
            for n in 0..<20 {
                let angle = Double(n)*Double.pi/10
                let x = 323+cos(angle)*51,y = 79+sin(angle)*51
                line([x,y,323+cos(angle)*83,79+sin(angle)*83],accent.opacity(0.40),2)
            }
            for n in 0..<12 { line([-8,690+CGFloat(n*12),94,825+CGFloat(n*5)],pale.opacity(0.22),2) }
        case 3: // bamboo, edge only
            for n in 0..<6 {
                let x = CGFloat(n*14)-12
                line([x,844,x+24,470,x+5,163],accent.opacity(0.45),5)
                for y in stride(from:180,through:800,by:98) {
                    line([x-5,CGFloat(y),x+9,CGFloat(y)-3],pale.opacity(0.28),3)
                    g.fill(coords([x+7,CGFloat(y),x+65,CGFloat(y)-30,x+31,CGFloat(y)+3]),with:.color(accent.opacity(0.4)))
                }
            }
            line([385,0,375,280,394,498],accent.opacity(0.4),7)
        case 4: // rim cherry blossom stamps
            for n in 0..<23 {
                let x = CGFloat(n%2 == 0 ? (n*29)%100 : 290+(n*17)%100)
                let y = CGFloat(n < 12 ? (n*41)%151 : 665+(n*43)%179)
                let radius = CGFloat(10+n%5*2)
                for petal in 0..<5 {
                    let angle = Double(petal)*2*Double.pi/5
                    let qx = x+cos(angle)*radius/2, qy = y+sin(angle)*radius/2
                    disk(qx,qy,radius*0.43,accent.opacity(0.48))
                }
                disk(x,y,2.2,pale.opacity(0.76))
            }
        case 5: // stamped iron plates and rivets
            for n in 0..<9 {
                let x = CGFloat(n*49)
                g.fill(coords([x-30,0,x+6,0,x+60,91,x+25,102]),with:.color(accent.opacity(0.20)))
                line([x-30,0,x+25,102],pale.opacity(0.28),1.5)
                disk(x+27,83,2.5,accent.opacity(0.65))
                line([x-50,844,x+24,746],accent.opacity(0.34),4)
            }
        case 6: // layered sand / woodblock contours
            for n in 0..<18 {
                var wave = Path()
                let y = CGFloat(688+n*9)
                wave.move(to:CGPoint(x:0,y:y))
                wave.addQuadCurve(to:CGPoint(x:190,y:y+23),control:CGPoint(x:90,y:y-44))
                wave.addQuadCurve(to:CGPoint(x:390,y:y-18),control:CGPoint(x:300,y:y+66))
                g.stroke(wave,with:.color(accent.opacity(0.22+Double(n%3)*0.05)),lineWidth:2)
            }
            for n in 0..<10 {
                let y = CGFloat(n*9)
                line([0,y,83,y+26,147,y+10,240,y+19],pale.opacity(0.18),2)
            }
        case 7: // purple mist, mountainous border
            g.fill(coords([0,844,0,738,62,669,101,730,156,695,222,755,291,648,390,736,390,844]),with:.color(accent.opacity(0.32)))
            g.fill(coords([0,844,0,799,96,742,160,792,241,724,324,784,390,742,390,844]),with:.color(accent.opacity(0.43)))
            for n in 0..<7 { line([0,95+CGFloat(n*9),84,93+CGFloat(n*9),176,119+CGFloat(n*9)],pale.opacity(0.17),2) }
        case 8: // angular lotus flames
            for n in 0..<8 {
                let x = CGFloat(n*56-28)
                g.fill(coords([x,844,x+19,730,x+34,771,x+46,705,x+64,794,x+78,755,x+92,844]),with:.color(accent.opacity(0.24+Double(n%3)*0.12)))
            }
            for n in 0..<6 { line([0,CGFloat(n*17),70,44+CGFloat(n*11),116,12+CGFloat(n*7)],pale.opacity(0.22),4) }
        case 9: // cold geometrical snow stamps
            for n in 0..<18 {
                let x = CGFloat(n%2 == 0 ? (n*47)%93 : 297+(n*23)%93)
                let y = CGFloat(n*107%844)
                let radius = CGFloat(8+n%4*3)
                for arm in 0..<6 {
                    let a = Double(arm)*Double.pi/3
                    line([x,y,x+cos(a)*radius,y+sin(a)*radius],pale.opacity(0.42),1.7)
                    let px = x+cos(a)*radius*0.7, py = y+sin(a)*radius*0.7
                    line([px+cos(a+2.4)*4,py+sin(a+2.4)*4,px,py,px+cos(a-2.4)*4,py+sin(a-2.4)*4],accent.opacity(0.55),1.3)
                }
            }
        case 10: // secret thunder
            for corner in 0..<2 {
                var a = g
                if corner == 1 { a.translateBy(x:390,y:844); a.rotate(by:.degrees(180)) }
                a.fill(coords([-8,11,125,1,88,50,143,53,37,158,70,80,8,86]),with:.color(accent.opacity(0.80)))
                a.fill(coords([216,0,270,0,228,40,259,40,183,109,207,57,182,55]),with:.color(pale.opacity(0.46)))
                for q in 0..<6 {
                    a.fill(coords([18+CGFloat(q*20),35,29+CGFloat(q*20),74,39+CGFloat(q*20),69]),with:.color(accent.opacity(0.22)))
                }
            }
        case 11: // secret Fuji woodblock, red sun / snow
            disk(296,95,56,accent.opacity(0.80))
            g.fill(coords([0,844,58,803,120,765,195,655,239,719,282,765,390,820,390,844]),with:.color(color(0x526C90).opacity(0.72)))
            g.fill(coords([128,754,195,655,243,723,218,709,208,722,192,700,181,725,162,718]),with:.color(pale.opacity(0.76)))
            for n in 0..<6 { line([0,793+CGFloat(n*9),90,775+CGFloat(n*12),180,800+CGFloat(n*7),390,781+CGFloat(n*9)],accent.opacity(0.25),2) }
        default: // secret eclipse: dark ring and gold-red corona
            for n in 0..<3 {
                let rad = CGFloat(58+n*9)
                g.stroke(Path(ellipseIn:CGRect(x:310-rad,y:84-rad,width:rad*2,height:rad*2)),with:.color((n == 0 ? pale:accent).opacity(0.68-Double(n)*0.16)),lineWidth:n == 0 ? 6:2)
            }
            disk(310,84,54,dark)
            for n in 0..<24 {
                let angle = Double(n)*Double.pi/12
                line([310+cos(angle)*78,84+sin(angle)*78,310+cos(angle)*(92+Double(n%3)*8),84+sin(angle)*(92+Double(n%3)*8)],accent.opacity(0.44),2)
            }
            for n in 0..<8 { line([0,730+CGFloat(n*13),59,748+CGFloat(n*9),118,802+CGFloat(n*5)],pale.opacity(0.29),2) }
        }
    }
}

// Five silhouettes and five engraving treatments distinguish all twenty-five
// collectible charms. The inset effect uses the actual game skill artwork.
struct CharmBadge:View {
    let charm:CharmReward
    var body:some View {
        ZStack {
            Canvas { context,size in
                var g = context
                let scale = min(size.width,size.height)/80
                g.translateBy(x:(size.width-80*scale)/2,y:(size.height-80*scale)/2)
                g.scaleBy(x:scale,y:scale)
                let tints:[Color] = [vermilion,Color(red:0.38,green:0.68,blue:0.77),neon,
                    Color(red:0.39,green:0.63,blue:0.47),Color(red:0.69,green:0.45,blue:0.76)]
                let tint = tints[(charm.art/5 + charm.art%5)%5]
                let border = charm.isSecret ? neon:tint
                let rect = CGRect(x:13,y:13,width:54,height:58)
                var shape = Path()
                switch charm.art%5 {
                case 0: shape = RoundedRectangle(cornerRadius:12).path(in:rect)
                case 1: shape = Path(ellipseIn:rect)
                case 2:
                    shape.addLines([CGPoint(x:40,y:10),CGPoint(x:69,y:35),CGPoint(x:60,y:69),CGPoint(x:20,y:69),CGPoint(x:11,y:35)]);shape.closeSubpath()
                case 3:
                    shape.addLines([CGPoint(x:40,y:8),CGPoint(x:69,y:40),CGPoint(x:40,y:74),CGPoint(x:11,y:40)]);shape.closeSubpath()
                default:
                    shape.addLines([CGPoint(x:14,y:17),CGPoint(x:40,y:9),CGPoint(x:66,y:17),CGPoint(x:66,y:55),CGPoint(x:40,y:73),CGPoint(x:14,y:55)]);shape.closeSubpath()
                }
                var side = g
                side.translateBy(x:2,y:3)
                side.fill(shape,with:.color(vermilion))
                g.fill(shape,with:.color(ink))
                g.stroke(shape,with:.color(border),lineWidth:3)
                var detail = g
                detail.clip(to:shape)
                var dots = Path()
                for row in 0..<5 {
                    for column in 0..<7 {
                        let d = 1+CGFloat((row+column+charm.art)%3)*0.48
                        dots.addEllipse(in:CGRect(x:CGFloat(14+column*3),y:CGFloat(17+row*3),width:d,height:d))
                        dots.addEllipse(in:CGRect(x:CGFloat(64-column*3),y:CGFloat(67-row*3),width:d,height:d))
                    }
                }
                detail.fill(dots,with:.color(border.opacity(0.7)))
                g.stroke(Path(ellipseIn:CGRect(x:34,y:3,width:12,height:12)),with:.color(border),lineWidth:3)
                if charm.isSecret {
                    g.stroke(Path(ellipseIn:CGRect(x:22,y:24,width:36,height:35)),with:.color(neon.opacity(0.65)),
                             style:StrokeStyle(lineWidth:1,dash:[3,2]))
                }
            }.allowsHitTesting(false)
            CharmInsignia(index:charm.art,secret:charm.isSecret)
                .padding(19).accessibilityHidden(true)

        }.aspectRatio(1,contentMode:.fit).accessibilityHidden(true)
    }
}


// Each charm is a different engraved object or crest, not a recolored icon.
// Two ink colors and a few hand-print marks keep it readable at tile size.
private struct CharmInsignia:View {
    let index:Int
    let secret:Bool
    var body:some View {
        Canvas { context,size in
            var g = context
            let scale = min(size.width,size.height)/40
            g.translateBy(x:(size.width-40*scale)/2,y:(size.height-40*scale)/2)
            g.scaleBy(x:scale,y:scale)
            let main = secret ? neon:ivory
            let red = vermilion
            func shape(_ v:[CGFloat]) -> Path {
                var p = Path()
                p.addLines(stride(from:0,to:v.count-1,by:2).map { CGPoint(x:v[$0],y:v[$0+1]) })
                p.closeSubpath()
                return p
            }
            func stamp(_ v:[CGFloat],_ color:Color? = nil) { g.fill(shape(v),with:.color(color ?? main)) }
            func line(_ v:[CGFloat],_ color:Color? = nil,_ width:CGFloat = 2.8) {
                var p = Path()
                p.move(to:CGPoint(x:v[0],y:v[1]))
                for i in stride(from:2,to:v.count-1,by:2) { p.addLine(to:CGPoint(x:v[i],y:v[i+1])) }
                g.stroke(p,with:.color(color ?? main),style:StrokeStyle(lineWidth:width,lineCap:.round,lineJoin:.round))
            }
            func circle(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ color:Color? = nil,outline:Bool = false) {
                let p = Path(ellipseIn:CGRect(x:x-r,y:y-r,width:r*2,height:r*2))
                if outline { g.stroke(p,with:.color(color ?? main),lineWidth:2.5) } else { g.fill(p,with:.color(color ?? main)) }
            }
            func loop(_ x:CGFloat,_ y:CGFloat,_ rad:CGFloat,_ color:Color? = nil) {
                g.stroke(Path(ellipseIn:CGRect(x:x-rad,y:y-rad,width:rad*2,height:rad*2)),with:.color(color ?? main),lineWidth:3)
            }
            func star(_ x:CGFloat,_ y:CGFloat,_ r:CGFloat,_ color:Color? = nil) {
                stamp([x,y-r,x+r*0.27,y-r*0.27,x+r,y,x+r*0.27,y+r*0.27,x,y+r,x-r*0.27,y+r*0.27,x-r,y,x-r*0.27,y-r*0.27],color)
            }
            func wave(_ x:CGFloat,_ y:CGFloat,_ color:Color) {
                var p = Path()
                p.move(to:CGPoint(x:x-13,y:y+3))
                p.addQuadCurve(to:CGPoint(x:x+1,y:y-4),control:CGPoint(x:x-5,y:y-12))
                p.addQuadCurve(to:CGPoint(x:x+13,y:y-5),control:CGPoint(x:x+8,y:y+3))
                g.stroke(p,with:.color(color),style:StrokeStyle(lineWidth:3,lineCap:.round))
            }

            switch index {
            case 0: // sprouting leaf crest
                stamp([20,30,8,21,4,8,18,12,23,24],main)
                stamp([21,25,23,8,36,4,35,19],red)
                line([20,34,22,21,30,11],main,2.5)
            case 1: // pinwheel
                for n in 0..<4 {
                    var a = g
                    a.translateBy(x:20,y:20);a.rotate(by:.degrees(Double(n*90)))
                    a.fill(shape([0,0,2,-15,15,-11,8,0]),with:.color(n%2 == 0 ? main:red))
                }
                circle(20,20,3,neon)
            case 2: // seal stamp, carved maze
                g.stroke(RoundedRectangle(cornerRadius:4).path(in:CGRect(x:5,y:5,width:30,height:30)),with:.color(red),lineWidth:3)
                line([11,29,11,11,29,11,29,18,18,18,18,29,29,29],main,3)
            case 3: // obsidian facets
                stamp([6,27,13,7,20,16,12,35],main)
                stamp([23,5,36,18,27,31,18,21],red)
                line([23,5,27,31,36,18],main,1.7)
            case 4: // linked cards
                loop(14,19,9,main);loop(25,21,9,red)
                line([17,13,23,27],main,3.5)
            case 5: // colored orb with rings
                circle(20,20,14,main)
                circle(15,12,8,red)
                loop(20,20,17,red)
                line([7,26,33,14],ink,2.5)
            case 6: // wind cut
                stamp([4,13,28,7,20,15,37,17,10,24,20,17],main)
                stamp([5,28,31,25,24,33,11,35],red)
            case 7: // star dust
                star(18,18,13);star(31,9,5,red);star(29,30,5,red)
                circle(8,31,2,main)
            case 8: // half white/black bell
                stamp([10,27,13,15,20,9,27,15,30,27,33,29,7,29],main)
                stamp([20,9,27,15,30,27,33,29,20,29],red)
                circle(20,34,3,main);loop(20,7,3,main)
            case 9: // duplicated diamonds
                stamp([14,5,26,16,14,27,2,16],red)
                stamp([25,13,38,26,25,38,12,26],main)
                line([25,20,25,32],ink,2)
            case 10: // braided cord knot
                loop(13,13,8,red);loop(27,13,8,main)
                loop(13,26,8,main);loop(27,26,8,red)
                circle(20,20,3,neon)
            case 11: // blade
                stamp([8,29,31,4,36,6,34,13,12,33],main)
                line([7,23,17,33],red,4)
                line([11,32,5,37],main,3)
            case 12: // miniature inro
                g.fill(RoundedRectangle(cornerRadius:5).path(in:CGRect(x:10,y:6,width:20,height:29)),with:.color(main))
                for y in [CGFloat(14),22,29] { line([11,y,29,y],ink,2) }
                line([31,8,34,31],red,2.5);circle(34,34,3,red)
            case 13: // double torii gate
                line([5,7,35,7],red,4);line([9,14,31,14],main,3)
                line([13,8,12,34],main,4);line([27,8,28,34],main,4)
                line([7,20,33,20],red,3)
            case 14: // carved vortex
                for n in 0..<3 {
                    var path = Path()
                    path.addArc(center:CGPoint(x:20+CGFloat(n),y:20),radius:CGFloat(15-n*4),
                                startAngle:.degrees(Double(15+n*80)),endAngle:.degrees(Double(305+n*80)),clockwise:false)
                    g.stroke(path,with:.color(n==1 ? red:main),style:StrokeStyle(lineWidth:3,lineCap:.round))
                }
            case 15: // jade bead ring
                loop(20,20,13,main)
                for n in 0..<7 { let angle = Double(n)*2*Double.pi/7;circle(20+cos(angle)*13,20+sin(angle)*13,4,n%2 == 0 ? main:red) }
                circle(20,20,4,red)
            case 16: // plover silhouette
                stamp([3,20,13,14,17,6,25,14,37,9,30,23,24,26,20,35,14,25],main)
                circle(17,14,2,red)
                line([4,32,12,31,20,34],red,2)
            case 17: // black and white twins
                circle(13,16,10,main);circle(26,24,10,red)
                circle(13,16,6,ink);circle(26,24,6,main)
            case 18: // dragon scales
                for row in 0..<3 { for col in 0..<3 {
                    let x=CGFloat(6+col*13+(row%2)*3),y=CGFloat(8+row*10)
                    stamp([x,y-4,x+6,y+3,x,y+8,x-6,y+3],(row+col)%2==0 ? main:red)
                } }
            case 19: // square formation
                g.stroke(Path(CGRect(x:6,y:6,width:28,height:28)),with:.color(main),lineWidth:3)
                line([20,6,20,34],red,2);line([6,20,34,20],red,2)
                for x in [CGFloat(12),28] { for y in [CGFloat(12),28] { circle(x,y,3,main) } }
            case 20: // secret thunder
                stamp([23,1,6,23,17,23,12,39,36,15,23,15],main)
                stamp([25,11,16,22,23,22,19,31,32,19,25,19],red)
                star(7,8,4,red)
            case 21: // secret divine wind
                wave(20,9,main);wave(20,19,red);wave(20,29,main)
                line([8,36,31,36],red,2)
            case 22: // secret dragon
                stamp([5,34,12,18,9,7,19,13,27,5,29,14,37,18,30,24,20,23,17,35],main)
                stamp([11,20,18,13,20,23,15,32],red)
                circle(25,17,2.8,ink);line([28,25,36,29],red,2)
            case 23: // secret star eater
                star(20,20,17,main)
                circle(24,17,11,ink)
                loop(24,17,12,red)
                star(34,6,4,red)
            default: // secret double moon
                circle(16,18,13,main);circle(21,14,10,ink)
                circle(25,25,11,red);circle(29,20,8,ink)
                star(7,9,4,neon)
            }
        }.accessibilityHidden(true)
    }
}

// Embossed ZURASHI control, rather than a floating system arrow.
// The two-tone coin and vermilion return arrow echo the board's printed pieces.
struct UndoMedallion: View {
    let enabled: Bool
    var body: some View {
        Canvas { context, size in
            var g = context
            let scale = min(size.width,size.height)/48
            g.translateBy(x:(size.width-48*scale)/2,y:(size.height-48*scale)/2)
            g.scaleBy(x:scale,y:scale)
            let base = RoundedRectangle(cornerRadius:11).path(in:CGRect(x:3,y:6,width:42,height:39))
            g.fill(base,with:.color(ink))
            let edge = RoundedRectangle(cornerRadius:11).path(in:CGRect(x:3,y:4,width:42,height:39))
            g.fill(edge,with:.color(vermilion.opacity(enabled ? 0.96:0.48)))
            let face = RoundedRectangle(cornerRadius:10).path(in:CGRect(x:3,y:2,width:42,height:38))
            g.fill(face,with:.linearGradient(Gradient(colors:[enabled ? ivory:ivory.opacity(0.55),enabled ? neon:ivory.opacity(0.35)]),
                startPoint:CGPoint(x:0,y:0),endPoint:CGPoint(x:0,y:43)))
            g.stroke(face,with:.color(enabled ? vermilion:ivory.opacity(0.55)),lineWidth:1.8)
            var arc = Path()
            arc.addArc(center:CGPoint(x:24,y:21),radius:12,startAngle:.degrees(218),endAngle:.degrees(-65),clockwise:true)
            g.stroke(arc,with:.color(enabled ? ink:ink.opacity(0.6)),style:StrokeStyle(lineWidth:4.2,lineCap:.round))
            var tip = Path()
            tip.move(to:CGPoint(x:9,y:9)); tip.addLine(to:CGPoint(x:21,y:9))
            tip.addLine(to:CGPoint(x:10,y:22)); tip.closeSubpath()
            g.fill(tip,with:.color(enabled ? vermilion:ink.opacity(0.6)))
            let stone = Path(ellipseIn:CGRect(x:19,y:17,width:10,height:10))
            g.fill(stone,with:.color(enabled ? vermilion:ink.opacity(0.5)))
            g.stroke(stone,with:.color(ink.opacity(0.45)),lineWidth:1)
        }.accessibilityHidden(true)
    }
}
