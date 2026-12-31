import SwiftUI

struct Stats: Codable {
    var wins = 0, losses = 0, draws = 0, best = 0
}

struct Archive: Codable {
    var active = Record(.normal)
    var stats: [String:Stats] = [:]
    var recent: [Record] = []

    mutating func complete(_ board:Board, best:Int) {
        let key = active.level.rawValue
        var row = stats[key] ?? Stats()
        let diff = board.count(1)-board.count(-1)
        if diff > 0 { row.wins += 1 }
        else if diff < 0 { row.losses += 1 }
        else { row.draws += 1 }
        row.best = max(row.best,best)
        stats[key] = row
        recent.insert(active,at:0)
        recent = Array(recent.prefix(10))
    }
}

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
            Text("\(best) COMBO").font(.lubri(38)).italic().foregroundStyle(neon)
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
    var body:some View {
        let diff = board.count(1)-board.count(-1)
        let outcome = diff == 0 ? "DRAW" : record.level == .local ? (diff > 0 ? "BLACK WINS" : "WHITE WINS") : (diff > 0 ? "YOU WIN" : "YOU LOSE")
        VStack(spacing:14) {
            Text(outcome).font(.lubri(43)).italic().foregroundStyle(neon)
                .scaleEffect(appeared || reduced ? 1 : 0.64)
            Text("黒  \(board.count(1))     VS     \(board.count(-1))  白").font(.lubri(24,relativeTo:.title2))
            Text("\(record.moves.count) 手   /   最高 \(best) COMBO   /   \(record.level.rawValue)").font(.lubri(16,relativeTo:.subheadline))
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
                withAnimation(.spring(duration:0.44)){ appeared = true }
                let renderer = ImageRenderer(content:ScoreCard(board:board,best:best,level:record.level))
                renderer.scale = 3
                if let cg = renderer.cgImage { image = Image(decorative:cg,scale:3) }
            }
    }
}
