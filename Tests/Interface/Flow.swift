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
        press("2行3列")
        let tip = app.descendants(matching:.any)["itemHelp"]
        XCTAssertTrue(tip.waitForExistence(timeout:2))
        sleep(4)
        XCTAssertTrue(tip.exists)
        press("3行4列")
        XCTAssertFalse(tip.exists)
        press("3番を右")
        XCTAssertFalse(tip.exists)
        let twin = app.buttons.matching(NSPredicate(format:"label BEGINSWITH %@", "3行3列に置く")).firstMatch
        XCTAssertTrue(twin.waitForExistence(timeout:7))
        twin.press(forDuration:0.55)
        XCTAssertTrue(tip.waitForExistence(timeout:2))
        press("3行3列")
        press("対局へ")
        XCTAssertFalse(app.buttons["3番を右へ"].exists)
        press("操作ガイド")
        XCTAssertTrue(app.buttons["3番を右へ"].waitForExistence(timeout:2))
        press("操作ガイド")
        press("一手の予告")
        press("2行3列")
        press("戻す")
        press("2行3列")
        press("この手で決定")
        sleep(3)
        app.terminate()
        app.launchArguments = ["-openingEnabled","NO","-learned", "YES", "-showMoveGuides", "NO"]
        app.launch()
        press("直前の一手を再生")
        press("次の手")
        sleep(2)
        press("閉じる")
        press("遊び方・戦績")
        press("逆転チャレンジ")
        press("第1問")
        press("ヒント")
        press("4行3列に置く")
        XCTAssertTrue(app.buttons["次の問題"].waitForExistence(timeout:5))
        press("次の問題")
        XCTAssertTrue(app.navigationBars["逆転チャレンジ 第2問"].waitForExistence(timeout:3))
        app.navigationBars.buttons.element(boundBy:0).tap()
        app.navigationBars.buttons.element(boundBy:0).tap()
        press("ふたり対戦")
        press("新しい対局を始める")
        sleep(1)
        press("操作ガイド")
        for _ in 0..<45 {
            if app.buttons["もう一局"].exists {break}
            let legal = app.buttons.matching(NSPredicate(format:"label CONTAINS '列に置く' AND enabled == true")).firstMatch
            if legal.exists {legal.tap()} else {
                let slide = app.buttons.matching(NSPredicate(format:"label CONTAINS '番を' AND enabled == true")).firstMatch
                if slide.exists {slide.tap()}
            }
            usleep(1300000)
        }
        XCTAssertTrue(app.buttons["結果画像"].waitForExistence(timeout:5))
        press("見せ場")
        press("連続再生")
        sleep(4)
        press("閉じる")
        press("もう一局")
        press("3番を右")
    }
}
