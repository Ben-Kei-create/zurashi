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
        press("設定")
        XCTAssertTrue(app.navigationBars["設定"].waitForExistence(timeout:3))
        press("閉じる")
        XCTAssertFalse(app.buttons["強い"].exists)
        press("1P")
        press("モード選択に戻る")
        press("1P")
        press("やさしい")
        press("スタート")
        press("3番を右")
        press("3行3列")
        press("対局へ")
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
        press("1P")
        press("強い")
        press("スタート")
        press("キャンセル")
        press("つづきから")
        XCTAssertTrue(app.buttons["CPU・やさしい"].waitForExistence(timeout:3))
        press("直前の一手を再生")
        press("次の手")
        sleep(2)
        press("閉じる")
        press("遊び方・戦績")
        press("アイテム図鑑")
        XCTAssertTrue(app.navigationBars["アイテム図鑑"].waitForExistence(timeout:3))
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
        press("2P")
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
        sleep(2)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["ふたり対戦"].waitForExistence(timeout:5))
        press("メニュー")
        press("対局をリフレッシュ")
        press("終了してタイトルへ")
        XCTAssertTrue(app.buttons["2P ふたり対戦"].waitForExistence(timeout:4))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["1P CPU対戦"].waitForExistence(timeout:4))
        XCTAssertFalse(app.buttons["強い"].exists)
        press("2P")
        XCTAssertTrue(app.buttons["ふたり対戦"].waitForExistence(timeout:4))
    }
}
