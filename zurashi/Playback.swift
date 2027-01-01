import SwiftUI

@MainActor @Observable final class Playback {
    var board = Board()
    var frame: Frame?
    var start = Date()
    var duration = 0.3
    var chain = 0
    var label = ""
    private var skillName = ""
    private(set) var autoDeal:Item?
    private(set) var swipeProgress = ""
    private(set) var accent: TurnAccent?
    var feedback: String {
        if let accent { return accent.detail }
        if !swipeProgress.isEmpty { return swipeProgress }
        guard chain > 0, !skillName.isEmpty else { return label }
        let score = "黒 \(board.count(1))  白 \(board.count(-1))"
        return "\(skillName)  ·  \(score)"
    }
    var busy = false
    let effects = Effects()
    var selected: Int?
    private var nextTip: Item?
    private(set) var nextMasked = false
    var showingNext: Bool { nextTip != nil }
    var tip: Item? { nextTip ?? selected.flatMap { board.token(at:$0) } }
    var released = 0.0
    var carry = 0.0
    private var expiry: Task<Void,Never>?
    func explain(_ cell: Int?, next: Item? = nil, masked: Bool = false) {
        nextMasked = masked
        nextTip = next
        expiry?.cancel()
        expiry = nil
        selected = cell
        guard tip != nil else { return }
        effects.pop()
        effects.tipImpact()
        expiry = Task { [weak self] in
            do { try await Task.sleep(for:.seconds(120), clock:.continuous) }
            catch { return }
            guard !Task.isCancelled else { return }
            self?.selected = nil
            self?.nextTip = nil
            self?.nextMasked = false
        }
    }

    func animate(_ frames:[Frame], reduced:Bool, sound:Bool, haptic:Bool, speed:() -> Double = { 1 }, priorTriggers:Int = 0, move:Moment? = nil) async {
        explain(nil)
        chain = priorTriggers
        skillName = ""
        defer { frame = nil; label = ""; chain = 0; accent = nil; autoDeal = nil; swipeProgress = "" }
        for (index,step) in frames.enumerated() {
            carry = index == 0 ? released : 0
            released = 0
            if Task.isCancelled { return }
            var impact = 0.45
            if step.swipeNumber == nil, case .slide = step.action { swipeProgress = "" }
            switch step.action {
            case .cast, .link:
                label = step.castSkill?.nextVariant.rawValue ?? ("NEXT・" + step.before.nextSkill(for:move?.player ?? 1).rawValue)
                duration = 0.24
            case .trigger(_,let item):
                swipeProgress = ""
                chain += 1
                skillName = item.rawValue
                label = item.detail
                duration = item.sweep != nil ? 0.78 : (item == .steal || item == .erase ? 0.54 : 0.39)
                if item == .secret { duration = 0.96; label = item.rawValue + "！" }
                impact = item == .steal ? 0.12 : 0.68
            case .slide(let s):
                label = "\(["右","左","下","上"][s.edge])にズラす"
                duration = carry > 0 ? 0.17 : 0.38
                if let count = step.swipeNumber {
                    autoDeal = step.before.nextSkill(for:move?.player ?? 1)
                    swipeProgress = "ゲームチェンジャー  \(count)/10  " + label
                    duration = count == 10 ? 0.38 : 0.24
                }
                impact = 0.73
            case .flip(let ids):
                label = "\(ids.count) 枚反転"
                duration = FlipTiming(ids.count).seconds(fast:UserDefaults.standard.bool(forKey:"fastFlips"))
                impact = 0.5
            case .land:
                label = "着手"
                duration = 0.21
                impact = 0.25
            case .spawn(let i):
                label = "\(step.after.dealToken(at:i)?.rawValue ?? "") 出現"
                duration = swipeProgress.isEmpty ? 0.36 : 0.18
                impact = 0.32
            }
            if chain >= 3 { duration *= 1.18 }
            duration = (reduced ? 0.22 : duration) / speed()
            frame = step
            start = Date()
            if case .flip(let ids) = step.action {
                let hits = reduced ? [0.5] : FlipTiming(ids.count).contacts
                do {
                    for (n,hit) in hits.enumerated() {
                        try await Task.sleep(for:.seconds(max(0,duration*hit + start.timeIntervalSinceNow)))
                        let last = n == hits.count-1
                        if sound { effects.contact(n,last:last) }
                        if last {
                            board = step.after
                            if haptic { effects.impact(step.action,chain:chain) }
                        }
                    }
                    try await Task.sleep(for:.seconds(max(0,duration + start.timeIntervalSinceNow)))
                } catch { return }
                continue
            }
            if sound { effects.fire(step.action,chain:chain) }
            do {
                try await Task.sleep(for:.seconds(duration*impact))
                board = step.after
                if haptic { effects.impact(step.action,chain:chain) }
                try await Task.sleep(for:.seconds(duration*(1-impact)))
            } catch { return }
        }
        frame = nil
        guard !Task.isCancelled else { return }
        if let move, let finish = TurnAccent(move) {
            label = finish.headline
            accent = finish
            start = Date()
            duration = (finish.comeback ? 0.80 : 0.60) / speed()
            effects.accent(finish,sound:sound,haptic:haptic)
            try? await Task.sleep(for:.seconds(duration))
        } else if chain > 0 {
            label = chain > 1 ? "連鎖成功！" : "スキル発動"
            try? await Task.sleep(for:.seconds(0.44/speed()))
        }
    }

}

