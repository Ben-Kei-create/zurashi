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
        case .flip: return // Timed by Playback for each landing.
        case .cast, .link: pitch = 810; length = 0.16; taps = 2
        case .spawn: pitch = 710; length = 0.09
        }

        render(pitch,length,rush,taps)
    }
    @MainActor func tipImpact() {
        #if os(iOS)
        guard UserDefaults.standard.object(forKey:"haptic") as? Bool ?? true else { return }
        UIImpactFeedbackGenerator(style:.soft).impactOccurred(intensity:0.45)
        #endif
    }
    func menuFlip() {
        guard UserDefaults.standard.object(forKey:"sound") as? Bool ?? true else { return }
        render(285,0.115,false,1,kind:"tap")
    }
    func menuSwipe() {
        guard UserDefaults.standard.object(forKey:"sound") as? Bool ?? true else { return }
        render(130,0.26,true,1,kind:"menuSwipe")
    }
    func pop() {
        guard UserDefaults.standard.object(forKey:"sound") as? Bool ?? true else { return }
        render(480,0.125,false,1,kind:"pop")
    }
    func contact(_ index: Int, last: Bool) {
        render(310 + 32*Double(index),last ? 0.14 : 0.085,false,1,kind:last ? "finish" : "tap")
    }
    @MainActor func accent(_ accent:TurnAccent, sound:Bool, haptic:Bool) {
        if sound {
            render(accent.comeback ? 185 : 255,accent.comeback ? 0.34 : 0.22,false,1,kind:"accent")
        }
        #if os(iOS)
        if haptic {
            let impact = UIImpactFeedbackGenerator(style:accent.comeback ? .heavy : .rigid)
            impact.impactOccurred(intensity:accent.comeback ? 0.85 : 0.58)
        }
        #endif
    }
    func openingCue(_ index: Int) {
        if index == 3 { render(176,0.19,false,1) }
        else { render(140 + Double(index)*65,0.14,true,1) }
    }
    func result(_ diff: Int) {
        render(diff > 0 ? 760 : diff < 0 ? 165 : 340, 0.49, diff < 0, diff > 0 ? 4 : 1)
    }
    private func render(_ pitch: Double, _ length: Double, _ rush: Bool, _ taps: Int, kind: String = "default") {
        let key = "\(kind)-\(pitch)-\(length)-\(rush)-\(taps)"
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
            let wave: Double
            if kind == "accent" {
                // A short wooden strike with a descending body and a delayed rim click.
                phase += 2 * .pi * pitch * (0.62 + 1.6 * exp(-19*t)) / 22050
                let body = sin(phase) * exp(-5*t) * (1-exp(-130*t))
                let edge = 0.45 * sin(phase*4.35) * exp(-32*t)
                let u = max(0,t-0.23)
                let rim = 0.52 * sin(2 * .pi * 1260 * u * length) * exp(-18*u)
                wave = body + edge + rim
            } else if kind == "pop" {
                phase += 2 * .pi * pitch * (0.58 + 1.3 * (1 - exp(-9*t))) / 22050
                wave = sin(phase) * (1-exp(-90*t)) * exp(-6*t)
            } else if kind == "finish" || kind == "tap" {
                phase += 2 * .pi * pitch * (1 + 0.45 * exp(-28*t)) / 22050
                let click = 0.46 * sin(phase*3.18) * exp(-20*t)
                let body = 0.78 * sin(phase) * exp(-7*t)
                let bass = kind == "finish" ? 0.48 * sin(phase*0.53) * exp(-6*t) : 0
                wave = click + body + bass
            } else {
                phase += 2 * .pi * (pitch + 42 * Double(tap)) * (rush ? 0.55+2*t*t : 1.5-t)/22050
                wave = rush ? (Double.random(in:-0.5...0.5)+sin(phase)*0.45)*sin(.pi*t) : sin(phase)*exp(-6*t)
            }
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
