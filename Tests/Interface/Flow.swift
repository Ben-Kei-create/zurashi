import XCTest
import UIKit
final class Flow:XCTestCase {
    @MainActor func testIPadRotationPreservesMatch() throws {
        guard UIDevice.current.userInterfaceIdiom == .pad else { throw XCTSkip("Requires iPad") }
        let app = XCUIApplication()
        app.launchArguments = ["-openingEnabled","NO","-zurashi.language","ja"]
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launch()
        func press(_ label:String) {
            let button = app.buttons[label]
            XCTAssertTrue(button.waitForExistence(timeout:8),label)
            if button.isHittable { button.tap() } else { button.swipeUp(); button.tap() }
        }
        let home = app.buttons["スタート"]
        XCTAssertTrue(home.waitForExistence(timeout:8))
        XCTAssertGreaterThan(app.frame.height,app.frame.width)
        XCUIDevice.shared.orientation = .landscapeLeft
        let landscape = NSPredicate { _,_ in app.frame.width > app.frame.height }
        expectation(for:landscape,evaluatedWith:app)
        waitForExpectations(timeout:8)
        press("スタート")
        press("2P ふたり対戦")
        press("隣で対戦")
        press("アシストあり")
        press("スタート")
        let next = app.buttons["nextHelp"]
        XCTAssertTrue(next.waitForExistence(timeout:8))
        let board = app.descendants(matching:.any)["matchBoard"].firstMatch
        XCTAssertTrue(board.waitForExistence(timeout:8))
        XCTAssertGreaterThan(board.frame.width,500)
        XCTAssertTrue(app.frame.contains(board.frame))
        XCTAssertTrue(app.frame.contains(next.frame))
        let nextBeforeRotation = next.label
        let assist = app.buttons["アシスト"]
        XCTAssertTrue(assist.exists)
        XCUIDevice.shared.orientation = .portrait
        let portrait = NSPredicate { _,_ in app.frame.height > app.frame.width }
        expectation(for:portrait,evaluatedWith:app)
        waitForExpectations(timeout:8)
        XCTAssertTrue(next.waitForExistence(timeout:8))
        XCTAssertEqual(next.label,nextBeforeRotation)
        XCTAssertTrue(app.frame.contains(board.frame))
        XCTAssertTrue(app.frame.contains(next.frame))
        XCTAssertTrue(assist.exists)
        XCTAssertFalse(app.buttons["1手戻る"].isEnabled)
    }

    @MainActor func testSpectatorPauseAndColdLaunch() {
        let app = XCUIApplication()
        app.launchArguments = ["-openingEnabled","NO","-zurashi.v1","invalid"]
        app.launch()
        XCTAssertTrue(app.buttons["スタート"].waitForExistence(timeout:7))
        app.buttons["スタート"].tap()
        let observe = app.buttons["CPU vs CPU 観戦"]
        XCTAssertTrue(observe.waitForExistence(timeout:4))
        observe.tap()
        XCTAssertTrue(app.buttons["黒CPU ふつう"].waitForExistence(timeout:4))
        XCTAssertTrue(app.buttons["白CPU ふつう"].exists)
        app.buttons["スタート"].tap()
        let pause = app.buttons["観戦を一時停止"]
        XCTAssertTrue(pause.waitForExistence(timeout:6))
        pause.tap()
        XCTAssertTrue(app.buttons["観戦を再開"].waitForExistence(timeout:4))
        app.terminate()
        app.launchArguments = ["-openingEnabled","NO"]
        app.launch()
        XCTAssertTrue(app.buttons["つづきから"].waitForExistence(timeout:6))
        app.buttons["つづきから"].tap()
        XCTAssertTrue(pause.waitForExistence(timeout:6))
    }

    @MainActor func testPrintedMenuSwipe() {
        let app = XCUIApplication()
        app.launchArguments = ["-openingEnabled","NO","-zurashi.v1","invalid"]
        app.launch()
        let start = app.buttons["スタート"]
        XCTAssertTrue(start.waitForExistence(timeout:7))
        XCTAssertLessThanOrEqual(start.frame.height,70)
        let help = app.buttons["遊び方"]
        XCTAssertTrue(help.exists)
        XCTAssertLessThanOrEqual(help.frame.height,60)
        start.swipeLeft()
        let cpu = app.buttons["1P CPU対戦"]
        XCTAssertTrue(cpu.waitForExistence(timeout:4))
        cpu.swipeRight()
        XCTAssertTrue(app.buttons["黒・先手"].waitForExistence(timeout:4))
    }

