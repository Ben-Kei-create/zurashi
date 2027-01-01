import XCTest
final class Flow:XCTestCase {
    @MainActor func testFlow() {
        let app = XCUIApplication()
        app.launchArguments = ["-openingEnabled","NO","-showMoveGuides","NO","-learned","NO","-zurashi.v1","invalid"]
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
        XCTAssertGreaterThan(app.frame.height,app.frame.width)
        XCUIDevice.shared.orientation = .portrait
        press("スキル一覧")
        let filter = app.switches["discoveredOnly"]
        XCTAssertTrue(filter.waitForExistence(timeout:3))
        filter.tap()
        XCTAssertEqual(filter.value as? String, "1")
        filter.tap()
        press("閉じる")
        press("チュートリアル")
        press("2行3列")
        press("ズラす練習へ")
        press("3番を右")
        press("3行3列")
        press("タイトルへ")
        press("設定")
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout:3))
        press("閉じる")
        XCTAssertFalse(app.buttons["強い"].exists)
        press("スタート")
        press("1P")
        press("モード選択に戻る")
        press("1P")
        press("やさしい")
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
        XCTAssertFalse(app.buttons["直前の一手を再生"].exists)
        XCTAssertFalse(app.buttons["3番を右へ"].exists)
        press("操作ガイド")
        XCTAssertTrue(app.buttons["3番を右へ"].waitForExistence(timeout:2))
        press("操作ガイド")
        XCTAssertFalse(app.buttons["3番を右へ"].exists)
        XCTAssertFalse(app.buttons["一手の予告"].exists)
        XCTAssertTrue(app.buttons["CPU・やさしい"].exists)
        press("2行3列")
        XCTAssertFalse(app.buttons["この手で決定"].exists)
        XCTAssertTrue(app.buttons["直前の一手を再生"].waitForExistence(timeout:5))
        sleep(3)
        app.terminate()
        app.launchArguments = ["-openingEnabled","NO","-learned", "YES", "-showMoveGuides", "NO"]
        app.launch()
        XCTAssertTrue(app.buttons["CPU・やさしい"].waitForExistence(timeout:5))
        XCTAssertFalse(app.buttons["つづきから"].exists)
        press("メニュー")
        press("タイトルに戻る")
        XCTAssertTrue(app.staticTexts["進行中の対局は終了します"].waitForExistence(timeout:3))
        press("つづきから")
        XCTAssertTrue(app.buttons["CPU・やさしい"].waitForExistence(timeout:3))
        press("直前の一手を再生")
        press("棋譜")
        press("1手目")
        press("次の手")
        sleep(2)
        press("閉じる")
        press("遊び方・戦績")
        press("スキル一覧")
        XCTAssertTrue(app.navigationBars["スキル一覧"].waitForExistence(timeout:3))
        app.navigationBars.buttons.element(boundBy:0).tap()
        press("逆転チャレンジ")
        press("第1問")
        press("ヒント")
        press("4行3列に置く")
        XCTAssertTrue(app.buttons["次の問題"].waitForExistence(timeout:5))
        press("次の問題")
        XCTAssertTrue(app.navigationBars["逆転チャレンジ 第2問"].waitForExistence(timeout:3))
        app.navigationBars.buttons.element(boundBy:0).tap()
        app.navigationBars.buttons.element(boundBy:0).tap()
        press("タイトルに戻る")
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
        sleep(1)
        press("操作ガイド")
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
        press("見せ場")
        let beforeMove = app.buttons["着手前"]
        XCTAssertTrue(beforeMove.waitForExistence(timeout:5))
        let manual = app.buttons["一手再生"]
        if manual.exists && manual.isEnabled { manual.tap() }
        let repeatMove = app.buttons["もう一度"]
        XCTAssertTrue(repeatMove.waitForExistence(timeout:15))
        press("着手前")
        XCTAssertTrue(manual.waitForExistence(timeout:3))
        press("棋譜")
        press("1手目")
        XCTAssertTrue(app.buttons["連続再生"].waitForExistence(timeout:3))
        press("閉じる")
        XCTAssertTrue(app.staticTexts["次は白が先手"].exists)
        press("もう一局")
        XCTAssertTrue(app.staticTexts["白の手番"].waitForExistence(timeout:3))
        press("3番を右")
        sleep(2)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["ふたり対戦"].waitForExistence(timeout:5))
        XCTAssertTrue(app.staticTexts["黒の手番"].waitForExistence(timeout:3))
        press("メニュー")
        press("対局をリフレッシュ")
        press("終了してタイトルへ")
        XCTAssertTrue(app.buttons["スタート"].waitForExistence(timeout:4))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["スタート"].waitForExistence(timeout:4))
        XCTAssertFalse(app.buttons["強い"].exists)
        press("スタート")
        press("2P")
        XCTAssertTrue(app.buttons["ふたり対戦"].waitForExistence(timeout:4))
    }
}
