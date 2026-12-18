import SwiftUI
import Combine
import AVFoundation
import MediaPlayer
import UIKit

struct NatureSound: Identifiable, Equatable {
    let id: String, name: String, file: String, symbol: String
    static let all = [NatureSound(id:"rain", name:"Rain", file:"rain", symbol:"cloud.rain"), .init(id:"ocean", name:"Ocean", file:"oceanwaves", symbol:"water.waves"), .init(id:"forest", name:"Forest", file:"forest", symbol:"tree"), .init(id:"waterfall", name:"Waterfall", file:"waterfall", symbol:"drop"), .init(id:"white", name:"White Noise", file:"whitenoise", symbol:"waveform")]
}
@MainActor final class AudioPlayer: ObservableObject {
    @Published var playing = false
    @Published var error: String?
    private var player: AVAudioPlayer?
    private var observer: NSObjectProtocol?
    private var commands: [(MPRemoteCommand, Any)] = []
    init() {
        let center = MPRemoteCommandCenter.shared()
        commands = [ (center.playCommand, center.playCommand.addTarget { [weak self] _ in Task { @MainActor in self?.resume() }; return .success }), (center.pauseCommand, center.pauseCommand.addTarget { [weak self] _ in Task { @MainActor in self?.pause() }; return .success }) ]
        observer = NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object:nil, queue:.main) { [weak self] note in
            let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            if type == AVAudioSession.InterruptionType.began.rawValue { Task { @MainActor in self?.pause() } }
        }
    }
    func start(_ sound: NatureSound) {
        stop()
        do {
            guard let url = Bundle.main.url(forResource:sound.file, withExtension:"mp3", subdirectory:"Sounds") else { throw CocoaError(.fileNoSuchFile) }
            try AVAudioSession.sharedInstance().setCategory(.playback, mode:.default)
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf:url); player?.numberOfLoops = -1; player?.prepareToPlay()
            MPNowPlayingInfoCenter.default().nowPlayingInfo = [MPMediaItemPropertyTitle:sound.name, MPMediaItemPropertyArtist:"Nature Sounds TY"]
            resume()
        } catch { self.error = "Audio could not start. Please try again." }
    }
    func resume() { guard player != nil else { error = "Audio is unavailable."; return }; do { try AVAudioSession.sharedInstance().setActive(true); playing = player?.play() ?? false; updateRate() } catch { self.error = "Audio is unavailable." } }
    func pause() { player?.pause(); playing = false; updateRate() }
    func stop() { player?.stop(); player = nil; playing = false; MPNowPlayingInfoCenter.default().nowPlayingInfo = nil; try? AVAudioSession.sharedInstance().setActive(false, options:.notifyOthersOnDeactivation) }
    private func updateRate() { guard var info = MPNowPlayingInfoCenter.default().nowPlayingInfo else { return }; info[MPNowPlayingInfoPropertyPlaybackRate] = playing ? 1 : 0; MPNowPlayingInfoCenter.default().nowPlayingInfo = info }
}
struct Resource: Identifiable { var id: String { url }; let name: String, detail: String, url: String }
@main struct NatureSoundsTYApp: App {
    #if DEBUG
    init() {
        if ProcessInfo.processInfo.arguments.contains("--reset-welcome") {
            UserDefaults.standard.removeObject(forKey: "welcomeSeen")
        }
        if ProcessInfo.processInfo.arguments.contains("--reset-theme") {
            UserDefaults.standard.removeObject(forKey: "appearanceTheme")
        }
    }
    #endif

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--qa-accessibility-size") {
                MainView().dynamicTypeSize(.accessibility5)
            } else {
                MainView()
            }
            #else
            MainView()
            #endif
        }
    }
}


private enum ResourceScreen: String, Equatable {
    case sounds, appearance, hub, talk, find, learn, affirmations
    var title: String {
        switch self {
        case .sounds: return "Nature Sounds TY"
        case .appearance: return "Appearance"
        case .hub: return "You are loved."
        case .talk: return "Talk to Someone"
        case .find: return "Find Resources"
        case .learn: return "Learn More"
        case .affirmations: return "Affirmations"
        }
    }
}

