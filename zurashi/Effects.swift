import AVFoundation
#if os(iOS)
import UIKit
#endif

final class Effects {
    private var voices = [AVAudioPlayer]()
    func impact(_ action: Action, chain: Int) {
        #if os(iOS)
        let style: UIImpactFeedbackGenerator.FeedbackStyle
        if case .slide = action { style = .rigid }
        else { style = chain > 0 ? .heavy : .light }
        UIImpactFeedbackGenerator(style:style).impactOccurred()
        #endif
    }
    func fire(_ action:Action, chain:Int) {
        let pitch:Double, length:Double
        var rush = false
        switch action {
        case .slide: pitch = 145; length = 0.29; rush = true
        case .trigger: pitch = 580 + Double(chain)*110; length = 0.24
        case .land: pitch = 215; length = 0.11
        case .flip: pitch = 380; length = 0.13
        case .spawn: pitch = 710; length = 0.09
        }

        let n = Int(22050*length)
        var data = Data()
        func word<T:FixedWidthInteger>(_ v:T) {
            withUnsafeBytes(of:v.littleEndian){ data.append(contentsOf:$0) }
        }
        data.append(contentsOf:"RIFF".utf8)
        word(UInt32(36+n*2))
        data.append(contentsOf:"WAVEfmt ".utf8)
        word(UInt32(16)); word(UInt16(1)); word(UInt16(1))
        word(UInt32(22050)); word(UInt32(44100)); word(UInt16(2)); word(UInt16(16))
        data.append(contentsOf:"data".utf8); word(UInt32(n*2))
        var phase = 0.0
        for i in 0..<n {
            let t = Double(i)/Double(n)
            phase += 2 * .pi * pitch * (rush ? 0.55+2*t*t : 1.5-t)/22050
            let wave = rush ? (Double.random(in:-0.5...0.5)+sin(phase)*0.45)*sin(.pi*t) : sin(phase)*exp(-6*t)
            word(Int16(10500*wave))
        }
        voices.removeAll{!$0.isPlaying}
        if let voice = try? AVAudioPlayer(data:data) {
            voices.append(voice)
            voice.play()
        }
    }
}
