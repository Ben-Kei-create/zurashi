import SwiftUI

// Lightweight, independent arcade modes. Nothing here affects match results.
struct MiniArcadeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                Text("1操作で、どこまで行ける？").font(.lubri(26)).foregroundStyle(neon)
                Text("本編とは別の、短いスコアアタック。").font(.lubri(16)).foregroundStyle(ivory)
                NavigationLink { SwipeSurvivalScreen() } label: {
                    arcadeCard(title:"ズラしサバイバル",subtitle:"スワイプで増える駒を3つ並べて消す",symbol:"arrow.left.and.right.square.fill",color:neon)
                }.buttonStyle(.plain)
                NavigationLink { TapRushScreen() } label: {
                    arcadeCard(title:"ズラしタップ",subtitle:"自動で動く光った駒をタップ",symbol:"hand.tap.fill",color:Color(red:0.49,green:0.85,blue:1))
                }.buttonStyle(.plain)
            }.padding(20).frame(maxWidth:480)
                .frame(maxWidth:.infinity,alignment:.center)
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle("ミニゲーム").navigationBarTitleDisplayMode(.inline)
    }
    private func arcadeCard(title:String,subtitle:String,symbol:String,color:Color) -> some View {
        HStack(spacing:14) {
            Image(systemName:symbol).font(.system(size:30,weight:.bold)).foregroundStyle(ink)
                .frame(width:66,height:66).background(color,in:RoundedRectangle(cornerRadius:13))
            VStack(alignment:.leading,spacing:6) {
                Text(title).font(.lubri(23))
                Text(subtitle).font(.lubri(15)).foregroundStyle(ivory.opacity(0.8))
            }
            Spacer(minLength:4)
            Image(systemName:"chevron.right")
        }.padding(14).background(cocoa,in:RoundedRectangle(cornerRadius:17))
    }
}

private enum ArcadeInk {
    static func color(_ kind:Int) -> Color {
        switch kind {
        case 0: return Color(red:0.96,green:0.33,blue:0.24)
        case 1: return Color(red:0.32,green:0.69,blue:0.98)
        case 2: return Color(red:0.96,green:0.76,blue:0.32)
        case 3: return Color(red:0.28,green:0.80,blue:0.60)
        case 4: return Color(red:0.79,green:0.56,blue:0.98)
        case 5: return Color(red:1,green:0.68,blue:0.83)
        case 6: return Color(red:0.50,green:0.90,blue:0.89)
        default: return Color(red:0.90,green:0.90,blue:0.86)
        }
    }
    static func symbol(_ kind:Int) -> String {
        ["triangle.fill","circle.fill","diamond.fill","plus","square.fill","heart.fill","hexagon.fill","star.fill"][min(7,max(0,kind))]
    }
    static func name(_ kind:Int) -> String {
        ["赤・三角","青・丸","黄・ひし形","緑・十字","紫・四角","桃・ハート","水色・六角形","白・星"][min(7,max(0,kind))]
    }
}

private struct ArcadeToken: View {
    let kind:Int
    var target = false
    var body: some View {
        let color = ArcadeInk.color(kind)
        ZStack {
            Circle().fill(color.gradient)
                .overlay(Circle().stroke(ivory.opacity(0.6),lineWidth:1.5))
            Image(systemName:target ? "star.fill" : ArcadeInk.symbol(kind))
                .font(.system(size:17,weight:.black)).foregroundStyle(ink)
            if target {
                Circle().strokeBorder(neon,lineWidth:4).padding(-3)
                    .shadow(color:neon,radius:5)
            }
        }.padding(5)
    }
}