private struct NatureTint {
    let pale: UInt32
    let vivid: UInt32
    let deep: UInt32

    static let rain = Self(pale: 0xd9efff, vivid: 0x76caff, deep: 0x124570)
    static let ocean = Self(pale: 0xcdf7f5, vivid: 0x59dece, deep: 0x09524f)
    static let forest = Self(pale: 0xdff4d3, vivid: 0xa4e487, deep: 0x284e25)
    static let waterfall = Self(pale: 0xeae3ff, vivid: 0xbda7ff, deep: 0x4a347a)
    static let whiteNoise = Self(pale: 0xffefcb, vivid: 0xffcd75, deep: 0x68400c)
    static let rose = Self(pale: 0xffe2ed, vivid: 0xff9cbc, deep: 0x7a2b53)

    static func color(_ rgb: UInt32) -> Color {
        Color(red: Double((rgb >> 16) & 255) / 255,
              green: Double((rgb >> 8) & 255) / 255,
              blue: Double(rgb & 255) / 255)
    }

    var wash: Color { Self.color(pale) }
    var highlight: Color { Self.color(vivid) }
    var shade: Color { Self.color(deep) }
}

private enum NatureTheme: String, CaseIterable, Identifiable {
    case daylight, meadow, lavender, dusk, midnight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .daylight: "Daylight"
        case .meadow: "Meadow"
        case .lavender: "Lavender"
        case .dusk: "Dusk"
        case .midnight: "Midnight (Original)"
        }
    }

    var paper: Color {
        let rgb: UInt32 = switch self {
        case .daylight: 0xfffcf5
        case .meadow: 0xfffae9
        case .lavender: 0xfff7fa
        case .dusk: 0x273247
        case .midnight: 0x0f2629
        }
        return NatureTint.color(rgb)
    }

    var accent: NatureTint {
        switch self {
        case .daylight: .rain
        case .meadow: .forest
        case .lavender, .dusk: .waterfall
        case .midnight: .rain
        }
    }

    var horizon: Color {
        switch self {
        case .daylight: NatureTint.ocean.wash
        case .meadow: NatureTint.whiteNoise.wash
        case .lavender: NatureTint.rose.wash
        case .dusk: NatureTint.color(0x374869)
        case .midnight: paper
        }
    }

    var isDark: Bool { self == .dusk || self == .midnight }
    var swatches: [Color] { [accent.highlight, paper, horizon] }

    var primaryInk: Color { isDark ? NatureTint.color(0xf5f9ff) : NatureTint.color(0x223b43) }
    var secondaryInk: Color { isDark ? NatureTint.color(0xc7d6e4) : NatureTint.color(0x476066) }
    var panel: Color {
        switch self {
        case .dusk: NatureTint.color(0x364159)
        case .midnight: NatureTint.color(0x192e31)
        default: .white
        }
    }

    func ink(_ tint: NatureTint) -> Color { isDark ? tint.highlight : tint.shade }
    func tile(_ tint: NatureTint) -> Color {
        switch self {
        case .dusk: tint.shade.opacity(0.42)
        case .midnight: tint.shade
        default: tint.highlight
        }
    }

    func card(_ tint: NatureTint) -> Color { isDark ? panel : tint.wash }
}

private extension NatureSound {
    // Rain and White Noise have much softer source artwork, so use a
    // stronger image and a lighter panel to match the visible texture on Forest.
    var isSoftArtwork: Bool { id == "rain" || id == "white" }
    func artworkOpacity(in theme: NatureTheme) -> Double {
        if isSoftArtwork { return theme.isDark ? 0.76 : 0.92 }
        return theme.isDark ? 0.55 : 0.70
    }
    func panelOpacity(in theme: NatureTheme) -> Double {
        isSoftArtwork ? (theme.isDark ? 0.80 : 0.68) : 0.84
    }

