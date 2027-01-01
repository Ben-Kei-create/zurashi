import SwiftUI

struct ContentView: View {
    #if ZURASHI_ADS && os(iOS)
    @ObservedObject private var ads = AdManager.shared
    #endif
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
        #if ZURASHI_ADS && os(iOS)
        .onChange(of:ads.presenting) { _,_ in refreshMusic() }
        #endif
        .onChange(of:phase,initial:true) { _,_ in refreshMusic() }
        .onChange(of:musicVolume) { _,_ in refreshMusic() }
        .onChange(of:musicEnabled) { _,_ in refreshMusic() }
        .onDisappear { music.update(active:false,volume:0) }
    }
    private func refreshMusic() {
        #if ZURASHI_ADS && os(iOS)
        if ads.presenting { music.update(active:false,volume:0); return }
        #endif
        music.update(active:phase == .active && musicEnabled,volume:musicVolume)
    }
}

private func menuScale(_ size:CGSize) -> CGFloat {
    max(1,min(1.32,size.width/365,size.height/710))
}

private struct MatchScreen: View {
    @AppStorage(GameLanguage.storageKey) private var language: GameLanguage = .systemDefault
    @AppStorage("openingEnabled") private var openingEnabled = true
    @AppStorage("musicEnabled") private var musicEnabled = true
    @AppStorage("musicVolume") private var musicVolume = 0.28
    @AppStorage("fxVolume") private var fxVolume = 0.8
    @State private var playback = Playback()
    @State private var turns = TurnState()
    @State private var archive = Archive()
    @State private var menu = false
    @State private var reel:Reel?
    @State private var pendingReel:Reel?
    @State private var ready = false
    @State private var best = 0
    @State private var note = ""
    @AppStorage("showMoveGuides") private var guides = false
    @State private var selectedSize = 6
    @State private var classic = false
    @State private var classicShift = true
    private var assisted:Bool { guides }
    @State private var atTitle = true
    @State private var choosingCPU = false
    @State private var choosingLocal = false
    @State private var choosingSpectator = false
    @AppStorage("spectator.black") private var spectatorBlack:Level = .normal
    @AppStorage("spectator.white") private var spectatorWhite:Level = .normal
    @State private var spectatorPaused = false
    @State private var spectatorSpeed = 1.0
    @State private var spectatorTargets = [Int]()
    @State private var earnedCosmetics = [MissionReward]()
    @Environment(\.scenePhase) private var scenePhase
    @State private var localWhiteFirst = false
    @AppStorage("localLayout") private var localLayout: LocalLayout = .sideBySide
    @State private var localCustomizationSide: LocalPlayer?
    @AppStorage("humanWhite") private var humanWhite = false
    @State private var confirmRefresh = false
    @AppStorage("cpuDifficulty") private var difficulty: Level = .normal
    @AppStorage("zurashi.v1") private var storage = Data()
    @AppStorage("zurashi.backup") private var backup = Data()
    @AppStorage("zurashi.recovery") private var recovery = Data()
    #if DEBUG
    // Progress kept aside while the developer unlock is active.
    @AppStorage("developer.archive") private var developerArchive = Data()
    @AppStorage("developer.mission") private var developerMission = Data()
    @State private var confirmDeveloperRestore = false
    #endif
    @State private var choosingMode = false
    @State private var flippingMenu = false
    private enum TitleDestination:String { case rules, missions, arcade, skills, charms, settings }
    @State private var titleDestination:TitleDestination?
    @State private var pageDirection = MenuPageDirection()
    @State private var pageAnimating = false
    private var movingBack:Bool {
        get { pageDirection.backwards }
        nonmutating set { pageDirection.backwards = newValue }
    }
    @State private var menuEffects = Effects()
    @AppStorage("mission.v1") private var missionData = Data()
    @AppStorage("challenge.v1") private var legacyChallengeData = Data()
    private var missionProgress: MissionProgress { MissionProgress.load(missionData,legacy:legacyChallengeData) }
    private var appearance: MissionAppearance { missionProgress.appearance }
    private var tableAppearance: MissionAppearance { archive.active.localStyle?.appearance(for:turn) ?? appearance }
    @State private var linkOrigin: Board?
    private var casting: Bool { archive.active.pendingLanding != nil && !busy }
    private var castTargets: [Int] {
        guard casting, let cell = archive.active.pendingLanding, let origin = linkOrigin else { return [] }
        return origin.nextTargets(at:cell,landed:board,player:turn)
    }
    @State private var animatingNext: Item?
    @State private var notice = ""
    @AppStorage("sound") private var sound = true
    @AppStorage("haptic") private var haptic = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var turn:Int { turns.player }
    private var board:Board { playback.board }
    private var level:Level { archive.active.level }
    private var cpuTurn:Bool { archive.active.isCPU(turn) && !turns.finished }
    private var spectating:Bool { archive.active.isSpectating }
    private var mayAdvanceCPU:Bool { cpuTurn && !atTitle && !menu && reel == nil && scenePhase == .active && (!spectating || !spectatorPaused) }
    private var busy:Bool { playback.busy || !ready || turns.finished }
    private var moves:[Int] { busy || casting ? [] : board.moves(turn) }
    private var slides:[Slide] { busy || casting ? [] : turns.slides(on:board) }
    private var blocked:Slide? {
        guard !busy, turns.streak == 1, let s = turns.last else {return nil}
        return Slide(edge:s.edge ^ 1,line:s.line)
    }
    private var hint:String {
        if spectating && spectatorPaused && !playback.busy { return "観戦一時停止中" }
        if playback.busy {
            if !playback.label.isEmpty { return playback.feedback }
            return cpuTurn ? "CPU 思考中" : "手番交代"
        }
        if casting {
            if let cell = archive.active.pendingLanding, let token = linkOrigin?.items[cell], token.isNext {
                return token.rawValue + "を発動！\n" + token.selectionPrompt
            }
            let target = board.nextSkill(for:turn)
            let masked = target == .secret && !archive.collection.contains(target) && !archive.nextCollection.contains(target)
            return (masked ? "NEXT" : target.rawValue) + "を発動！\n光る自分の石を1つ選択"
        }
        if !note.isEmpty { return note }
        if spectating { return "CPU同士の対局を観戦中" }
        if !board.allowsShift { return "相手の石を挟めるマスをタップ" }
        if let advice = turns.guidance(on:board) { return advice }
        if level == .local && archive.active.moves.isEmpty {
            return turn == 1 ? "黒が先手です" : "白が先手です"
        }
        if moves.contains(where:{ board.isLink($0) }) {
            if board.directNext && !board.oldLinks { return "金枠のNに置くと、発動する石を選べます" }
            if !board.nextSkill(for:turn).isPayload { return "右下が虹駒・NEXTのときは連携なし" }
            if !board.oldLinks { return "盤上のNEXTに置いて、光る石を選択" }
            return "稲妻マークに置くと、自分の石でNEXT発動"
        }
        if turns.streak == 2 { return "石を置くと、また2回ズラせます" }
        let wild = board.stones.filter { $0 == Board.wild }.count
        if wild > 0 { return "虹駒は得点外。通常の石が0枚で負け" }
        if !board.items.isEmpty { return "置けないスキルはタップ、置けるものは長押し" }
        return assisted ? "光るマスに置くか、矢印でズラす" : "タップで置く・スワイプでズラす"
    }
    private var screenKey:String {
        if !ready { return "loading" }
        if !atTitle { return "match" }
        if let titleDestination { return "title-" + titleDestination.rawValue }
        if choosingSpectator { return "spectator-setup" }
        if choosingCPU { return "cpu-setup" }
        if choosingLocal { return "local-setup" }
        return choosingMode ? "mode-choice" : "home"
    }
    private var titleArtworkVisible:Bool { atTitle && titleDestination == nil }
    // Persistent backdrop is outside the clipped page viewport. Never
    // reveal the safe-area bars or a blank frame between adjacent pages.
    private var screenBackdrop:some View {
        GeometryReader { geo in
            ZStack {
                Paper()
                if !atTitle {
                    BattleBackdrop(id:tableAppearance.background)
                        .id(tableAppearance.background).transition(.opacity)
                }
                Image("ZInk").resizable().scaledToFill()
                    .frame(width:geo.size.width,height:geo.size.height)
                    .clipped().opacity(titleArtworkVisible ? 1:0)
            }.frame(width:geo.size.width,height:geo.size.height)
        }.ignoresSafeArea().allowsHitTesting(false)
            .animation(reduced ? nil : .easeInOut(duration:0.30),value:titleArtworkVisible)
            .animation(reduced ? nil : .easeInOut(duration:0.25),value:tableAppearance.background)
    }
    private var pageTransition:AnyTransition {
        if reduced { return .opacity }
        // Both the outgoing page and its replacement read the same current
        // navigation direction, rather than retaining the direction they had
        // when they were first inserted.
        return .asymmetric(
            insertion:.modifier(active:MenuPageSlide(direction:pageDirection,entering:true,fraction:1),
                                identity:MenuPageSlide(direction:pageDirection,entering:true,fraction:0)),
            removal:.modifier(active:MenuPageSlide(direction:pageDirection,entering:false,fraction:1),
                              identity:MenuPageSlide(direction:pageDirection,entering:false,fraction:0)))
    }
    var body:some View {
        ZStack {
            Group {
                if !ready { Color.clear }
                else if atTitle {
                    if let titleDestination { titlePage(titleDestination) }
                    else { titleScreen }
                } else { table }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
                .id(screenKey).transition(pageTransition)
        }
        .frame(maxWidth:.infinity,maxHeight:.infinity)
        .clipped()
        .animation(reduced ? nil : .timingCurve(0.27,0.08,0.24,1,duration:MenuMotion.page),value:screenKey)
        .allowsHitTesting(!pageAnimating)
        .task(id:screenKey) {
            pageAnimating = !reduced
            if !reduced { do { try await Task.sleep(for:.seconds(MenuMotion.page)) } catch { return } }
            pageAnimating = false
        }
        .foregroundStyle(ivory)
        .background { screenBackdrop }
        .preferredColorScheme(.dark)
        .sheet(isPresented:$menu,onDismiss:{
            if let pendingReel { reel = pendingReel; self.pendingReel = nil }
            else { startCPUIfNeeded() }
        }) { options }
        .sheet(item:$reel,onDismiss:{startCPUIfNeeded()}) { value in
            FeatureView(moments:value.moments,tutorial:value.tutorial,tutorialExit:"タイトルへ",spotlight:value.spotlight)
        }
        .sheet(item:$localCustomizationSide) { side in
            NavigationStack {
                MissionCustomization(localSide:side).leadingExit("閉じる") { localCustomizationSide = nil }
            }.tint(neon)
        }
        .accessibilityHidden(!notice.isEmpty && !menu && titleDestination != .settings)
        .overlay {
            if !notice.isEmpty && !menu && titleDestination != .settings {
                PrintedDialog(title:"対局データ",message:notice,primary:"OK",effects:menuEffects,confirm:{ notice = "" })
            }
        }
        .onChange(of:scenePhase) { _,phase in if phase == .active { startCPUIfNeeded() } }
        .onChange(of:spectatorPaused) { _,paused in if !paused { startCPUIfNeeded() } }
        .task {
            guard !ready else {return}
            #if ZURASHI_ADS && os(iOS)
            AdManager.shared.start()
            #endif
            if !storage.isEmpty {
                if let saved = Archive.restore(storage) {
                    archive = saved
                } else {
                    recovery = storage
                    if let previous = Archive.restore(backup) {
                        archive = previous
                        notice = "最新の保存を読み込めず、前回の保存から復元しました。"
                    } else {
                        notice = "保存を読み込めませんでした。元のデータを別に保管し、新しい対局を開始します。"
                    }
                }
            }
            let needsMigration = archive.discovered == nil || archive.needsSkillMigration || archive.recent.count > Archive.replayLimit
            archive.prepare()
            _ = syncSkillUnlocks()
            if !archive.cpuLevels.contains(difficulty) { difficulty = .normal }
            if needsMigration && notice.isEmpty && !storage.isEmpty { save() }
            loadActiveMatch()
            // A pre-update save may now end immediately with only a wild item left.
            if turns.finished && !board.hasBothColors && board.stones.contains(Board.wild)
                && archive.recent.first?.seed != archive.active.seed {
                archive.complete(board, best: best, at:nil)
                save()
            }
            loadPendingLanding()
            // A cold launch always opens the title. The saved board, pending NEXT
            // selection and side to move are restored only when Continue is pressed.
            ready = true
        }
    }
    private func loadActiveMatch() {
        let history = archive.active.timeline()
        best = archive.active.personalBest(in:history)
        turns = history.last?.after ?? archive.active.initialTurn
        playback.board = history.last?.frames.last?.after ?? archive.active.initialBoard
    }
    private func loadPendingLanding() {
        if let cell = archive.active.pendingLanding,
           let landed = board.linkedLanding(cell,player:turn)?.last?.after {
            linkOrigin = board
            playback.board = landed
        }
    }
    private var canResume: Bool { !turns.finished && (!archive.active.moves.isEmpty || archive.active.pendingLanding != nil || cpuTurn) }

    private func openTitle(_ destination:TitleDestination) {
        movingBack = false
        titleDestination = destination
    }
    private func closeTitleDestination() {
        movingBack = true
        menuEffects.menuSwipe()
        titleDestination = nil
    }
    @ViewBuilder private func titlePage(_ destination:TitleDestination) -> some View {
        switch destination {
        case .settings: options
        case .rules:
            NavigationStack {
                RuleGuideView(classicUnlocked:archive.classicUnlocked,close:closeTitleDestination)
                    .leadingExit(action:closeTitleDestination)
            }.tint(neon)
        case .missions:
            NavigationStack {
                MissionScreen().leadingExit(action:closeTitleDestination)
            }.tint(neon)
        case .arcade:
            NavigationStack {
                MiniArcadeView().leadingExit(action:closeTitleDestination)
            }.tint(neon)
        case .charms:
            NavigationStack {
                CharmScreen().leadingExit(action:closeTitleDestination)
            }.tint(neon)
        case .skills:
            NavigationStack {
                ItemBook(known:archive.collection,linked:archive.nextCollection,mastered:archive.mastery,nextMastered:archive.nextMastery)
                    .leadingExit(action:closeTitleDestination)
            }.tint(neon)
        }
    }
    private var titleScreen: some View {
        GeometryReader { geo in
            let setup = choosingCPU || choosingLocal || choosingSpectator
            let scale = menuScale(geo.size)
            let topSpace:CGFloat = setup ? 8 : max(12,min(145,(geo.size.height - (canResume && !choosingMode ? 525 : 412)*scale)*0.36))
            ScrollView {
                VStack(spacing:14) {
                    if setup {
                        Wordmark().frame(maxWidth:250*scale)
                    } else {
                        Wordmark().frame(maxWidth:370*scale).padding(.bottom,21)
                    }
                    if !choosingMode && canResume {
                        PrintedFlipButton(groupBusy:$flippingMenu,face:neon,lightFace:true,height:62*scale,selected:true,effects:menuEffects,navigates:true,action:resumeMatch) {
                            VStack(spacing:2) {
                                HStack(spacing:6) {
                                    MenuEmblem(name:"play.circle.fill").frame(width:27*scale,height:27*scale)
                                    Text(GameText.text("つづきから")).font(.lubri(22*scale))
                                }
                                Text(GameText.text("\(archive.active.modeLabel)  \(archive.active.sizeLabel)  \(archive.active.moves.count)手"))
                                    .font(.lubri(15*scale)).lineLimit(1)
                            }
                        }.frame(maxWidth:360*scale).accessibilityLabel(GameText.text("つづきから"))
                    }
                    if !choosingMode {
                        VStack(spacing:6) {
                            modeButton(scale,"", "スタート", icon:"play.fill", color:vermilion) {
                                if canResume { refreshMatch() }
                                movingBack = false
                                classic = false
                                selectedSize = 6
                                choosingMode = true
                            }
                            .disabled(playback.busy)
                            .accessibilityHint(GameText.text(canResume ? "進行中の対局は終了します" : "モードを選択します"))
                            if canResume {
                                Text(GameText.text("進行中の対局は終了します"))
                                    .font(.lubri(17*scale)).foregroundStyle(ivory)
                            }
                        }.frame(maxWidth:360*scale)
                        VStack(spacing:9) {
                            HStack(spacing:9) {
                                modeButton(scale,"", "遊び方", icon:"graduationcap.fill", color:ivory,compact:true) { openTitle(.rules) }
                                modeButton(scale,"", "ミッション", icon:"flag.checkered", color:ivory,compact:true) { openTitle(.missions) }
                            }
                            HStack(spacing:9) {
                                modeButton(scale,"", "ミニゲーム", icon:"gamecontroller.fill", color:ivory,compact:true) { openTitle(.arcade) }
                                modeButton(scale,"", "スキル一覧", icon:"square.grid.2x2.fill", color:ivory,compact:true) { openTitle(.skills) }
                            }
                            modeButton(scale,"", "設定", icon:"gearshape.fill", color:ivory,compact:true) { openTitle(.settings) }
                                .frame(maxWidth:175*scale)
                        }.frame(maxWidth:360*scale)
                        Text(GameText.text("タップ / 左右スワイプ")).font(.lubri(15*scale)).foregroundStyle(ivory.opacity(0.76))
                    } else if choosingCPU || choosingLocal || choosingSpectator {
                        matchSetup(scale)
                    } else {
                        modeButton(scale,"1P", "CPU対戦", icon:"person.fill", color:vermilion) {
                            choosingCPU = true
                        }
                        modeButton(scale,"2P", "ふたり対戦", icon:"person.2.fill", color:ivory) {
                            localWhiteFirst = false
                            choosingLocal = true
                        }
                        modeButton(scale,"", "観戦", icon:"person.2.fill", color:ivory) {
                            if !archive.cpuLevels.contains(spectatorBlack) { spectatorBlack = .normal }
                            if !archive.cpuLevels.contains(spectatorWhite) { spectatorWhite = .normal }
                            choosingSpectator = true
                        }

                    }
                    if choosingMode {
                        Divider().overlay(ivory.opacity(0.35))
                        setupOption("遊び方・ミッション・戦績",selected:false,symbol:"gearshape.fill",navigates:true) { openTitle(.settings) }
                    }
                }.font(.lubri(18*scale)).buttonStyle(.plain).lineLimit(1).minimumScaleFactor(0.7)
                    .frame(maxWidth:390*scale).padding(.horizontal,16)
                    .padding(.top,topSpace).padding(.bottom,18)
                    .frame(maxWidth:.infinity,minHeight:geo.size.height,alignment:.top)
            }.scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge:.top,spacing:0) {
                if choosingMode {
                    Button {
                        movingBack = true
                        if setup { choosingCPU = false; choosingLocal = false; choosingSpectator = false }
                        else { choosingMode = false }
                    } label: {
                        Label(GameText.text("戻る"),systemImage:"chevron.left")
                            .font(.lubri(18*scale)).padding(.horizontal,16).frame(minHeight:46)
                            .background(cocoa,in:Capsule())
                    }.buttonStyle(.plain).foregroundStyle(ivory).disabled(flippingMenu)
                        .accessibilityLabel(GameText.text(setup ? "モード選択に戻る" : "タイトルに戻る"))
                        .padding(.leading,16).frame(maxWidth:.infinity,alignment:.leading)
                }
            }
        }
        .disabled(!ready)
    }
    private func modeButton(_ scale:CGFloat, _ mode:String, _ name:String, icon:String, color:Color,
                            compact:Bool = false,action:@escaping () -> Void) -> some View {
        PrintedFlipButton(groupBusy:$flippingMenu,face:color,lightFace:true,height:(compact ? 51:58)*scale,
                          compact:compact,effects:menuEffects,navigates:true,action:{ movingBack=false; action() }) {
            HStack(spacing:compact ? 7:12) {
                MenuEmblem(name:icon).frame(width:(compact ? 28:34)*scale,height:(compact ? 28:34)*scale)
                if !mode.isEmpty { Text(GameText.text(mode)).font(.lubri(26*scale)) }
                Text(GameText.text(name)).font(.lubri((compact ? 19:25)*scale)).lineLimit(1).minimumScaleFactor(0.7)
                if !compact { Spacer(minLength:4); MenuEmblem(name:"chevron.right").frame(width:15,height:15) }
            }.frame(maxWidth:.infinity)
        }.frame(maxWidth:360*scale).accessibilityLabel(Text(GameText.text(mode.isEmpty ? name : mode + " " + name)))
    }
    private func setupOption(_ title:String,selected:Bool,locked:Bool = false,
                             symbol:String? = nil,navigates:Bool = false,action:@escaping () -> Void) -> some View {
        PrintedFlipButton(groupBusy:$flippingMenu,face:selected ? neon : cocoa,lightFace:selected,
                          height:44,compact:true,selected:selected,effects:menuEffects,navigates:navigates,selectsImmediately:!navigates,action:action) {
            HStack(spacing:4) {
                if locked { MenuEmblem(name:"lock.fill").frame(width:17,height:17) }
                else if let symbol { MenuEmblem(name:symbol).frame(width:20,height:20) }
                Text(GameText.text(title)).font(.lubri(15)).lineLimit(1).minimumScaleFactor(0.65)
            }.frame(maxWidth:.infinity)
        }.disabled(locked).accessibilityLabel(Text(GameText.text(title)))
            .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var boardOptions: some View {
        VStack(alignment:.leading,spacing:7) {
            HStack {
                Text(GameText.text("盤面"))
                Spacer()
                if archive.maxSize < 8 {
                    Text(GameText.text("CPU戦で6×6に勝つと8×8解放"))
                        .font(.lubri(14)).foregroundStyle(neon)
                }
            }
            HStack(spacing:6) {
                ForEach([6,8],id:\.self) { size in
                    setupOption("\(size)×\(size)",selected:!classic && selectedSize == size,locked:size > archive.maxSize) {
                        classic = false
                        selectedSize = size
                    }
                }
            }
            if archive.classicUnlocked {
                PrintedFlipButton(groupBusy:$flippingMenu,
                                  face:Color(red:0.035,green:0.40,blue:0.27),lightFace:false,
                                  height:44,compact:true,selected:classic,effects:menuEffects,selectsImmediately:true,
                                  action:{ selectedSize = 8; classic = true }) {
                    HStack(spacing:5) {
                        MenuEmblem(name:"circle.lefthalf.filled").frame(width:24,height:24)
                        Text(GameText.text("シークレット・クラシック")).font(.lubri(16))
                    }
                }.accessibilityAddTraits(classic ? .isSelected : [])
            }
            if classic {
                Text(GameText.text("クラシックのルール")).padding(.top,8)
                HStack(spacing:6) {
                    setupOption("ズラしあり",selected:classicShift) { classicShift = true }
                    setupOption("ズラしなし",selected:!classicShift) { classicShift = false }
                }
                Text(GameText.text(classicShift ? "8×8・スキルなし・列の移動あり" : "8×8・スキルなし・石を置くだけ"))
                    .font(.lubri(16)).foregroundStyle(neon)
            }
            Text(GameText.text("アシスト")).padding(.top,8)
            HStack(spacing:6) {
                setupOption("アシストあり",selected:guides,symbol:"arrow.up.and.down.and.arrow.left.and.arrow.right") { guides = true }
                setupOption("アシストなし",selected:!guides,symbol:"hand.draw.fill") { guides = false }
            }
        }
    }

    private func matchSetup(_ scale:CGFloat) -> some View {
        VStack(spacing:12) {
            VStack(alignment:.leading,spacing:15) {
                if !choosingSpectator {
                VStack(alignment:.leading,spacing:7) {
                    Text(GameText.text(choosingLocal ? "先手の色" : "あなたの色"))
                    HStack(spacing:6) {
                        ForEach([false,true],id:\.self) { white in
                            let choice = choosingLocal ? $localWhiteFirst : $humanWhite
                            let name = choosingLocal ? (white ? "白から" : "黒から") : (white ? "白・後手" : "黒・先手")
                            PrintedFlipButton(groupBusy:$flippingMenu,face:choice.wrappedValue == white ? neon:cocoa,
                                              lightFace:choice.wrappedValue == white,height:44,compact:true,
                                              selected:choice.wrappedValue == white,effects:menuEffects,selectsImmediately:true,action:{ choice.wrappedValue = white }) {
                                HStack(spacing:5) {
                                    piece(white ? -1 : 1).resizable().scaledToFit().frame(width:28,height:28)
                                    Text(GameText.text(name)).font(.lubri(15)).lineLimit(1).minimumScaleFactor(0.7)
                                }.frame(maxWidth:.infinity)
                            }.accessibilityLabel(Text(GameText.text(name))).accessibilityAddTraits(choice.wrappedValue == white ? .isSelected : [])
                        }
                    }
                }
                }
                if choosingSpectator {
                    spectatorSetup
                }
                if choosingCPU {
                    VStack(alignment:.leading,spacing:7) {
                        Text(GameText.text("CPUの強さ"))
                        HStack(spacing:6) {
                            ForEach(archive.cpuLevels,id:\.self) { choice in
                                setupOption(choice.rawValue,selected:choice == difficulty) { difficulty = choice }
                            }
                        }
                    }
                }
                if choosingLocal {
                    localSetup
                }
                boardOptions
                if choosingCPU && !classic {
                    setupOption("チャーム  \(missionProgress.equippedCharms.count)/3",selected:false,
                                symbol:"paintpalette.fill",navigates:true) { openTitle(.charms) }
                }
            }.padding(16).background(ink.opacity(0.91),in:RoundedRectangle(cornerRadius:22))
                .overlay { RoundedRectangle(cornerRadius:22).stroke(ivory.opacity(0.22)) }
                .animation(guideFade(reduced),value:selectedSize)
            modeButton(scale,"", "スタート", icon:"play.fill", color:vermilion) {
                guard [6,8].contains(selectedSize), selectedSize <= archive.maxSize, !classic || archive.classicUnlocked else { return }
                if choosingSpectator { reset(.local,size:selectedSize,classic:classic,classicShift:classicShift,spectator:SpectatorMatch(black:spectatorBlack,white:spectatorWhite)) }
                else if choosingLocal { reset(.local,whiteFirst:localWhiteFirst,size:selectedSize,classic:classic,classicShift:classicShift,layout:localLayout) }
                else { reset(difficulty,asWhite:humanWhite,size:selectedSize,classic:classic,classicShift:classicShift) }
            }

        }
    }
    private var spectatorSetup: some View {
        VStack(alignment:.leading,spacing:10) {
            ForEach(LocalPlayer.allCases) { side in
                let selection = side == .black ? $spectatorBlack:$spectatorWhite
                HStack(spacing:6) {
                    MissionPiece(player:side.color,appearance:appearance).frame(width:32,height:27)
                    Text(GameText.text(side.title + "CPUの強さ"))
                }
                HStack(spacing:5) {
                    ForEach(archive.cpuLevels,id:\.self) { choice in
                        setupOption(choice.rawValue,selected:selection.wrappedValue == choice) { selection.wrappedValue = choice }
                            .accessibilityLabel(GameText.text(side.title + "CPU " + choice.rawValue))
                    }
                }
            }
            Text(GameText.text("観戦した対局は戦績・図鑑・習得に加算されません。"))
                .font(.caption).foregroundStyle(ivory.opacity(0.8))
        }
    }
    private var localSetup: some View {
        VStack(alignment:.leading,spacing:7) {
            Text(GameText.text("対戦スタイル"))
            HStack(spacing:6) {
                ForEach(LocalLayout.allCases,id:\.self) { style in
                    setupOption(style.title,selected:localLayout == style) { localLayout = style }
                }
            }
            HStack(spacing:6) {
                ForEach(LocalPlayer.allCases) { side in
                    let look = missionProgress.appearance(for:side)
                    Button { localCustomizationSide = side } label: {
                        VStack(spacing:4) {
                            HStack(spacing:4) {
                                MissionPiece(player:side.color,appearance:look).frame(width:36,height:30)
                                Text(GameText.text(side.title + "のカスタム")).font(.lubri(14))
                            }
                         }.frame(maxWidth:.infinity,minHeight:70)
                            .background(cocoa,in:RoundedRectangle(cornerRadius:12))
                    }.buttonStyle(.plain)
                }
            }
            Text(GameText.text("それぞれ外見を選べます。出現率は標準です。"))
                .font(.caption).foregroundStyle(ivory.opacity(0.8))
        }
    }
    private func resumeMatch() {
        guard canResume, !playback.busy else { return }
        movingBack = false
        atTitle = false
        startCPUIfNeeded()
    }
    private func startCPUIfNeeded() {
        if mayAdvanceCPU && !playback.busy {
            playback.busy = true
            Task { @MainActor in await respond() }
        }
    }
    private func returnToTitle() {
        movingBack = true
        titleDestination = nil
        playback.explain(nil)
        choosingCPU = false
        choosingLocal = false
        choosingSpectator = false
        spectatorPaused = false
        choosingMode = false
        menu = false
        atTitle = true
    }
    private func refreshMatch() {
        guard canResume, !playback.busy else { return }
        linkOrigin = nil
        archive.active = Record(.normal)
        playback.board = archive.active.initialBoard
        turns = TurnState()
        note = ""
        best = 0
        save()
        returnToTitle()
    }
    // Restart the same match configuration without recording an unfinished game.
    private func restartMatch() {
        guard !playback.busy, !turns.finished else { return }
        let previous = archive.active
        reset(previous.level,whiteFirst:previous.startsWhite,asWhite:previous.playsWhite,
              size:previous.boardSize == 7 ? 8 : previous.boardSize,
              classic:previous.classic,classicShift:previous.classicShift,layout:previous.localLayout,spectator:previous.spectator)
    }
    private var table: some View {
        GeometryReader { geo in
            let w = min(geo.size.width*0.98,(geo.size.height-52)*0.54,680)
            ZStack {
                if level == .local && !turns.finished {
                    // Tint only the paper. Keep the board and score contrast unchanged.
                    (turn == 1 ? Color.black.opacity(0.24) : ivory.opacity(0.105))
                        .ignoresSafeArea()
                        .animation(reduced ? nil : .easeInOut(duration:0.36),value:turn)
                        .allowsHitTesting(false)
                }
                Group {
                    if level == .local && !spectating && archive.active.localLayout == .faceToFace {
                        faceToFaceGame(min(geo.size.width*0.98,max(150,geo.size.height-224),680))
                    } else {
                        game(w,height:geo.size.height)
                    }
                }.allowsHitTesting(!turns.finished).accessibilityHidden(turns.finished)
                if turns.finished {
                    Color.black.opacity(0.72).ignoresSafeArea()
                    ScrollView {
                        FinishPanel(unlockMessage:archive.unlockMessage,known:archive.collection,linked:archive.nextCollection,record:archive.active,board:board,best:best,
                                cosmeticRewards:earnedCosmetics,replay:{ show(archive.active,highlight:$0) },
                                again:rematch,menu:{menu = true})
                            .frame(maxWidth:415).padding(12)
                            .frame(maxWidth:.infinity,minHeight:geo.size.height)
                    }.scrollBounceBehavior(.basedOnSize)
                }
            }.frame(maxWidth:.infinity,maxHeight:.infinity)
        }
    }
    private func faceToFaceGame(_ w:CGFloat) -> some View {
        VStack(spacing:4) {
            faceToFacePanel(-1,w).rotationEffect(.degrees(180))
            Stage(playback:playback,moves:moves,slides:slides,blocked:casting ? nil : blocked,
                  guides:assisted && !casting,expanded:!assisted,castCells:castTargets,
                  appearance:tableAppearance,localStyle:archive.active.localStyle,play:play)
                .frame(width:w,height:w)
            faceToFacePanel(1,w)
        }.frame(maxWidth:.infinity,maxHeight:.infinity)
    }
    private func faceToFacePanel(_ player:Int,_ w:CGFloat) -> some View {
        let active = turn == player
        return HStack(spacing:8) {
            score(player,w)
            VStack(spacing:3) {
                Text(GameText.text(active ? (busy ? "処理中" : "あなたの手番") : "相手の手番"))
                    .font(.lubri(14)).foregroundStyle(active ? neon : ivory.opacity(0.65))
                Text(GameText.text(active ? (playback.tip?.detail ?? hint) : board.allowsShift ? "ズラし残り \(max(0,TurnState.limit-turns.streak))回" : "クラシック"))
                    .font(.caption2).lineLimit(2).minimumScaleFactor(0.75)
                    .multilineTextAlignment(.center)
                HStack(spacing:8) {
                    Button { playback.effects.pop(); guides.toggle() } label: {
                        Image(systemName:assisted ? "eye.fill" : "eye.slash")
                            .frame(minWidth:44,minHeight:44)
                    }.accessibilityLabel(GameText.text("アシスト"))
                    undoButton(size:26)
                    Button { menu = true } label: {
                        MenuEmblem(name:"gearshape.fill").frame(width:26,height:26).frame(minWidth:44,minHeight:44)
                    }.accessibilityLabel(GameText.text("設定")).disabled(busy)
                }.buttonStyle(.plain)
            }.frame(maxWidth:.infinity)
            if !board.classic { nextBox(w*0.65) }
        }.frame(width:w,height:100)
    }
    func game(_ w:CGFloat,height:CGFloat) -> some View {
        // Reserve the actual fixed heights first. Keep half of the surplus above
        // the heading and center the status/NEXT row in the remaining lower gap.
        let headerHeight = max(44,w*0.57/4.55)
        let fixedHeight = headerHeight + w*0.229 + w + w*0.24 + 48
        let freeSpace = max(0,height-fixedHeight)
        return VStack(spacing:0) {
            Color.clear.frame(height:freeSpace*0.5).accessibilityHidden(true)
            Wordmark(activeGlitch:!menu && reel == nil && !turns.finished)
                .frame(width:w*0.57).frame(width:w,height:headerHeight)
                .overlay(alignment:.trailing) {
                    Button { menu = true } label: {
                        MenuEmblem(name:"gearshape.fill").frame(width:29,height:29).frame(width:44,height:44)
                    }.disabled(busy && !spectating).accessibilityLabel(GameText.text("設定"))
                }
                .overlay(alignment:.leading) {
                    if board.size >= 6 {
                        Button { playback.effects.pop(); guides.toggle() } label: {
                            VStack(spacing:2) {
                                Image(systemName:assisted ? "eye.fill" : "eye.slash").font(.title3)
                                    .contentTransition(.symbolEffect(.replace))
                                Text(GameText.text("アシスト")).font(.lubri(w*0.029))
                            }.frame(minWidth:50,minHeight:44).foregroundStyle(assisted ? appearance.accentColor:ivory)
                        }.accessibilityLabel(GameText.text("アシスト")).accessibilityValue(GameText.text(assisted ? "アシストあり" : "アシストなし"))
                    }
                }
            HStack(spacing:w*0.036) {
                score(1,w)
                if !board.allowsShift {
                    Text(GameText.text("クラシック")).font(.lubri(w*0.04)).foregroundStyle(ivory)
                        .frame(width:w*0.18)
                } else {
                    VStack(spacing:5) {
                        Text(GameText.text("ズラし 残り\(TurnState.limit - turns.streak)回"))
                            .font(.lubri(w*0.031)).lineLimit(1).minimumScaleFactor(0.8)
                            .contentTransition(.opacity)
                            .animation(guideFade(reduced),value:turns.streak)
                        HStack(spacing:4) {
                            ForEach(0..<2,id:\.self) { i in
                                Capsule().fill(i < 2-turns.streak ? appearance.accentColor : Color(white:0.25))
                                    .frame(width:w*0.075,height:6)
                                    .animation(guideFade(reduced),value:turns.streak)
                            }
                        }
                        Text(GameText.text(turns.streak == TurnState.limit ? "置くと2回に回復" : "両者共通")).lineLimit(1).minimumScaleFactor(0.75).font(.lubri(w*0.027)).foregroundStyle(ivory.opacity(0.8))
                    }.accessibilityElement(children:.ignore).accessibilityLabel(GameText.text("両者共通の連続ズラし残り\(2-turns.streak)回"))
                }
                score(-1,w)
            }.padding(.vertical,w*0.042)
            Stage(playback:playback,moves:moves,slides:slides,blocked:casting ? nil : blocked,guides:assisted && !casting,expanded:!assisted,castCells:spectating ? spectatorTargets : castTargets,appearance:tableAppearance,localStyle:archive.active.localStyle,play:play)
                .frame(width:w,height:w)
            Color.clear.frame(height:freeSpace*0.25).accessibilityHidden(true)
            HStack(spacing:w*0.03) {
                VStack(spacing:0) {
                Group {
                    if let accent = playback.accent {
                        Text(GameText.text(accent.headline)).font(.lubri(w*0.071)).italic()
                            .foregroundStyle(neon)
                            .shadow(color:vermilion.opacity(0.65),radius:5)
                            .transition(reduced ? .identity : .scale(scale:0.85).combined(with:.opacity))
                    } else if playback.chain > 0 {
                        Text(GameText.text("\(playback.chain) COMBO"))
                            .font(.lubri(w*0.078)).italic()
                            .foregroundStyle(playback.chain >= 3 ? Color.orange : appearance.accentColor)
                            .shadow(color:neon.opacity(0.6),radius:CGFloat(min(8,playback.chain*2)))
                            .id(playback.chain)
                            .transition(reduced ? .identity : .scale(scale:0.52).combined(with:.opacity))
                    } else {
                        HStack(spacing:10) {
                            Rectangle().frame(width:w*0.10,height:1).opacity(0.4)
                            Text(GameText.text(turn == 1 ? "黒の手番" : "白の手番"))
                                .font(.lubri(w*0.035))
                                .contentTransition(.opacity)
                                .animation(guideFade(reduced),value:turn)
                            Rectangle().frame(width:w*0.10,height:1).opacity(0.4)
                        }.foregroundStyle(vermilion)
                    }
                }.frame(height:w*0.115).animation(guideFade(reduced),value:playback.accent != nil).animation(reduced ? nil : .spring(duration:0.28,bounce:0.4),value:playback.chain)
                Text(GameText.text(hint)).foregroundStyle(ivory).font(.lubri(w*0.039))
                    .lineLimit(2).multilineTextAlignment(.center).minimumScaleFactor(0.73)
                    .frame(width:w*0.64,height:w*0.107)
                    .contentTransition(.opacity)
                    .animation(guideFade(reduced),value:turn)
                }.itemHelp(playback.tip,masked:playback.nextMasked) { playback.explain(nil) }
                if !board.classic { nextBox(w) }
            }.frame(width:w*0.94,height:w*0.24)
            Color.clear.frame(height:freeSpace*0.25).accessibilityHidden(true)
            HStack {
                if spectating {
                    Button {
                        spectatorPaused.toggle()
                    } label: {
                        Label(GameText.text(spectatorPaused ? "再開" : "一時停止"),systemImage:spectatorPaused ? "play.fill":"pause.fill")
                    }.accessibilityLabel(GameText.text(spectatorPaused ? "観戦を再開" : "観戦を一時停止"))
                    Spacer(minLength:4)
                    Button { spectatorSpeed = spectatorSpeed == 1 ? 2:1 } label: {
                        Text(GameText.text(spectatorSpeed == 1 ? "1×":"2×")).monospacedDigit().foregroundStyle(neon)
                    }.accessibilityLabel(GameText.text("観戦速度")).accessibilityValue(GameText.text(spectatorSpeed == 1 ? "標準":"2倍"))
                } else {
                    Text(GameText.text(archive.active.modeLabel)).lineLimit(1).minimumScaleFactor(0.65)
                }
                Spacer()
                if !spectating {
                    undoButton(size:29)
                }
            }.font(.lubri(16,relativeTo:.subheadline)).disabled(busy && !spectating).padding(.horizontal,16).frame(width:w*0.94,height:48)
                .overlay(alignment:.top){ Rectangle().fill(ivory.opacity(0.2)).frame(height:1) }
        }
    }
    private func undoButton(size:CGFloat) -> some View {
        Button(action:undoMove) {
            MenuEmblem(name:"undo.move").frame(width:size,height:size)
                .shadow(color:.black.opacity(0.72),radius:1.5,y:1)
                .frame(width:44,height:44).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityLabel(GameText.text("1手戻る"))
            .disabled(!canUndoMove).opacity(canUndoMove ? 1 : 0.28)
    }
    private var canUndoMove:Bool {
        !spectating && !busy && !turns.finished && !cpuTurn &&
            (archive.active.pendingLanding != nil || archive.active.moves.count > (archive.active.playsWhite ? 1:0))
    }
    private func undoMove() {
        guard canUndoMove,archive.undoActive() else { return }
        let history = archive.active.timeline()
        linkOrigin = nil
        animatingNext = nil
        playback.explain(nil)
        playback.frame = nil
        playback.board = history.last?.frames.last?.after ?? archive.active.initialBoard
        turns = history.last?.after ?? archive.active.initialTurn
        best = archive.active.personalBest(in:history)
        note = ""
        playback.effects.pop()
        save()
    }
    private func nextBox(_ w:CGFloat) -> some View {
        let skill = playback.autoDeal ?? animatingNext ?? board.nextSkill(for:turn)
        let hidden = skill.baseItem == .secret && (animatingNext != nil || !(skill.isNext ? archive.nextCollection : archive.collection).contains(.secret))
        let usingPreview = casting && (!board.directNext || board.oldLinks)
        let prompt = usingPreview ? "発動先を選択" : playback.showingNext ? "閉じる" : "タップで説明"
        return Button {
            if playback.showingNext { playback.explain(nil) }
            else { playback.explain(nil,next:skill,masked:hidden) }
        } label: {
            VStack(spacing:w*0.008) {
                Text(GameText.text("NEXT")).tracking(1.6).font(.lubri(w*0.033))
                if hidden {
                    Text(GameText.text("？")).font(.lubri(w*0.105)).frame(height:w*0.155)
                } else {
                    if let drop = skill.dropColor {
                        MissionPiece(player:drop,appearance:archive.active.localStyle?.appearance(for:drop) ?? appearance)
                            .frame(width:w*0.155,height:w*0.155)
                    } else {
                        skill.badge(appearance:tableAppearance).frame(width:w*0.155,height:w*0.155)
                    }
                }
            }.lineLimit(1).minimumScaleFactor(0.68)
                .foregroundStyle(usingPreview ? ink : ivory)
                .frame(width:w*0.255,height:w*0.235)
                .background(usingPreview ? neon : cocoa,in:RoundedRectangle(cornerRadius:14))
                .overlay { RoundedRectangle(cornerRadius:14).stroke(usingPreview ? neon : ivory.opacity(0.35),lineWidth:usingPreview ? 2 : 1) }
        }.buttonStyle(.plain).disabled(busy)
            .accessibilityIdentifier("nextHelp")
            .accessibilityHint(GameText.text("説明を左に表示。もう一度タップで閉じる"))
            .accessibilityLabel(Text(GameText.text("NEXT " + (hidden ? "未出現" : skill.rawValue) + " " + prompt)))
            .animation(guideFade(reduced),value:usingPreview)
    }
    func score(_ p:Int,_ w:CGFloat)->some View {
        let active = turn == p
        let count = board.count(p)
        return HStack(spacing:w*0.02) {
            MissionPiece(player:p,appearance:archive.active.localStyle?.appearance(for:p) ?? appearance).frame(width:w*0.109)
            VStack(alignment:.leading,spacing:0) {
                Text(GameText.text(spectating ? "CPU・" + archive.active.cpuDifficulty(for:p).rawValue : level == .local ? (p == 1 ? "BLACK" : "WHITE") : (archive.active.isCPU(p) ? "CPU" : "あなた"))).tracking(0.8)
                    .font(.lubri(w*0.032)).lineLimit(1).minimumScaleFactor(0.72)
                Text(GameText.text("\(count)")).font(.lubri(w*0.073)).monospacedDigit()
            }
        }.foregroundStyle(active ? ink : ivory)
            .frame(width:w*0.31,height:w*0.145)
            .background(active ? ivory:cocoa,in:RoundedRectangle(cornerRadius:w*0.046))
            .overlay(alignment:.bottom) {
                TriangleMarker().fill(ivory).frame(width:w*0.047,height:w*0.021)
                    .offset(y:w*0.019).opacity(active ? 1 : 0)
            }
            .animation(guideFade(reduced),value:active)
            .accessibilityElement(children:.ignore)
            .accessibilityLabel(GameText.text((spectating ? "CPU・" + archive.active.cpuDifficulty(for:p).rawValue + "、" : level == .local ? "" : archive.active.isCPU(p) ? "CPU、" : "あなた、") + "\(p == 1 ? "黒":"白") \(count)枚\(active ? "、手番":"")"))
    }
    @ViewBuilder private var preferences: some View {
        #if ZURASHI_ADS && os(iOS)
        AdPreferences(ads:AdManager.shared)
        #endif
        Section {
            NavigationLink {
                LanguageSettings()
            } label: {
                HStack {
                    MenuEmblem(name:"globe").frame(width:26,height:26)
                    Text(GameText.text("言語"))
                    Spacer()
                    Text(GameText.text(language.nativeName)).foregroundStyle(neon)
                }
            }
        }
        Section(GameText.text("実績")) {
            NavigationLink(GameText.text("称号コレクション")) { Honors(stats:archive.stats) }
        }
        PieceSettings()
        Section {
            Toggle(GameText.text("起動アニメーション"),isOn:$openingEnabled)
            Toggle(GameText.text("BGM"),isOn:$musicEnabled)
            if musicEnabled { Slider(value:$musicVolume,in:0...1).accessibilityLabel(GameText.text("BGM音量")) }
            Toggle(GameText.text("効果音"),isOn:$sound)
            if sound { Slider(value:$fxVolume,in:0...1).accessibilityLabel(GameText.text("効果音量")) }
            Toggle(GameText.text("振動"),isOn:$haptic)
        }
    }
    #if DEBUG
    private var developerUnlocked: Bool { !developerArchive.isEmpty }
    private var developerSection: some View {
        Section {
            if developerUnlocked {
                Button("元の進行状況に戻す") { confirmDeveloperRestore = true }
                    .foregroundStyle(vermilion)
                    .accessibilityIdentifier("developerRestore")
                    .confirmationDialog("全開放する前の状態に戻しますか？",isPresented:$confirmDeveloperRestore,titleVisibility:.visible) {
                        Button("元に戻す",role:.destructive) { restoreDeveloperProgress() }
                        Button("キャンセル",role:.cancel) {}
                    } message: {
                        Text("全開放してからの対局・戦績・ミッションの記録は消えます。")
                    }
            } else {
                Button("全開放する") { unlockDeveloperProgress() }
                    .accessibilityIdentifier("developerUnlock")
            }
        } header: {
            Text("開発者モード")
        } footer: {
            Text(developerUnlocked ? "全開放中です。" : "スキル・ミッション・外見・チャーム・8×8・ウルトラ・クラシックを解放します。今の進行状況は保管され、あとで戻せます。")
        }
    }
    private func unlockDeveloperProgress() {
        guard !playback.busy, !developerUnlocked,
              let savedArchive = try? JSONEncoder().encode(archive),
              let savedMission = try? JSONEncoder().encode(missionProgress) else { return }
        var progress = missionProgress
        progress.unlockEverything()
        guard let openedMission = try? JSONEncoder().encode(progress) else { return }
        developerMission = savedMission
        developerArchive = savedArchive
        archive.unlockEverything()
        missionData = openedMission
        if save() { notice = "全開放しました。" }
    }
    private func restoreDeveloperProgress() {
        guard atTitle, !playback.busy, developerUnlocked else { return }
        guard let saved = Archive.restore(developerArchive) else {
            notice = "保管した進行状況を読み込めませんでした。"
            return
        }
        linkOrigin = nil
        archive = saved
        missionData = developerMission
        loadActiveMatch()
        loadPendingLanding()
        if !archive.cpuLevels.contains(difficulty) { difficulty = .normal }
        if selectedSize > archive.maxSize { selectedSize = 6 }
        if !archive.classicUnlocked { classic = false }
        guard save() else { return }
        developerArchive = Data()
        developerMission = Data()
        notice = "元の進行状況に戻しました。"
    }
    #endif
    var options: some View {
        NavigationStack {
            List {
                if !atTitle {
                    Button(action:returnToTitle) {
                        HStack(spacing:9) {
                            MenuEmblem(name:"house.fill").frame(width:26,height:26)
                            Text(GameText.text("タイトルに戻る"))
                        }
                    }.disabled(playback.busy)
                    if !turns.finished {
                        Button { confirmRefresh = true } label: {
                            HStack(spacing:9) {
                                MenuEmblem(name:"arrow.clockwise").frame(width:26,height:26)
                                Text(GameText.text("最初から")).foregroundStyle(vermilion)
                            }
                        }.disabled(playback.busy)
                    }
                }
                Section {
                    NavigationLink {
                        ItemBook(known:archive.collection,linked:archive.nextCollection,mastered:archive.mastery,nextMastered:archive.nextMastery)
                    } label: {
                        HStack {
                            HStack(spacing:7) {
                                MenuEmblem(name:"square.grid.2x2.fill").frame(width:26,height:26)
                                Text(GameText.text("スキル一覧"))
                            }
                            Spacer()
                        }
                    }
                    NavigationLink { rules } label: {
                        HStack(spacing:7) {
                            MenuEmblem(name:"graduationcap.fill").frame(width:26,height:26)
                            Text(GameText.text("遊び方"))
                        }
                    }
                }
                MissionLinks(showMission:atTitle,localMatch:!atTitle && level == .local && !spectating,showCharms:atTitle || (!spectating && level != .local))
                preferences
                Section(GameText.text("戦績")) {
                    HStack(spacing:5) {
                        Text(GameText.text("1P")).font(.lubri(15)).foregroundStyle(ivory)
                        ForEach(archive.cpuLevels,id:\.self) { l in
                            let row = archive.stats[l.rawValue] ?? Stats()
                            VStack(spacing:3) {
                                Text(GameText.text(l.rawValue)).font(.lubri(13)).lineLimit(1)
                                Text(GameText.text(row.played == 0 ? "—" : String(format:"%.0f%%",100 * Double(row.wins)/Double(row.played))))
                                    .font(.lubri(14)).monospacedDigit().foregroundStyle(neon).lineLimit(1)
                                Text(GameText.text("\(row.played)局")).font(.caption2).foregroundStyle(ivory.opacity(0.75))
                            }.frame(maxWidth:.infinity)
                                .accessibilityElement(children:.ignore)
                                .accessibilityLabel(GameText.text("\(l.rawValue)、" + row.rateLabel + "、\(row.played)局、\(row.wins)勝、\(row.losses)敗、\(row.draws)分、最高\(row.best)連鎖"))
                        }
                    }.padding(.vertical,3)

                }
                Section(GameText.text("リプレイ")) {
                    if archive.recent.isEmpty { Text(GameText.text("対局が終わるとここに記録されます")).foregroundStyle(.secondary) }
                    ForEach(archive.recent.indices,id:\.self) { i in
                        let r = archive.recent[i]
                        ReplayRow(known:archive.collection,linked:archive.nextCollection,record:r, showGame:{ show(r) })
                    }
                }
                #if DEBUG
                if atTitle { developerSection }
                #endif
            }.font(.lubri(18)).scrollContentBackground(.hidden).background { Paper() }.navigationTitle(GameText.text("設定")).leadingExit("戻る") { if atTitle && titleDestination == .settings { closeTitleDestination() } else { menu = false } }
        }.tint(neon)
            .allowsHitTesting(!confirmRefresh && notice.isEmpty)
            .accessibilityHidden(confirmRefresh || !notice.isEmpty)
            .overlay {
                if confirmRefresh {
                    PrintedDialog(title:"この対局を最初からやり直しますか？",
                         message:"同じモード・盤面・先手で新しい対局を始めます。戦績・図鑑・設定は残ります。",
                         symbol:"arrow.clockwise",primary:"最初から始める",cancel:"キャンセル",
                         destructive:true,effects:menuEffects,
                         confirm:{ confirmRefresh = false; restartMatch() },
                         dismiss:{ confirmRefresh = false })
                } else if !notice.isEmpty {
                    PrintedDialog(title:"対局データ",message:notice,primary:"OK",effects:menuEffects,confirm:{ notice = "" })
                }
            }
            .onDisappear { confirmRefresh = false }
    }
    var rules:some View {
        RuleGuideView(classicUnlocked:archive.classicUnlocked)
    }
    func show(_ r:Record,highlight:Bool = false,last:Bool = false) {
        let history = r.timeline()
        guard let final = history.last else {return}
        let peak = highlight && !last ? r.peakIndex(in:history) : nil
        let value = Reel(moments:last ? [final] : history,spotlight:peak)
        if menu {
            pendingReel = value
            menu = false
        } else { reel = value }
    }
    private func rematch() {
        guard turns.finished, !menu, reel == nil else { return }
        let previous = archive.active
        #if ZURASHI_ADS && os(iOS)
        if previous.level != .local {
            AdManager.shared.rematch(seed:previous.seed) {
                guard turns.finished, archive.active.seed == previous.seed else { return }
                reset(previous.level,asWhite:previous.playsWhite,size:previous.boardSize == 7 ? 8 : previous.boardSize,classic:previous.classic,classicShift:previous.classicShift)
            }
            return
        }
        #endif
        reset(previous.level,whiteFirst:previous.rematchStartsWhite,asWhite:previous.playsWhite,size:previous.boardSize == 7 ? 8 : previous.boardSize,classic:previous.classic,classicShift:previous.classicShift,layout:previous.localLayout,spectator:previous.spectator)
    }
    @discardableResult func save() -> Bool {
        guard let data = try? JSONEncoder().encode(archive) else {
            notice = "この手を保存できませんでした。"
            return false
        }
        if !storage.isEmpty, storage != recovery { backup = storage }
        storage = data
        return true
    }
    func reset(_ l:Level, whiteFirst:Bool = false, asWhite:Bool = false, size:Int, classic:Bool, classicShift:Bool = false, layout:LocalLayout = .sideBySide, spectator:SpectatorMatch? = nil) {
        playback.explain(nil)
        menu = false
        linkOrigin = nil
        movingBack = false
        titleDestination = nil
        atTitle = false
        if l != .local { difficulty = l }
        spectatorPaused = false
        spectatorTargets = []
        earnedCosmetics = []
        let localStyle = l == .local && spectator == nil ? LocalMatchStyle(layout:layout,black:missionProgress.appearance(for:.black),white:missionProgress.appearance(for:.white)) : nil
        archive.active = Record(l,whiteFirst:whiteFirst,humanWhite:asWhite,size:size,classic:classic,classicShift:classicShift,skillOdds:missionProgress.charmOdds,localStyle:localStyle,spectator:spectator)
        playback.board = archive.active.initialBoard
        turns = archive.active.initialTurn
        best = 0
        note = ""
        save()
        startCPUIfNeeded()
    }
    func play(_ action:Action) {
        guard !atTitle && !busy && !cpuTurn && !menu && reel == nil else { return }
        let move: Action
        if let cell = archive.active.pendingLanding {
            guard case .cast(let target) = action, let origin = linkOrigin,
                  turns.accepts(.link(cell,target),on:origin) else { return }
            move = .link(cell,target)
        } else {
            guard turns.accepts(action,on:board) else { return }
            if case .land(let cell) = action, let landing = board.linkedLanding(cell,player:turn) {
                note = ""
                linkOrigin = board
                archive.active.pendingLanding = cell
                save()
                playback.busy = true
                Task { @MainActor in
                    await playback.animate(landing,reduced:reduced,sound:sound,haptic:haptic)
                    playback.busy = false
                }
                return
            }
            move = action
        }
        playback.busy = true
        Task { @MainActor in
            await apply(move)
            await respond()
        }
    }
    func respond() async {
        playback.busy = true
        while mayAdvanceCPU {
            let delay = spectating && spectatorSpeed == 2 ? 210:420
            do { try await Task.sleep(for:.milliseconds(delay)) } catch { break }
            guard mayAdvanceCPU,
                  let choice = turns.computer(on:board,level:archive.active.cpuDifficulty(for:turn),useSkills:true) else { break }
            await apply(choice)
        }
        playback.busy = false
    }
    @discardableResult private func syncSkillUnlocks() -> [MissionReward] {
        var next = missionProgress
        let gained = next.recordSkillProgress(appeared:archive.collection.count+archive.nextCollection.count,
                                              mastered:archive.mastery.count+archive.nextMastery.count)
        if next != missionProgress,let encoded = try? JSONEncoder().encode(next) { missionData = encoded }
        return gained
    }
    func apply(_ action:Action) async {
        note = ""
        guard let moment = turns.preview(action,on:linkOrigin ?? board), let end = moment.frames.last?.after else {return}
        let frames = moment.frames
        let remaining = linkOrigin == nil ? frames : Array(frames.drop { frame in
            if case .cast = frame.action { return false }
            return true
        })
        archive.active.pendingLanding = nil
        linkOrigin = nil
        animatingNext = board.nextSkill(for:moment.player)
        if spectating || !archive.active.isCPU(moment.player) { best = max(best,moment.combo) }
        _ = archive.recordMove(action,frames:frames,player:moment.player)
        let unlockedCosmetics = syncSkillUnlocks()
        earnedCosmetics += unlockedCosmetics
        let mastered = (archive.active.masteries ?? []).filter { $0.turn == archive.active.moves.count }
        // Persist the accepted move before playback, but show its result only on landing.
        var nextTurn = turns
        let skipped = nextTurn.finish(action,on:end)
        if nextTurn.finished { archive.complete(end,best:best) }
        let saved = save()
        #if ZURASHI_ADS && os(iOS)
        if nextTurn.finished && !spectating {
            let total = Level.allCases.filter { $0 != .local }.reduce(0) { count, mode in
                let stats = archive.stats[mode.rawValue] ?? Stats()
                return count + stats.played
            }
            AdManager.shared.result(seed:archive.active.seed,cpuGames:total,local:level == .local,saved:saved)
        }
        #endif
        let previousTriggers = frames.prefix(frames.count - remaining.count).filter {
            if case .trigger = $0.action { return true }
            return false
        }.count
        if spectating,let selection = moment.guideNextSelection {
            await playback.animate(selection.landing,reduced:reduced,sound:sound,haptic:haptic,speed:{ spectatorSpeed })
            spectatorTargets = selection.candidates
            try? await Task.sleep(for:.milliseconds(spectatorSpeed == 2 ? 250:500))
            spectatorTargets = [selection.selected]
            try? await Task.sleep(for:.milliseconds(spectatorSpeed == 2 ? 150:300))
            spectatorTargets = []
            await playback.animate(selection.activation,reduced:reduced,sound:sound,haptic:haptic,speed:{ spectatorSpeed },move:moment)
        } else {
            await playback.animate(remaining,reduced:reduced,sound:sound,haptic:haptic,speed:{ spectating ? spectatorSpeed:1 },priorTriggers:previousTriggers,move:moment)
        }
        playback.board = end
        animatingNext = nil
        turns = nextTurn
        if let skipped {
            note = (skipped == 1 ? "黒" : "白") + (!end.allowsShift ? "は置けないためパス" : "は置けず、ズラせないためパス")
            if let advice = turns.guidance(on:end) {
                note += "\n" + String(advice.prefix { $0 != "\n" })
            }
            if cpuTurn {
                playback.label = note
                try? await Task.sleep(for:.milliseconds(950))
                playback.label = ""
            }
        }
        if turns.finished && sound {
            let diff = archive.active.resultGap(end)
            playback.effects.result(level == .local ? abs(diff) : diff)
        }
        if !turns.finished, let unlocked = unlockedCosmetics.first {
            playback.label = "カスタム解放！ \(unlocked.name)" + (unlockedCosmetics.count > 1 ? "  ほか\(unlockedCosmetics.count-1)種" : "")
            try? await Task.sleep(for:.milliseconds(800))
            playback.label = ""
        } else if !turns.finished, let learned = mastered.first {
            playback.label = "習得済み  \(learned.title)" + (mastered.count > 1 ? "  ほか\(mastered.count-1)種" : "")
            try? await Task.sleep(for:.milliseconds(780))
            playback.label = ""
        }
    }
}

private struct MissionLinks: View {
    let showMission: Bool
    var localMatch = false
    var showCharms = true
    @AppStorage("mission.v1") private var data = Data()
    @AppStorage("challenge.v1") private var legacy = Data()
    private var progress: MissionProgress { .load(data,legacy:legacy) }
    var body: some View {
        Section {
            if showMission {
                NavigationLink {
                    MissionScreen()
                } label: {
                    HStack {
                        HStack(spacing:7) {
                            MenuEmblem(name:"flag.checkered").frame(width:26,height:26)
                            Text(GameText.text("ミッション"))
                        }
                        Spacer()
                        Text(GameText.text(progress.nextIndex.map { "#\($0+1)" } ?? "全クリア")).foregroundStyle(neon)
                    }
                }
            }
            if localMatch {
                ForEach(LocalPlayer.allCases) { side in
                    NavigationLink(GameText.text(side.title + "のカスタマイズ")) { MissionCustomization(localSide:side) }
                }
            } else {
                if showCharms {
                    NavigationLink { CharmScreen() } label: {
                        Label(GameText.text("チャーム"),systemImage:"sparkle")
                    }
                }
                NavigationLink { MissionCustomization() } label: {
                    HStack(spacing:7) {
                        MenuEmblem(name:"paintpalette.fill").frame(width:26,height:26)
                        Text(GameText.text("カスタマイズ"))
                    }
                }
            }
        }
    }
}

private struct MissionScreen: View {
    @AppStorage("mission.v1") private var data = Data()
    @AppStorage("challenge.v1") private var legacy = Data()
    private var progress: MissionProgress { .load(data,legacy:legacy) }
    private var nextReward: MissionUnlock? { MissionUnlock.catalog.first { !progress.isUnlocked($0) } }
    var body: some View {
        GeometryReader { geo in
            missionList(menuScale(geo.size))
        }.navigationTitle(GameText.text("ミッション")).navigationBarTitleDisplayMode(.inline)
    }
    private func missionList(_ scale:CGFloat) -> some View {
        List {
            Section {
                VStack(alignment:.leading,spacing:10) {
                    Text(GameText.text("ミッション・ロード")).font(.lubri(23*scale)).foregroundStyle(neon)
                    Text(GameText.text("\(progress.count) / \(MissionCatalog.count) クリア")).monospacedDigit()
                        .font(.lubri(20*scale))
                    ProgressView(value:Double(progress.count),total:Double(MissionCatalog.count)).tint(neon)
                    if let nextReward {
                        Label(GameText.text("#\(nextReward.required)でプレゼント"),systemImage:"gift.fill")
                            .font(.lubri(16*scale)).foregroundStyle(neon)
                    }
                }.padding(.vertical,8)
                if let index = progress.nextIndex {
                    NavigationLink {
                        PuzzleScreen(mission:index)
                    } label: {
                        Label(GameText.text("ミッション #\(index+1) に挑戦"),systemImage:"play.circle.fill")
                            .font(.lubri(20*scale)).foregroundStyle(neon)
                    }
                }
            }
            Section(GameText.text("ミッション一覧")) {
                ForEach(0..<min(MissionCatalog.count,progress.count+8),id:\.self) { index in
                    if progress.canPlay(index) {
                        NavigationLink { PuzzleScreen(mission:index) } label: { missionRow(index,scale) }
                    } else {
                        missionRow(index,scale).foregroundStyle(ivory.opacity(0.55)).accessibilityHint(GameText.text("前のミッションをクリアすると解放"))
                    }
                }
            }
        }.font(.lubri(19*scale)).scrollContentBackground(.hidden).background { Paper() }
            .foregroundStyle(ivory).environment(\.defaultMinListRowHeight,50*scale)
    }
    private func missionRow(_ index:Int,_ scale:CGFloat) -> some View {
        HStack {
            Group {
                if progress.canPlay(index) { Image(systemName:progress.isCleared(index) ? "checkmark.circle.fill" : "play.circle") }
                else { MenuEmblem(name:"lock.fill").frame(width:18,height:18) }
            }.foregroundStyle(progress.canPlay(index) ? neon : ivory.opacity(0.45))
            Text(GameText.text("ミッション #\(index+1)")).font(.lubri(18*scale))
            Spacer()
            let rewards = MissionUnlock.catalog.filter { $0.required == index+1 }
            if !rewards.isEmpty {
                Image(systemName:"gift")
                    .font(.lubri(21*scale)).foregroundStyle(progress.isCleared(index) ? neon : ivory.opacity(0.75))
                    .accessibilityLabel(GameText.text("プレゼントあり"))
            }
        }
    }
}

private struct MissionCustomization: View {
    var localSide:LocalPlayer? = nil
    @AppStorage("mission.v1") private var data = Data()
    @AppStorage("challenge.v1") private var legacy = Data()
    private var progress: MissionProgress { .load(data,legacy:legacy) }
    private var selectedAppearance:MissionAppearance { progress.appearance(for:localSide) }
    private var previewBoard: Board {
        var board = Board(seed:1)
        if let index = board.stones.indices.first(where:{ board.stones[$0] == 0 && board.items[$0] == nil }) {
            board.stones[index] = Board.wild
        }
        return board
    }
    var body: some View {
        GeometryReader { geo in
            VStack(spacing:8) {
                pinnedPreview(side:min(236,max(120,geo.size.height*0.36),geo.size.width-32))
                    .padding(.horizontal,16)
                    .padding(.top,6)
                List {
                    Section {
                        Text(GameText.text("ミッションクリア、または通常対局でスキルの出現・習得を増やすと外見が解放されます。"))
                            .font(.caption).foregroundStyle(ivory.opacity(0.85))
                    }
                    ForEach(MissionCategory.allCases,id:\.self) { category in
                        Section(GameText.text(category.title)) {
                            ScrollView(.horizontal,showsIndicators:false) {
                                HStack(spacing:8) {
                                    ForEach(MissionReward.displayCatalog(category)) { reward in
                                        rewardButton(reward)
                                    }
                                }.padding(.vertical,4)
                            }
                        }
                    }
                }.scrollContentBackground(.hidden)
                    .accessibilityIdentifier("customizationOptions")
            }
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle(GameText.text(localSide.map { $0.title + "のカスタマイズ" } ?? "カスタマイズ")).navigationBarTitleDisplayMode(.inline)
    }
    private func pinnedPreview(side:CGFloat) -> some View {
        let board = previewBoard
        let state = TurnState()
        return VStack(spacing:3) {
            HStack {
                Text(GameText.text("対局プレビュー")).font(.lubri(17)).foregroundStyle(neon)
                Spacer()
                Text(GameText.text("選択と同時に反映")).font(.caption2).foregroundStyle(ivory.opacity(0.75))
            }
            Arena(board:board,frame:nil,progress:1,moves:board.moves(1),slides:state.slides(on:board),
                  appearance:selectedAppearance,play:{_ in})
                .frame(width:side,height:side)
                .allowsHitTesting(false).accessibilityHidden(true)
        }.padding(10).frame(maxWidth:.infinity)
            .background {
                BattleBackdrop(id:selectedAppearance.background)
                    .clipShape(RoundedRectangle(cornerRadius:15))
            }
            .overlay { RoundedRectangle(cornerRadius:15).stroke(ivory.opacity(0.24)) }
            .accessibilityIdentifier("customizationPreview")
    }
    private func rewardButton(_ reward:MissionReward) -> some View {
        let unlocked = progress.isUnlocked(reward)
        let selected = selectedAppearance.value(reward.category) == reward.id
        let hidden = reward.isSecret && !unlocked
        var preview = selectedAppearance
        preview.apply(reward)
        return Button {
            var next = progress
            guard next.select(reward,for:localSide), let encoded = try? JSONEncoder().encode(next) else { return }
            data = encoded
        } label: {
            VStack(spacing:6) {
                if hidden {
                    ZStack {
                        Capsule().strokeBorder(neon.opacity(0.65),style:StrokeStyle(lineWidth:1.5,dash:[4,3]))
                        Text(GameText.text("？")).font(.lubri(24)).foregroundStyle(neon)
                    }.frame(width:60,height:42).accessibilityHidden(true)
                    Text(GameText.text("シークレット")).font(.lubri(13)).foregroundStyle(neon).lineLimit(1)
                } else {
                    MissionRewardPreview(reward:reward,appearance:preview)
                        .frame(width:reward.category == .background ? 56:60,height:reward.category == .background ? 76:42)
                    Text(GameText.text(reward.name)).font(.lubri(15)).foregroundStyle(reward.isSecret ? neon : ivory).lineLimit(1)
                }
                if selected { Label(GameText.text("使用中"),systemImage:"checkmark.circle.fill").foregroundStyle(neon) }
                else if unlocked { Text(GameText.text("解放済み")).foregroundStyle(neon) }
                else {
                    HStack(spacing:3) { MenuEmblem(name:"lock.fill").frame(width:13,height:13); Text(GameText.text("#\(reward.required)")) }
                    if let skill = reward.skillRequirement {
                        Text(GameText.text("または " + skill.label)).font(.system(size:10)).foregroundStyle(neon.opacity(0.85)).lineLimit(1)
                    }
                }
            }.font(.caption).frame(width:112,height:reward.category == .background ? 148:112)
                .background(selected ? neon.opacity(0.13) : ink,in:RoundedRectangle(cornerRadius:12))
                .overlay(RoundedRectangle(cornerRadius:12).stroke(selected ? neon : reward.isSecret ? neon.opacity(0.63) : ivory.opacity(0.25)))
                .opacity(unlocked ? 1 : 0.55)
        }.buttonStyle(.plain).disabled(!unlocked)
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct MissionRewardPreview: View {
    let reward: MissionReward
    let appearance: MissionAppearance
    var body: some View {
        switch reward.category {
        case .color:
            Circle().fill(appearance.accentColor).frame(width:35,height:35)
        case .piece, .faceColor, .facePattern:
            HStack(spacing:2) {
                MissionPiece(player:1,appearance:appearance)
                MissionPiece(player:-1,appearance:appearance)
            }
        case .board:
            RoundedRectangle(cornerRadius:6).fill(appearance.cellColor())
                .overlay(RoundedRectangle(cornerRadius:6).stroke(ivory.opacity(0.6)))
                .frame(width:48,height:42)
        case .arrow:
            Canvas { c,size in
                var g = c
                g.translateBy(x:size.width/2,y:size.height/2)
                g.scaleBy(x:0.53,y:0.53)
                MissionArt.drawArrow(g,edge:0,appearance:appearance,hot:false)
            }
        case .rainbow:
            Item.rainbow.badge(appearance:appearance).frame(width:43,height:43)
        case .background:
            BattleBackdrop(id:reward.id).clipShape(RoundedRectangle(cornerRadius:6))
                .overlay { RoundedRectangle(cornerRadius:6).stroke(ivory.opacity(0.35)) }
        }
    }
}

struct CharmScreen:View {
    @AppStorage("mission.v1") private var data = Data()
    @AppStorage("challenge.v1") private var legacy = Data()
    private var progress:MissionProgress { .load(data,legacy:legacy) }
    private var equipped:[CharmReward] { progress.equippedCharms }
    private func toggle(_ charm:CharmReward) {
        var next = progress
        guard next.toggleCharm(charm),let encoded = try? JSONEncoder().encode(next) else { return }
        data = encoded
    }
    var body:some View {
        VStack(spacing:8) {
            slots.padding(.horizontal,14).padding(.top,6)
            ScrollView {
                VStack(alignment:.leading,spacing:15) {
                    Text(GameText.text("チャーム")).font(.lubri(20)).foregroundStyle(neon)
                    grid(CharmReward.catalog.filter { !$0.isSecret })
                    Text(GameText.text("シークレット")).font(.lubri(20)).foregroundStyle(neon)
                    grid(CharmReward.catalog.filter(\.isSecret))
                }.padding(14)
            }.scrollIndicators(.hidden)
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle(GameText.text("チャーム")).navigationBarTitleDisplayMode(.inline)
    }
    private var slots:some View {
        VStack(spacing:6) {
            Text(GameText.text("装備中")).font(.lubri(18))
                .frame(maxWidth:.infinity,alignment:.leading)
            HStack(spacing:7) {
                ForEach(0..<3,id:\.self) { i in
                    if equipped.indices.contains(i) {
                        let charm = equipped[i]
                        Button { toggle(charm) } label: {
                            VStack(spacing:2) {
                                CharmBadge(charm:charm).frame(width:46,height:46)
                                Text(GameText.text(charm.name)).font(.lubri(14)).lineLimit(1).minimumScaleFactor(0.7)
                                Text(GameText.text("タップで外す")).font(.system(size:9)).foregroundStyle(neon)
                            }.frame(maxWidth:.infinity,minHeight:76)
                                .background(cocoa,in:RoundedRectangle(cornerRadius:10))
                                .overlay { RoundedRectangle(cornerRadius:10).stroke(neon,lineWidth:1.4) }
                        }.buttonStyle(.plain).accessibilityLabel(GameText.text(charm.name + "を外す"))
                    } else {
                        VStack(spacing:4) {
                            Text(GameText.text("＋")).font(.lubri(25)).foregroundStyle(ivory.opacity(0.48))
                            Text(GameText.text("空き枠")).font(.caption2).foregroundStyle(ivory.opacity(0.55))
                        }.frame(maxWidth:.infinity,minHeight:76)
                            .background(ink,in:RoundedRectangle(cornerRadius:10))
                            .overlay { RoundedRectangle(cornerRadius:10).strokeBorder(ivory.opacity(0.24),style:StrokeStyle(lineWidth:1,dash:[4,4])) }
                    }
                }
            }
            Text(GameText.text("次の1P対局で自分のズラしに反映されます。")).font(.caption2).foregroundStyle(ivory.opacity(0.75))
        }.padding(10).background(ink,in:RoundedRectangle(cornerRadius:15))
            .overlay { RoundedRectangle(cornerRadius:15).stroke(neon.opacity(0.35)) }
    }
    private func grid(_ charms:[CharmReward]) -> some View {
        LazyVGrid(columns:[GridItem(.adaptive(minimum:96),spacing:8)],spacing:8) {
            ForEach(charms) { charm in
                let unlocked = progress.isUnlocked(charm)
                let selected = equipped.contains(charm)
                let hidden = charm.isSecret && !unlocked
                Button { toggle(charm) } label: {
                    VStack(spacing:4) {
                        if hidden {
                            Text(GameText.text("？")).font(.lubri(24)).foregroundStyle(neon).frame(width:60,height:60)
                        } else { CharmBadge(charm:charm).frame(width:60,height:60) }
                        Text(GameText.text(charm.displayName(unlocked:unlocked))).font(.lubri(14)).lineLimit(1).minimumScaleFactor(0.64)
                        Text(GameText.text(hidden ? "？" : charm.effectLabel))
                            .font(.system(size:10,weight:.bold)).foregroundStyle(neon).lineLimit(1).minimumScaleFactor(0.7)
                        Text(GameText.text(selected ? "装備中" : unlocked ? (equipped.count == 3 ? "枠が満杯" : "装備する") : "#\(charm.required)"))
                            .font(.caption2).foregroundStyle(selected ? neon : ivory.opacity(0.75))
                    }.frame(maxWidth:.infinity,minHeight:123)
                        .background(selected ? cocoa : ink,in:RoundedRectangle(cornerRadius:12))
                        .overlay { RoundedRectangle(cornerRadius:12).stroke(selected ? neon : charm.isSecret ? neon.opacity(0.58):ivory.opacity(0.25),lineWidth:selected ? 1.5:1) }
                        .opacity(unlocked ? 1:0.6)
                }.buttonStyle(.plain).disabled(!unlocked || (!selected && equipped.count >= 3))
                    .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }
}

struct PuzzleScreen: View {
    @State private var index: Int
    @AppStorage("mission.v1") private var data = Data()
    @AppStorage("challenge.v1") private var legacy = Data()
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
    @State private var rewards = [MissionUnlock]()
    let practice: Bool

    init(mission:Int, practice:Bool = false) {
        self.practice = practice
        _index = State(initialValue:mission)
    }
    private var progress: MissionProgress { .load(data,legacy:legacy) }
    private var title: String { practice ? "自力で逆転" : "ミッション #\(index+1)" }
    private var shareResult: String {
        let score = "黒 \(playback.board.count(1)) 対 白 \(playback.board.count(-1))"
        return "ズラーシ｜\(title)\n\(score) で逆転！ \(attempts)回目・" + (hinted ? "ヒントあり" : "ヒントなし") + "\nあなたは1手で解ける？ #ズラーシ"
    }
    private var available: Bool { pending == nil && won == nil && puzzle != nil }
    private var message: String {
        if let won {
            return won ? "逆転成功！  \(attempts)回目でクリア" : "黒が白を上回れば成功。もう一度！"
        }
        if pending != nil { return playback.label }
        if practice && !hinted { return "黒の番。どの列をズラせば逆転できる？" }
        return hinted ? puzzle?.hint ?? "" : "黒で1手。白より多くしよう"
    }
    var body: some View {
        GeometryReader { geo in
            let scale = menuScale(geo.size)
            let width = min(geo.size.width, max(220, geo.size.height - 280), 580)
            ScrollView {
                VStack(spacing:10) {
                    if puzzle == nil {
                        Text(GameText.text("前のミッションをクリアしてください")).font(.lubri(18))
                    } else {
                        scoreRow(scale)
                        puzzleBoard(width)
                        Text(GameText.text(message)).font(.lubri(19*scale)).foregroundStyle(won == false ? ivory : neon)
                            .lineLimit(2).minimumScaleFactor(0.7).frame(width:width*0.94).frame(minHeight:44).itemHelp(playback.tip) { playback.explain(nil) }
                        rewardPanel
                        controls.font(.lubri(19*scale)).controlSize(.large)
                        Text(GameText.text("通常対局の戦績・図鑑には影響しません")).font(.lubri(14*scale)).foregroundStyle(.secondary)
                    }
                }.frame(maxWidth:.infinity,minHeight:geo.size.height)
            }
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle(GameText.text(title)).navigationBarTitleDisplayMode(.inline)
            .onAppear { if puzzle == nil { loadPuzzle() } }
            .task(id:pending) {
                guard let action = pending, let puzzle else { return }
                var end = puzzle.board
                let frames = end.resolve(action,player:1,canSpawn:false)
                await playback.animate(frames,reduced:reduced,sound:sound,haptic:haptic)
                guard !Task.isCancelled else { return }
                attempts += 1
                playback.board = end
                let success = end.count(1) > end.count(-1)
                if sound { playback.effects.result(success ? 1 : -1) }
                if success && !practice {
                    var next = progress
                    let before = Set(MissionUnlock.catalog.filter { next.isUnlocked($0) }.map(\.id))
                    _ = next.recordClear(index)
                    rewards = MissionUnlock.catalog.filter { next.isUnlocked($0) && !before.contains($0.id) }
                    if let encoded = try? JSONEncoder().encode(next) { data = encoded }
                }
                won = success
                pending = nil
            }
    }
    private func scoreRow(_ scale:CGFloat) -> some View {
        HStack {
            Text(GameText.text("黒  \(playback.board.count(1))    VS    \(playback.board.count(-1))  白"))
                .font(.lubri(26*scale)).monospacedDigit()
            Button { playback.effects.pop(); guides.toggle() } label: {
                Image(systemName:guides ? "eye.fill" : "eye.slash").frame(width:44,height:44)
            }.accessibilityLabel(GameText.text("操作ガイド"))
        }
    }
    private func puzzleBoard(_ width:CGFloat) -> some View {
        Stage(playback:playback,
              moves:available && !practice ? playback.board.moves(1) : [],
              slides:available ? TurnState().slides(on:playback.board) : [],
              guides:guides,expanded:!guides,appearance:progress.appearance) { action in
            if available { pending = action }
        }.frame(width:width,height:width)
    }
    @ViewBuilder private var rewardPanel: some View {
        if !rewards.isEmpty {
            VStack(spacing:5) {
                ForEach(rewards) { reward in
                    Label(GameText.text("解放！ \(reward.category)・\(reward.name)"),systemImage:"gift.fill")
                        .font(.lubri(16)).foregroundStyle(neon)
                }
            }.padding(10).background(neon.opacity(0.1),in:RoundedRectangle(cornerRadius:12))
        }
    }
    @ViewBuilder private var controls: some View {
        HStack {
            if won == nil {
                Button(GameText.text("ヒント")) { hinted = true }.disabled(hinted || !available)
            } else {
                Button(GameText.text("もう一度")) {
                    if let puzzle { playback.board = puzzle.board }
                    won = nil
                    rewards = []
                }
                if won == true && !practice {
                    ShareLink(item:shareResult) { Label(GameText.text("共有"),systemImage:"square.and.arrow.up") }
                    if progress.canPlay(index+1) {
                        Button(GameText.text("次のミッション")) { index += 1; loadPuzzle() }.buttonStyle(.borderedProminent)
                    }
                }
            }
        }.buttonStyle(.bordered).frame(minHeight:44)
    }
    private func loadPuzzle() {
        playback.explain(nil)
        puzzle = practice ? Comeback.shiftPractice : progress.canPlay(index) ? MissionCatalog.puzzle(index) : nil
        if let puzzle { playback.board = puzzle.board }
        attempts = 0
        hinted = false
        won = nil
        rewards = []
    }
}

// All coordinates are in a centered 420 x 560 design area. The canvas is full screen.
private struct ZMotion {
    static let cues = [0.08,0.33,0.64,1.43,2.12]
    let t: Double
    func phase(_ start: Double, _ length: Double) -> CGFloat {
        CGFloat(max(0,min(1,(t-start)/length)))
    }
    func ease(_ start: Double, _ length: Double) -> CGFloat {
        let x = phase(start,length)
        return x*x*(3-2*x)
    }
    var top: CGFloat { ease(0.08,0.23) }
    var slash: CGFloat { ease(0.33,0.29) }
    var base: CGFloat { ease(0.64,0.23) }
    var launch: CGFloat { phase(0.87,0.31) }
    var fall: CGFloat { phase(1.18,0.25) }
    var bounce: CGFloat { phase(1.43,0.23) }
    var scale: CGFloat { 0.42 + 0.58*ease(0.87,0.52) }
    var center: CGPoint {
        if t < 0.33 { return CGPoint(x:-125+240*top,y:-104) }
        if t < 0.64 { return CGPoint(x:115-230*slash,y:-104+208*slash) }
        if t < 0.87 { return CGPoint(x:-115+240*base,y:104) }
        if t < 1.18 {
            let left = 1-launch
            return CGPoint(x:125*left*left,y:-174+278*left*left)
        }
        let rebound = 4*bounce*(1-bounce)
        return CGPoint(x:0,y:-174*(1-fall*fall)-15*rebound)
    }
    var tilt: Double { -18 + 360*Double(ease(0.87,0.54)) }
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
                let unit = min(geo.size.width/420,geo.size.height/560,1.55)
                TimelineView(.animation) { tick in
                    let t = reduced ? 2.1 : max(0,tick.date.timeIntervalSince(start))
                    Canvas { context, size in
                        context.translateBy(x:size.width/2,y:size.height/2)
                        context.scaleBy(x:unit,y:unit)
                        emblem(&context,motion:ZMotion(t:t))
                    }
                    .frame(width:geo.size.width,height:geo.size.height)
                }
            }
        }
        .background { Image("ZInk").resizable().scaledToFill() }
        .background(ink).clipped().ignoresSafeArea().contentShape(Rectangle())
        .onTapGesture { finish() }
        .accessibilityElement(children:.ignore).accessibilityLabel(GameText.text("オープニングをスキップ"))
        .accessibilityAddTraits(.isButton).accessibilityAction { finish() }
        .task {
            start = Date()
            for (i, target) in ZMotion.cues.enumerated() {
                let wait = max(0,target - Date().timeIntervalSince(start))
                do { try await Task.sleep(for:.seconds(wait)) } catch { return }
                guard !Task.isCancelled else { return }
                if i == 4 { finish(); return }
                if sound && !reduced { effects.openingCue(i) }
            }
        }
    }

    private func emblem(_ g: inout GraphicsContext, motion m: ZMotion) {
        let red = Color(red:1,green:0.25,blue:0.06)
        func strip(_ x: CGFloat, _ y: CGFloat, _ end: CGFloat, _ bottom: CGFloat, _ width: CGFloat) -> Path {
            var p = Path()
            p.addLines([CGPoint(x:x+12,y:y-width),CGPoint(x:end+12,y:bottom-width),
                        CGPoint(x:end-12,y:bottom+width),CGPoint(x:x-12,y:y+width)])
            p.closeSubpath()
            return p
        }
        if m.top > 0 { g.fill(strip(-140,-104,-140+298*m.top,-104,24),with:.color(red)) }
        if m.slash > 0 {
            let x = 104-208*m.slash
            let y = -104+208*m.slash
            var diagonal = Path()
            diagonal.addLines([CGPoint(x:62,y:-104),CGPoint(x:146,y:-104),
                               CGPoint(x:x+42,y:y),CGPoint(x:x-42,y:y)])
            diagonal.closeSubpath()
            g.fill(diagonal,with:.color(red))
        }
        if m.base > 0 { g.fill(strip(-158,104,-158+298*m.base,104,24),with:.color(red)) }

        if m.t < 0.87 {
            for n in 1...4 {
                let p = ZMotion(t:m.t-Double(n)*0.017).center
                g.fill(Path(ellipseIn:CGRect(x:p.x-26,y:p.y-17,width:52,height:34)),
                       with:.color(neon.opacity(0.36/Double(n))))
            }
        } else {
            let radius = 29 + 47*m.fall
            let shadow = CGRect(x:-radius,y:34,width:2*radius,height:30)
            g.fill(Path(ellipseIn:shadow),with:.color(ink.opacity(0.22+0.58*Double(m.fall))))
        }
        if m.fall >= 1 {
            let pulse = m.phase(1.43,0.32)
            let r = 74+94*pulse
            g.stroke(Path(ellipseIn:CGRect(x:-r,y:22-r*0.44,width:2*r,height:r*0.88)),
                     with:.color(neon.opacity(Double(1-pulse))),lineWidth:5*(1-pulse))
            for i in 0..<3 {
                let y = CGFloat(i-1)*21
                let end = -79+CGFloat(1-i)*9
                g.fill(strip(end-(36+CGFloat(i)*9)*pulse,y,end,y,3),with:.color(red))
            }
        }

        // Build the disc from its face and sidewall, independent of the app icon bitmap.
        var disc = g
        disc.translateBy(x:m.center.x,y:m.center.y)
        disc.rotate(by:.degrees(m.tilt))
        let squash = sin(m.bounce * .pi*2)*(1-m.bounce)*0.13
        disc.scaleBy(x:m.scale*(1+squash),y:m.scale*(1-squash))
        let depth: CGFloat = 33
        let ry = 43 - 25*sin(m.launch * .pi)
        let face = CGRect(x:-80,y:-ry-depth/2,width:160,height:2*ry)
        let lower = Path(ellipseIn:face.offsetBy(dx:0,dy:depth))
        disc.fill(lower,with:.color(ink))
        disc.stroke(lower,with:.color(ink),lineWidth:6)
        disc.fill(Path(CGRect(x:-80,y:-depth/2,width:160,height:depth)),with:.color(red))
        disc.fill(lower,with:.color(red))
        for i in -12...12 {
            let x = CGFloat(i)*6
            let y = ry*sqrt(1-x*x/6400)
            for j in 0..<4 {
                let dot = CGRect(x:x-2,y:y-13+CGFloat(j)*7,width:4,height:4)
                disc.fill(Path(ellipseIn:dot),with:.color(ink))
            }
        }
        disc.fill(Path(ellipseIn:face),with:.color(ivory))
        disc.stroke(Path(ellipseIn:face),with:.color(red),lineWidth:5)
    }
}

private struct Honors: View {
    let stats: [String:Stats]
    @AppStorage("challenge.v1") private var data = Data()
    @AppStorage("mission.v1") private var missionData = Data()
    @AppStorage("honor.selected") private var selected = ""
    private var titles: [(name:String, goal:String, earned:Bool)] {
        let rows = Level.allCases.filter { $0 != .local }.compactMap { stats[$0.rawValue] }
        let wins = rows.reduce(0) { $0 + $1.wins }
        let progress = MissionProgress.load(missionData,legacy:data)
        let old = (try? JSONDecoder().decode(ChallengeProgress.self,from:data)) ?? ChallengeProgress()
        return [
            ("初陣","CPU戦で初勝利",wins > 0),
            ("十番勝負","CPU戦で10勝",wins >= 10),
            ("連鎖職人","CPU戦で自分が3連鎖",rows.contains { $0.best >= 3 }),
            ("読みの達人","強いCPUに勝利",(stats[Level.hard.rawValue]?.wins ?? 0) > 0),
            ("逆転の芽","ミッションを1問クリア",progress.count > 0 || old.cleared != 0),
            ("逆転王","ミッション#12クリア",progress.count >= Comeback.stages.count || old.cleared.nonzeroBitCount == Comeback.stages.count)
        ]
    }
    var body: some View {
        List {
            Section(GameText.text("獲得した称号を選ぶと対局結果に表示されます")) {
                ForEach(titles.indices,id: \.self) { i in
                    let row = titles[i]
                    Button {
                        selected = selected == row.name ? "" : row.name
                    } label: {
                        HStack {
                            if row.earned { Image(systemName:"medal.fill") } else { MenuEmblem(name:"lock.fill").frame(width:20,height:20) }
                            VStack(alignment:.leading) {
                                Text(GameText.text(row.name))
                                Text(GameText.text(row.goal)).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if selected == row.name { Image(systemName:"checkmark") }
                        }
                    }.disabled(!row.earned)
                }
            }
        }.navigationTitle(GameText.text("称号コレクション"))
    }
}

private struct PieceSettings: View {
    @AppStorage("fastFlips") private var fast = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var run = 0
    @State private var progress = 1.0

    var body: some View {
        Section(GameText.text("駒の設定")) {
            Text(GameText.text("反転速度"))
            Picker(GameText.text("反転速度"),selection:$fast) {
                Text(GameText.text("標準")).tag(false)
                Text(GameText.text("高速")).tag(true)
            }.pickerStyle(.segmented)
                .onChange(of:fast) { _,_ in run += 1 }
            Button { run += 1 } label: {
                HStack {
                    Label(GameText.text("反転を試す"),systemImage:"play.circle")
                    Spacer()
                    ForEach(0..<3,id:\.self) { index in
                        let timing = FlipTiming(3)
                        let u = timing.progress(progress,index:index)
                        let angle = timing.rotation(u)
                        piece(angle < 0.5 ? -1 : 1)
                            .resizable().scaledToFit().frame(width:32,height:32)
                            .scaleEffect(x:max(0.11,abs(cos(.pi*angle))),y:1)
                            .offset(y:-6*timing.height(u))
                    }
                }
            }
            .task(id:run) {
                guard run > 0, !reduced else { progress = 1; return }
                let duration = FlipTiming(3).seconds(fast:fast)
                let start = Date()
                repeat {
                    progress = min(1,max(0,-start.timeIntervalSinceNow/duration))
                    do { try await Task.sleep(for:.milliseconds(16)) } catch { return }
                } while progress < 1
            }

        }
    }
}

private struct ItemBook: View {
    let known: Set<Item>
    let linked: Set<Item>
    let mastered: Set<Item>
    let nextMastered: Set<Item>
    @State private var masteredOnly = false
    @State private var flipped = Set<Item>()
    @State private var discoveredOnly = false
    @Environment(\.accessibilityReduceMotion) private var reduced
    private var unlocked: Set<Item> { known.union(linked) }
    private var displayed: [Item] {
        Item.visibleCatalog(known:unlocked).filter { base in
            (!discoveredOnly || unlocked.contains(base)) && (!masteredOnly || mastered.contains(base) || nextMastered.contains(base))
        }
    }
    private var total: Int {
        Item.visibleCatalog(known:known).count + Item.visibleCatalog(known:linked).count
    }
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:14) {
                HStack {
                    Text(GameText.text("出現済みだけ表示")).font(.lubri(16,relativeTo:.subheadline))
                    Text(GameText.text("\(known.count + linked.count) / \(total)")).monospacedDigit().foregroundStyle(neon)
                    Spacer()
                    Toggle(GameText.text("出現済みだけ表示"),isOn:$discoveredOnly).labelsHidden()
                        .tint(vermilion).accessibilityIdentifier("discoveredOnly")
                        .onChange(of:discoveredOnly) { _,_ in flipped.removeAll() }
                }
                HStack {
                    Text(GameText.text("習得済み \(mastered.count + nextMastered.count)種")).foregroundStyle(skillGold)
                    Spacer()
                    Toggle(GameText.text("習得済みだけ表示"),isOn:$masteredOnly).tint(vermilion)
                        .accessibilityIdentifier("masteredOnly")
                        .onChange(of:masteredOnly) { _,_ in flipped.removeAll() }
                }.font(.subheadline)
                Label(GameText.text("カード右上で通常版とNEXT版を切り替え"),systemImage:"arrow.triangle.2.circlepath")
                    .font(.footnote).foregroundStyle(ivory.opacity(0.85))
                if displayed.isEmpty {
                    Text(GameText.text(masteredOnly ? "自分の手でスキルを発動すると、ここに並びます。" : "対局でスキルが出現すると、ここに並びます。")).font(.subheadline)
                }
                LazyVGrid(columns:[GridItem(.adaptive(minimum:100),spacing:10)],spacing:12) {
                    ForEach(displayed,id:\.self) { base in
                        tile(base)
                    }
                }
            }.padding(.horizontal,14).padding(.vertical)
        }.font(.system(.body,design:.rounded)).background { Paper() }.foregroundStyle(ivory).navigationTitle(GameText.text("スキル一覧"))
    }
    private func tile(_ base:Item) -> some View {
        let preferNext = masteredOnly ? (nextMastered.contains(base) && !mastered.contains(base)) : ((base == .secret || discoveredOnly) && linked.contains(base) && !known.contains(base))
        let next = flipped.contains(base) != preferNext
        let card = next ? base.nextVariant : base
        let found = (next ? linked : known).contains(base)
        let learned = (next ? nextMastered : mastered).contains(base)
        let accent = next ? skillGold : neon
        let otherFound = (next ? known : linked).contains(base)
        let otherMastered = (next ? mastered : nextMastered).contains(base)
        return VStack(spacing:0) {
            HStack(spacing:0) {
                Text(GameText.text(String(format:"No.%02d",card.number)))
                    .font(.system(.caption,design:.rounded,weight:.bold)).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.7).padding(.leading,9)
                Spacer(minLength:0)
                if base.isPayload && (base != .secret || otherFound) && (!masteredOnly || otherMastered) {
                    Button {
                        withAnimation(guideFade(reduced)) {
                            if !flipped.insert(base).inserted { flipped.remove(base) }
                        }
                    } label: {
                        Image(systemName:"arrow.triangle.2.circlepath")
                            .font(.system(size:15,weight:.bold))
                            .frame(width:30,height:30).background(accent.opacity(0.14),in:Circle())
                            .frame(width:44,height:44).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                        .accessibilityLabel(GameText.text(next ? "通常版に切り替え" : "NEXT版に切り替え"))
                        .accessibilityIdentifier("changeSkill\(base.number)")
                }
            }.frame(height:44).foregroundStyle(accent)
            Group {
                if found {
                    NavigationLink {
                        SkillBrowser(known:known,linked:linked,initial:card,mastered:mastered,nextMastered:nextMastered)
                    } label: {
                        VStack(spacing:6) {
                            card.badge.frame(width:64,height:64)
                            Text(GameText.text(card.rawValue)).font(.lubri(16,relativeTo:.subheadline)).bold()
                            Text(GameText.text(card.percent)).font(.lubri(13,relativeTo:.caption))
                                .monospacedDigit().foregroundStyle(accent)
                            Label(GameText.text(learned ? "習得済み" : "出現済み"),systemImage:learned ? "checkmark.seal.fill" : "eye")
                                .font(.caption2.bold()).foregroundStyle(learned ? skillGold : ivory.opacity(0.8))
                        }.padding(.horizontal,5).frame(maxWidth:.infinity).contentShape(Rectangle())
                    }.buttonStyle(.plain)
                } else {
                    VStack(spacing:6) {
                        MenuEmblem(name:"lock.fill").frame(width:28,height:28).frame(height:64)
                        Text(GameText.text(next ? "NEXT 未出現" : "未出現")).font(.subheadline.bold())
                        if otherFound { Text(GameText.text(next ? "通常版あり" : "NEXT版あり")).font(.caption) }
                    }.opacity(0.65)
                }
            }.id(card).transition(.opacity).lineLimit(1).minimumScaleFactor(0.6)
                .frame(maxWidth:.infinity,minHeight:114).padding(.bottom,10)
        }.foregroundStyle(next ? Color.white : ivory)
            .background(next ? skillBlack : cocoa,in:RoundedRectangle(cornerRadius:16))
            .overlay { RoundedRectangle(cornerRadius:16).stroke(accent.opacity(next ? 0.92 : 0.35),lineWidth:next ? 1.5 : 1) }
    }
}

private let skillGold = Color(red:1,green:0.81,blue:0.34)
// Explicit RGB avoids the overloaded static black member in newer SDKs.
private let skillBlack: SwiftUI.Color = SwiftUI.Color(red:0,green:0,blue:0)

struct SkillBrowser: View {
    let known: Set<Item>, linked: Set<Item>
    let mastered: Set<Item>, nextMastered: Set<Item>
    @State private var card: Item
    @Environment(\.accessibilityReduceMotion) private var reduced
    init(known:Set<Item>,linked:Set<Item>,initial:Item,mastered:Set<Item> = [],nextMastered:Set<Item> = []) {
        self.known = known
        self.linked = linked
        self.mastered = mastered
        self.nextMastered = nextMastered
        _card = State(initialValue:initial)
    }
    private var pages: [Item] {
        let found = known.union(linked)
        return Item.visibleCatalog(known:found).filter { found.contains($0) }
    }
    private var detailBackground: SwiftUI.Color { card.isNext ? skillBlack : ink }
    private var alternate: Item? { card.availableCounterpart(known:known,linked:linked) }
    private var alternateFound: Bool { alternate != nil }
    private func switchVariant() {
        guard let alternate else { return }
        withAnimation(guideFade(reduced)) { card = alternate }
    }
    private func advance(_ delta:Int) {
        guard pages.count > 1, let i = pages.firstIndex(of:card.baseItem) else { return }
        let base = pages[(i + delta + pages.count) % pages.count]
        let next = linked.contains(base) && (card.isNext || !known.contains(base))
        withAnimation(guideFade(reduced)) { card = next ? base.nextVariant : base }
    }
    private var variantTapAction: (() -> Void)? {
        guard alternateFound else { return nil }
        return { switchVariant() }
    }
    private var variantButton: some View {
        let title: String = card.isNext ? "通常へ" : "NEXTへ"
        let symbol: String = alternateFound ? "arrow.triangle.2.circlepath" : "lock.fill"
        return Button { switchVariant() } label: {
            HStack(spacing:5) {
                if alternateFound { Image(systemName:symbol) } else { MenuEmblem(name:"lock.fill").frame(width:18,height:18) }
                Text(GameText.text(title))
            }.padding(.horizontal,12).frame(height:34)
                .background(skillGold.opacity(0.13),in:Capsule()).frame(minHeight:44)
        }.disabled(!alternateFound)
    }
    private var navigationControls: some View {
        HStack(spacing:6) {
            Button { advance(-1) } label: {
                Image(systemName:"chevron.left").frame(width:44,height:44)
            }.disabled(pages.count < 2).accessibilityLabel(GameText.text("前のスキル"))
            Spacer(minLength:0)
            Text(GameText.text(String(format:"No.%02d",card.number))).monospacedDigit()
            if card.baseItem.isPayload && (card.baseItem != .secret || alternateFound) {
                variantButton
            }
            Spacer(minLength:0)
            Button { advance(1) } label: {
                Image(systemName:"chevron.right").frame(width:44,height:44)
            }.disabled(pages.count < 2).accessibilityLabel(GameText.text("次のスキル"))
        }.font(.system(.subheadline,design:.rounded,weight:.bold))
            .padding(.horizontal,6).tint(skillGold).foregroundStyle(skillGold)
    }
    @ViewBuilder private var masteryBadge: some View {
        if (card.isNext ? nextMastered : mastered).contains(card.baseItem) {
            Label(GameText.text("習得済み"),systemImage:"checkmark.seal.fill").font(.caption.bold()).foregroundStyle(skillGold)
        } else {
            Label(GameText.text("出現済み"),systemImage:"eye").font(.caption.bold()).foregroundStyle(ivory.opacity(0.8))
        }
    }
    private var demoContent: some View {
        ItemDemo(item:card.baseItem,nextMode:card.isNext,onVariantTap:variantTapAction)
            .id(card).transition(.opacity)
    }
    private var pageSwipe: some Gesture {
        DragGesture(minimumDistance:28).onEnded { drag in
            let x = drag.translation.width
            guard abs(x) > 48, abs(x) > abs(drag.translation.height)*1.5 else { return }
            advance(x < 0 ? 1 : -1)
        }
    }
    var body: some View {
        ZStack {
            detailBackground
            VStack(spacing:0) {
                navigationControls
                masteryBadge
                demoContent
            }
        }.font(.system(.body,design:.rounded))
            .navigationTitle(GameText.text(card.rawValue)).navigationBarTitleDisplayMode(.inline)
            .contentShape(Rectangle()).simultaneousGesture(pageSwipe)
    }
}

struct ItemDemo: View {
    let item: Item
    let nextMode: Bool
    var onVariantTap: (() -> Void)? = nil
    private var card: Item { nextMode ? item.nextVariant : item }
    @State private var playback = Playback()
    @State private var caption = ""
    @State private var example = 0
    @State private var focus: Int?
    @State private var openingScore = ""
    private func score(_ board: Board) -> String {
        "黒 \(board.count(1))  白 \(board.count(-1))"
    }
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.scenePhase) private var phase
    private var running: Bool { phase == .active }
    private var skillHeader: some View {
        HStack(spacing:14) {
            card.badge.frame(width:66,height:66)
            VStack(alignment:.leading,spacing:6) {
                Text(GameText.text("基本出現率  \(card.percent)")).font(.lubri(17,relativeTo:.headline)).monospacedDigit().foregroundStyle(neon)
                Text(GameText.text(card.detail)).font(.lubri(17,relativeTo:.body))
                if nextMode { Text(GameText.text(card.selectionPrompt)).font(.caption).foregroundStyle(neon) }
                if onVariantTap != nil {
                    Label(GameText.text(nextMode ? "タップで通常版へ" : "タップでNEXT版へ"),systemImage:"arrow.triangle.2.circlepath")
                        .font(.caption.weight(.semibold)).foregroundStyle(skillGold)
                }
            }
            Spacer(minLength:0)
        }.padding(.horizontal).contentShape(Rectangle())
    }
    var body: some View {
        ScrollView {
            VStack(spacing:12) {
                if let onVariantTap {
                    Button(action:onVariantTap) { skillHeader }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("skillDetailVariant")
                        .accessibilityHint(GameText.text(nextMode ? "通常版に切り替えます" : "NEXT版に切り替えます"))
                } else {
                    skillHeader
                }
                HStack(spacing:10) {
                    Text(GameText.text("実演 \(example + 1) / 2")).foregroundStyle(ivory.opacity(0.8))
                    Text(GameText.text(playback.swipeProgress.isEmpty ? caption : playback.swipeProgress)).foregroundStyle(neon)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }.font(.system(.subheadline,design:.rounded,weight:.semibold))
                ZStack {
                    Stage(playback:playback,moves:[],slides:[],guides:false,castCells:focus.map { [$0] } ?? [])
                        .aspectRatio(1,contentMode:.fit)
                        .allowsHitTesting(false)
                    if let onVariantTap {
                        Color.clear.contentShape(Rectangle()).onTapGesture(perform:onVariantTap)
                    }
                }.frame(maxWidth:400).aspectRatio(1,contentMode:.fit)
                    .accessibilityHidden(true)
                HStack(spacing:14) {
                    Text(GameText.text(openingScore)).foregroundStyle(ivory.opacity(0.75))
                    Image(systemName:"arrow.right").foregroundStyle(neon)
                    Text(GameText.text(score(playback.board))).foregroundStyle(ivory)
                        .contentTransition(.numericText())
                        .animation(guideFade(reduced),value:playback.board.scoreGap)
                }.font(.system(.headline,design:.rounded)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal,16).frame(minHeight:46)
                    .background(ink.opacity(0.8),in:Capsule())
                    .accessibilityElement(children:.ignore)
                    .accessibilityLabel(GameText.text("着手前は" + openingScore + "、現在は" + score(playback.board)))
                Text(GameText.text("左右にスワイプして出現済みのスキルを表示")).font(.footnote)
            }.padding(.vertical)
        }.background {
            if nextMode { skillBlack } else { Paper() }
        }.foregroundStyle(nextMode ? Color.white : ivory)
            .task(id:running) {
                guard running else { return }
                let examples = nextMode ? item.nextDemonstrations : item.demonstrations
                guard examples.indices.contains(example) else { return }
                do {
                    while !Task.isCancelled {
                        let frames = examples[example]
                        guard let first = frames.first, case .land(let cell) = first.action,
                              let trigger = frames.firstIndex(where:{ frame in
                                  if nextMode, case .cast = frame.action { return true }
                                  return frame.action == .trigger(cell,item)
                              })
                        else { return }
                        playback.board = first.before
                        openingScore = score(first.before)
                        focus = cell
                        caption = "黒が\(cell/6+1)行\(cell%6+1)列に置きます"
                        try await Task.sleep(for:.milliseconds(950))
                        focus = nil
                        caption = "黒が挟んで反転"
                        await playback.animate(Array(frames[..<trigger]),reduced:reduced,sound:false,haptic:false)
                        try Task.checkCancellation()
                        caption = "まだ白が\(-playback.board.scoreGap)枚リード"
                        try await Task.sleep(for:.milliseconds(680))
                        if case .cast(let target) = frames[trigger].action {
                            focus = target
                            caption = card.selectionPrompt + "  \(target/6+1)行\(target%6+1)列"
                            try await Task.sleep(for:.milliseconds(1050))
                            focus = nil
                        }
                        caption = card.rawValue + " 発動"
                        await playback.animate(Array(frames[trigger...]),reduced:reduced,sound:false,haptic:false)
                        try Task.checkCancellation()
                        let gap = playback.board.scoreGap
                        caption = gap > 0 ? "黒が逆転！  \(gap)枚リード" : "発動後"
                        try await Task.sleep(for:.milliseconds(1650))
                        example = (example + 1) % examples.count
                    }
                } catch { return }
            }
    }
}


private struct RuleGuideView: View {
    let classicUnlocked: Bool
    var close:(() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var index = 0
    private let pages = RuleGuidePage.pages
    var body: some View {
        VStack(spacing:10) {
            HStack {
                Spacer()
                Text(GameText.text("\(index+1) / \(pages.count)")).font(.lubri(20)).monospacedDigit().foregroundStyle(neon)
                    .accessibilityLabel(GameText.text("全\(pages.count)ページ中\(index+1)ページ"))
            }.padding(.horizontal,18)
            ProgressView(value:Double(index+1),total:Double(pages.count))
                .tint(neon).padding(.horizontal,18)
            TabView(selection:$index) {
                ForEach(pages.indices,id:\.self) { i in
                    RuleGuideCard(page:pages[i],number:i,active:i==index,classicUnlocked:classicUnlocked)
                        .tag(i)
                }
            }.tabViewStyle(.page(indexDisplayMode:.never))
            HStack(spacing:12) {
                Button { move(-1) } label: {
                    Label(GameText.text("前へ"),systemImage:"chevron.left")
                        .frame(maxWidth:.infinity,minHeight:46)
                }.buttonStyle(.bordered).disabled(index==0)
                Button {
                    if index==pages.count-1 { if let close { close() } else { dismiss() } } else { move(1) }
                } label: {
                    HStack {
                        Text(GameText.text(index==pages.count-1 ? "遊び方を閉じる" : "次へ"))
                        Image(systemName:index==pages.count-1 ? "checkmark" : "chevron.right")
                    }.frame(maxWidth:.infinity,minHeight:46)
                }.buttonStyle(.borderedProminent).tint(neon).foregroundStyle(ink)
            }.font(.lubri(18)).padding(.horizontal,18)
            Text(GameText.text("左右にスワイプしてページを切り替え")).font(.caption).foregroundStyle(ivory.opacity(0.7))
                .padding(.bottom,5)
        }.foregroundStyle(ivory).background { Paper() }
            .navigationTitle(GameText.text("遊び方")).navigationBarTitleDisplayMode(.inline)
    }
    private func move(_ delta:Int) {
        let next = min(pages.count-1,max(0,index+delta))
        withAnimation(reduced ? nil : .easeInOut(duration:0.22)) { index = next }
    }
}

private struct RuleGuideCard: View {
    let page: RuleGuidePage
    let number: Int
    let active: Bool
    let classicUnlocked: Bool
    @State private var playback = Playback()
    @State private var markedMoves = [Int]()
    @State private var markedSlides = [Slide]()
    @State private var markedCastCells = [Int]()
    @State private var blocked: Slide?
    @State private var remaining = 2
    @State private var assist = true
    @Environment(\.accessibilityReduceMotion) private var reduced
    @Environment(\.scenePhase) private var scenePhase

    private var playing: Bool { active && scenePhase == .active }
    var body: some View {
        GeometryReader { geo in
            let width = max(1,geo.size.width-24)
            let chars = page.explanation.count + (number == 10 && classicUnlocked ? 30:0)
            let charsPerLine = max(10,Int(width/16))
            let estimate = CGFloat((chars+charsPerLine-1)/charsPerLine+1)*19
            let overhead:CGFloat = number == 5 ? 105:74
            let boardSide = min(width,340,max(100,geo.size.height-overhead-estimate-12))
            VStack(spacing:6) {
                Text(GameText.text(page.title)).font(.lubri(24)).foregroundStyle(neon)
                    .multilineTextAlignment(.center).lineLimit(1).minimumScaleFactor(0.75)
                HStack(spacing:12) {
                    Text(GameText.text("黒 \(playback.board.count(1))")).foregroundStyle(ivory)
                    if number == 4 {
                        Text(GameText.text("ズラし残り \(remaining)回")).font(.caption.bold()).foregroundStyle(neon)
                    } else { Text(GameText.text("VS")).foregroundStyle(ivory.opacity(0.6)) }
                    Text(GameText.text("白 \(playback.board.count(-1))")).foregroundStyle(ivory)
                }.font(.lubri(18)).monospacedDigit()
                if number == 5 {
                    HStack(spacing:6) {
                        Text(GameText.text("NEXT予告")).font(.caption.bold())
                        page.opening.nextSkill.badge.frame(width:24,height:24)
                        Text(GameText.text(page.opening.nextSkill.rawValue)).font(.caption)
                    }.foregroundStyle(neon)
                }
                Stage(playback:playback,moves:markedMoves,slides:markedSlides,blocked:blocked,
                      guided:true,guides:assist,expanded:!assist,castCells:markedCastCells)
                    .frame(width:boardSide,height:boardSide)
                    .allowsHitTesting(false).accessibilityHidden(true)
                ViewThatFits(in:.vertical) {
                    explanation(font:17)
                    explanation(font:15)
                    explanation(font:13)
                }.frame(maxWidth:width,maxHeight:.infinity,alignment:.top)
            }.frame(width:geo.size.width,height:geo.size.height,alignment:.top)
        }
            .task(id:playing) {
                guard playing, !page.moments.isEmpty else { return }
                defer { markedCastCells = []; playback.selected = nil }
                do {
                    while !Task.isCancelled {
                        playback.board = page.opening
                        remaining = 2
                        blocked = nil
                        for moment in page.moments {
                            try Task.checkCancellation()
                            markedMoves = []; markedSlides = []; markedCastCells = []
                            if let first = moment.frames.first {
                                playback.board = first.before
                                switch first.action {
                                case .land(let cell): markedMoves = [cell]
                                case .slide(let slide): markedSlides = [slide]
                                default: break
                                }
                            }
                            try await Task.sleep(for:.milliseconds(650))
                            markedMoves = []; markedSlides = []
                            if let selection = moment.guideNextSelection {
                                await playback.animate(selection.landing,reduced:reduced,sound:false,haptic:false)
                                try Task.checkCancellation()
                                // Pause on the same gold-outlined targets as live NEXT.
                                markedCastCells = selection.candidates
                                try await Task.sleep(for:.milliseconds(1050))
                                markedCastCells = [selection.selected]
                                playback.selected = selection.selected
                                try await Task.sleep(for:.milliseconds(650))
                                markedCastCells = []
                                playback.selected = nil
                                await playback.animate(selection.activation,reduced:reduced,sound:false,haptic:false,move:moment)
                            } else {
                                await playback.animate(moment.frames,reduced:reduced,sound:false,haptic:false,move:moment)
                            }
                            try Task.checkCancellation()
                            remaining = TurnState.limit - moment.after.streak
                            if moment.after.streak == 1, let last = moment.after.last {
                                blocked = Slide(edge:last.edge ^ 1,line:last.line)
                            } else { blocked = nil }
                            if let final = moment.frames.last?.after {
                                playback.board = final
                            }
                            try await Task.sleep(for:.milliseconds(650))
                        }
                        try await Task.sleep(for:.milliseconds(1700))
                        if number == 10 { assist.toggle() }
                    }
                } catch { return }
            }
    }
    private func explanation(font:CGFloat) -> some View {
        VStack(alignment:.leading,spacing:4) {
            Text(GameText.text(page.explanation)).font(.lubri(font)).lineSpacing(2)
            if number == 10 && classicUnlocked {
                Text(GameText.text("クラシックはスキルなしで、ズラしあり／なしの2種類。")).font(.lubri(max(12,font-1)))
            }
        }.fixedSize(horizontal:false,vertical:true)
            .frame(maxWidth:.infinity,alignment:.leading)
            .padding(10).background(cocoa,in:RoundedRectangle(cornerRadius:12))
    }
}


// MARK: - Mini games (compiled with the main screen in both Xcode targets)
// Lightweight, independent arcade modes. Nothing here affects match results.
struct MiniArcadeView: View {
    var body: some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                Text("ENDLESS").font(.lubri(30)).foregroundStyle(neon)
                Text(GameText.text("黒を操作。反転1枚で＋2回復、連続反転で最大8倍。12手ごとに消費が増え、残量ゼロで終了。詰まったら得点を引き継いで次の盤へ。"))
                    .font(.lubri(18)).foregroundStyle(ivory)
                ForEach([MiniMatch.Mode.auto,.shift,.rhythm],id:\.self) { mode in
                    NavigationLink { MiniMatchScreen(mode:mode) } label: {
                        arcadeCard(title:mode.title,subtitle:mode.rule,
                                   symbol:mode == .auto ? "hand.tap.fill" : mode == .shift ? "arrow.left.arrow.right" : "repeat",
                                   color:mode == .rhythm ? vermilion : neon)
                    }.buttonStyle(.plain)
                }
                Text(GameText.text("黒でCPUに挑戦")).font(.lubri(26)).foregroundStyle(neon)
                Text(GameText.text("通常の6×6盤。黒の手だけに制限があります。")).font(.lubri(16)).foregroundStyle(ivory)
                NavigationLink { MiniMatchScreen(mode:.survival) } label: {
                    arcadeCard(title:"ズラしサバイバル",subtitle:"石を置けるのは3回。ズラした回数が得点",symbol:"arrow.left.and.right.square.fill",color:neon)
                }.buttonStyle(.plain)
                NavigationLink { MiniMatchScreen(mode:.tap) } label: {
                    arcadeCard(title:"ズラしタップ",subtitle:"毎手5秒。石を置いた回数が得点。ズラし禁止",symbol:"hand.tap.fill",color:Color(red:0.49,green:0.85,blue:1))
                }.buttonStyle(.plain)
            }.padding(20).frame(maxWidth:480)
                .frame(maxWidth:.infinity,alignment:.center)
        }.background { Paper() }.foregroundStyle(ivory)
            .navigationTitle(GameText.text("ミニゲーム")).navigationBarTitleDisplayMode(.inline)
    }
    private func arcadeCard(title:String,subtitle:String,symbol:String,color:Color) -> some View {
        HStack(spacing:14) {
            Image(systemName:symbol).font(.system(size:30,weight:.bold)).foregroundStyle(ink)
                .frame(width:66,height:66).background(color,in:RoundedRectangle(cornerRadius:13))
            VStack(alignment:.leading,spacing:6) {
                Text(GameText.text(title)).font(.lubri(23))
                Text(GameText.text(subtitle)).font(.lubri(15)).foregroundStyle(ivory.opacity(0.8))
            }
            Spacer(minLength:4)
            Image(systemName:"chevron.right")
        }.padding(14).background(cocoa,in:RoundedRectangle(cornerRadius:17))
    }
}

private struct ArcadeScore: View {
    let score:Int
    let best:Int
    var body: some View {
        HStack {
            VStack(alignment:.leading,spacing:0) {
                Text(GameText.text("SCORE")).font(.caption.bold()).foregroundStyle(ivory.opacity(0.7))
                Text(GameText.text("\(score)")).font(.lubri(44)).monospacedDigit().foregroundStyle(neon)
            }
            Spacer()
            VStack(alignment:.trailing,spacing:3) {
                Text(GameText.text("BEST")).font(.caption.bold()).foregroundStyle(ivory.opacity(0.7))
                Text(GameText.text("\(best)")).font(.lubri(25)).monospacedDigit()
            }
        }.padding(.horizontal,16)
    }
}
private struct MiniMatchScreen:View {
    let mode:MiniMatch.Mode
    @State private var game:MiniMatch
    @State private var playback = Playback()
    @State private var started = false
    @State private var pending:Action?
    @State private var origin:Int?
    @State private var landingCount = 0
    @State private var guides = true
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduced
    @State private var appearance = MissionAppearance.standard
    @AppStorage("sound") private var sound = true
    @AppStorage("haptic") private var haptic = true
    @AppStorage private var best:Int