private struct ArcadeLocation: Identifiable {
    let index:Int
    let tile:ArcadeTile
    var id: Int { tile.id }
}
private struct ArcadeBoardView: View {
    let tiles:[ArcadeTile?]
    var target: Int?
    var nextCell: Int?
    var cleared = Set<Int>()
    var onSwipe: ((Slide)->Void)?
    var onTap: ((Int)->Void)?
    var animated = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var locations: [ArcadeLocation] {
        tiles.enumerated().compactMap { (index,tile) in tile.map { ArcadeLocation(index:index,tile:$0) } }
    }
    var body: some View {
        GeometryReader { geo in
            let unit = min(geo.size.width,geo.size.height)/6
            ZStack(alignment:.topLeading) {
                ForEach(0..<36,id:\.self) { cell in
                    cellFace(cell)
                        .frame(width:unit-2,height:unit-2)
                        .position(x:CGFloat(cell%6)*unit+unit/2,y:CGFloat(cell/6)*unit+unit/2)
                }
                ForEach(locations) { entry in
                    ArcadeToken(kind:entry.tile.kind,target:entry.index==target)
                        .frame(width:unit,height:unit)
                        .position(x:CGFloat(entry.index%6)*unit+unit/2,y:CGFloat(entry.index/6)*unit+unit/2)
                        .transition(.opacity)
                }
                .animation(animated && !reduced ? .easeOut(duration:0.16) : nil,value:tiles)
                hitLayer(unit)
            }.frame(width:unit*6,height:unit*6).clipped()
        }.aspectRatio(1,contentMode:.fit)
            .background(ink,in:RoundedRectangle(cornerRadius:12))
            .overlay(RoundedRectangle(cornerRadius:12).stroke(ivory.opacity(0.45),lineWidth:1))
    }
    private func cellFace(_ cell:Int) -> some View {
        RoundedRectangle(cornerRadius:8)
            .fill(cleared.contains(cell) ? neon.opacity(0.28) : cocoa)
            .overlay {
                if nextCell == cell {
                    RoundedRectangle(cornerRadius:8).strokeBorder(neon,style:StrokeStyle(lineWidth:2,dash:[5,4]))
                    Image(systemName:"plus").font(.caption.bold()).foregroundStyle(neon)
                }
            }.accessibilityHidden(true)
    }
    @ViewBuilder private func hitLayer(_ unit:CGFloat) -> some View {
        if let onSwipe {
            Color.clear.contentShape(Rectangle()).gesture(
                DragGesture(minimumDistance:12).onEnded { value in
                    let x = min(5,max(0,Int(value.startLocation.x/unit)))
                    let y = min(5,max(0,Int(value.startLocation.y/unit)))
                    if let slide = Slide.swipe(cell:y*6+x,dx:Double(value.translation.width),dy:Double(value.translation.height),unit:Double(unit)) {
                        onSwipe(slide)
                    }
                }
            ).accessibilityLabel("盤面。上下左右にスワイプ")
        } else if let onTap {
            ForEach(0..<36,id:\.self) { cell in
                Button { onTap(cell) } label: { Color.clear.contentShape(Rectangle()) }
                    .buttonStyle(.plain).frame(width:unit,height:unit)
                    .position(x:CGFloat(cell%6)*unit+unit/2,y:CGFloat(cell/6)*unit+unit/2)
                    .accessibilityLabel("\(cell/6+1)行\(cell%6+1)列 " + (target == cell ? "光った駒" : tiles[cell].map { ArcadeInk.name($0.kind) } ?? "空き"))
            }
        }
    }
}