    var tint: NatureTint {
        switch id {
        case "rain": .rain
        case "ocean": .ocean
        case "forest": .forest
        case "waterfall": .waterfall
        default: .whiteNoise
        }
    }
}

// Match only a press beginning in the discreet footer. Observe touches
// at the window so SwiftUI's background and scroll hit testing cannot steal it.
private struct ResourcePressArea: UIViewRepresentable {
    var openResources: () -> Void

    final class Footer: UIView, UIGestureRecognizerDelegate {
        var openResources: (() -> Void)?
        private weak var gestureWindow: UIWindow?
        private lazy var press: UILongPressGestureRecognizer = {
            let gesture = UILongPressGestureRecognizer(target: self, action: #selector(didPress(_:)))
            gesture.minimumPressDuration = 0.9
            gesture.cancelsTouchesInView = false
            gesture.delegate = self
            return gesture
        }()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard gestureWindow !== window else { return }
            detach()
            window?.addGestureRecognizer(press)
            gestureWindow = window
        }

        func detach() {
            gestureWindow?.removeGestureRecognizer(press)
            gestureWindow = nil
        }

        func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard window != nil, !isHidden, openResources != nil else { return false }
            return bounds.contains(touch.location(in: self))
        }

        @objc private func didPress(_ gesture: UILongPressGestureRecognizer) {
            guard gesture.state == .began, window != nil,
                  bounds.contains(gesture.location(in: self)) else { return }
            openResources?()
        }
    }

    func makeUIView(context: Context) -> Footer {
        let footer = Footer()
        footer.backgroundColor = .clear
        return footer
    }

    func updateUIView(_ footer: Footer, context: Context) {
        footer.openResources = openResources
    }

    static func dismantleUIView(_ footer: Footer, coordinator: Void) { footer.detach() }
}

struct MainView: View {
    @StateObject private var audio = AudioPlayer()
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var colorContrast
    @AppStorage("welcomeSeen") private var welcomeSeen = false
    @AppStorage("appearanceTheme") private var theme: NatureTheme = .daylight
    @State private var welcome = false
    @State private var sound: NatureSound?
    @State private var page: ResourceScreen = .sounds
    @State private var affirmation = 0
    @State private var pending: Resource?

    private let pink = Color(red:0.96,green:0.66,blue:0.73), blue = Color(red:0.35,green:0.76,blue:0.91)
    private let teal = Color(red:0.12,green:0.34,blue:0.34)
    private let night = Color(red:0.06,green:0.15,blue:0.16)
    private var soundInk: Color { theme.primaryInk }
    private var paper: Color { theme.paper }
    private var supportingInk: Color { theme.secondaryInk }
    private var resourceTint: NatureTint {
        switch page {
        case .talk, .hub: .rose
        case .find: .ocean
        case .learn: .waterfall
        case .affirmations: .whiteNoise
        case .appearance, .sounds: .rain
        }
    }