    init(mode:MiniMatch.Mode) {
        self.mode = mode
        _game = State(initialValue:MiniMatch(mode))
        _best = AppStorage(wrappedValue:0,"mini.board.\(mode.rawValue).best")
    }
    private var ready:Bool { started && phase == .active && pending == nil && !game.over }
    private var ticking:Bool { ready && mode == .tap && origin == nil && game.turn.player == 1 }
    private var targets:[Int] {
        guard let origin, ready else { return [] }
        return game.board.nextTargets(at:origin,landed:playback.board,player:1)
    }
    private var message:String {
        if pending != nil { return playback.label.isEmpty ? "手番交代" : playback.feedback }
        if mode.solo {
            if !started { return mode.rule }
            if game.over { return GameText.text("終了") + "  ·  \(game.steps)  ·  SCORE \(game.score)" }
            if origin != nil { return "発動先を選択" }
            return game.shifting ? "列をズラす" : mode == .auto ? "黒を置く → 自動ズラし" : "黒を置く"
        }
        if game.remaining <= 0 { return "時間切れ" }
        if game.turn.finished { return game.board.endReason }
        if game.over { return "制限内で打てる手がありません" }
        if origin != nil { return "発動先を選択" }
        if !started { return mode == .tap ? "毎手5秒。石を置いた回数が得点。ズラし禁止" : "石を置けるのは3回。ズラした回数が得点" }
        return game.turn.guidance(on:game.board) ?? "黒の手番"
    }

