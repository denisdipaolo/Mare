import SwiftUI

@main struct Mare: App {
    var body: some Scene { WindowGroup { MainView() } }
}

let sea = Color(red: 48/255, green: 107/255, blue: 130/255)
func type(_ size: Double) -> Font { .custom("AvenirNext-Regular", size: size) }

struct MainView: View {
    @StateObject private var s = Session()
    @State private var choosing = false
    @State private var history = false
    @State private var base: Int?
    @State private var dimmed = false
    @State private var idleTask: Task<Void,Never>?
    private var dark: Bool { s.active && s.elapsed < s.end }
    private var ink: Color { dark ? Color(red:0.51,green:0.75,blue:0.83) : sea }
    private var fade: Animation { .easeInOut(duration: reduced ? 0.2 : 1.4) }

    func wake() {
        idleTask?.cancel()
        if dimmed { withAnimation(.easeOut(duration:0.22)) { dimmed = false } }
        idleTask = Task { @MainActor in
            do { try await Task.sleep(for:.seconds(30)) } catch { return }
            withAnimation(fade) { dimmed = true }
        }
    }
    @Environment(\.accessibilityReduceMotion) var reduced
    @Environment(\.scenePhase) var phase
    var ease: Animation { .easeInOut(duration: reduced ? 0.16 : 0.28) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                (dark ? Color.black : Color.white).animation(fade,value:dark)
                if !history {
                    if !s.active && !choosing {
                        Button { withAnimation(ease) { history = true } } label: {
                            Image(systemName:"chevron.up").font(.system(size:15,weight:.regular))
                                .frame(width:64,height:52).opacity(0.7)
                        }.accessibilityLabel("Practice history")
                        .position(x:geo.size.width/2,y:geo.size.height-74)
                    }
                    VStack {
                        if choosing {
                            Text("minutes").font(type(15))
                            Spacer()
                            Button("done") { finishSelection() }.font(type(17)).frame(minWidth: 80,minHeight: 48)
                        } else if s.paused {
                            Spacer()
                            Button("resume") { s.resume() }.frame(height: 48)
                            Button("end session") { s.stop() }.frame(height: 48)
                        }
                    }.padding(.vertical, geo.size.height * 0.11)
                    if s.settling {
                        let progress = max(0,min(1,-s.elapsed/s.preparation))
                        let radius = 56 + (reduced ? 12 : (min(geo.size.width,geo.size.height)*0.48-56)*progress)
                        Circle().stroke(ink,lineWidth:1.5)
                            .frame(width:radius*2,height:radius*2)
                            .opacity(reduced ? 0.6*progress : 0.55)
                            .allowsHitTesting(false)
                    } else if s.active {
                        let age = s.age
                        let u = min(1, age/3.6)
                        let radius = reduced ? 65 : 56 + (hypot(geo.size.width,geo.size.height)/2 - 56) * (1-pow(1-u,1.35))
                        Circle().stroke(ink,lineWidth: 1.25).animation(fade,value:dark)
                            .frame(width: radius*2,height: radius*2)
                            .opacity(reduced ? 0.24 * max(0,1-age/0.65) : 0.43 * min(1,age/0.12) * (1-u*u*(3-2*u)))
                            .allowsHitTesting(false)
                    }
                    dial
                    if choosing {
                        ForEach([-1,1],id: \.self) { direction in
                            let n = s.minutes + direction*5
                            if (5...60).contains(n) {
                                Button { change(n) } label: {
                                    Color.clear.frame(width:100,height:64).contentShape(Rectangle())
                                }.offset(y:CGFloat(direction)*108).accessibilityLabel("\(n) minutes")
                            }
                        }
                    }
                } else {
                    PracticeView(stats: Practice(s.starts)) { withAnimation(ease) { history = false } }
                        .transition(reduced ? .opacity : .move(edge: .bottom))
                }
            }
            .frame(width: geo.size.width,height: geo.size.height)
            .contentShape(Rectangle())
            .simultaneousGesture(swipe)
            .simultaneousGesture(DragGesture(minimumDistance:0).onEnded { _ in wake() })
            .allowsHitTesting(!dimmed)
            .overlay {
                if dimmed {
                    Color.black.opacity(s.active ? 0.62 : 0.87)
                        .contentShape(Rectangle())
                        .onTapGesture { wake() }
                        .accessibilityLabel("Wake screen")
                }
            }
        }
        .ignoresSafeArea()
        .foregroundStyle(ink).font(type(16)).buttonStyle(.plain)
        .preferredColorScheme(.light).statusBarHidden().persistentSystemOverlays(.hidden)
        .onAppear { wake() }
        .onChange(of: phase) { _, value in if value == .active { s.update(); wake() } }
        .onChange(of: dark) { _, _ in wake() }
        .onChange(of: s.paused) { _, _ in wake() }
        .onChange(of: s.minutes) { _, _ in wake() }
        .alert("mare", isPresented: Binding(get: { s.issue != nil },set: { _ in s.issue = nil })) {
            Button("ok") { s.issue = nil }
        } message: { Text(s.issue ?? "") }
        #if DEBUG
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            if args.contains("-selector") { choosing = true }
            if args.contains("-history") { history = true }
            if args.contains("-session") { s.begin() }
        }
        #endif
    }

    var dial: some View {
        let over = s.elapsed - s.end
        let fraction = !s.active ? 1 : min(1,max(0,1-s.elapsed/s.end))
        return ZStack {
            Circle().trim(from: 0.016667 + (1-fraction)*0.966666, to: 0.983333)
                .stroke(ink, lineWidth: 6).animation(fade,value:dark).rotationEffect(.degrees(-90))
                .opacity(fraction > 0 ? 1 : 0)
            if s.active && over >= 0 {
                Circle().trim(from: 0.016667,to: 0.983333).stroke(sea,lineWidth: 6)
                    .rotationEffect(.degrees(-90)).opacity(min(1,max(0,(over-4.05)/0.45)))
            }
            ForEach(1...12,id: \.self) { i in
                let delta = i-s.minutes/5
                Text(String(i*5)).font(type(delta == 0 ? 23 : 17))
                    .opacity(delta == 0 ? (s.active ? 0 : 1) : (choosing && abs(delta)==1 ? 0.85 : 0))
                    .offset(y: CGFloat(delta)*108)
                    .animation(reduced ? nil : .easeOut(duration: 0.19),value:s.minutes)
                    .animation(.easeInOut(duration: 0.45),value:s.active)
            }
        }
        .frame(width:112,height:112).contentShape(Rectangle())
        .gesture(LongPressGesture(minimumDuration:s.active ? 0.45 : 0.23, maximumDistance:20).exclusively(before:TapGesture()).onEnded { v in
            switch v {
            case .first: hold()
            case .second: tap()
            }
        })
        .accessibilityElement(children:.ignore)
        .accessibilityLabel(s.active ? "Meditation" : "\(s.minutes) minutes")
        .accessibilityHint(s.active ? "Double tap to pause" : "Double tap to begin. Adjust for duration.")
        .accessibilityAction { if s.active { s.pause() } else { tap() } }
        .accessibilityAction(named:"Practice history") { if !s.active { history = true } }
        .accessibilityAdjustableAction { dir in
            guard !s.active else { return }
            change(s.minutes + (dir == .increment ? 5 : -5))
            UserDefaults.standard.set(s.minutes,forKey:"minutes")
        }
    }

    func tap() {
        if choosing { finishSelection() }
        else if !s.active {
            UIImpactFeedbackGenerator(style:.soft).impactOccurred()
            s.begin()
        }
    }

    func hold() {
        if s.active { s.pause() }
        else if !choosing {
            UIImpactFeedbackGenerator(style:.light).impactOccurred()
            withAnimation(ease) { choosing = true }
        }
    }

    func finishSelection() {
        UserDefaults.standard.set(s.minutes,forKey:"minutes")
        withAnimation(ease) { choosing = false }
    }

    func change(_ n: Int) {
        let next = min(60,max(5,n))
        if next != s.minutes {
            s.minutes = next
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }

    var swipe: some Gesture {
        DragGesture(minimumDistance:12).onChanged { v in
            if !s.active && !history && !choosing && abs(v.translation.height) >= 16 &&
                abs(v.startLocation.x-UIScreen.main.bounds.midX)<64 && abs(v.startLocation.y-UIScreen.main.bounds.midY)<64 {
                hold()
            }
            if choosing {
                if base == nil { base = s.minutes }
                change((base ?? s.minutes)-5*Int((v.translation.height/60).rounded()))
            }
        }.onEnded { v in
            base = nil
            guard !choosing, !s.active else { return }
            if v.translation.height < -52 { withAnimation(ease) { history = true } }
            if v.translation.height > 52 { withAnimation(ease) { history = false } }
        }
    }
}

