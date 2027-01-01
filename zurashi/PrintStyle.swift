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
            .accessibilityHint("タップまたは左右にスワイプ")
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
            case "undo.move":
                // Leave the bend open so the silhouette reads as a return, not a restart.
                var hook = Path()
                hook.move(to:CGPoint(x:2,y:15))
                hook.addLine(to:CGPoint(x:20,y:2))
                hook.addLine(to:CGPoint(x:20,y:10))
                hook.addCurve(to:CGPoint(x:44,y:39),
                              control1:CGPoint(x:39,y:10),control2:CGPoint(x:46,y:21))
                hook.addCurve(to:CGPoint(x:20,y:20),
                              control1:CGPoint(x:39,y:25),control2:CGPoint(x:32,y:20))
                hook.addLine(to:CGPoint(x:20,y:27))
                hook.closeSubpath()
                stamp(hook)
                disk(23,37.7,-1,0.225)
            case "arrow.clockwise":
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


// Keep both illustrated corners visible even in the compact customization tiles.
struct BattleBackdrop:View {
    let id:String
    private var asset:String {
        id.dropFirst("background.".count).replacingOccurrences(of:".",with:"-") + "-wall"
    }
    var body:some View {
        Image(asset).resizable().interpolation(.high)
            .overlay {
                // Protect the score and bottom actions from bright ink on the edges.
                LinearGradient(stops:[
                    .init(color:.black.opacity(0.12),location:0),
                    .init(color:.black.opacity(0.38),location:0.14),
                    .init(color:.clear,location:0.31),
                    .init(color:.clear,location:0.69),
                    .init(color:.black.opacity(0.44),location:0.91),
                    .init(color:.black.opacity(0.14),location:1)
                ],startPoint:.top,endPoint:.bottom)
            }
            .accessibilityHidden(true).allowsHitTesting(false)
    }
}

// The frame follows the original art index. A stable reward ID selects
// the same transparent crest in the collection and the equipment slots.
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
                let asset = charm.id.replacingOccurrences(of:".",with:"-")
                let centerY: CGFloat = charm.art % 5 == 2 ? 45 : 42
                let span: CGFloat = charm.art % 5 == 3 ? 36 : 42
                detail.draw(Image(asset),in:CGRect(x:40-span/2,y:centerY-span/2,width:span,height:span))
            }.allowsHitTesting(false)
        }.aspectRatio(1,contentMode:.fit).accessibilityHidden(true)
    }
}

extension View {
    func leadingExit(_ title:String = "閉じる", action:@escaping () -> Void) -> some View {
        toolbar {
            ToolbarItem(placement:.topBarLeading) {
                Button(GameText.text(title),action:action).font(.lubri(18)).frame(minHeight:44)
            }
        }
    }
}