    private let affirmations = ["You are loved.", "You deserve respect.", "You do not need to have everything figured out.", "Your identity is yours to explore.", "You deserve to feel safe."]
    private let resources = [
        Resource(name:"PFLAG", detail:"Find local support for you and your family. Even if your family isn’t ready, you deserve support.", url:"https://pflag.org/findachapter/"),
        .init(name:"CenterLink · LGBTQ+ centers", detail:"Find local community centers and services through a national network.", url:"https://www.lgbtqcenters.org/"),
        .init(name:"Transgender Law Center", detail:"Explore U.S. legal information and resources. Information is not individual legal advice.", url:"https://transgenderlawcenter.org/get-help/"),
        .init(name:"REFUGE Restrooms", detail:"Community-submitted restroom listings; accuracy and safety aren’t guaranteed.", url:"https://www.refugerestrooms.org/")
    ]
    private let learning = [
        Resource(name:"Gender identity and pronouns · Trevor Project", detail:"Explore gender identities, expression, and pronouns at your own pace.", url:"https://www.thetrevorproject.org/resources/article/understanding-gender-identities-and-pronouns/"),
        .init(name:"Coming Out Handbook · Trevor Project", detail:"Explore identity and decide if, when, or how coming out feels right for you.", url:"https://www.thetrevorproject.org/resources/guide/the-coming-out-handbook/"),
        .init(name:"LGBTQ+ students · Glisten", detail:"Find youth-focused school resources, peer support, and information about inclusion.", url:"https://glisten.org/resources/resources-lgbtqi-youth/"),
        .init(name:"Transgender and nonbinary FAQ · HRC", detail:"Get answers to common questions from the Human Rights Campaign.", url:"https://www.hrc.org/resources/transgender-and-non-binary-faq"),
        .init(name:"LGBTQ+ youth resource library · Trevor Project", detail:"Explore more guides on identity, relationships, and mental health.", url:"https://www.thetrevorproject.org/resources/")
    ]

