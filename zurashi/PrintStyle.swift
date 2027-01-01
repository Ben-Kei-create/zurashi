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
        if appearance.piece == "piece.original" {
            context.draw(piece(player),in:CGRect(x:-46,y:-39,width:92,height:78))
            return
        }
        let dark = player == 1
        let pureWhite = SwiftUI.Color(red:1,green:1,blue:1)
        let pale = Color(red:0.96,green:0.95,blue:0.88)
        let coal = Color(red:0.08,green:0.10,blue:0.13)
        let edge: Color
        let face: Color
        let gloss: Color
        switch appearance.piece {
        case "piece.ceramic":
            edge = Color(red:0.30,green:0.65,blue:0.93)
            face = dark ? coal : pale
            gloss = dark ? Color(red:0.24,green:0.32,blue:0.40) : pureWhite
        case "piece.metal":
            edge = Color(red:0.78,green:0.60,blue:0.30)
            face = dark ? coal : Color(red:0.88,green:0.89,blue:0.89)
            gloss = dark ? Color(red:0.29,green:0.32,blue:0.34) : pureWhite
        case "piece.wood":
            edge = Color(red:0.66,green:0.42,blue:0.22)
            face = dark ? Color(red:0.18,green:0.11,blue:0.065) : Color(red:0.90,green:0.80,blue:0.57)
            gloss = dark ? Color(red:0.38,green:0.24,blue:0.14) : Color(red:1,green:0.93,blue:0.76)
        case "piece.crystal":
            edge = Color(red:0.49,green:0.87,blue:0.96)
            face = dark ? Color(red:0.05,green:0.13,blue:0.23) : Color(red:0.83,green:0.95,blue:1)
            gloss = dark ? Color(red:0.18,green:0.39,blue:0.59) : pureWhite
        default:
            edge = dark ? Color(red:0.58,green:0.63,blue:0.69) : Color(red:0.54,green:0.57,blue:0.63)
            face = dark ? coal : pale
            gloss = dark ? Color(red:0.22,green:0.25,blue:0.30) : pureWhite
        }
        let lower = Path(ellipseIn:CGRect(x:-43,y:-16,width:86,height:50))
        context.fill(lower,with:.color(edge.opacity(0.85)))
        let top = Path(ellipseIn:CGRect(x:-43,y:-32,width:86,height:52))
        context.fill(top,with:.linearGradient(Gradient(colors:[gloss,face]),startPoint:CGPoint(x:-22,y:-33),endPoint:CGPoint(x:23,y:20)))
        context.stroke(top,with:.color(edge),lineWidth:3)
        let inner = Path(ellipseIn:CGRect(x:-34,y:-26,width:68,height:40))
        if appearance.piece == "piece.metal" {
            context.stroke(inner,with:.color(edge.opacity(0.75)),lineWidth:2)
            context.stroke(Path(ellipseIn:CGRect(x:-25,y:-20,width:50,height:28)),with:.color(edge.opacity(0.38)),lineWidth:1)
        } else if appearance.piece == "piece.ceramic" {
            let light = Path(ellipseIn:CGRect(x:-25,y:-25,width:24,height:7))
            context.fill(light,with:.color(pureWhite.opacity(dark ? 0.22 : 0.72)))
        } else {
            context.stroke(inner,with:.color(edge.opacity(0.32)),lineWidth:1.5)
        }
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
