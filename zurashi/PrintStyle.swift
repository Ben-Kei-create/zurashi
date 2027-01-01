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
        }.aspectRatio(4.55,contentMode:.fit).accessibilityLabel("ズラーシ")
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
    let action:() -> Void
    @ViewBuilder let content:() -> Content
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.isEnabled) private var enabled
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("haptic") private var haptic = true
    @State private var start:Date?
    @State private var turned = false
    @State private var axisIsVertical = false
    @State private var direction = 1.0
    @State private var task:Task<Void,Never>?
    @State private var feedback = 0
    private let duration = 0.28

    var body:some View {
        Button { activate(swiping:false,direction:1) } label: {
            TimelineView(.animation(paused:start == nil || reduced)) { clock in
                let raw = start.map { min(1,max(0,clock.date.timeIntervalSince($0)/duration)) } ?? (turned ? 1:0)
                let eased = raw*raw*(3-2*raw)
                let angle = reduced ? 0 : eased*180
                let reverse = angle >= 90
                tile(reverse:reverse)
                    .rotation3DEffect(.degrees(direction*(reverse ? angle-180 : angle)),
                        axis:(x:axisIsVertical ? 0.0:1.0,y:axisIsVertical ? 1.0:0.0,z:0.0),perspective:0.6)
                    .scaleEffect(reduced ? 1 : 1-0.035*sin(raw*Double.pi))
            }.contentShape(Rectangle())
        }.buttonStyle(.plain)
            .simultaneousGesture(DragGesture(minimumDistance:18)
                .onEnded { value in
                    let x = value.translation.width, y = value.translation.height
                    guard abs(x) >= 36,abs(x) > abs(y)*1.5 else { return }
                    activate(swiping:true,direction:x > 0 ? 1 : -1)
                })
            .accessibilityHint("タップまたは左右にスワイプ")
            .sensoryFeedback(.impact(weight:.light),trigger:feedback)
            .opacity(enabled ? 1:0.55)
            .onDisappear { cancel() }
            .onChange(of:scenePhase) { _,phase in
                if phase != .active { cancel() }
            }
    }
    private func tile(reverse:Bool) -> some View {
        let radius:CGFloat = compact ? 12:18
        let shape = RoundedRectangle(cornerRadius:radius)
        let color = reverse ? (lightFace ? ink : ivory) : face
        let textColor = reverse ? (lightFace ? ivory : ink) : (lightFace ? ink : ivory)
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
        axisIsVertical = swiping
        self.direction = direction
        start = Date()
        task = Task { @MainActor in
            do { try await Task.sleep(for:.seconds(duration)) }
            catch { return }
            guard !Task.isCancelled else { return }
            start = nil
            if navigates {
                // Keep the back face visible while the whole old page slides away.
                turned = true
                effects?.menuSwipe()
                action()
                do { try await Task.sleep(for:.milliseconds(360)) } catch { return }
                guard !Task.isCancelled else { return }
                turned = false
                task = nil
                groupBusy = false
            } else {
                task = nil
                groupBusy = false
                action()
            }
        }
    }
    private func cancel() {
        guard task != nil else { return }
        task?.cancel()
        task = nil
        start = nil
        turned = false
        groupBusy = false
    }
}