    var body:some View {
        GeometryReader { geo in
            let width = min(geo.size.width, max(240,geo.size.height-325),580)
            ScrollView {
                VStack(spacing:8) {
                    ArcadeScore(score:game.score,best:best)
                    HStack {
                        Text(GameText.text("黒  \(playback.board.count(1))    VS    \(playback.board.count(-1))  白")).font(.lubri(25))
                        Button { guides.toggle() } label: {
                            Image(systemName:guides ? "eye.fill":"eye.slash").frame(width:44,height:44)
                        }.accessibilityLabel(GameText.text("操作ガイド"))
                    }
                    Stage(playback:playback,moves:ready && origin == nil ? game.moves : [],
                          slides:ready && origin == nil ? game.slides : [],guides:guides && origin == nil,
                          expanded:!guides,castCells:targets,appearance:appearance,
                          play:submit)
                        .frame(width:width,height:width).allowsHitTesting(ready)
                    limits
                    Text(GameText.text(message)).font(.lubri(19)).multilineTextAlignment(.center)
                        .foregroundStyle(neon).frame(minHeight:50).itemHelp(playback.tip,masked:playback.nextMasked) { playback.explain(nil) }
                    if !started || (game.over && pending == nil) {
                        Button(GameText.text(started ? "もう一度":"スタート")) {
                            if started { game = MiniMatch(mode) }
                            playback.explain(nil)
                            playback.board = game.board
                            started = true
                        }.buttonStyle(.borderedProminent).controlSize(.large).foregroundStyle(ink)
                    }
                }.frame(maxWidth:width).frame(maxWidth:.infinity,minHeight:geo.size.height)
            }.scrollBounceBehavior(.basedOnSize)
        }.background { Paper() }.foregroundStyle(ivory)
        .navigationTitle(GameText.text(mode.title))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            let storage = UserDefaults.standard
            appearance = MissionProgress.load(storage.data(forKey:"mission.v1") ?? Data(),
                                              legacy:storage.data(forKey:"challenge.v1") ?? Data()).appearance
        }
        .task(id:pending) {
            guard let action = pending else { return }
            await resolve(action)
            if !Task.isCancelled { pending = nil }
        }
        .task(id:ticking) {
            guard ticking else { return }
            var last = ContinuousClock.now
            while ticking {
                do { try await Task.sleep(for:.milliseconds(50)) } catch { return }
                guard ticking, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let delta = (now-last).components
                game.advance(Double(delta.seconds)+Double(delta.attoseconds)/1e18)
                last = now
            }
        }
    }
    private var limits:some View {
        HStack {
            if mode.solo {
                VStack(spacing:4) {
                    HStack {
                        Text("ROUND \(game.round)")
                        Spacer()
                        Text("⚡︎ \(game.energy) / 20   −\(game.cost)")
                        Spacer()
                        Text("×\(game.combo)").foregroundStyle(neon)
                    }
                    ProgressView(value:Double(game.energy),total:20).tint(game.energy <= game.cost ? vermilion : neon)
                }
            } else if mode == .tap {
                Label(GameText.text("残り時間"),systemImage:"timer")
                ProgressView(value:game.remaining,total:MiniMatch.window).tint(neon)
                Text(String(format:"%.1f",game.remaining)).monospacedDigit()
            } else {
                Text(GameText.text("置ける回数"))
                Text("\(game.placements) / 3").foregroundStyle(neon)
                Spacer()
                Text("NEXT")
                let skill = game.board.nextSkill
                Button {
                    if playback.showingNext { playback.explain(nil) }
                    else { playback.explain(nil,next:skill,masked:skill.baseItem == .secret) }
                } label: {
                    if skill.baseItem == .secret { Text("？") }
                    else { skill.badge(appearance:appearance).frame(width:44,height:44) }
                }.disabled(!ready || origin != nil)
            }
        }.font(.lubri(19)).frame(minHeight:44).padding(.horizontal,16)
    }
    private func submit(_ action:Action) {
        guard ready else { return }
        playback.explain(nil)
        if let origin {
            guard case .cast(let cell) = action, targets.contains(cell) else { return }
            pending = .link(origin,cell)
        } else { pending = action }
    }
    private func resolve(_ action:Action) async {
        if case .land(let cell) = action, game.moves.contains(cell),
           let landing = game.board.linkedLanding(cell,player:1) {
            await playback.animate(landing,reduced:reduced,sound:sound,haptic:haptic)
            origin = cell
            landingCount = landing.count
            return
        }
        var next:Action? = action
        while let step = next, !Task.isCancelled {
            guard let move = game.play(step) else { return }
            best = max(best,game.score)
            let frames = Array(move.frames.dropFirst(landingCount))
            origin = nil
            landingCount = 0
            await playback.animate(frames,reduced:reduced,sound:sound,haptic:haptic,move:move)
            if mode.solo {
                if !Task.isCancelled {
                    withAnimation(reduced ? nil : .easeInOut(duration:0.32)) { playback.board = game.board }
                }
                return
            }
            guard !Task.isCancelled, !game.over, game.turn.player == -1 else { return }
            do { try await Task.sleep(for:.milliseconds(350)) } catch { return }
            next = game.turn.computer(on:game.board,level:.easy,useSkills:true)
        }
    }
}

private struct LanguageSettings: View {
    @AppStorage(GameLanguage.storageKey) private var language: GameLanguage = .systemDefault
    var body: some View {
        List {
            ForEach(GameLanguage.allCases,id:\.self) { choice in
                Button {
                    language = choice
                } label: {
                    HStack {
                        Text(GameText.text(choice.nativeName)).font(.lubri(18))
                        Spacer()
                        if language == choice { Image(systemName:"checkmark.circle.fill").foregroundStyle(neon) }
                    }.foregroundStyle(ivory).frame(minHeight:44).contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityAddTraits(language == choice ? .isSelected : [])
            }
        }.scrollContentBackground(.hidden).background { Paper() }
            .navigationTitle(GameText.text("言語")).navigationBarTitleDisplayMode(.inline)
    }
}
