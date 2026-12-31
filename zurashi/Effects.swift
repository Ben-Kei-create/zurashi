import AVFoundation
#if os(iOS)
import UIKit
import SwiftUI
#endif

final class Effects {
    private var voices = [AVAudioPlayer]()
    private var samples = [String: Data]()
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
        var taps = 1
        switch action {
        case .slide: pitch = 145; length = 0.29; rush = true
        case .trigger(_, let item):
            let step = Double(min(chain, 6)) * 60
            switch item {
            case .erase: pitch = 180; length = 0.25; rush = true
            case .twin: pitch = 490 + step; length = 0.24; taps = 2
            case .steal: pitch = 620 + step; length = 0.26; taps = 3
            default:
                rush = item.sweep != nil
                pitch = rush ? 95 : 580 + step
                length = rush ? 0.46 : 0.24
            }
        case .land: pitch = 215; length = 0.11
        case .flip(let ids):
            taps = min(6, max(1, ids.count))
            pitch = 380
            length = 0.10 + 0.03 * Double(taps - 1)
        case .spawn: pitch = 710; length = 0.09
        }

        render(pitch,length,rush,taps)
    }
    func openingCue(_ index: Int) {
        if index == 3 { render(176,0.19,false,1) }
        else { render(140 + Double(index)*65,0.14,true,1) }
    }
    func result(_ diff: Int) {
        render(diff > 0 ? 760 : diff < 0 ? 165 : 340, 0.49, diff < 0, diff > 0 ? 4 : 1)
    }
    private func render(_ pitch: Double, _ length: Double, _ rush: Bool, _ taps: Int) {
        let key = "\(pitch)-\(length)-\(rush)-\(taps)"
        if let data = samples[key] { play(data); return }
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
            let tap = i * taps / n
            let t = Double(i * taps % n) / Double(n)
            if tap > 0 && (i-1) * taps / n != tap { phase = 0 }
            phase += 2 * .pi * (pitch + 42 * Double(tap)) * (rush ? 0.55+2*t*t : 1.5-t)/22050
            let wave = rush ? (Double.random(in:-0.5...0.5)+sin(phase)*0.45)*sin(.pi*t) : sin(phase)*exp(-6*t)
            word(Int16(10500*wave))
        }
        samples[key] = data
        play(data)
    }

    private func play(_ data: Data) {
        voices.removeAll{!$0.isPlaying}
        if let voice = try? AVAudioPlayer(data:data) {
            voice.volume = Float(UserDefaults.standard.object(forKey:"fxVolume") as? Double ?? 0.8)
            voices.append(voice)
            voice.play()
        }
    }
}

#if os(iOS)
@MainActor final class MusicLoop {
    private var player: AVAudioPlayer?
    func update(active: Bool, volume: Double) {
        guard active, volume > 0 else { player?.pause(); return }
        if player == nil, let asset = NSDataAsset(name:"Pulse") {
            player = try? AVAudioPlayer(data:asset.data)
            player?.numberOfLoops = -1
        }
        player?.volume = Float(volume)
        if player?.isPlaying == false { player?.play() }
    }
}
#endif