private struct ArcadeScore: View {
    let score:Int
    let best:Int
    var body: some View {
        HStack {
            VStack(alignment:.leading,spacing:0) {
                Text("SCORE").font(.caption.bold()).foregroundStyle(ivory.opacity(0.7))
                Text("\(score)").font(.lubri(44)).monospacedDigit().foregroundStyle(neon)
            }
            Spacer()
            VStack(alignment:.trailing,spacing:3) {
                Text("BEST").font(.caption.bold()).foregroundStyle(ivory.opacity(0.7))
                Text("\(best)").font(.lubri(25)).monospacedDigit()
            }
        }.padding(.horizontal,16)
    }
}
private struct SwipeSurvivalScreen: View {
    @State private var game = SwipeSurvival()
    @AppStorage("mini.swipe.best") private var best = 0
    var body: some View {
        ScrollView {
            VStack(spacing:13) {
                ArcadeScore(score:game.score,best:best)
                HStack(spacing:10) {
                    Text("NEXT").font(.caption.bold())
                    ArcadeToken(kind:game.nextKind).frame(width:38,height:38)
                    Spacer()
                    Text("\(game.kindCount)種類・消去\(game.cleared)").font(.lubri(16))
                }.padding(.horizontal,16)
                ArcadeBoardView(tiles:game.tiles,nextCell:game.nextCell,cleared:game.lastCleared,onSwipe:swipe,animated:true)
                    .frame(maxWidth:420).padding(.horizontal,10)
                    .allowsHitTesting(!game.over)
                if game.over {
                    VStack(spacing:8) {
                        Text("GAME OVER").font(.lubri(32)).foregroundStyle(neon)
                        Text("盤がいっぱいになりました。")
                        Button("もう一度"){ game = SwipeSurvival() }
                            .buttonStyle(.borderedProminent).tint(neon).foregroundStyle(ink)
                    }.padding(10)
                } else {
                    Text(game.lastCleared.isEmpty ? "列や行をスワイプしてズラそう" : "\(game.lastCleared.count)個消去！")
                        .font(.lubri(19)).foregroundStyle(neon)
                    Text("1スワイプで1個追加。縦横3個以上で消去。手数が伸びるほど種類が増えます。点線が次の出現位置です。")
                        .font(.lubri(16)).multilineTextAlignment(.center).padding(.horizontal,18)
                }
            }.padding(.vertical,12).frame(maxWidth:440).frame(maxWidth:.infinity)
        }.background { Paper() }.foregroundStyle(ivory).navigationTitle("ズラしサバイバル")
            .navigationBarTitleDisplayMode(.inline)
    }
    private func swipe(_ slide:Slide) {
        guard game.swipe(slide) else { return }
        best = max(best,game.score)
    }
}

private struct TapRushScreen: View {
    @State private var game = TapRush()
    @State private var started = false
    @AppStorage("mini.tap.best") private var best = 0
    @Environment(\.scenePhase) private var phase
    private var running: Bool { started && !game.over && phase == .active }
    var body: some View {
        ScrollView {
            VStack(spacing:13) {
                ArcadeScore(score:game.score,best:best)
                HStack {
                    Label("残り時間",systemImage:"timer").font(.lubri(16))
                    ProgressView(value:game.remaining,total:game.window).tint(neon)
                    Text(String(format:"%.1f",game.remaining)).font(.lubri(17)).monospacedDigit()
                }.padding(.horizontal,16)
                ArcadeBoardView(tiles:game.tiles,target:started ? game.target : nil,onTap:tap)
                    .frame(maxWidth:420).padding(.horizontal,10)
                    .allowsHitTesting(running)
                if !started {
                    Button("スタート"){ start() }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(ink)
                    Text("盤が自動でズレる。光る星の駒だけをタップ！")
                        .font(.lubri(16)).multilineTextAlignment(.center)
                } else if game.over {
                    Text("GAME OVER").font(.lubri(32)).foregroundStyle(neon)
                    Text(game.failure ?? "終了").font(.lubri(18))
                    Button("もう一度"){ start() }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(ink)
                } else {
                    Text("光った星の駒をタップ").font(.lubri(19)).foregroundStyle(neon)
                    Text("成功すると駒が増え、ズレる速さも上がります。ミスタップか時間切れで終了。")
                        .font(.lubri(16)).multilineTextAlignment(.center).padding(.horizontal,16)
                }
            }.padding(.vertical,12).frame(maxWidth:440).frame(maxWidth:.infinity)
        }.background { Paper() }.foregroundStyle(ivory).navigationTitle("ズラしタップ")
            .navigationBarTitleDisplayMode(.inline)
            .task(id:running) {
                guard running else { return }
                var last = Date()
                while !Task.isCancelled && running {
                    do { try await Task.sleep(for:.milliseconds(40)) } catch { return }
                    guard !Task.isCancelled, running else { return }
                    let now = Date()
                    game.advance(min(0.12,max(0,now.timeIntervalSince(last))))
                    last = now
                }
            }
    }
    private func start() { game = TapRush(); started = true }
    private func tap(_ index:Int) {
        guard running,game.hit(index) else { return }
        best = max(best,game.score)
    }
}
