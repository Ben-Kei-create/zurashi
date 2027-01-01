import SwiftUI

struct Reel: Identifiable {
    let id = UUID()
    let moments:[Moment]
    var tutorial = false
    var spotlight: Int? = nil
}

struct ScoreCard: View {
    let board:Board
    let best:Int
    let level:Level
    let sideLabel:String
    var spectatorMode = false
    var body:some View {
        VStack(spacing:16) {
            Wordmark().frame(width:248)
            Text("\(board.count(1))  VS  \(board.count(-1))").font(.lubri(44)).italic()
            Arena(board:board,frame:nil,progress:1,moves:[],slides:[],play:{_ in})
                .frame(width:350,height:350)
            Text(best > 0 ? "\(level == .local ? "対局" : "あなた")最高 \(best) COMBO" : "点差 \(abs(board.count(1) - board.count(-1)))").font(.lubri(38)).italic().foregroundStyle(neon)
            Text((spectatorMode ? "CPU観戦" : level == .local ? "ふたり対戦" : "CPU・" + level.rawValue) + "  /  " + sideLabel).bold()
        }.font(.lubri(18)).foregroundStyle(ivory).padding(24).background(ink)
    }
}

private struct DiscoveryStrip: View {
    let known: Set<Item>, linked: Set<Item>
    let found: [SkillDiscovery]
    let learned: [SkillDiscovery]
    var accent:Color = neon
    @State private var selected: SkillDiscovery?
    private struct Card: Identifiable {
        let entry: SkillDiscovery
        let mastered: Bool
        var id: String { entry.item.rawValue + (entry.nextMode ? "-next" : "-base") }
    }
    private var cards: [Card] {
        var result = [Card]()
        var positions = [String:Int]()
        for card in found.map({ Card(entry:$0,mastered:false) }) + learned.map({ Card(entry:$0,mastered:true) }) {
            if let index = positions[card.id] {
                if card.mastered { result[index] = card }
            } else {
                positions[card.id] = result.count
                result.append(card)
            }
        }
        return result
    }

    var body: some View {
        if !cards.isEmpty {
            ScrollView(.horizontal,showsIndicators:false) {
                HStack(spacing:7) {
                    ForEach(cards) { card in
                        let entry = card.entry
                        Button { selected = entry } label: {
                            HStack(spacing:5) {
                                (entry.nextMode ? entry.item.nextVariant : entry.item).badge.frame(width:34,height:34)
                                VStack(alignment:.leading,spacing:2) {
                                    Text(card.mastered ? "習得" : "発見")
                                        .font(.lubri(12)).foregroundStyle(card.mastered ? accent : ivory.opacity(0.7))
                                    Text(entry.item.rawValue).font(.lubri(15)).foregroundStyle(ivory).lineLimit(1)
                                }
                            }.padding(.horizontal,8).frame(minHeight:46)
                            .background(ink.opacity(0.85),in:RoundedRectangle(cornerRadius:10))
                            .overlay { RoundedRectangle(cornerRadius:10).stroke(accent.opacity(card.mastered ? 0.85:0.38)) }
                        }.buttonStyle(.plain)
                            .accessibilityLabel((card.mastered ? "習得" : "発見") + "、" + entry.title)
                    }
                }
            }.scrollBounceBehavior(.basedOnSize,axes:.horizontal)
            .sheet(item:$selected) { entry in
                NavigationStack {
                    SkillBrowser(known:known,linked:linked,initial:entry.nextMode ? entry.item.nextVariant : entry.item)
                        .toolbar { Button("閉じる") { selected = nil } }
                }.tint(neon).preferredColorScheme(.dark)
            }
        }
    }
}

