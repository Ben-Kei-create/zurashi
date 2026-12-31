import SwiftUI

struct ContentView: View {
    @AppStorage("openingEnabled") private var openingEnabled = true
    @AppStorage("sound") private var sound = true
    @AppStorage("musicVolume") private var musicVolume = 0.28
    @AppStorage("musicEnabled") private var musicEnabled = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.scenePhase) private var phase
    @State private var opening = true
    @State private var music = MusicLoop()
    private var showing: Bool { opening && openingEnabled && !reduced }
    var body: some View {
        ZStack {
            if showing {
                ZOpening(sound:sound) { withAnimation(.easeOut(duration:0.17)) { opening = false } }
            } else {
                MatchScreen().onAppear { opening = false }
            }
        }
        .onChange(of:phase,initial:true) { _,_ in refreshMusic() }
        .onChange(of:musicVolume) { _,_ in refreshMusic() }
        .onChange(of:musicEnabled) { _,_ in refreshMusic() }
        .onDisappear { music.update(active:false,volume:0) }
    }
    private func refreshMusic() {
        music.update(active:phase == .active && musicEnabled,volume:musicVolume)
    }
}

private struct MatchScreen: View {
    @AppStorage("openingEnabled") private var openingEnabled = true
    @AppStorage("musicEnabled") private var musicEnabled = true
    @AppStorage("musicVolume") private var musicVolume = 0.28
    @AppStorage("fxVolume") private var fxVolume = 0.8
    @State private var playback = Playback()
    @State private var turns = TurnState()
    @State private var archive = Archive()
    @State private var menu = false
    @State private var previewOpening = false
    @State private var reel:Reel?
    @State private var pendingReel:Reel?
    @State private var ready = false
    @State private var best = 0
    @State private var note = ""
    @AppStorage("showMoveGuides") private var guides = false
    @State private var inspecting = false
    @State private var forecast: Moment?
    @State private var pending:Level?
    @AppStorage("zurashi.v1") private var storage = Data()
    @AppStorage("zurashi.backup") private var backup = Data()
    @AppStorage("zurashi.recovery") private var recovery = Data()
    @AppStorage("seenSwipeUpdate") private var seenSwipeUpdate = false
    @State private var showUpdate = false
    @State private var notice = ""
    @AppStorage("learned") private var learned = false
    @AppStorage("sound") private var sound = true
    @AppStorage("haptic") private var haptic = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var turn:Int { turns.player }
    private var board:Board { playback.board }
    private var level:Level { archive.active.level }
    private var busy:Bool { playback.busy || !ready || turns.finished }
    private var moves:[Int] { busy ? [] : board.moves(turn) }
    private var slides:[Slide] { busy ? [] : turns.slides(on:board) }
    private var blocked:Slide? {
        guard !busy, turns.streak == 1, let s = turns.last else {return nil}
        return Slide(edge:s.edge ^ 1,line:s.line)
    }
    private var hint:String {
        if let forecast {
            let items = forecast.frames.compactMap { frame -> String? in
                if case .trigger(_,let item) = frame.action { return item.rawValue }
                return nil
            }
            return items.isEmpty ? "予告・点差の変化 ＋\(forecast.gain)" : items.joined(separator:" → ") + "   ＋\(forecast.gain)"
        }
        if inspecting { return "予告したいマスか矢印をタップ" }
        if playback.busy {
            if !playback.label.isEmpty { return playback.label }
            return level != .local && turn == -1 ? "CPU 思考中" : "手番交代"
        }
        if !note.isEmpty { return "自動パス" }
        if turns.streak == 2 { return "石を置いて共有SHIFTを回復" }
        let wild = board.stones.filter { $0 == Board.wild }.count
        if wild > 0 { return "虹駒は得点外。通常の石が0枚で負け" }
        if !board.items.isEmpty { return "置けないアイテムはタップ、置けるものは長押し" }
        return guides ? "黄色に置くか、矢印でズラす" : "タップで置く・スワイプでズラす・目でガイド"
    }
    var body:some View {
        GeometryReader { geo in
            let w = min(geo.size.width*0.98,(geo.size.height-52)*0.57,680)
            ZStack {
                game(w).allowsHitTesting(!turns.finished).accessibilityHidden(turns.finished)
                if turns.finished {
                    Color.black.opacity(0.72).ignoresSafeArea()
                    FinishPanel(record:archive.active,board:board,best:best,
                                replay:{ show(archive.active,highlight:$0) },
                                again:{reset(level)},menu:{menu = true})
                        .frame(maxWidth:415).padding(12)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }
        .foregroundStyle(ivory)
        .background { Paper() }
        .preferredColorScheme(.dark)
        .sheet(isPresented:$menu,onDismiss:{
            if let pendingReel { reel = pendingReel; self.pendingReel = nil }
        }) { options }
        .sheet(item:$reel) { value in
            FeatureView(moments:value.moments,tutorial:value.tutorial)
                .onDisappear { if value.tutorial { learned = true } }
        }
        .sheet(isPresented: $showUpdate) {
            NavigationStack {
                List {
                    Text("タップで置く、上下左右にスワイプでズラす。左上の目で矢印と着手ガイドを切り替えます。")
                    Text("金色の矢印で、石とアイテムが盤面ごと1マス移動します。")
                    Text("白黒の虹駒は両者が挟む端に使えるアイテム。得点には含まず、通常の石が0枚になると負けです。")
                    Text("−3 は相手の通常の石をランダムに最大3枚消します。")
                    Text("置けないアイテムはタップ、置けるものは長押しで下に説明が出ます。")
                }.navigationTitle("新しい遊び方")
                    .toolbar { Button("閉じる") { showUpdate = false } }
            }.presentationDetents([.medium, .large])
        }
        .alert("対局データの復元", isPresented: Binding(
            get: { !notice.isEmpty }, set: { if !$0 { notice = "" } }
        )) { Button("OK") { notice = "" } } message: { Text(notice) }
        .task {
            guard !ready else {return}
            if !storage.isEmpty {
                if let saved = try? JSONDecoder().decode(Archive.self, from: storage) {
                    archive = saved
                } else {
                    recovery = storage
                    if let previous = try? JSONDecoder().decode(Archive.self, from: backup) {
                        archive = previous
                        notice = "最新の保存を読み込めず、前回の保存から復元しました。"
                    } else {
                        notice = "保存を読み込めませんでした。元のデータを別に保管し、新しい対局を開始します。"
                    }
                }
            }
            archive.prepare()
            let history = archive.active.timeline()
            best = level.highlight(in: history)?.combo ?? 0
            turns = history.last?.after ?? TurnState()
            playback.board = history.last?.frames.last?.after ?? Board(seed:archive.active.seed)
            // A pre-update save may now end immediately with only a wild item left.
            if turns.finished && !board.hasBothColors && board.stones.contains(Board.wild)
                && archive.recent.first?.seed != archive.active.seed {
                archive.complete(board, best: best)
                save()
            }
            ready = true
            if notice.isEmpty && !learned && history.isEmpty { reel = Reel(moments:Lesson.moments,tutorial:true) }
            if turn == -1 && level != .local && !turns.finished { await respond() }
        }
    }
    func game(_ w:CGFloat) -> some View {
        VStack(spacing:0) {
            Spacer(minLength:0)
            Wordmark().frame(width:w*0.57).frame(width:w)
                .overlay(alignment:.trailing) {
                    Button { menu = true } label: {
                        Image(systemName:"pause.fill").font(.title3).frame(width:44,height:44)
                    }.disabled(busy).accessibilityLabel("メニュー")
                }
                .overlay(alignment:.leading) {
                    Button {
                        guides = !(guides || inspecting)
                        inspecting = false
                        forecast = nil
                    } label: {
                        Image(systemName:(guides || inspecting) ? "eye.fill" : "eye.slash")
                            .foregroundStyle((guides || inspecting) ? neon:ivory).frame(width:44,height:44)
                    }.disabled(busy).accessibilityLabel("操作ガイド").accessibilityValue((guides || inspecting) ? "表示" : "非表示")
                }
            HStack(spacing:w*0.036) {
                score(1,w)
                VStack(spacing:5) {
                    Text("共有 SHIFT").tracking(1.3).font(.lubri(w*0.034))
                    HStack(spacing:4) {
                        ForEach(0..<2,id:\.self) { i in
                            Capsule().fill(i < 2-turns.streak ? neon : Color(white:0.25))
                                .frame(width:w*0.075,height:6)
                        }
                    }
                }.accessibilityElement(children:.ignore).accessibilityLabel("両者共通の連続ズラし残り\(2-turns.streak)回")
                score(-1,w)
            }.padding(.vertical,w*0.042)
            Group {
                if let end = forecast?.forecast {
                    Arena(board:end,frame:nil,progress:1,moves:[],slides:[],play:{_ in})
                } else {
                    Stage(playback:playback,moves:moves,slides:slides,blocked:blocked,guides:guides || inspecting,play:play)
                }
            }
                .frame(width:w,height:w)
            VStack(spacing:0) {
            Group {
                if let action = forecast?.frames.first?.action {
                    HStack {
                        Button("戻す"){forecast = nil}.buttonStyle(.bordered)
                        Button("この手で決定") {
                            forecast = nil
                            inspecting = false
                            play(action)
                        }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(ink)
                    }
                } else if playback.chain > 0 {
                    Text("\(playback.chain) COMBO")
                        .font(.lubri(w*0.078)).italic()
                        .foregroundStyle(playback.chain >= 3 ? Color.orange : neon)
                        .shadow(color:neon.opacity(0.6),radius:CGFloat(min(8,playback.chain*2)))
                        .id(playback.chain)
                        .transition(reduced ? .identity : .scale(scale:0.52).combined(with:.opacity))
                } else {
                    HStack(spacing:10) {
                        Rectangle().frame(width:w*0.10,height:1).opacity(0.4)
                        Text(inspecting ? "一手の予告" : turn == 1 ? "黒の手番" : "白の手番")
                            .font(.lubri(w*0.035))
                        Rectangle().frame(width:w*0.10,height:1).opacity(0.4)
                    }.foregroundStyle(vermilion)
                }
            }.frame(height:w*0.115).animation(reduced ? nil : .spring(duration:0.28,bounce:0.4),value:playback.chain)
            Text(note+hint).foregroundStyle(ivory).font(.lubri(w*0.041)).lineLimit(1)
                .minimumScaleFactor(0.7).frame(width:w,height:w*0.055)
            }.itemHelp(playback.tip)
            Spacer(minLength:0)
            if learned && !seenSwipeUpdate && archive.active.moves.isEmpty && !inspecting && !busy {
                Button("新操作！ スワイプと白黒の虹駒") {
                    seenSwipeUpdate = true
                    showUpdate = true
                }.font(.lubri(15)).foregroundStyle(neon)
            }
            HStack {
                Button {menu = true} label: {
                    Text(level == .local ? "ふたり対戦" : "CPU・\(level.rawValue)").lineLimit(1).minimumScaleFactor(0.65)
                }
                Spacer()
                Button(inspecting ? "予告中" : "予告") {
                    inspecting.toggle()
                    forecast = nil
                }.accessibilityLabel("一手の予告").frame(minWidth:44,minHeight:44)
                Spacer()
                if !archive.active.moves.isEmpty {
                    Button { show(archive.active,highlight:false,last:true) } label: {
                        Image(systemName:"gobackward").frame(width:44,height:44)
                    }.accessibilityLabel("直前の一手を再生")
                }
                Button("挑戦・戦績"){ menu = true }.accessibilityLabel("遊び方・戦績・挑戦").lineLimit(1).minimumScaleFactor(0.7)
            }.font(.lubri(16,relativeTo:.subheadline)).disabled(busy).padding(.horizontal,16).frame(width:w*0.94,height:48)
                .overlay(alignment:.top){ Rectangle().fill(ivory.opacity(0.2)).frame(height:1) }
        }
    }
    func score(_ p:Int,_ w:CGFloat)->some View {
        let active = turn == p
        let count = (forecast?.forecast ?? board).count(p)
        return HStack(spacing:w*0.02) {
            piece(p).resizable().scaledToFit().frame(width:w*0.109)
            VStack(alignment:.leading,spacing:0) {
                Text(p == 1 ? "BLACK" : "WHITE").tracking(0.8)
                    .font(.lubri(w*0.032))
                Text("\(count)").font(.lubri(w*0.073)).monospacedDigit()
            }
        }.foregroundStyle(active ? ink : ivory)
            .frame(width:w*0.31,height:w*0.145)
            .background(active ? ivory:cocoa,in:RoundedRectangle(cornerRadius:w*0.046))
            .overlay(alignment:.bottom) {
                if active {
                    TriangleMarker().fill(ivory).frame(width:w*0.047,height:w*0.021).offset(y:w*0.019)
                }
            }
            .accessibilityElement(children:.ignore)
            .accessibilityLabel("\(p == 1 ? "黒":"白") \(count)枚\(active ? "、手番":"")")
    }
    var options: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("逆転レッスン・3手で体験") {
                        FeatureView(moments:Lesson.moments,tutorial:true).navigationBarBackButtonHidden()
                    }
                    NavigationLink("遊び方とアイテム") { rules }
                }
                ChallengeLinks()
                Section("新しい対局") {
                    ForEach(Level.allCases,id:\.self) { l in
                        Button {
                            if !turns.finished && !archive.active.moves.isEmpty { pending = l }
                            else {reset(l)}
                        } label: {
                            HStack {
                                Text(l == .local ? "ふたり対戦" : "CPU・\(l.rawValue)")
                                Spacer()
                                Text(description(l)).font(.lubri(14,relativeTo:.caption)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section("実績") {
                    NavigationLink("称号コレクション") { Honors(stats:archive.stats) }
                }
                Section("戦績・黒から見た結果") {
                    ForEach(Level.allCases,id:\.self) { l in
                        let row = archive.stats[l.rawValue] ?? Stats()
                        LabeledContent(l.rawValue,value:"\(row.wins)勝 \(row.losses)敗 \(row.draws)分  /  \(row.best)連鎖")
                    }
                }
                Section("リプレイ・直近10局") {
                    if archive.recent.isEmpty { Text("対局が終わるとここに記録されます").foregroundStyle(.secondary) }
                    ForEach(archive.recent.indices,id:\.self) { i in
                        let r = archive.recent[i]
                        HStack {
                            Button("\(i+1)  \(r.level.rawValue)・\(r.moves.count)手"){show(r)}
                            Spacer()
                            Button("見せ場"){show(r,highlight:true)}
                        }.buttonStyle(.borderless)
                    }
                }
                Section {
                    Toggle("起動アニメーション",isOn:$openingEnabled)
                    Button("起動演出を再生") { previewOpening = true }
                        .fullScreenCover(isPresented:$previewOpening) {
                            ZOpening(sound:sound) { previewOpening = false }
                        }
                    Toggle("BGM",isOn:$musicEnabled)
                    if musicEnabled { Slider(value:$musicVolume,in:0...1).accessibilityLabel("BGM音量") }
                    Toggle("効果音",isOn:$sound)
                    if sound { Slider(value:$fxVolume,in:0...1).accessibilityLabel("効果音量") }
                    Toggle("振動",isOn:$haptic)
                }
            }.font(.lubri(18)).scrollContentBackground(.hidden).background { Paper() }.navigationTitle("ズラーシ").toolbar { Button("戻る"){menu = false} }
                .confirmationDialog("現在の対局を終了しますか？",isPresented:Binding(get:{pending != nil},set:{if !$0 {pending = nil}}),titleVisibility:.visible) {
                    Button("新しい対局を始める",role:.destructive){if let l = pending {reset(l)}}
                }
        }.tint(neon)
    }
    var rules:some View {
        List {
                    Section("遊び方") {
                        Text("左上の目で着手位置と矢印を表示・非表示にできます。下の「予告」を押すと、選んだ手の結果を決定前に確認できます。新しく出るアイテムは決定するまで伏せられます。")
                        Text("黒が先手。黄色い点か黄色い枠のマスに石を置いて、縦・横・斜めに挟んだ相手の石を裏返そう。")
                        Text("毎ターン、石を置くか、上下左右のスワイプか矢印で一列をズラすかを選びます。ズラした自分の石を起点に挟むと裏返ります。")
                        Text("直前と同じ列を逆に戻すことはできません。ズラしは両者合わせて連続2回まで。石を置くとリセットされます。")
                        Text("石もアイテムも一緒に動き、端を越えると反対側に戻ります。手動でズラすと、動かした列の空きマスからランダムに1つ選んでアイテムが出現します。空きがなければ出現しません。")
                        Text("アイテムにも、相手の石を挟めるときだけ置けます。分身がアイテムに乗っても発動し、連鎖します。")
                        Text("最初はアイテムなし。出現する種類は毎回ランダムです。矢印が指す方向に、石を置いて裏返した後で列が自動で動きます。置けないアイテムはタップで3秒間、置けるものは長押し中に盤面下へ説明を表示します。")
                        Text("金色の縁の全体移動は各2％、−3は8％、虹駒は4％で出現します。白黒の虹駒は得点外で、虹駒だけ残っても負けです。挟む端に使え、分身や消去、反転では変わりません。")
                        ForEach(Item.allCases,id: \.self) { item in
                            HStack {
                                item.badge.frame(width:34,height:34)
                                VStack(alignment:.leading) {
                                    Text(item.rawValue).bold()
                                    Text(item.detail).font(.lubri(16,relativeTo:.subheadline))
                                }
                            }
                        }
                        Text("分身は上下の相手の石も自分の色に変えます。逆転で等距離の石があるときは上の行、次に左の列が優先です。")
                        Text("アイテムの連鎖は回数に含みません。どちらかの石が0枚になったら、残った色の勝ちです。置くこともズラすこともできないときは自動パス。盤が埋まるか両者が動けなくなったら、石の多い方が勝ち。")
                    }
        }.font(.lubri(18)).scrollContentBackground(.hidden).background { Paper() }
    }
    func description(_ l:Level)->String {
        switch l {
        case .easy: return "ランダムに選ぶ"
        case .normal: return "石数と次の手を重視"
        case .hard: return "相手の応手まで読む"
        case .local: return "同じ端末で交代"
        }
    }
    func show(_ r:Record,highlight:Bool = false,last:Bool = false) {
        let history = r.timeline()
        guard let final = history.last else {return}
        let peak = r.level.highlight(in: history) ?? final
        let value = Reel(moments:last ? [final] : highlight ? [peak] : history)
        if menu {
            pendingReel = value
            menu = false
        } else { reel = value }
    }
    func save() {
        guard let data = try? JSONEncoder().encode(archive) else {
            notice = "この手を保存できませんでした。"
            return
        }
        if !storage.isEmpty, storage != recovery { backup = storage }
        storage = data
    }
    func reset(_ l:Level) {
        playback.explain(nil,timed:false)
        menu = false
        pending = nil
        inspecting = false
        forecast = nil
        archive.active = Record(l)
        playback.board = Board(seed:archive.active.seed)
        turns = TurnState()
        best = 0
        note = ""
        save()
    }
    func play(_ action:Action) {
        guard !busy && !menu && reel == nil && turns.actions(on:board).contains(action) else {return}
        if inspecting {
            playback.released = 0
            playback.explain(nil,timed:false)
            forecast = turns.preview(action,on:board)
            return
        }
        playback.busy = true
        Task { @MainActor in
            seenSwipeUpdate = true
            await apply(action)
            await respond()
        }
    }
    func respond() async {
        playback.busy = true
        while level != .local && turn == -1 && !turns.finished {
            try? await Task.sleep(for:.milliseconds(420))
            guard let choice = turns.computer(on:board,level:level) else {break}
            await apply(choice)
        }
        playback.busy = false
    }
    func apply(_ action:Action) async {
        note = ""
        guard let moment = turns.preview(action,on:board), let end = moment.frames.last?.after else {return}
        let frames = moment.frames
        await playback.animate(frames,reduced:reduced,sound:sound,haptic:haptic)
        playback.board = end
        if level.credits(moment.player) { best = max(best,moment.combo) }
        archive.active.moves.append(action)
        if let skipped = turns.finish(action,on:end) { note = skipped == 1 ? "黒パス　":"白パス　" }
        if turns.finished {
            archive.complete(end,best:best)
            let diff = end.count(1) - end.count(-1)
            if sound { playback.effects.result(level == .local ? abs(diff) : diff) }
        }
        save()
    }
}

private extension ChallengeProgress {
    static func load(_ data: Data) -> Self {
        (try? JSONDecoder().decode(Self.self, from:data)) ?? Self()
    }
}

private struct ChallengeLinks: View {
    @AppStorage("challenge.v1") private var data = Data()
    @State private var day = Comeback.day(Date())
    private var stats: ChallengeProgress { .load(data) }

    var body: some View {
        Section("黒で一手逆転") {
            NavigationLink {
                PuzzleScreen(day:day, stage:nil)
            } label: {
                HStack {
                    Label("今日の一手",systemImage:"calendar")
                    Spacer()
                    if stats.lastDay == day {
                        Text("達成・\(stats.streak)日連続").foregroundStyle(neon)
                    } else {
                        Text(stats.lastDay == day - 1 ? "昨日まで\(stats.streak)日連続" : "未クリア").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            NavigationLink {
                List(Comeback.stages.indices, id: \.self) { index in
                    NavigationLink {
                        PuzzleScreen(day:nil, stage:index)
                    } label: {
                        HStack {
                            Text("第\(index+1)問")
                            Spacer()
                            if stats.cleared & (1 << index) != 0 {
                                Label("クリア",systemImage:"checkmark.circle.fill").foregroundStyle(neon)
                            }
                        }
                    }
                }.navigationTitle("逆転チャレンジ")
            } label: {
                HStack {
                    Label("逆転チャレンジ",systemImage:"flag.checkered")
                    Spacer()
                    Text("\(stats.cleared.nonzeroBitCount) / \(Comeback.stages.count)")
                }
            }
        }.onAppear { day = Comeback.day(Date()) }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            day = Comeback.day(Date())
        }
    }
}

private struct PuzzleScreen: View {
    @State private var day: Int?
    @State private var index: Int
    @AppStorage("challenge.v1") private var data = Data()
    @AppStorage("sound") private var sound = true
    @AppStorage("haptic") private var haptic = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var playback = Playback()
    @State private var puzzle: Comeback?
    @State private var won: Bool?
    @State private var hinted = false
    @State private var attempts = 0
    @State private var pending: Action?
    @State private var guides = true

    init(day: Int?, stage: Int?) {
        _day = State(initialValue:day)
        _index = State(initialValue:stage ?? 0)
    }
    private var title: String {
        if let day { return "今日の一手 #\(day % Comeback.daily.count + 1)" }
        return "逆転チャレンジ 第\(index+1)問"
    }
    private var shareResult: String {
        let score = "黒 \(playback.board.count(1)) 対 白 \(playback.board.count(-1))"
        let clue = hinted ? "ヒントあり" : "ヒントなし"
        return "ズラーシ｜\(title)\n\(score) で逆転！ \(attempts)回目・\(clue)\nあなたは1手で解ける？ #ズラーシ"
    }
    private var available: Bool { pending == nil && won == nil && puzzle != nil }
    private var message: String {
        if let won {
            return won ? "逆転成功！  \(attempts)回目でクリア" : "黒が白を上回れば成功。もう一度！"
        }
        if pending != nil { return playback.label }
        return hinted ? puzzle?.hint ?? "" : "黒で1手。白より多くしよう"
    }
    var body: some View {
        GeometryReader { geo in
            let width = min(geo.size.width, max(220, geo.size.height - 238), 580)
            ScrollView {
                VStack(spacing:12) {
                    HStack {
                        Text("黒  \(playback.board.count(1))    VS    \(playback.board.count(-1))  白")
                            .font(.lubri(26)).monospacedDigit()
                        Button { guides.toggle() } label: {
                            Image(systemName:guides ? "eye.fill" : "eye.slash").frame(width:44,height:44)
                        }.accessibilityLabel("操作ガイド")
                    }
                    Stage(playback:playback,
                          moves:available ? playback.board.moves(1) : [],
                          slides:available ? TurnState().slides(on:playback.board) : [],
                          guides:guides) { action in
                        if available { pending = action }
                    }.frame(width:width,height:width)
                    Text(message).foregroundStyle(won == false ? ivory : neon)
                        .lineLimit(1).minimumScaleFactor(0.7).frame(width:width*0.94,height:60).itemHelp(playback.tip)
                    controls
                    Text(won == true && day != nil ? "\(ChallengeProgress.load(data).streak)日連続クリア" : "通常対局の戦績には影響しません").font(.caption).foregroundStyle(.secondary)
                }.frame(maxWidth:.infinity,minHeight:geo.size.height)
            }
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .onAppear { if puzzle == nil { loadPuzzle() } }
            .task(id:pending) {
                guard let action = pending, let puzzle else { return }
                var end = puzzle.board
                let frames = end.resolve(action,player:1)
                await playback.animate(frames,reduced:reduced,sound:sound,haptic:haptic)
                guard !Task.isCancelled else { return }
                attempts += 1
                playback.board = end
                let success = end.count(1) > end.count(-1)
                if sound { playback.effects.result(success ? 1 : -1) }
                if success {
                    var stats = ChallengeProgress.load(data)
                    stats.record(day:day,stage:day == nil ? index : nil)
                    if let encoded = try? JSONEncoder().encode(stats) { data = encoded }
                }
                won = success
                pending = nil
            }
    }
    @ViewBuilder private var controls: some View {
        HStack {
            if won == nil {
                Button("ヒント") { hinted = true }.disabled(hinted || !available)
            } else {
                Button("もう一度") {
                    if let puzzle { playback.board = puzzle.board }
                    won = nil
                }
                if won == true {
                    ShareLink(item:shareResult) {
                        Label("共有",systemImage:"square.and.arrow.up")
                    }
                    if day == nil && index + 1 < Comeback.stages.count {
                        Button("次の問題") { index += 1; loadPuzzle() }.buttonStyle(.borderedProminent)
                    }
                }
            }
        }.buttonStyle(.bordered).frame(minHeight:44)
    }
    private func loadPuzzle() {
        playback.explain(nil,timed:false)
        let seed = day.map { Comeback.seed(day:$0) } ?? Comeback.stages[index]
        puzzle = Comeback.build(seed:seed)
        if let puzzle { playback.board = puzzle.board }
        attempts = 0
        hinted = false
        won = nil
    }
}

private struct ZOpening: View {
    let sound: Bool
    let finish: () -> Void
    @State private var start = Date()
    @State private var effects = Effects()
    @Environment(\.accessibilityReduceMotion) private var reduced

    var body: some View {
        ZStack {
            GeometryReader { geo in
                let side = min(geo.size.width * 0.76, geo.size.height * 0.62, 490)
                TimelineView(.animation) { tick in
                    let t = reduced ? 1.4 : max(0,tick.date.timeIntervalSince(start))
                    Canvas { context, size in
                        context.scaleBy(x:size.width/330,y:size.height/330)
                        emblem(&context, time:t)
                    }
                    .frame(width:side,height:side)
                    .position(x:geo.size.width/2,y:geo.size.height/2)
                }
            }
        }
        .background { Image("ZInk").resizable().scaledToFill() }
        .background(ink).clipped().ignoresSafeArea().contentShape(Rectangle())
        .onTapGesture { finish() }
        .accessibilityElement(children:.ignore).accessibilityLabel("オープニングをスキップ")
        .accessibilityAddTraits(.isButton).accessibilityAction { finish() }
        .task {
            start = Date()
            for (i, target) in [0.06,0.26,0.46,0.93,1.65].enumerated() {
                let wait = max(0,target - Date().timeIntervalSince(start))
                do { try await Task.sleep(for:.seconds(wait)) } catch { return }
                guard !Task.isCancelled else { return }
                if i == 4 { finish(); return }
                if sound && !reduced { effects.openingCue(i) }
            }
        }
    }

    // Coordinates in the original app icon, normalized to a 330-unit square.
    private func emblem(_ g: inout GraphicsContext, time: Double) {
        func phase(_ start: Double, _ duration: Double) -> CGFloat {
            CGFloat(min(1,max(0,(time-start)/duration)))
        }
        let top = phase(0.06,0.17)
        let diagonal = phase(0.26,0.17)
        let bottom = phase(0.46,0.17)
        let landing = phase(0.65,0.28)
        let bounce = phase(0.93,0.25)
        let impact = sin(bounce * .pi) * (1-bounce)
        let icon = Image("OpeningEmblem")
        let rect = CGRect(x:0,y:0,width:330,height:330)
        var z = Path()
        z.addLines([CGPoint(x:78,y:38),CGPoint(x:322,y:38),CGPoint(x:141,y:242),
                    CGPoint(x:311,y:242),CGPoint(x:279,y:293),CGPoint(x:12,y:293),
                    CGPoint(x:198,y:80),CGPoint(x:55,y:80)])
        z.closeSubpath()
        var strokes = g
        strokes.clip(to:z)
        var reveal = Path()
        reveal.addRect(CGRect(x:52,y:36,width:272*top,height:44))
        reveal.addRect(CGRect(x:0,y:79,width:310,height:164*diagonal))
        reveal.addRect(CGRect(x:0,y:242,width:314*bottom,height:52))
        strokes.clip(to:reveal)
        strokes.fill(z,with:.color(Color(red:1,green:0.25,blue:0.06)))
        if bounce >= 1 { strokes.draw(icon,in:rect) }
        for (i, amount) in [top,diagonal,bottom].enumerated() where amount > 0 && amount < 1 {
            var flash = strokes
            let xs: [CGFloat] = [52+272*amount,250-153*amount,314*amount]
            let ys: [CGFloat] = [59,79+164*amount,268]
            flash.translateBy(x:xs[i],y:ys[i])
            flash.rotate(by:.degrees(i == 1 ? 132 : 0))
            flash.fill(Path(CGRect(x:-10,y:-80,width:16,height:160)),with:.color(neon))
        }
        guard landing > 0 else { return }
        var puck = g
        let ease = 1-(1-landing)*(1-landing)
        puck.translateBy(x:166-360*(1-ease)+12*impact,y:166-72*sin(landing * .pi)+6*impact)
        puck.rotate(by:.degrees(Double(1-landing)*(-32)))
        puck.scaleBy(x:1+impact*0.09,y:1-impact*0.14)
        puck.translateBy(x:-166,y:-166)
        var mask = Path()
        mask.move(to:CGPoint(x:87,y:163))
        mask.addCurve(to:CGPoint(x:241,y:130),control1:CGPoint(x:91,y:105),control2:CGPoint(x:225,y:76))
        mask.addLine(to:CGPoint(x:249,y:166))
        mask.addCurve(to:CGPoint(x:96,y:205),control1:CGPoint(x:249,y:226),control2:CGPoint(x:112,y:258))
        mask.closeSubpath()
        for i in 0..<3 {
            let y = CGFloat(111+i*22)
            mask.addRect(CGRect(x:CGFloat(51-i*22),y:y,width:66+CGFloat(i)*6,height:11))
        }
        var token = puck
        token.clip(to:mask)
        token.draw(icon,in:rect)
        if bounce > 0 && bounce < 1 {
            let r = 83+76*bounce
            g.stroke(Path(ellipseIn:CGRect(x:166-r,y:166-r,width:r*2,height:r*2)),
                     with:.color(neon.opacity(Double(1-bounce))),lineWidth:4*(1-bounce))
        }
    }
}

private struct Honors: View {
    let stats: [String:Stats]
    @AppStorage("challenge.v1") private var data = Data()
    @AppStorage("honor.selected") private var selected = ""
    private var titles: [(name:String, goal:String, earned:Bool)] {
        let rows = Level.allCases.filter { $0 != .local }.compactMap { stats[$0.rawValue] }
        let wins = rows.reduce(0) { $0 + $1.wins }
        let progress = ChallengeProgress.load(data)
        return [
            ("初陣","CPU戦で初勝利",wins > 0),
            ("十番勝負","CPU戦で10勝",wins >= 10),
            ("連鎖職人","CPU戦で自分が3連鎖",rows.contains { $0.best >= 3 }),
            ("読みの達人","強いCPUに勝利",(stats[Level.hard.rawValue]?.wins ?? 0) > 0),
            ("逆転の芽","逆転チャレンジを1問クリア",progress.cleared != 0),
            ("逆転王","逆転チャレンジを全問クリア",progress.cleared.nonzeroBitCount == Comeback.stages.count)
        ]
    }
    var body: some View {
        List {
            Section("獲得した称号を選ぶと対局結果に表示されます") {
                ForEach(titles.indices,id: \.self) { i in
                    let row = titles[i]
                    Button {
                        selected = selected == row.name ? "" : row.name
                    } label: {
                        HStack {
                            Image(systemName: row.earned ? "medal.fill" : "lock.fill")
                            VStack(alignment:.leading) {
                                Text(row.name)
                                Text(row.goal).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if selected == row.name { Image(systemName:"checkmark") }
                        }
                    }.disabled(!row.earned)
                }
            }
        }.navigationTitle("称号コレクション")
    }
}
