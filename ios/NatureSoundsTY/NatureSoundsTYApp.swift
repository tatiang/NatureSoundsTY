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

struct MainView: View {
    @StateObject private var audio = AudioPlayer()
    @Environment(\.scenePhase) private var phase
    @AppStorage("welcomeSeen") private var welcomeSeen = false
    @State private var welcome = false
    @State private var sound: NatureSound?
    @State private var page = "home"
    @State private var affirmation = 0
    @State private var pending: Resource?
    private var installedVersion: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown" }
    private let pink = Color(red:0.96,green:0.66,blue:0.73), blue = Color(red:0.35,green:0.76,blue:0.91)
    private let affirmations = ["You are loved.", "You deserve respect.", "You do not need to have everything figured out.", "Your identity is yours to explore.", "You deserve to feel safe."]
    private let resources = [Resource(name:"PFLAG", detail:"Support for LGBTQ+ people and families", url:"https://pflag.org/"), .init(name:"LGBTQ+ centers",detail:"Find community organizations",url:"https://www.lgbtqcenters.org/"), .init(name:"Transgender Law Center",detail:"Rights and advocacy",url:"https://transgenderlawcenter.org/"), .init(name:"REFUGE Restrooms",detail:"Find restrooms",url:"https://www.refugerestrooms.org/")]
    private let learning = [Resource(name:"Gender identity",detail:"Information and resources",url:"https://www.hrc.org/resources/transgender-and-non-binary-faq"), .init(name:"Pronouns and inclusion",detail:"Educational resources",url:"https://glisten.org/resources/allyship-101/"), .init(name:"LGBTQ+ youth",detail:"Support and education",url:"https://www.thetrevorproject.org/resources/")]
    var body: some View {
        GeometryReader { geo in
            ZStack {
                let imageName = page == "home" ? (sound?.id ?? "home") : "hub"
                LinearGradient(colors: [Color(red:0.91,green:0.96,blue:0.98), Color(red:0.75,green:0.87,blue:0.87)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
                    .accessibilityHidden(true)
                if let artwork = UIImage(named: imageName) {
                    Image(uiImage: artwork).resizable().scaledToFill().frame(width:geo.size.width,height:geo.size.height)
                        .clipped().accessibilityHidden(true)
                }
                if phase != .active { Color(red:0.92,green:0.95,blue:0.96).overlay(Text("Nature Sounds TY").font(.title)) }
                else { VStack(spacing:16) {
                    if page == "home" { home }
                    else { hub }
                }.padding(24).frame(maxWidth:650).frame(maxWidth:.infinity,maxHeight:.infinity) }
            }
        }
        .preferredColorScheme(.light)
        .overlay {
            // Mask a still-visible sheet immediately while the system takes a
            // privacy snapshot; the scene-phase handler separately dismisses it.
            if phase != .active {
                Color(red:0.92,green:0.95,blue:0.96).ignoresSafeArea()
                    .overlay(Text("Nature Sounds TY").font(.title)).accessibilityHidden(true)
            }
        }
        .onAppear { if !welcomeSeen { welcome = true } }
        .onChange(of:phase) { _, value in if value != .active { page = "home"; pending = nil; welcome = false } else if !welcomeSeen { welcome = true } }
        .sheet(isPresented:$welcome) {
            ScrollView {
                VStack(spacing:24) {
                    Image(systemName:"heart.fill").font(.system(size:64)).foregroundStyle(LinearGradient(colors:[blue,pink,.white,pink,blue],startPoint:.top,endPoint:.bottom)).accessibilityHidden(true)
                    Text("Welcome to Nature Sounds TY").font(.largeTitle.bold()).multilineTextAlignment(.center)
                    Text("A quiet space to relax, find support and be yourself.").font(.title3).multilineTextAlignment(.center)
                    Divider()
                    Text("Enjoy calming nature sounds whenever you need a moment of peace.")
                    Text("To access LGBTQ+ resources, affirmations and support, press and hold the bottom of the main screen for one second.")
                    Text("No account is required. Visiting external websites may leave browsing records.").font(.footnote).foregroundStyle(.secondary)
                    Button { welcomeSeen = true; welcome = false } label: { Text("Get started").font(.headline).frame(maxWidth:.infinity).padding(12) }.buttonStyle(.borderedProminent).tint(Color(red:0.16,green:0.31,blue:0.39))
                    Text("You can find these instructions again under About.").font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.padding(28).frame(maxWidth:520).frame(maxWidth:.infinity)
            }.background(Color(red:0.96,green:0.98,blue:0.99))
                .overlay {
                    if phase != .active {
                        Color(red:0.92,green:0.95,blue:0.96).ignoresSafeArea()
                            .overlay(Text("Nature Sounds TY").font(.title)).accessibilityHidden(true)
                    }
                }
                .presentationDragIndicator(.visible).interactiveDismissDisabled(!welcomeSeen)
        }
        .alert("Audio", isPresented: Binding(get:{audio.error != nil},set:{if !$0 { audio.error = nil }})) { Button("OK") { audio.error = nil } } message: { Text(audio.error ?? "") }
        .confirmationDialog("Open external website?",isPresented:Binding(get:{pending != nil},set:{if !$0 { pending = nil }}),titleVisibility:.visible,presenting:pending) { r in Button("Open website") { if let url = URL(string:r.url) { UIApplication.shared.open(url) }; pending = nil }; Button("Cancel",role:.cancel) { pending = nil } } message: { _ in Text("External browsing may be recorded by your device or network.") }
    }
    var home: some View { Group {
        HStack { if sound != nil { Button { audio.stop(); sound = nil } label:{ Image(systemName:"chevron.left").font(.title2).frame(minWidth:44,minHeight:44).background(.regularMaterial,in:Circle()) }.accessibilityLabel("Back") }; Spacer(); Button { page = "about" } label:{ Image(systemName:"info.circle").font(.title2).frame(minWidth:44,minHeight:44).background(.regularMaterial,in:Circle()) }.accessibilityLabel("About") }.foregroundStyle(.primary)
        Text(sound?.name ?? "Nature Sounds TY").font(.largeTitle.bold()).multilineTextAlignment(.center).padding(12).background(.regularMaterial,in:RoundedRectangle(cornerRadius:20))
        if let sound { Spacer(); Button { if audio.playing { audio.pause() } else { audio.resume() } } label:{ Image(systemName:audio.playing ? "pause.circle.fill" : "play.circle.fill").font(.system(size:90)).foregroundStyle(Color.primary).padding(20).background(.regularMaterial,in:Circle()) }.accessibilityLabel(audio.playing ? "Pause \(sound.name)" : "Play \(sound.name)"); Spacer() }
        else { ScrollView { VStack(spacing:12) { ForEach(NatureSound.all) { item in Button { sound = item; audio.start(item) } label:{ Label(item.name,systemImage:item.symbol).font(.title2.weight(.medium)).frame(maxWidth:.infinity,minHeight:52).padding(8).background(.regularMaterial,in:RoundedRectangle(cornerRadius:22)) }.buttonStyle(.plain) } } }; Color.clear.frame(height:90).contentShape(Rectangle()).onLongPressGesture(minimumDuration:0.9) { page = "hub" }.accessibilityIdentifier("support.longPress").accessibilityLabel("Open support resources").accessibilityAddTraits(.isButton).accessibilityAction { page = "hub" } }
    } }
    var hub: some View { Group {
        HStack { Button { page = page == "hub" || page == "about" ? "home" : "hub" } label:{ Label("Back",systemImage:"chevron.left").padding(8).frame(minHeight:44).background(.regularMaterial,in:Capsule()) }; Spacer(); Button { page = "home"; pending = nil } label:{ Label("Home",systemImage:"house").padding(8).frame(minHeight:44).background(.regularMaterial,in:Capsule()) } }.font(.headline)
        ScrollView { VStack(spacing:16) {
            Text(page == "about" ? "About" : page == "hub" ? "You are loved." : page).font(.largeTitle.bold()).multilineTextAlignment(.center)
            switch page {
            case "about": Text("Nature Sounds TY \(installedVersion)\nPress and hold the bottom of the main screen for one second to open support resources. No account or analytics. External websites may leave records.").padding(); card("Resources", "Open the support hub", "heart",pink) { page = "hub" }; Button("Show welcome instructions") { welcome = true }
            case "hub": card("Talk to Someone","Text and phone support","phone.fill",pink) { page = "Talk to Someone" }; card("Find Resources","Centers, restrooms, rights and laws","binoculars.fill",blue) { page = "Find Resources" }; card("Learn More","Gender identity, pronouns, LGBTQ+ history","book.fill",pink) { page = "Learn More" }; card("Affirmations", "A moment for yourself", "heart.fill",blue) { page = "Affirmations" }
            case "Talk to Someone": Text("Support services have their own privacy policies. In immediate danger, contact local emergency services.").padding(); resourceCard(.init(name:"The Trevor Project",detail:"LGBTQ+ youth support",url:"https://www.thetrevorproject.org/get-help/")); resourceCard(.init(name:"988 Lifeline",detail:"US crisis support",url:"https://988lifeline.org/"))
            case "Find Resources": ForEach(resources) { resourceCard($0) }
            case "Learn More": ForEach(learning) { resourceCard($0) }
            case "Affirmations": Text(affirmations[affirmation]).font(.title.bold()).padding(30).frame(maxWidth:.infinity).background(.regularMaterial,in:RoundedRectangle(cornerRadius:20)); Button("Next affirmation") { affirmation = (affirmation + 1) % affirmations.count }.buttonStyle(.borderedProminent)
            default: EmptyView()
            }
        }.padding(12) }.background(.regularMaterial,in:RoundedRectangle(cornerRadius:28))
    } }
    func card(_ title:String,_ detail:String,_ icon:String,_ color:Color, action:@escaping ()->Void) -> some View { Button(action:action) { HStack(spacing:16) { Image(systemName:icon).font(.title).frame(width:54,height:74).background(color,in:RoundedRectangle(cornerRadius:12)).accessibilityHidden(true); VStack(alignment:.leading,spacing:6) { Text(title).font(.title3.bold()); Text(detail).font(.subheadline) }; Spacer(); Image(systemName:"chevron.right").accessibilityHidden(true) }.padding(10).frame(maxWidth:.infinity,alignment:.leading).background(.white,in:RoundedRectangle(cornerRadius:16)) }.buttonStyle(.plain).accessibilityIdentifier("resource.card." + title) }
    func resourceCard(_ r:Resource) -> some View { card(r.name,r.detail,"arrow.up.right",blue) { pending = r } }
}