struct FinishPanel: View {
    let unlockMessage:String?
    let known: Set<Item>, linked: Set<Item>
    let record: Record
    let board: Board
    let best:Int
    var cosmeticRewards:[MissionReward] = []
    let replay:(Bool)->Void
    let again:()->Void
    let menu:()->Void
    @State private var image:Image?
    @Environment(\.accessibilityReduceMotion) var reduced
    @State private var appeared = false
    @State private var award: String?
    @State private var gaps: [Int] = []
    @AppStorage("honor.selected") private var title = ""
    private var comeback: Bool { award?.hasPrefix("大逆転") == true }
    var body:some View {
        let diff = record.resultGap(board)
        let outcome = diff == 0 ? "DRAW" : record.level == .local ? (diff > 0 ? "BLACK WINS" : "WHITE WINS") : (diff > 0 ? "YOU WIN" : "YOU LOSE")
        let lost = outcome == "YOU LOSE"
        let resultAccent = lost ? Color(red:0.73,green:0.60,blue:0.92) : neon
        let resultPanel = lost ? Color(red:0.17,green:0.10,blue:0.25) : cocoa
        let resultInk = lost ? Color(red:0.095,green:0.055,blue:0.15) : ink
        VStack(spacing:14) {
            if let award {
                Text(award).font(.lubri(comeback ? 27 : 22)).foregroundStyle(.yellow)
                    .shadow(color:comeback ? vermilion : .clear,radius:9)
                    .rotationEffect(.degrees(comeback && !reduced ? -4 : 0))
                    .lineLimit(1).minimumScaleFactor(0.65)
                    .transition(reduced ? .identity : .scale.combined(with:.opacity))
            }
            Text(outcome).font(.lubri(43)).italic().foregroundStyle(resultAccent)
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
            let wildCount = board.stones.filter { $0 == Board.wild }.count
            Text(board.endReason + (wildCount == 0 ? "" : "  ・  虹駒\(wildCount)枚は得点外"))
                .font(.lubri(17)).foregroundStyle(ivory).multilineTextAlignment(.center)
                .accessibilityIdentifier("endReason")
            if let unlockMessage {
                Label(unlockMessage,systemImage:"lock.open.fill")
                    .font(.lubri(17)).foregroundStyle(neon)
                    .padding(.horizontal,12).padding(.vertical,7)
                    .background(neon.opacity(0.12),in:Capsule())
            }
            if gaps.count > 1 { LeadGraph(gaps:gaps,accent:resultAccent,background:resultInk) }
            Text("\(title.isEmpty || record.level == .local ? "" : "【\(title)】")\(record.sizeLabel)   /   \(record.moves.count) 手   /   \(record.isSpectating ? "CPU観戦" : record.level.rawValue)").font(.lubri(16,relativeTo:.subheadline))
            if record.level != .local || record.isSpectating { Text(record.sideLabel).font(.lubri(16)).foregroundStyle(ivory) }
            if best > 0 {
                Text("\(record.level == .local ? "対局" : "あなた")最高 \(best) COMBO").font(.lubri(20))
            }
            if record.isSpectating {
                Text("観戦結果は戦績・図鑑に加算されません").font(.caption).foregroundStyle(ivory)
            } else if record.level == .local {
                Text(record.rematchStartsWhite ? "次は白が先手" : "次は黒が先手")
                    .font(.lubri(16)).foregroundStyle(ivory)
            }
            Button(action:again) {
                Label("もう一局",systemImage:"arrow.clockwise").bold().frame(maxWidth:.infinity,minHeight:42)
            }.buttonStyle(.borderedProminent).tint(resultAccent).foregroundStyle(.black)
            HStack {
                Button("REPLAY"){replay(false)}
                Button("メニュー",action:menu)
            }.buttonStyle(.bordered)
            if !cosmeticRewards.isEmpty {
                VStack(alignment:.leading,spacing:4) {
                    ForEach(cosmeticRewards) { reward in
                        Label("カスタム解放！ \(reward.category.title)・\(reward.name)",systemImage:"gift.fill")
                            .font(.lubri(15)).foregroundStyle(resultAccent)
                    }
                }.frame(maxWidth:.infinity,alignment:.leading)
            }
            DiscoveryStrip(known:known,linked:linked,found:record.discoveries ?? [],learned:record.masteries ?? [],accent:resultAccent)
            HStack(spacing:24) {
                if let image {
                    ShareLink(item:image,preview:SharePreview("ズラーシ",image:image)) {
                        Label("結果画像",systemImage:"photo")
                    }
                }
            }.font(.lubri(16,relativeTo:.subheadline)).frame(minHeight:44)
        }.padding(20).background(resultPanel,in:RoundedRectangle(cornerRadius:24))
            .overlay(RoundedRectangle(cornerRadius:24).stroke(resultAccent.opacity(0.7),lineWidth:2))
            .onAppear {
                award = record.victoryTitle()
                let history = record.timeline()
                gaps = [0] + history.compactMap { $0.frames.last?.after.scoreGap }
                DispatchQueue.main.async {
                    withAnimation(reduced ? nil : .spring(duration:0.44)){ appeared = true }
                }
                let renderer = ImageRenderer(content:ScoreCard(board:board,best:best,level:record.level,sideLabel:record.sideLabel,spectatorMode:record.isSpectating))
                renderer.scale = 3
                if let cg = renderer.cgImage { image = Image(decorative:cg,scale:3) }
            }
    }
}

