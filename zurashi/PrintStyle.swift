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
        if appearance.facePattern != "facePattern.none" {
            layer.translateBy(x:0,y:bounds.midY)
            layer.scaleBy(x:1,y:0.56)
            drawFacePattern(layer,player:player,id:appearance.facePattern)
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

    private static func drawFacePattern(_ g:GraphicsContext,player:Int,id:String) {
        // Restrained two-ink motifs in the same plane as the printed face.
        // Each colorway retains high light/dark player contrast.
        let tone = player == 1 ? ivory.opacity(0.48) : ink.opacity(0.36)
        let line = StrokeStyle(lineWidth:2.4,lineCap:.round,lineJoin:.round)
        var path = Path()
        switch id {
        case "facePattern.sun":
            path.addEllipse(in:CGRect(x:-16,y:-16,width:32,height:32))
            path.addEllipse(in:CGRect(x:-21,y:-21,width:42,height:42))
            for i in 0..<12 {
                let a = Double(i)*Double.pi/6
                path.move(to:CGPoint(x:cos(a)*26,y:sin(a)*26))
                path.addLine(to:CGPoint(x:cos(a)*33,y:sin(a)*33))
            }
            g.stroke(path,with:.color(tone),style:line)
        case "facePattern.waves":
            for row in -2...2 {
                let y = CGFloat(row)*16
                for col in -2...2 {
                    let x = CGFloat(col)*24 + (row.isMultiple(of:2) ? 0 : 12)
                    for radius in [CGFloat(6),10,14] {
                        path.move(to:CGPoint(x:x-radius,y:y))
                        path.addQuadCurve(to:CGPoint(x:x+radius,y:y),control:CGPoint(x:x,y+radius*2.0))
                    }
                }
            }
            g.stroke(path,with:.color(tone),style:StrokeStyle(lineWidth:1.8,lineCap:.round))
        case "facePattern.checker":
            for row in -4...3 {
                for col in -4...3 where (row+col).isMultiple(of:2) {
                    path.addRect(CGRect(x:CGFloat(col)*11,y:CGFloat(row)*11,width:11,height:11))
                }
            }
            g.fill(path,with:.color(tone.opacity(0.72)))
        case "facePattern.swirl":
            for i in 0...80 {
                let u = Double(i)/80
                let angle = u*Double.pi*4.2
                let point = CGPoint(x:cos(angle)*(3+u*29),y:sin(angle)*(3+u*29))
                if i == 0 { path.move(to:point) } else { path.addLine(to:point) }
            }
            g.stroke(path,with:.color(tone),style:StrokeStyle(lineWidth:4,lineCap:.round,lineJoin:.round))
        case "facePattern.fuji":
            path.move(to:CGPoint(x:-29,y:20))
            path.addLine(to:CGPoint(x:-7,y:-21))
            path.addLine(to:CGPoint(x:5,y:-21))
            path.addLine(to:CGPoint(x:29,y:20))
            path.closeSubpath()
            path.move(to:CGPoint(x:-15,y:-6))
            path.addLines([CGPoint(x:-8,y:-1),CGPoint(x:-1,y:-5),CGPoint(x:6,y:0),CGPoint(x:13,y:-6)])
            path.addEllipse(in:CGRect(x:18,y:-27,width:13,height:13))
            g.stroke(path,with:.color(tone),style:line)
        case "facePattern.moon":
            path.move(to:CGPoint(x:10,y:-25))
            path.addQuadCurve(to:CGPoint(x:10,y:25),control:CGPoint(x:-50,y:0))
            path.addQuadCurve(to:CGPoint(x:10,y:-25),control:CGPoint(x:-9,y:0))
            path.closeSubpath()
            g.fill(path,with:.color(tone))
            g.stroke(Path(ellipseIn:CGRect(x:-31,y:-31,width:62,height:62)),with:.color(tone),style:StrokeStyle(lineWidth:1.5))
        default: break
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
