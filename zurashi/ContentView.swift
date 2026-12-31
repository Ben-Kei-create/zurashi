import SwiftUI

struct ContentView: View {
    @State private var board = Board()
    @State private var turns = TurnState()
    private var turn: Int { turns.player }
    @State private var busy = false
    @State private var cpu = true
    @State private var menu = false
    @State private var over = false
    @State private var frame:Frame?
    @State private var start = Date()
    @State private var duration = 0.3
    @State private var chain = 0
    @State private var best = 0
    @State private var label = ""
    @State private var note = ""
    @State private var effects = Effects()
    @AppStorage("sound") private var sound = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    var body:some View {
        GeometryReader { geo in
            let w = min(geo.size.width*0.98,(geo.size.height-50)*0.60,690)
            VStack(spacing:0) {
                Spacer()
                Image("TitleMark").resizable().scaledToFit().frame(width:w*0.73)
                    .contrast(1.4).blendMode(.screen)
                    .frame(width:w)
                    .overlay(alignment:.trailing) {
                        Button { menu = true } label: {
                            Image(systemName:"pause.fill").font(.title3).frame(width:44,height:44)
                        }.disabled(busy)
                    }
                HStack(spacing:w*0.06) {
                    score(1,w)
                    Text("VS").italic().font(.system(size:w*0.066,weight:.black))
                    score(-1,w)
                }.padding(.vertical,w*0.047)
                let moves = busy || over ? [] : board.moves(turn)
                let slides = busy || over ? [] : turns.slides(on: board)
                TimelineView(.animation(paused:frame == nil)) { clock in
                    let t = min(1,max(0,clock.date.timeIntervalSince(start)/duration))
                    Arena(board:board,frame:reduced ? nil:frame,progress:t,moves:moves,slides:slides,play:play)
                        .offset(x:reduced || frame == nil ? 0 : sin(t*30)*(1-t)*Double(min(chain,4)))
                }.frame(width:w,height:w)
                HStack(spacing:w*0.035) {
                    Image(systemName:"line.3.horizontal").foregroundStyle(neon)
                    Text(chain>0 ? "\(chain) COMBO" : label.isEmpty ? (turn==1 ? "BLACK" : "WHITE") : label)
                        .foregroundStyle(chain>0 || turn==1 ? neon : ivory)
                        .contentTransition(.numericText())
                    Image(systemName:"line.3.horizontal").foregroundStyle(neon)
                }.font(.system(size:w*0.095,weight:.black,design:.rounded)).italic()
                    .padding(.top,w*0.045)
                Text(busy ? (label.isEmpty ? "CPU 思考中" : label) : note + hint(moves, slides))
                    .font(.system(size:w*0.035,weight:.bold)).foregroundStyle(ivory.opacity(0.84))
                    .padding(.top,6)
                Button { menu = true } label: {
                    HStack(spacing:w*0.022) {
                        ForEach(Item.allCases,id: \.self) { item in
                            HStack(spacing:4) {
                                item.badge.frame(width:w*0.058,height:w*0.058)
                                Text(item.rawValue).font(.system(size:w*0.032,weight:.bold))
                            }
                        }
                    }.padding(.vertical,w*0.025)
                }.disabled(busy)
                Spacer()
                Button {menu = true} label: {
                    HStack {
                        Image(systemName:cpu ? "cpu":"person.2.fill")
                        Text(cpu ? "CPU 対戦":"ふたり対戦")
                        Spacer()
                        Text("遊び方")
                        Image(systemName:"questionmark.circle")
                    }.font(.subheadline.bold()).foregroundStyle(.secondary).padding(.horizontal,20).frame(width:w,height:40)
                }.disabled(busy)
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
        .sheet(isPresented:$menu) {
            NavigationStack {
                List {
                    Section("遊び方") {
                        Text("黒が先手。黄色い点か黄色い枠のマスに石を置いて、縦・横・斜めに挟んだ相手の石を裏返そう。")
                        Text("毎ターン、石を置くか、矢印で一列をズラすかを選びます。ズラして挟んでも石が裏返ります。")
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
                        Text("アイテムの連鎖は回数に含みません。どちらかの石が0枚になったら、残った色の勝ちです。置くこともズラすこともできないときは自動パス。盤が埋まるか両者が動けなくなったら、石の多い方が勝ち。")
                    }
                    Toggle("効果音と振動",isOn:$sound)
                    Section("最初から遊ぶ") {
                        Button("CPU 対戦"){ reset(true) }
                        Button("ふたり対戦"){ reset(false) }
                    }
                }.navigationTitle("ズラーシ").toolbar {
                    Button("戻る"){menu=false}
                }
            }.tint(neon)
        }
        .alert(result,isPresented:$over) {
            Button("もう一度"){reset(cpu)}
            Button(cpu ? "ふたり対戦":"CPU 対戦"){reset(!cpu)}
        } message: {Text("黒 \(board.count(1))  −  白 \(board.count(-1))　最高 \(best) COMBO")}
    }
    var result:String {
        let d = board.count(1)-board.count(-1)
        return d==0 ? "引き分け" : d>0 ? "黒の勝ち！":"白の勝ち！"
    }
    func score(_ p:Int,_ w:CGFloat)->some View {
        Text("\(board.count(p))").font(.system(size:w*0.08,weight:.black)).italic()
            .foregroundStyle(p==1 ? ivory:.black)
            .frame(width:w*0.15,height:w*0.15)
            .background(p==1 ? Color.black:ivory,in:Circle())
            .overlay(Circle().stroke(ivory,lineWidth:2))
            .overlay(alignment:.bottom) {
                Capsule().fill(turn==p ? neon:.clear).frame(height:5).offset(y:5)
            }
    }
    func reset(_ solo:Bool) {
        menu = false
        cpu = solo
        board = Board()
        turns = TurnState()
        chain = 0
        best = 0
        label = ""
        note = ""
        over = false
    }
    func play(_ action:Action) {
        guard !busy && !over && !menu else {return}
        if case .land(let i) = action, !board.canPlace(i, player: turn) { return }
        busy = true
        Task { @MainActor in
            await apply(action)
            while cpu && turn == -1 && !over {
                try? await Task.sleep(for:.milliseconds(480))
                guard let choice = turns.computer(on: board) else { break }
                await apply(choice)
            }
            busy = false
        }
    }
    func apply(_ action:Action) async {
        note = ""
        chain = 0
        var next = board
        for step in next.resolve(action,player:turn) {
            switch step.action {
            case .trigger(_,let item):
                chain += 1
                best = max(best,chain)
                label = item.detail
                duration = item == .steal ? 0.55 : 0.36
            case .slide: label = "SHIFT"; duration = 0.35
            case .flip(let ids): label = "\(ids.count) 枚反転"; duration = 0.26
            case .land: label = "DROP"; duration = 0.19
            case .spawn: label = "ITEM"; duration = 0.18
            }
            frame = step
            start = Date()
            board = step.after
            if sound {effects.fire(step.action,chain:chain)}
            try? await Task.sleep(for:.seconds(duration))
        }
        frame = nil
        if chain > 0 {
            label = "連鎖成功！"
            try? await Task.sleep(for:.milliseconds(420))
        }
        chain = 0
        label = ""
        if let skipped = turns.finish(action, on: board) {
            note = skipped == 1 ? "黒パス　" : "白パス　"
        }
        over = turns.finished
    }

    func hint(_ moves: [Int], _ slides: [Slide]) -> String {
        if moves.isEmpty { return "矢印でズラそう" }
        if slides.isEmpty { return "今回は石を置こう" }
        if turns.streak == 1 { return "ズラす（あと1回）か、置くか" }
        return "矢印でズラすか、光るマスに置くか"
    }
}