private struct LeadGraph: View {
    let gaps: [Int]
    let accent:Color
    let background:Color
    var body: some View {
        let black = max(0,gaps.max() ?? 0)
        let white = max(0,-(gaps.min() ?? 0))
        VStack(spacing:4) {
            HStack {
                Text("黒 最大＋\(black)")
                Spacer()
                Text("点差の推移")
                Spacer()
                Text("白 最大＋\(white)")
            }.font(.lubri(14)).foregroundStyle(ivory)
            Canvas { context,size in
                let mid = size.height/2
                let step = size.width/CGFloat(max(gaps.count-1,1))
                let unit = (mid-6)/CGFloat(max(black,white,1))
                var baseline = Path()
                baseline.move(to:CGPoint(x:0,y:mid))
                baseline.addLine(to:CGPoint(x:size.width,y:mid))
                context.stroke(baseline,with:.color(ivory.opacity(0.4)),style:StrokeStyle(lineWidth:1,dash:[3,4]))
                var line = Path()
                line.move(to:CGPoint(x:0,y:mid))
                for (i,gap) in gaps.enumerated() {
                    let p = CGPoint(x:CGFloat(i)*step,y:mid-CGFloat(gap)*unit)
                    line.addLine(to:p)
                    if i == gaps.count - 1 {
                        context.fill(Path(ellipseIn:CGRect(x:p.x-3,y:p.y-3,width:6,height:6)),with:.color(ivory))
                    }
                }
                context.stroke(line,with:.color(accent),style:StrokeStyle(lineWidth:2,lineJoin:.round))
            }.frame(height:48).padding(.horizontal,6).background(background,in:RoundedRectangle(cornerRadius:8))
        }.accessibilityElement(children:.ignore)
            .accessibilityLabel("最大リードは黒が\(black)点、白が\(white)点。グラフは上が黒、下が白。")
    }
}

struct ReplayRow: View {
    let known: Set<Item>, linked: Set<Item>
    let record:Record
    let showGame:()->Void
    @State private var result = ""
    var body: some View {
        VStack(alignment:.leading,spacing:8) {
            HStack {
                Button(action:showGame) {
                    VStack(alignment:.leading,spacing:4) {
                        Text(result).foregroundStyle(ivory)
                        Text("\(record.sizeLabel)・\(record.level.rawValue)・\(record.moves.count)手・\(record.sideLabel)").font(.lubri(15))
                    }.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())
                }.accessibilityHint("全手を再生")
            }.buttonStyle(.borderless)
            DiscoveryStrip(known:known,linked:linked,found:record.discoveries ?? [],learned:record.masteries ?? [])
        }
            .task(id:record.seed) {
                result = record.timeline().last?.frames.last?.after.resultLine ?? "REPLAY"
            }
    }
}