struct PracticeView: View {
    let stats: Practice
    let close: () -> Void
    var body: some View {
        VStack {
            Text("practice").font(type(15))
            Spacer()
            HStack(spacing:0) {
                metric(stats.streak,"day streak")
                metric(stats.days,"total days")
            }
            Spacer()
            Text("start times").font(type(15))
            HStack(alignment:.bottom, spacing:0) {
                ForEach(0..<24,id: \.self) { i in
                    let value = stats.hours[i]
                    Rectangle().frame(width:4,height:max(3,84*CGFloat(value)/CGFloat(max(1,stats.hours.max() ?? 1))))
                        .opacity(value == 0 ? 0.25 : 1).frame(maxWidth:.infinity)
                        .accessibilityLabel("\(i) hours, \(value) sessions")
                }
            }.frame(height:108,alignment:.bottom)
            HStack { ForEach(0...4,id: \.self) { i in
                if i > 0 { Spacer() }
                Text(String(format:"%02d",6*i))
            }}.font(type(12)).padding(.horizontal,-7)
            Text(summary).font(type(14)).padding(.top,22)
            Spacer()
            Button(action:close) { Image(systemName:"chevron.down").frame(width:56,height:48) }.accessibilityLabel("Close practice")
        }.frame(maxWidth:288).padding(.vertical,82).frame(maxWidth:.infinity,maxHeight:.infinity).background(.white)
    }
    func metric(_ n:Int,_ name:String) -> some View {
        VStack { Text(String(n)).font(type(30)); Text(name).font(type(14)) }.frame(maxWidth:.infinity)
    }
    var summary:String {
        guard let peak = stats.hours.max(), peak > 0 else { return "no sessions yet" }
        let peaks = stats.hours.indices.filter { stats.hours[$0] == peak }
        if peaks.count > 1 { return "varied start times" }
        return String(format:"most often %02d–%02d",peaks[0],peaks[0]+1)
    }
}
