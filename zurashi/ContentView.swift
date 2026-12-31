import SwiftUI

struct ContentView: View {
    @State private var playback = Playback()
    @State private var turns = TurnState()
    @State private var archive = Archive()
    @State private var menu = false
    @State private var reel:Reel?
    @State private var pendingReel:Reel?
    @State private var ready = false
    @State private var best = 0
    @State private var note = ""
    @State private var imported = ""
    @State private var invalid = false
    @State private var inspecting = false
    @State private var forecast: Moment?
    @State private var pending:Level?
    @AppStorage("zurashi.v1") private var storage = Data()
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
        if turns.streak == 2 { return "2回連続でズラしたので、石を置こう" }
        if turns.finished { return "対局終了" }
        if moves.isEmpty { return "置ける場所がありません。ズラそう" }
        if slides.isEmpty { return "光るマスに石を置こう" }
        if turns.streak == 1 { return "ズラしはあと1回・鍵の方向には戻せません" }
        return "矢印でズラすか、光るマスに置くか"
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
        .background {
            ZStack {
                Color.black
                ForEach(-5...5,id:\.self) { i in
                    Rectangle().fill(Color(white:0.045)).frame(width:90,height:2500)
                        .offset(x:CGFloat(i)*220).rotationEffect(.degrees(35))
                }
            }.ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented:$menu,onDismiss:{
            if let pendingReel { reel = pendingReel; self.pendingReel = nil }
        }) { options }
        .sheet(item:$reel) { value in
            FeatureView(moments:value.moments,tutorial:value.tutorial)
                .onDisappear { if value.tutorial { learned = true } }
        }
        .task {
            guard !ready else {return}
            if let saved = try? JSONDecoder().decode(Archive.self,from:storage) { archive = saved }
            let history = archive.active.timeline()
            best = history.map(\.combo).max() ?? 0
            turns = history.last?.after ?? TurnState()
            playback.board = history.last?.frames.last?.after ?? Board(seed:archive.active.seed)
            ready = true
            if !learned && history.isEmpty { reel = Reel(moments:Lesson.moments,tutorial:true) }
            if turn == -1 && level != .local && !turns.finished { await respond() }
        }
    }
    func game(_ w:CGFloat) -> some View {
        VStack(spacing:0) {
            Spacer(minLength:0)
            Image("TitleMark").resizable().scaledToFit().frame(width:w*0.67)
                .contrast(1.4).blendMode(.screen).frame(width:w)
                .overlay(alignment:.trailing) {
                    Button { menu = true } label: {
                        Image(systemName:"pause.fill").font(.title3).frame(width:44,height:44)
                    }.disabled(busy).accessibilityLabel("メニュー")
                }
                .overlay(alignment:.leading) {
                    Button {
                        inspecting.toggle()
                        forecast = nil
                    } label: {
                        Image(systemName:inspecting ? "eye.fill" : "eye")
                            .foregroundStyle(inspecting ? neon:ivory).frame(width:44,height:44)
                    }.disabled(busy).accessibilityLabel("一手の予告")
                }
            HStack(spacing:w*0.045) {
                score(1,w)
                VStack(spacing:5) {
                    Text("SHIFT").font(.system(size:w*0.035,weight:.black)).italic()
                    HStack(spacing:4) {
                        ForEach(0..<2,id:\.self) { i in
                            Capsule().fill(i < 2-turns.streak ? neon : Color(white:0.25))
                                .frame(width:w*0.075,height:6)
                        }
                    }
                }.accessibilityElement(children:.ignore).accessibilityLabel("連続ズラし残り\(2-turns.streak)回")
                score(-1,w)
            }.padding(.vertical,w*0.032)
            Group {
                if let end = forecast?.forecast {
                    Arena(board:end,frame:nil,progress:1,moves:[],slides:[],play:{_ in})
                } else {
                    Stage(playback:playback,moves:moves,slides:slides,blocked:blocked,play:play)
                }
            }
                .frame(width:w,height:w)
            if let action = forecast?.frames.first?.action {
                HStack {
                    Button("戻す"){forecast = nil}.buttonStyle(.bordered)
                    Button("この手で決定") {
                        forecast = nil
                        inspecting = false
                        play(action)
                    }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(.black)
                }.frame(height:w*0.136)
            } else {
            HStack(spacing:w*0.035) {
                Image(systemName:"line.3.horizontal")
                Text(playback.chain > 0 ? "\(playback.chain) COMBO" : turn == 1 ? "BLACK" : "WHITE")
                Image(systemName:"line.3.horizontal")
            }.foregroundStyle(playback.chain > 0 || turn == 1 ? neon : ivory)
                .font(.system(size:w*0.086,weight:.black,design:.rounded)).italic().padding(.top,w*0.032)
            }
            Text(note+hint).font(.system(size:w*0.038,weight:.bold)).lineLimit(1)
                .minimumScaleFactor(0.7).frame(width:w).padding(.top,6)
            Button {menu = true} label: {
                HStack(spacing:w*0.021) {
                    ForEach(Item.allCases,id:\.self) { item in
                        HStack(spacing:3) {
                            item.badge.frame(width:w*0.059,height:w*0.059)
                            Text(item.rawValue).font(.system(size:w*0.032,weight:.bold))
                        }
                    }
                }.padding(.vertical,w*0.026)
            }.disabled(busy)
            Spacer(minLength:0)
            HStack {
                Button {menu = true} label: {
                    Label(level == .local ? "ふたり対戦" : "CPU・\(level.rawValue)",systemImage:level == .local ? "person.2.fill":"cpu")
                }
                Spacer()
                if !archive.active.moves.isEmpty {
                    Button { show(archive.active,highlight:false,last:true) } label: {
                        Image(systemName:"gobackward").frame(width:44,height:44)
                    }.accessibilityLabel("直前の一手を再生")
                }
                Button("遊び方・戦績"){ menu = true }
            }.font(.subheadline.bold()).disabled(busy).padding(.horizontal,14).frame(width:w,height:44)
        }
    }
    func score(_ p:Int,_ w:CGFloat)->some View {
        Text("\((forecast?.forecast ?? board).count(p))").font(.system(size:w*0.073,weight:.black)).italic()
            .foregroundStyle(p==1 ? ivory:.black)
            .frame(width:w*0.138,height:w*0.138)
            .background(p==1 ? Color.black:ivory,in:Circle())
            .overlay(Circle().stroke(ivory,lineWidth:2))
            .overlay(alignment:.bottom) {
                Capsule().fill(turn==p ? neon:.clear).frame(height:5).offset(y:5)
            }
            .accessibilityLabel("\(p == 1 ? "黒":"白") \(board.count(p))枚")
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
                Section("新しい対局") {
                    ForEach(Level.allCases,id:\.self) { l in
                        Button {
                            if !turns.finished && !archive.active.moves.isEmpty { pending = l }
                            else {reset(l)}
                        } label: {
                            HStack {
                                Text(l == .local ? "ふたり対戦" : "CPU・\(l.rawValue)")
                                Spacer()
                                Text(description(l)).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section("戦績・黒から見た結果") {
                    ForEach(Level.allCases,id:\.self) { l in
                        let row = archive.stats[l.rawValue] ?? Stats()
                        LabeledContent(l.rawValue,value:"\(row.wins)勝 \(row.losses)敗 \(row.draws)分  /  \(row.best)連鎖")
                    }
                }
                Section("リプレイ・直近10局") {
                    TextField("再生コードを貼り付け",text:$imported)
                    Button("コードから再生") {
                        if let r = Record.parse(imported) {invalid = false; show(r)}
                        else {invalid = true}
                    }
                    if invalid {Text("コードを確認してください").foregroundStyle(.orange)}
                    ForEach(archive.recent.indices,id:\.self) { i in
                        let r = archive.recent[i]
                        HStack {
                            Button("\(i+1)  \(r.level.rawValue)・\(r.moves.count)手"){show(r)}
                            Spacer()
                            Button("見せ場"){show(r,highlight:true)}
                            ShareLink(item:r.code){Image(systemName:"square.and.arrow.up")}
                        }.buttonStyle(.borderless)
                    }
                }
                Section {
                    Toggle("効果音",isOn:$sound)
                    Toggle("振動",isOn:$haptic)
                }
            }.navigationTitle("ズラーシ").toolbar { Button("戻る"){menu = false} }
                .confirmationDialog("現在の対局を終了しますか？",isPresented:Binding(get:{pending != nil},set:{if !$0 {pending = nil}}),titleVisibility:.visible) {
                    Button("新しい対局を始める",role:.destructive){if let l = pending {reset(l)}}
                }
        }.tint(neon)
    }
    var rules:some View {
        List {
                    Section("遊び方") {
                        Text("左上の目を押すと、選んだ手の結果を決定前に確認できます。新しく出るアイテムは決定するまで伏せられます。")
                        Text("黒が先手。黄色い点か黄色い枠のマスに石を置いて、縦・横・斜めに挟んだ相手の石を裏返そう。")
                        Text("毎ターン、石を置くか、矢印で一列をズラすかを選びます。ズラした自分の石を起点に挟むと裏返ります。")
                        Text("直前と同じ列を逆に戻すことはできません。ズラしは両者合わせて連続2回まで。石を置くとリセットされます。")
                        Text("石もアイテムも一緒に動き、端を越えると反対側に戻ります。端が空なら入口にアイテムが出現します。")
                        Text("アイテムにも、相手の石を挟めるときだけ置けます。分身がアイテムに乗っても発動し、連鎖します。")
                        Text("最初はアイテムなし。出現する種類は毎回ランダムです。白い棒が寄った方向に、石を置いて裏返した後で列が自動で動きます。分身は2/7、上下左右と逆転は各1/7です。")
                        ForEach(Item.allCases,id: \.self) { item in
                            HStack {
                                item.badge.frame(width:34,height:34)
                                VStack(alignment:.leading) {
                                    Text(item.rawValue).bold()
                                    Text(item.detail).font(.subheadline)
                                }
                            }
                        }
                        Text("分身は上下の相手の石も自分の色に変えます。逆転で等距離の石があるときは上の行、次に左の列が優先です。")
                        Text("アイテムの連鎖は回数に含みません。どちらかの石が0枚になったら、残った色の勝ちです。置くこともズラすこともできないときは自動パス。盤が埋まるか両者が動けなくなったら、石の多い方が勝ち。")
                    }
        }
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
        let peak = history.max { ($0.combo,$0.gain) < ($1.combo,$1.gain) } ?? final
        let value = Reel(moments:last ? [final] : highlight ? [peak] : history)
        if menu {
            pendingReel = value
            menu = false
        } else { reel = value }
    }
    func save() {
        if let data = try? JSONEncoder().encode(archive) { storage = data }
    }
    func reset(_ l:Level) {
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
            forecast = turns.preview(action,on:board)
            return
        }
        playback.busy = true
        Task { @MainActor in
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
        best = max(best,moment.combo)
        archive.active.moves.append(action)
        if let skipped = turns.finish(action,on:end) { note = skipped == 1 ? "黒パス　":"白パス　" }
        if turns.finished {archive.complete(end,best:best)}
        save()
    }
}