    var body: some View {
        ZStack {
            if page == .sounds { soundscape }
            else { resourceScreen }
            if phase != .active { privacyCover }
        }
        // The explicit app theme does not change the device appearance.
        .preferredColorScheme(theme.isDark ? .dark : .light)
        .onAppear { if !welcomeSeen && phase == .active { welcome = true } }
        .onChange(of: phase) { _, value in
            if value != .active { leaveResources(); welcome = false }
            else if !welcomeSeen { welcome = true }
        }
        .sheet(isPresented: $welcome) { welcomeSheet }
        .alert("Audio", isPresented: Binding(get: { audio.error != nil }, set: { if !$0 { audio.error = nil } })) {
            Button("OK") { audio.error = nil }
        } message: { Text(audio.error ?? "") }
        .alert("Open external website?", isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }), presenting: pending) { resource in
            Button("Open website") {
                if phase == .active, let url = URL(string: resource.url), url.scheme == "https" {
                    UIApplication.shared.open(url)
                }
                pending = nil
            }
            Button("Cancel", role: .cancel) { pending = nil }
        } message: { resource in
            Text("External browsing may be recorded in your browser history or by your device or network. Only open this website if it feels safe to do so.") +
            Text("\n\n" + (URL(string: resource.url)?.host ?? resource.name))
        }
    }

    private var privacyCover: some View {
        night.ignoresSafeArea()
            .overlay(Text("Nature Sounds TY").font(.title2.weight(.semibold)).foregroundStyle(.white))
            .accessibilityHidden(true)
    }

    private var welcomeSheet: some View {
        ScrollView {
            VStack(spacing: 24) {
                Image(systemName:"heart.fill").font(.system(size:64))
                    .foregroundStyle(LinearGradient(colors:[blue,pink,.white,pink,blue],startPoint:.top,endPoint:.bottom))
                    .accessibilityHidden(true)
                Text("Welcome to Nature Sounds TY").font(.largeTitle.bold()).multilineTextAlignment(.center)
                Text("A quiet space to relax, find support and be yourself.").font(.title3).multilineTextAlignment(.center)
                Divider()
                Text("Enjoy calming nature sounds whenever you need a moment of peace.")
                Text("To access LGBTQ+ resources, affirmations and support, press and hold the bottom of the main screen for one second.")
                Text("No account is required. Visiting external websites may leave browsing records.").font(.footnote).foregroundStyle(.secondary)
                Button { welcomeSeen = true; welcome = false } label: {
                    Text("Get started").font(.headline).frame(maxWidth:.infinity).padding(12)
                }.buttonStyle(.borderedProminent).tint(teal)
                Text("With VoiceOver or Switch Control, activate More options at the bottom of the sounds screen.").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }.padding(28).frame(maxWidth:520).frame(maxWidth:.infinity)
        }
        .background(Color(red:0.96,green:0.98,blue:0.99))
        .environment(\.colorScheme, .light)
        .overlay { if phase != .active { privacyCover } }
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(!welcomeSeen)
    }

    private var soundscape: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                if sound != nil { soundIcon("chevron.left", label: "Back") { audio.stop(); sound = nil } }
                Spacer(minLength: 0)
                soundIcon("paintpalette", label: "Appearance") { page = .appearance }
            }.padding(.horizontal, 22).padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let current = sound { nowPlaying(current) }
                    else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("SOUNDSCAPES").font(.caption.weight(.heavy)).tracking(2.8).foregroundStyle(soundInk).accessibilityHidden(true)
                            Text("Nature Sounds TY").font(.largeTitle.weight(.bold)).accessibilityAddTraits(.isHeader)
                            Text("A quiet moment, whenever you need it.").font(.body).foregroundStyle(supportingInk)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 16)
                        ForEach(NatureSound.all) { item in soundRow(item) }
                    }
                }
                .padding(.horizontal, 22).padding(.vertical, 12)
                .frame(maxWidth: 620).frame(maxWidth: .infinity)
            }
            if sound == nil {
                ResourcePressArea(openResources: openHub)
                    .frame(height: 64)
                    .accessibilityElement(children: .ignore)
                    .accessibilityIdentifier("support.longPress")
                    .accessibilityLabel("More options")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { openHub() }
            }
        }
        .foregroundStyle(soundInk)
        .background {
            GeometryReader { size in
                let tint = sound?.tint ?? theme.accent
                ZStack(alignment: .topTrailing) {
                    if let current = sound, let artwork = UIImage(named: current.id) {
                        // Playback pages should feel like distinct places rather
                        // than a muted tint. Keep the top navigation readable.
                        LinearGradient(colors: [theme.isDark ? theme.horizon : tint.wash, paper, theme.horizon],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        Image(uiImage: artwork).resizable().scaledToFill()
                            .frame(width: size.size.width, height: size.size.height)
                            .clipped().opacity(current.artworkOpacity(in: theme))
                        LinearGradient(colors: [paper.opacity(theme.isDark ? 0.60 : 0.65), .clear],
                                       startPoint: .top, endPoint: .bottom)
                            .frame(height: 140)
                    } else if theme == .midnight {
                        paper
                        if let artwork = UIImage(named: sound?.id ?? "home") {
                            Image(uiImage: artwork).resizable().scaledToFill()
                                .frame(width: size.size.width, height: size.size.height).clipped()
                        }
                        LinearGradient(colors: [tint.shade.opacity(0.94), paper.opacity(0.87), paper],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    } else {
                        LinearGradient(colors: [theme.isDark ? theme.horizon : tint.wash, paper, theme.horizon],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                        if !theme.isDark {
                            Circle()
                                .fill(RadialGradient(colors: [.white, .white.opacity(0)],
                                                     center: .center, startRadius: 10, endRadius: 145))
                                .frame(width: 290, height: 290)
                                .offset(x: 80, y: -95)
                        }
                    }
                }.accessibilityHidden(true).allowsHitTesting(false)
            }.ignoresSafeArea()
        }
    }

    private func soundIcon(_ icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.title3.weight(.semibold))
                .frame(width: 48, height: 48)
                .background(theme.panel.opacity(0.94), in: Circle())
                .overlay(Circle().strokeBorder(soundInk.opacity(0.18)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func soundRow(_ item: NatureSound) -> some View {
        let tint = item.tint
        return Button { sound = item; audio.start(item) } label: {
            HStack(spacing: 14) {
                Image(systemName: item.symbol).font(.title3.weight(.semibold))
                    .frame(width: 44, height: 44)
                    .foregroundStyle(theme.ink(tint))
                    .background(theme.tile(tint), in: RoundedRectangle(cornerRadius: 13))
                    .accessibilityHidden(true)
                Text(item.name).font(.headline).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "play.fill").font(.footnote.weight(.bold)).foregroundStyle(theme.ink(tint)).accessibilityHidden(true)
            }
            .padding(12).frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(theme.card(tint), in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(theme.ink(tint).opacity(0.24)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.name)
        .accessibilityHint("Starts a looping soundscape.")
    }

    private func nowPlaying(_ current: NatureSound) -> some View {
        let tint = current.tint
        return VStack(spacing: 18) {
            Text("NOW PLAYING").font(.caption.weight(.heavy)).tracking(2.5).foregroundStyle(theme.ink(tint)).accessibilityHidden(true)
            Text(current.name).font(.largeTitle.bold()).multilineTextAlignment(.center).accessibilityAddTraits(.isHeader)
            Image(systemName: current.symbol)
                .font(.system(size: 52, weight: .medium)).foregroundStyle(theme.ink(tint))
                .frame(width: 110, height: 110)
                .background(theme.card(tint), in: Circle())
                .accessibilityHidden(true)
            Button { if audio.playing { audio.pause() } else { audio.resume() } } label: {
                Label(audio.playing ? "Pause" : "Play", systemImage: audio.playing ? "pause.fill" : "play.fill")
                    .font(.title3.bold()).padding(.horizontal, 26).padding(.vertical, 14)
                    .frame(minHeight: 48)
                    .foregroundStyle(tint.shade)
                    .background(tint.highlight, in: Capsule())
            }.buttonStyle(.plain).accessibilityLabel(audio.playing ? "Pause \(current.name)" : "Play \(current.name)")
            Text(audio.playing ? "Loops until you pause" : "Paused")
                .font(.subheadline).foregroundStyle(soundInk)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 26).padding(.horizontal, 12)
        .background(theme.panel.opacity(reduceTransparency || colorContrast == .increased ? 1 : current.panelOpacity(in: theme)),
                    in: RoundedRectangle(cornerRadius: 28))
            .overlay(RoundedRectangle(cornerRadius: 28).strokeBorder(theme.ink(tint).opacity(0.14)))
    }

    private var resourceScreen: some View {
        VStack(spacing: 0) {
            resourceToolbar
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    resourceHeading
                    resourceContent
                }
                .padding(.horizontal, 22).padding(.vertical, 20)
                .frame(maxWidth: 650).frame(maxWidth: .infinity, alignment: .center)
            }.id(page)
        }
        .foregroundStyle(soundInk)
        .background {
            LinearGradient(colors: [paper, theme.isDark ? theme.panel : resourceTint.wash, theme.horizon],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        }
    }

    private var resourceToolbar: some View {
        HStack(spacing: 10) {
            if page != .appearance && page != .hub {
                Button { page = .hub; pending = nil } label: {
                    Image(systemName: "chevron.left").font(.headline).frame(width: 48, height: 48)
                }.buttonStyle(.plain).accessibilityLabel("Back")
            }
            Spacer(minLength: 0)
            Button { leaveResources() } label: {
                Label("Sounds", systemImage: "waveform")
                    .font(.subheadline.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 8)
                    .frame(minHeight: 48)
                    .foregroundStyle(theme.ink(resourceTint))
                    .background(theme.card(resourceTint), in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Home")
            .accessibilityHint("Returns to the sound screen.")
            .accessibilityIdentifier("support.exit")
        }
        .padding(.horizontal, 22).padding(.vertical, 4)
        .background(paper.opacity(0.92))
    }

    private var resourceHeading: some View {
        VStack(alignment: .leading, spacing: 8) {
            if page == .hub {
                Text("SUPPORT & RESOURCES").font(.caption.weight(.heavy)).tracking(1.6)
                    .foregroundStyle(theme.ink(resourceTint))
            }
            Text(page.title).font(.largeTitle.weight(.bold)).accessibilityAddTraits(.isHeader)
            switch page {
            case .hub: Text("Find LGBTQ+ support, information, or a moment of encouragement. Start wherever you need.")
            case .talk: Text("Find someone to listen. The options below serve people in the United States.")
            case .find: Text("Find community, practical help, and information about your rights.")
            case .learn: Text("Take things at your own pace. You don’t have to have all the answers.")
            case .affirmations: Text("A little reminder, whenever you need it.")
            case .appearance: Text("Nature Sounds TY · \(installedVersion)")
            case .sounds: EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background {
            LinearGradient(colors: theme.isDark ? [theme.panel, paper] : [resourceTint.wash, page == .hub ? (theme == .daylight ? NatureTint.whiteNoise.wash : theme.horizon) : Color.white],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .clipShape(RoundedRectangle(cornerRadius: 24))
        }
    }

    @ViewBuilder private var resourceContent: some View {
        switch page {
        case .appearance:
            themeMenu
            Button {
                pending = Resource(name: "Privacy Policy", detail: "", url: "https://tatiang.github.io/NatureSoundsTY/privacy-ios.html")
            } label: {
                Label("Privacy Policy", systemImage: "hand.raised")
                    .frame(minHeight: 44)
            }
            .foregroundStyle(soundInk)
            .accessibilityHint("Asks before opening in your browser; visits may appear in browser history.")
            .accessibilityIdentifier("appearance.privacyPolicy")
            importantInformation
        case .hub:
            card("Talk to Someone", "Chat, text, or call a counselor or peer.", "message.fill", badge: "24/7 U.S. options", isLink: false) { page = .talk }
            card("Find Resources", "Community centers, safer restrooms, and rights.", "map", badge: nil, isLink: false) { page = .find }
            card("Learn More", "Explore gender identity, pronouns, and allyship.", "book", badge: nil, isLink: false) { page = .learn }
            card("Affirmations", "A moment for yourself.", "heart", badge: nil, isLink: false) { affirmation = 0; page = .affirmations }
            infoBox("Use Sounds anytime to leave this section. Nature Sounds TY doesn’t save your resource history. External sites and networks may keep records.", icon: "lock")
            importantInformation
        case .talk:
            resourceCard(.init(name: "The Trevor Project", detail: "24/7 U.S. crisis support for LGBTQ+ young people ages 13–24. Chat, text, and phone options.", url: "https://www.thetrevorproject.org/get-help/"), "message")
            resourceCard(.init(name: "Trans Lifeline", detail: "Trans-led peer support for trans and questioning people. Check current hotline hours; not 24/7.", url: "https://translifeline.org/hotline/"), "phone")
            resourceCard(.init(name: "988 Lifeline", detail: "24/7 general U.S. crisis support. Call or text 988, or chat online.", url: "https://988lifeline.org/"), "phone")
            infoBox("In immediate danger, contact local emergency services. Support services have their own privacy policies.", icon: "info.circle")
        case .find:
            ForEach(resources) { resourceCard($0, "map") }
        case .learn:
            ForEach(learning) { resourceCard($0, "book") }
        case .affirmations:
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: "heart.fill").foregroundStyle(theme.ink(resourceTint)).accessibilityHidden(true)
                Text(affirmations[affirmation]).font(.title.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
                Text("\(affirmation + 1) of \(affirmations.count)").font(.footnote.monospacedDigit()).foregroundStyle(supportingInk)
            }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.card(.whiteNoise), in: RoundedRectangle(cornerRadius: 22))
                .accessibilityElement(children: .contain)
            Button { affirmation = (affirmation + 1) % affirmations.count } label: {
                Label("Next affirmation", systemImage: "arrow.right").padding(.vertical, 8).frame(minHeight: 48)
            }
            .buttonStyle(.borderedProminent)
            .tint(resourceTint.shade)
        case .sounds: EmptyView()
        }
    }

    private var themeMenu: some View {
        Menu {
            ForEach(NatureTheme.allCases) { choice in
                Button {
                    theme = choice
                } label: {
                    if theme == choice { Label(choice.title, systemImage: "checkmark") }
                    else { Text(choice.title) }
                }
                .accessibilityAddTraits(theme == choice ? .isSelected : [])
            }
        } label: {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                : AnyLayout(HStackLayout(spacing: 12))
            layout {
                Image(systemName: "paintpalette")
                    .font(.headline).foregroundStyle(theme.ink(theme.accent))
                    .accessibilityHidden(true)
                Text("Theme").font(.headline)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 4) }
                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        ForEach(Array(theme.swatches.enumerated()), id: \.offset) { _, swatch in
                            Circle().fill(swatch)
                                .overlay(Circle().strokeBorder(theme.ink(theme.accent).opacity(0.25)))
                                .frame(width: 12, height: 12)
                        }
                    }.accessibilityHidden(true)
                    Text(theme.title).foregroundStyle(supportingInk)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.weight(.semibold)).accessibilityHidden(true)
                }
            }
            .padding(14).frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .background(theme.panel.opacity(0.96), in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(theme.ink(theme.accent).opacity(0.18)))
        }
        .foregroundStyle(soundInk)
        .accessibilityLabel("Theme")
        .accessibilityValue(theme.title)
        .accessibilityIdentifier("appearance.theme")
    }

    private var importantInformation: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Important Information", systemImage: "info.circle")
                .font(.headline)
                .foregroundStyle(soundInk)
                .accessibilityAddTraits(.isHeader)
            Text("Nature Sounds TY provides relaxing sounds and general informational resources. It is not a medical, mental-health, legal, or emergency service and does not replace professional advice or care.")
            Text("External resources are independently operated and may change. Their availability, privacy, and accuracy are not guaranteed.")
            Text("If you are in immediate danger, contact local emergency services. Listen at a comfortable volume and do not use sounds when they could distract you from your surroundings.")
        }
        .font(.footnote)
        .foregroundStyle(supportingInk)
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("importantInformation")
    }

    private func infoBox(_ copy: String, icon: String) -> some View {
        Label {
            Text(copy).font(.footnote).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: icon).accessibilityHidden(true)
        }
        .foregroundStyle(supportingInk).padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: 14))
    }

    private func card(_ title: String, _ detail: String, _ icon: String, badge: String?, isLink: Bool, action: @escaping () -> Void) -> some View {
        let tint: NatureTint = switch icon {
        case "message.fill", "message", "phone": .rose
        case "map": .ocean
        case "book": .waterfall
        case "heart": .whiteNoise
        default: resourceTint
        }
        return Button(action: action) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
                                                       : AnyLayout(HStackLayout(alignment: .center, spacing: 14))
            layout {
                Image(systemName: icon).font(.headline).frame(width: 44, height: 44)
                    .foregroundStyle(theme.ink(tint))
                    .background(theme.tile(tint), in: RoundedRectangle(cornerRadius: 13))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    if let badge {
                        Text(badge).font(.caption.weight(.semibold))
                            .foregroundStyle(theme.ink(tint))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(title).font(.headline).fixedSize(horizontal: false, vertical: true)
                    Text(detail).font(.subheadline).foregroundStyle(supportingInk).fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize {
                    Image(systemName: isLink ? "arrow.up.right" : "chevron.right")
                        .font(.caption.weight(.semibold)).foregroundStyle(supportingInk).accessibilityHidden(true)
                }
            }
            .padding(14).frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(theme.card(tint), in: RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(theme.ink(tint).opacity(0.18)))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("resource.card." + title)
        .accessibilityHint(isLink ? "Asks before opening in your browser." : "")
    }

    private func resourceCard(_ resource: Resource, _ icon: String) -> some View {
        card(resource.name, resource.detail, icon, badge: nil, isLink: true) { pending = resource }
    }
    private func openHub() {
        guard phase == .active, !welcome, page == .sounds, sound == nil else { return }
        page = .hub
    }
    private func leaveResources() { page = .sounds; affirmation = 0; pending = nil }
    private var installedVersion: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown" }
}