    @MainActor func testFlow() {
        let app = XCUIApplication()
        app.launchArguments = ["-openingEnabled","NO","-learned","NO","-zurashi.v1","invalid"]
        app.launch()
        func press(_ label:String) {
            let b = app.buttons.matching(NSPredicate(format:"label BEGINSWITH %@",label)).firstMatch
            guard b.waitForExistence(timeout:7) else {print(app.debugDescription); XCTFail(label);return}
            b.tap()
        }
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .landscapeLeft
        let home = app.buttons["スタート"]
        XCTAssertTrue(home.waitForExistence(timeout:5))
        if UIDevice.current.userInterfaceIdiom != .pad {
            XCTAssertGreaterThan(app.frame.height,app.frame.width)
        }
        XCUIDevice.shared.orientation = .portrait
        press("スキル一覧")
        let change = app.buttons["changeSkill1"]
        XCTAssertTrue(change.waitForExistence(timeout:3))
        XCTAssertFalse(app.segmentedControls["発動方法"].exists)
        change.tap()
        XCTAssertTrue(app.staticTexts["No.40"].waitForExistence(timeout:2))
        change.tap()
        XCTAssertTrue(app.staticTexts["No.01"].waitForExistence(timeout:2))
        let filter = app.switches["discoveredOnly"]
        XCTAssertTrue(filter.waitForExistence(timeout:3))
        filter.tap()
        XCTAssertEqual(filter.value as? String, "1")
        filter.tap()
        XCTAssertTrue(app.switches["masteredOnly"].exists)
        press("閉じる")
        XCTAssertFalse(app.buttons["チュートリアル"].exists)
        press("遊び方")
        XCTAssertTrue(app.staticTexts["ゴールは石の数"].waitForExistence(timeout:3))
        XCTAssertFalse(app.buttons["実演を止める"].exists)
        XCTAssertFalse(app.buttons["実演を再生"].exists)
        for _ in 1..<12 { press("次へ") }
        XCTAssertTrue(app.staticTexts["パスと決着"].waitForExistence(timeout:3))
        press("遊び方を閉じる")
        press("設定")
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout:3))
        XCTAssertFalse(app.segmentedControls["虹駒の見た目"].exists)
        press("戻る")
        XCTAssertFalse(app.buttons["強い"].exists)
        press("スタート")
        press("1P")
        press("モード選択に戻る")
        press("1P")
        press("黒・先手")
        press("やさしい")
        XCTAssertFalse(app.buttons["7×7"].exists)
        XCTAssertTrue(app.buttons["8×8"].exists)
        press("6×6")
        press("アシストなし")
        press("スタート")
        let next = app.buttons["nextHelp"]
        XCTAssertTrue(next.waitForExistence(timeout:4))
        let before = next.label
        next.tap()
        let help = app.descendants(matching:.any)["itemHelp"]
        XCTAssertTrue(help.waitForExistence(timeout:2))
        XCTAssertLessThan(help.frame.midX,next.frame.midX)
        next.tap()
        XCTAssertTrue(help.waitForNonExistence(timeout:2))
        XCTAssertEqual(next.label,before)
        next.tap()
        XCTAssertTrue(help.waitForExistence(timeout:2))
        help.coordinate(withNormalizedOffset:CGVector(dx:0.93,dy:0.17)).tap()
        XCTAssertTrue(help.waitForNonExistence(timeout:2))
        XCTAssertEqual(next.label,before)
        XCTAssertFalse(app.buttons["1手戻る"].isEnabled)
        if app.buttons["3番を右へ"].exists { press("アシスト") }
        XCTAssertFalse(app.buttons["3番を右へ"].exists)
        press("アシスト")
        XCTAssertTrue(app.buttons["3番を右へ"].waitForExistence(timeout:2))
        press("アシスト")
        XCTAssertFalse(app.buttons["3番を右へ"].exists)
        XCTAssertFalse(app.buttons["一手の予告"].exists)
        XCTAssertTrue(app.staticTexts["CPU・やさしい"].exists)
        press("2行3列")
        XCTAssertFalse(app.buttons["この手で決定"].exists)
        XCTAssertTrue(app.buttons["1手戻る"].waitForExistence(timeout:5))
        sleep(3)
        app.terminate()
        app.launchArguments = ["-openingEnabled","NO","-learned", "YES"]
        app.launch()
        XCTAssertTrue(app.buttons["つづきから"].waitForExistence(timeout:5))
        XCTAssertTrue(app.buttons["スタート"].exists)
        press("つづきから")
        XCTAssertTrue(app.staticTexts["CPU・やさしい"].waitForExistence(timeout:5))
        press("設定")
        press("タイトルに戻る")
        XCTAssertTrue(app.staticTexts["進行中の対局は終了します"].waitForExistence(timeout:3))
        press("つづきから")
        XCTAssertTrue(app.staticTexts["CPU・やさしい"].waitForExistence(timeout:3))
        XCTAssertTrue(app.buttons["1手戻る"].exists)
        press("設定")
        XCTAssertFalse(app.buttons["ミッション"].exists)
        press("スキル一覧")
        XCTAssertTrue(app.navigationBars["スキル一覧"].waitForExistence(timeout:3))
        app.navigationBars.buttons.element(boundBy:0).tap()
        press("タイトルに戻る")
        press("ミッション")
        press("ミッション #1 に挑戦")
        press("ヒント")
        press("4行3列に置く")
        XCTAssertTrue(app.buttons["次のミッション"].waitForExistence(timeout:5))
        press("次のミッション")
        XCTAssertTrue(app.navigationBars["ミッション #2"].waitForExistence(timeout:3))
        app.navigationBars.buttons.element(boundBy:0).tap()
        press("閉じる")
        let resume = app.buttons.matching(NSPredicate(format:"label BEGINSWITH %@", "つづきから")).firstMatch
        XCTAssertTrue(resume.waitForExistence(timeout:3))
        press("スタート")
        XCTAssertTrue(app.buttons["1P CPU対戦"].waitForExistence(timeout:3))
        XCTAssertFalse(resume.exists)
        press("1P")
        XCTAssertTrue(app.buttons["強い"].waitForExistence(timeout:3))
        XCTAssertFalse(resume.exists)
        press("モード選択に戻る")
        press("タイトルに戻る")
        XCTAssertTrue(home.waitForExistence(timeout:3))
        XCTAssertFalse(resume.exists)
        XCTAssertFalse(app.staticTexts["進行中の対局は終了します"].exists)
        app.terminate()
        app.launch()
        press("スタート")
        press("2P")
        press("黒から")
        press("スタート")
        sleep(1)
        press("アシスト")
        press("3番を右")
        press("ロック中")
        XCTAssertTrue(app.staticTexts["直前のズラしは逆に戻せません"].waitForExistence(timeout:1))
        XCTAssertTrue(app.staticTexts["白の手番"].exists)
        for _ in 0..<45 {
            if app.buttons["もう一局"].exists {break}
            let legal = app.buttons.matching(NSPredicate(format:"label CONTAINS '列に置く' AND enabled == true")).firstMatch
            let target = app.buttons.matching(NSPredicate(format:"label CONTAINS 'で発動'")).firstMatch
            if target.exists {target.tap()} else if legal.exists {legal.tap()} else {
                let slide = app.buttons.matching(NSPredicate(format:"label CONTAINS '番を' AND enabled == true")).firstMatch
                if slide.exists {slide.tap()}
            }
            usleep(1300000)
        }
        XCTAssertTrue(app.buttons["結果画像"].waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["endReason"].exists)
        press("REPLAY")
        XCTAssertTrue(app.buttons["次の手"].waitForExistence(timeout:4))
        XCTAssertFalse(app.buttons["棋譜"].exists)
        app.buttons["replaySpeed"].tap()
        press("次の手")
        XCTAssertTrue(app.buttons["前の手"].waitForExistence(timeout:4))
        press("閉じる")
        XCTAssertTrue(app.staticTexts["次は白が先手"].exists)
        press("もう一局")
        XCTAssertTrue(app.staticTexts["白の手番"].waitForExistence(timeout:3))
        press("3番を右")
        sleep(2)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["つづきから"].waitForExistence(timeout:5))
        press("つづきから")
        XCTAssertTrue(app.staticTexts["ふたり対戦"].waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["黒の手番"].waitForExistence(timeout:3))
        press("設定")
        press("最初から")
        XCTAssertTrue(app.buttons["キャンセル"].waitForExistence(timeout:3))
        press("キャンセル")
        XCTAssertTrue(app.buttons["最初から"].waitForExistence(timeout:3))
        press("最初から")
        press("最初から始める")
        XCTAssertTrue(app.staticTexts["ふたり対戦"].waitForExistence(timeout:4))
        XCTAssertTrue(app.staticTexts["白の手番"].waitForExistence(timeout:3))
        XCTAssertFalse(app.buttons["1手戻る"].isEnabled)
        press("設定")
        press("タイトルに戻る")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["スタート"].waitForExistence(timeout:4))
        XCTAssertFalse(app.buttons["強い"].exists)
        press("スタート")
        press("2P")
        press("白から")
        press("スタート")
        XCTAssertTrue(app.staticTexts["ふたり対戦"].waitForExistence(timeout:4))
        XCTAssertTrue(app.staticTexts["白の手番"].waitForExistence(timeout:3))
        press("設定")
        press("タイトルに戻る")
        press("スタート")
        press("1P")
        press("白・後手")
        press("ふつう")
        press("スタート")
        let whiteTurn = app.staticTexts["白の手番"]
        XCTAssertTrue(whiteTurn.waitForExistence(timeout:8))
        XCTAssertTrue(app.buttons["1手戻る"].waitForExistence(timeout:5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["つづきから"].waitForExistence(timeout:5))
        press("つづきから")
        XCTAssertTrue(whiteTurn.waitForExistence(timeout:5))
        XCTAssertTrue(app.buttons["1手戻る"].exists)
        XCTAssertFalse(app.buttons["1手戻る"].isEnabled)
    }
}