struct Stage: View {
    let playback:Playback
    let moves:[Int]
    let slides:[Slide]
    var blocked:Slide? = nil
    var guided = false
    var guides = true
    var expanded = false
    var castCells: [Int] = []
    var appearance = MissionAppearance.standard
    var localStyle: LocalMatchStyle? = nil
    var play:(Action)->Void = { _ in }
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body:some View {
        TimelineView(.animation(paused:(playback.frame == nil && playback.accent == nil) || reduced)) { clock in
            let t = min(1,max(0,clock.date.timeIntervalSince(playback.start)/playback.duration))
            let metrics = BoardMetrics(size:playback.board.size)
            let large = expanded
            Arena(board:reduced ? playback.board : (playback.frame?.after ?? playback.board),
                  frame:reduced ? nil : playback.frame,progress:t,moves:moves,slides:slides,
                  blocked:blocked,guided:guided,guides:guides && !large,castCells:castCells,selected:playback.selected,
                  explain:{ playback.explain($0) },release:{ playback.released = $0 },
                  carry:playback.carry,appearance:appearance,localStyle:localStyle,play:play)
                // Scale and crop the board and its edge effects together.
                .overlay {
                    if let finish = playback.accent {
                        ImpactRim(metrics:metrics,progress:t,comeback:finish.comeback,reduced:reduced,accent:appearance.accentColor)
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                .scaleEffect(large ? CGFloat(metrics.expandedScale) : 1)
                .animation(reduced ? nil : .spring(duration:0.40,bounce:0.12),value:large)
                .clipped()
                .offset(x:reduced || playback.frame == nil ? 0 : sin(t*30)*(1-t)*Double(min(playback.chain,3)))
        }
    }
}

// Keep the middle of the board clear so the last flip stays visible.
private struct ImpactRim: View {
    let metrics: BoardMetrics
    let progress: Double
    let comeback: Bool
    let reduced: Bool
    let accent: Color
    var body: some View {
        Canvas { context,size in
            let side = min(size.width,size.height)
            context.translateBy(x:size.width/2,y:size.height/2)
            context.scaleBy(x:side/CGFloat(metrics.canvasSide),y:side/CGFloat(metrics.canvasSide))
            let t = CGFloat(progress)
            let hue = comeback ? vermilion : accent
            let radius = CGFloat(metrics.rimRadius)
            let rect = CGRect(x:-radius,y:-radius,width:2*radius,height:2*radius)
            let rim = Path(roundedRect:rect,cornerRadius:CGFloat(metrics.rimCornerRadius))
            context.opacity = reduced ? 0.85 : 1-progress*progress
            context.stroke(rim,with:.color(hue),lineWidth:6)
            guard !reduced else { return }
            let sweep = 1-(1-t)*(1-t)
            for _ in 0..<4 {
                for i in 0..<3 {
                    // Particles travel just inside the true rim, even when cropped.
                    let x = -radius + 18 + CGFloat(i)*34 + (2*radius-120)*sweep
                    let y = -radius + 9 + CGFloat(i)*5
                    let length = min((92-CGFloat(i)*21)*(1-t),radius-14-x)
                    guard length > 2 else { continue }
                    var streak = Path()
                    streak.move(to:CGPoint(x:x,y:y))
                    streak.addLine(to:CGPoint(x:x+length,y:y))
                    streak.addLine(to:CGPoint(x:x+9,y:y+4))
                    streak.closeSubpath()
                    context.fill(streak,with:.color(i == 0 ? ivory : neon))
                }
                context.rotate(by:.degrees(90))
            }
        }
    }
}

struct FeatureView: View {
    let moments:[Moment]
    let tutorial:Bool
    var tutorialExit = "対局へ"
    var spotlight: Int? = nil
    @State private var featuring = false
    @Environment(\.dismiss) var dismiss
    @Environment(\.accessibilityReduceMotion) var reduced
    @AppStorage("sound") var sound = true
    @AppStorage("haptic") var haptic = true
    @State private var playback = Playback()
    @State private var index = 0
    @State private var run = 0
    @State private var endIndex = 0
    @State private var continuous = false
    @State private var speed = 1.0
    @State private var practiceComplete = false
    @State private var showingPractice = false
    @State private var showingMoves = false
    @State private var ready = false

    var done:Bool { index == moments.count }
    private var progressLabel: String {
        if let accent = playback.accent { return accent.headline }
        if playback.chain > 0 { return "\(playback.chain) COMBO" }
        if tutorial {
            if done { return "逆転成功！" }
            if index == 0 || practiceComplete { return "1 / 3  置く" }
            return index < 3 ? "2 / 3  ズラす" : "3 / 3  逆転"
        }
        if featuring, let spotlight { return "見せ場  \(spotlight+1)手目" }
        return "\(min(index+1,moments.count)) / \(moments.count)"
    }
    var actor:Int { done ? 1 : moments[index].player }
    var prompt:String {
        if featuring, let n = spotlight {
            if index > n { return moments[n].replaySummary }
            if playback.label.isEmpty { return moments[n].moveLabel }
        }
        if playback.busy { return playback.label.isEmpty ? (tutorial ? "白の応手" : "再生中") : playback.feedback }
        if tutorial {
            if done { return "逆転成功！ 本番は左上の目でガイド表示" }
            if index == 0 { return "黄色い点に黒を置いて、白を挟もう" }
            if practiceComplete { return "白を1枚返せました！ 次は別の盤面で練習" }
            return index == 1 ? "3行目を右にスワイプしよう" : "黄色い点に置いて逆転しよう"
        }
        if done { return moments.last?.comebackCaption ?? "再生終了" }
        return moments[index].moveLabel
    }
    var body:some View {
        GeometryReader { geo in
            let w = min(geo.size.width*0.97, geo.size.height*0.59,620)
            VStack(spacing:12) {
                HStack {
                    Text(tutorial ? "逆転レッスン" : "REPLAY").font(.lubri(24,relativeTo:.title2))
                    Spacer()
                    if !tutorial {
                        Button("棋譜") { showingMoves = true }.disabled(playback.busy)
                            .frame(minWidth:44,minHeight:44)
                        Menu {
                            Picker("再生速度",selection:$speed) {
                                Text("0.5倍").tag(0.5)
                                Text("1倍").tag(1.0)
                                Text("2倍").tag(2.0)
                            }
                        } label: {
                            Text(speed == 0.5 ? "0.5×" : speed == 1 ? "1×" : "2×")
                                .monospacedDigit().frame(minWidth:44,minHeight:44)
                        }.accessibilityIdentifier("replaySpeed")
                    }
                    Button(tutorial && !done ? "スキップ" : "閉じる"){dismiss()}.frame(height:44)
                }.padding(.horizontal)
                Spacer(minLength:0)
                HStack(spacing:12) {
                    piece(1).resizable().scaledToFit().frame(width:w*0.096)
                    Text("\(playback.board.count(1))")
                    Text("VS").font(.lubri(14,relativeTo:.caption)).foregroundStyle(vermilion)
                    Text("\(playback.board.count(-1))")
                    piece(-1).resizable().scaledToFit().frame(width:w*0.096)
                }.font(.lubri(w*0.073)).monospacedDigit()
                let interactive = tutorial && !practiceComplete && !playback.busy && !done
                Stage(playback:playback,moves:interactive && (index == 0 || index == 3) ? [index == 0 ? 8 : 14]:[],
                      slides:interactive && index == 1 ? [Slide(edge:0,line:2)]:[],
                      guided:true) { action in
                    guard ready && interactive && moments.indices.contains(index) && moments[index].frames.first?.action == action else { return }
                    begin(index,index == 1 ? 3 : index + 1)
                }.frame(width:w,height:w)
                VStack(spacing:6) {
                Text(progressLabel)
                    .font(.lubri(30,relativeTo:.title)).foregroundStyle(neon)
                Text(prompt).font(.lubri(18,relativeTo:.headline)).minimumScaleFactor(0.7).lineLimit(1)
                }.frame(width:w,height:64).itemHelp(playback.tip) { playback.explain(nil) }
                Spacer(minLength:0)
                if tutorial {
                    if done {
                        HStack {
                            Button("もう一度"){ seek(0) }
                            Button("自力で逆転") { showingPractice = true }
                            Button(tutorialExit){dismiss()}.buttonStyle(.borderedProminent).foregroundStyle(.black)
                        }
                    } else if practiceComplete {
                        Button("ズラす練習へ") { seek(1) }.buttonStyle(.borderedProminent).foregroundStyle(.black)
                    } else {
                        Text(index == 0 ? "同じ色で挟むと相手の石が裏返ります" : index < 3 ? "直前の列を逆向きには戻せません" : "ズラしは両者で連続2回。置くと復活！").font(.lubri(16,relativeTo:.subheadline))
                    }
                } else {
                    HStack(spacing:12) {
                        if featuring, let n = spotlight {
                            Button("着手前") { seek(n) }.disabled(playback.busy || index == n)
                            Button(index == n ? "一手再生" : "もう一度") {
                                begin(n,n+1)
                            }.disabled(playback.busy)
                            Button(index == moments.count ? "全手再生" : "続きへ") {
                                featuring = false
                                begin(done ? 0 : index,moments.count,continuous:true)
                            }.disabled(playback.busy)
                        } else if playback.busy && continuous {
                            Button("一時停止"){ endIndex = index + 1 }
                        } else {
                            Button("前の手"){seek(index-1)}.disabled(index==0 || playback.busy)
                            Button(done ? "最初から" : "連続再生"){
                                begin(done ? 0:index,moments.count, continuous:true)
                            }.disabled(playback.busy)
                            Button("次の手"){begin(index,index+1)}.disabled(done || playback.busy)
                        }
                    }.buttonStyle(.bordered).frame(height:44)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity).padding(.bottom,8)
        }
        .font(.lubri(18)).foregroundStyle(ivory).background { Paper() }.tint(neon)
        .sheet(isPresented:$showingMoves) {
            NavigationStack {
                List(moments.indices,id:\.self) { n in
                    Button {
                        featuring = false
                        seek(n)
                        showingMoves = false
                    } label: {
                        HStack {
                            Text("\(n+1)手目").foregroundStyle(neon)
                            VStack(alignment:.leading,spacing:4) {
                                Text(moments[n].moveLabel).foregroundStyle(ivory)
                                Text(moments[n].replaySummary).font(.lubri(15))
                                    .foregroundStyle(moments[n].comebackCaption == nil ? ivory.opacity(0.72) : neon)
                            }
                            if spotlight == n { Image(systemName:"star.fill").accessibilityLabel("見せ場") }
                            Spacer()
                            if n == index { Image(systemName:"play.fill") }
                        }.lineLimit(1).minimumScaleFactor(0.7)
                    }.accessibilityIdentifier("replayMove\(n+1)").accessibilityHint("この手の直前へ移動")
                }.scrollContentBackground(.hidden).background { Paper() }
                    .navigationTitle("棋譜")
                    .toolbar { Button("閉じる") { showingMoves = false } }
            }.tint(neon).preferredColorScheme(.dark)
        }
        .onAppear {
            guard !ready else { return }
            ready = true
            if let n = spotlight, moments.indices.contains(n), !tutorial {
                featuring = true
                if reduced { seek(n) } else { begin(n,n+1) }
            } else { seek(0) }
        }
        .sheet(isPresented:$showingPractice) {
            NavigationStack {
                PuzzleScreen(mission:0,practice:true)
                    .toolbar { Button("練習を閉じる") { showingPractice = false } }
            }.tint(neon).preferredColorScheme(.dark)
        }
        .task(id:run) {
            guard run > 0 else {return}
            if featuring && !reduced {
                do { try await Task.sleep(for:.milliseconds(850)) } catch { return }
            }
            while index < endIndex && !Task.isCancelled {
                if tutorial && index == 2 {
                    playback.label = "白も一列ズラします"
                    try? await Task.sleep(for:.milliseconds(680))
                }
                await playback.animate(moments[index].frames,reduced:reduced,sound:sound,haptic:haptic,speed:{ tutorial ? 1 : speed },move:tutorial ? nil : moments[index])
                if Task.isCancelled { return }
                if tutorial && index == 0 { practiceComplete = true }
                index += 1
            }
            playback.busy = false
        }
    }
    func seek(_ value:Int) {
        practiceComplete = false
        playback.explain(nil)
        index = value
        if moments.indices.contains(value), let b = moments[value].frames.first?.before { playback.board = b }
    }
    func begin(_ from:Int,_ to:Int, continuous:Bool = false) {
        guard !playback.busy, moments.indices.contains(from), to <= moments.count else {return}
        seek(from)
        self.continuous = continuous
        endIndex = to
        playback.busy = true
        run += 1
    }
}

extension Lesson {
    static var moments:[Moment] {
        var b = board, t = TurnState()
        guard let opening = TurnState().preview(.land(8),on:Board(seed:1)) else { return [] }
        return [opening] + sequence.map { action in
            let player = t.player
            let frames = b.resolve(action,player:player,canSpawn:false)
            _ = t.finish(action,on:b)
            return Moment(player:player,frames:frames,after:t)
        }
    }
}

private struct ItemHelp: ViewModifier {
    let item: Item?
    let masked: Bool
    let close: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduced
    func body(content: Content) -> some View {
        content.opacity(item == nil ? 1 : 0)
            .accessibilityHidden(item != nil)
            .overlay {
                if let item {
                    HStack(spacing:8) {
                        if !masked { item.badge.frame(width:32,height:32) }
                        VStack(alignment:.leading,spacing:1) {
                            HStack(spacing:4) {
                                Text(masked ? "未発見" : item.rawValue).font(.lubri(16))
                                if !masked && item == .relay {
                                    Image(systemName:"bolt.fill").font(.caption2)
                                    Text("連携専用").font(.lubri(12))
                                }
                            }.foregroundStyle(neon).lineLimit(1).minimumScaleFactor(0.75)
                                .padding(.trailing,24)
                            Text(masked ? "盤面に出るか、連携で発動すると判明します" : item.detail).font(.lubri(16)).foregroundStyle(ivory)
                                .lineLimit(3).minimumScaleFactor(0.72)
                        }
                    }.padding(.horizontal,8)
                        .frame(maxWidth:480,maxHeight:.infinity,alignment:.leading)
                        .background(ink,in:RoundedRectangle(cornerRadius:15))
                        .overlay(RoundedRectangle(cornerRadius:15).stroke(neon,lineWidth:2))
                        .overlay(alignment:.topTrailing) {
                            if close != nil {
                                Image(systemName:"xmark.circle.fill")
                                    .font(.system(size:17,weight:.semibold))
                                    .foregroundStyle(ivory)
                                    .padding(.top,6).padding(.trailing,7)
                                    .accessibilityHidden(true)
                                    .allowsHitTesting(false)
                            }
                        }
                        .shadow(color:vermilion.opacity(0.42),radius:6)
                        .accessibilityElement(children:.combine)
                        .accessibilityIdentifier("itemHelp")
                        .contentShape(Rectangle())
                        .onTapGesture { close?() }
                        .accessibilityHint(close == nil ? "" : "タップで閉じる")
                        .transition(.asymmetric(insertion:.scale(scale:0.78,anchor:.top).combined(with:.opacity),removal:.identity))
                }
            }
            .animation(reduced || item == nil ? nil : .spring(duration:0.23,bounce:0.32),value:item)
    }
}
extension View {
    func itemHelp(_ item: Item?, masked:Bool = false, close: (() -> Void)? = nil) -> some View { modifier(ItemHelp(item:item,masked:masked,close:close)) }
}
