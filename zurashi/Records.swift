import SwiftUI

struct Reel: Identifiable {
    let id = UUID()
    let moments:[Moment]
    var tutorial = false
}

struct ScoreCard: View {
    let board:Board
    let best:Int
    let level:Level
    var body:some View {
        VStack(spacing:16) {
            Wordmark().frame(width:248)
            Text("\(board.count(1))  VS  \(board.count(-1))").font(.lubri(44)).italic()
            Arena(board:board,frame:nil,progress:1,moves:[],slides:[],play:{_ in})
                .frame(width:350,height:350)
            Text(best > 0 ? "\(level == .local ? "対局" : "あなた")最高 \(best) COMBO" : "点差 \(abs(board.count(1) - board.count(-1)))").font(.lubri(38)).italic().foregroundStyle(neon)
            Text(level == .local ? "ふたり対戦" : "CPU  /  \(level.rawValue)").bold()
        }.font(.lubri(18)).foregroundStyle(ivory).padding(24).background(ink)
    }
}

struct FinishPanel: View {
    let record: Record
    let board: Board
    let best:Int
    let replay:(Bool)->Void
    let again:()->Void
    let menu:()->Void
    @State private var image:Image?
    @Environment(\.accessibilityReduceMotion) var reduced
    @State private var appeared = false
    @State private var award: String?
    @AppStorage("honor.selected") private var title = ""
    private var comeback: Bool { award?.hasPrefix("大逆転") == true }
    var body:some View {
        let diff = board.count(1)-board.count(-1)
        let outcome = diff == 0 ? "DRAW" : record.level == .local ? (diff > 0 ? "BLACK WINS" : "WHITE WINS") : (diff > 0 ? "YOU WIN" : "YOU LOSE")
        VStack(spacing:14) {
            if let award {
                Text(award).font(.lubri(comeback ? 27 : 22)).foregroundStyle(.yellow)
                    .shadow(color:comeback ? vermilion : .clear,radius:9)
                    .rotationEffect(.degrees(comeback && !reduced ? -4 : 0))
                    .lineLimit(1).minimumScaleFactor(0.65)
                    .transition(reduced ? .identity : .scale.combined(with:.opacity))
            }
            Text(outcome).font(.lubri(43)).italic().foregroundStyle(neon)
                .scaleEffect(appeared || reduced ? 1 : 0.64)
                .background {
                    if award != nil && !reduced {
                        ForEach(0..<(comeback ? 32 : 16), id: \.self) { index in
                            Capsule().fill(index.isMultiple(of:2) ? neon : ivory)
                                .frame(width:3,height:14)
                                .offset(y:appeared ? -120 : -24)
                                .rotationEffect(.degrees(Double(index)*(comeback ? 11.25 : 22.5)))
                                .opacity(appeared ? 0 : 1)
                                .animation(.easeOut(duration:0.8),value:appeared)
                        }
                    }
                }
            Text("黒  \(board.count(1))     VS     \(board.count(-1))  白").font(.lubri(24,relativeTo:.title2))
            Text("\(title.isEmpty || record.level == .local ? "" : "【\(title)】")\(record.moves.count) 手   /   \(record.level.rawValue)").font(.lubri(16,relativeTo:.subheadline))
            if best > 0 {
                Text("\(record.level == .local ? "対局" : "あなた")最高 \(best) COMBO").font(.lubri(20))
            }
            Button(action:again) {
                Label("もう一局",systemImage:"arrow.clockwise").bold().frame(maxWidth:.infinity,minHeight:42)
            }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(.black)
            HStack {
                Button("見せ場"){replay(true)}
                Button("全手再生"){replay(false)}
                Button("メニュー",action:menu)
            }.buttonStyle(.bordered)
            HStack(spacing:24) {
                if let image {
                    ShareLink(item:image,preview:SharePreview("ズラーシ",image:image)) {
                        Label("結果画像",systemImage:"photo")
                    }
                }
            }.font(.lubri(16,relativeTo:.subheadline)).frame(minHeight:44)
        }.padding(20).background(cocoa,in:RoundedRectangle(cornerRadius:24))
            .overlay(RoundedRectangle(cornerRadius:24).stroke(neon.opacity(0.7),lineWidth:2))
            .onAppear {
                award = record.victoryTitle()
                DispatchQueue.main.async {
                    withAnimation(reduced ? nil : .spring(duration:0.44)){ appeared = true }
                }
                let renderer = ImageRenderer(content:ScoreCard(board:board,best:best,level:record.level))
                renderer.scale = 3
                if let cg = renderer.cgImage { image = Image(decorative:cg,scale:3) }
            }
    }
}
