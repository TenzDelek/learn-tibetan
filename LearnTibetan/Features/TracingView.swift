import TibetanCore
import SwiftUI

/// The square a letter is traced in. The faint letter is always drawn at the same size and
/// position relative to the square, so stroke data recorded on one device lines up on any other.
struct GlyphCanvas<Overlay: View>: View {
    let tibetan: String
    var onStroke: (([StrokePoint]) -> Void)?
    @ViewBuilder var overlay: (CGFloat) -> Overlay

    @State private var drawing: [CGPoint] = []

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: 36)
                    .fill(Theme.card)
                Path { path in
                    path.move(to: CGPoint(x: side / 2, y: 12))
                    path.addLine(to: CGPoint(x: side / 2, y: side - 12))
                    path.move(to: CGPoint(x: 12, y: side / 2))
                    path.addLine(to: CGPoint(x: side - 12, y: side / 2))
                }
                .stroke(Color(.separator), style: StrokeStyle(lineWidth: 1, dash: [4, 6]))

                // Tibetan letters hang from the head line, so the text box is moved down a
                // little to sit the letter in the middle. Stroke data is drawn against this
                // position: changing it means redrawing the strokes.
                TibetanText(tibetan, size: side * 0.5, fixed: true)
                    .foregroundStyle(Color(.systemGray3))
                    .frame(width: side, height: side)
                    .offset(y: side * 0.07)

                overlay(side)

                StrokeShape(points: drawing)
                    .stroke(Color.primary, style: .tracing(side))
            }
            .frame(width: side, height: side)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drawing.append($0.location) }
                    .onEnded { _ in
                        let points = drawing.map { StrokePoint(x: $0.x / side, y: $0.y / side) }
                        drawing = []
                        onStroke?(points)
                    },
                isEnabled: onStroke != nil
            )
            .accessibilityElement()
            .accessibilityLabel("Tracing area for \(tibetan)")
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

/// A smooth line through a list of points.
struct StrokeShape: Shape {
    var points: [CGPoint]

    init(points: [CGPoint]) { self.points = points }

    init(stroke: [StrokePoint], side: CGFloat) {
        points = stroke.map { CGPoint(x: $0.x * side, y: $0.y * side) }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        guard points.count > 2 else {
            for point in points.dropFirst() { path.addLine(to: point) }
            return path
        }
        // Curve through the midpoints so a jittery finger still gives a clean line.
        for index in 1..<points.count - 1 {
            let mid = CGPoint(x: (points[index].x + points[index + 1].x) / 2,
                              y: (points[index].y + points[index + 1].y) / 2)
            path.addQuadCurve(to: mid, control: points[index])
        }
        if let last = points.last { path.addLine(to: last) }
        return path
    }
}

extension StrokeStyle {
    static func tracing(_ side: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: max(6, side * 0.03), lineCap: .round, lineJoin: .round)
    }
}

/// One step of a lesson: trace the letter, then carry on.
struct TracingView: View {
    let item: Item
    let onDone: () -> Void

    @State private var isDone = false

    var body: some View {
        VStack(spacing: 6) {
            Text("Trace the letter")
                .font(.title2.bold())
                .padding(.top, 8)
            TracingPad(item: item, isDone: $isDone)
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .safeAreaInset(edge: .bottom) {
            Button(action: onDone) { MorphingLabel(isDone ? "Continue" : "Skip") }
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
    }
}

/// Teaches how a letter is written: watch the strokes, then trace them in order. Letters with
/// no stroke data yet are drawn free-hand over the grey letter.
struct TracingPad: View {
    let item: Item
    /// Turns true once every stroke has been traced or, free-hand, once something is drawn.
    @Binding var isDone: Bool

    @Environment(AppModel.self) private var model
    @State private var completed = 0
    @State private var freeStrokes: [[StrokePoint]] = []
    @State private var hint: String?
    @State private var demoStroke: Int?
    @State private var demoTrim: CGFloat = 0
    @State private var demoTask: Task<Void, Never>?
    @State private var misses = 0

    private var glyph: StrokeGlyph? { model.strokes.glyph(for: item.id) }

    var body: some View {
        VStack(spacing: 16) {
            Text(instruction)
                .font(.subheadline.weight(hint == nil ? .regular : .semibold))
                .foregroundStyle(hint == nil ? Color.secondary : Theme.wrong)
                .multilineTextAlignment(.center)
                .frame(minHeight: 40)
                .contentTransition(.opacity)
                .animation(Motion.quick, value: instruction)
                .shake(trigger: misses)
                .padding(.horizontal, 20)

            if let glyph {
                GlyphCanvas(tibetan: item.tibetan, onStroke: isComplete(glyph) ? nil : { check($0, against: glyph) }) { side in
                    guidedOverlay(glyph, side: side)
                }
                .padding(.horizontal, 24)
            } else {
                GlyphCanvas(tibetan: item.tibetan, onStroke: { freeStrokes.append($0) }) { side in
                    ForEach(freeStrokes.indices, id: \.self) { index in
                        StrokeShape(stroke: freeStrokes[index], side: side)
                            .stroke(Theme.accent, style: .tracing(side))
                    }
                }
                .padding(.horizontal, 24)
            }

            HStack(spacing: 8) {
                if let glyph {
                    Button("Show me", systemImage: "play.fill") { playDemo(glyph) }
                    Button("Start again", systemImage: "arrow.counterclockwise") {
                        completed = 0
                        hint = nil
                    }
                    .disabled(completed == 0)
                } else {
                    Button("Clear", systemImage: "arrow.counterclockwise") { freeStrokes = [] }
                        .disabled(freeStrokes.isEmpty)
                }
                if model.audio.hasAudio(for: item.id) {
                    Button("Listen", systemImage: "speaker.wave.2.fill") { model.audio.play(item.id) }
                }
            }
            .buttonStyle(.pill)
        }
        .sensoryFeedback(.impact(weight: .light), trigger: completed)
        .sensoryFeedback(.success, trigger: canContinue) { _, new in new }
        .sensoryFeedback(.error, trigger: misses)
        .onChange(of: canContinue, initial: true) { _, done in isDone = done }
        .task {
            if let glyph { playDemo(glyph) }
        }
        .onDisappear { demoTask?.cancel() }
    }

    private var canContinue: Bool {
        if let glyph { isComplete(glyph) } else { !freeStrokes.isEmpty }
    }

    private var instruction: String {
        if let hint { return hint }
        guard let glyph else { return "Draw over the grey letter with your finger." }
        if isComplete(glyph) { return "Well done." }
        return "Stroke \(completed + 1) of \(glyph.strokes.count). Start at the dot."
    }

    private func isComplete(_ glyph: StrokeGlyph) -> Bool {
        completed >= glyph.strokes.count
    }

    @ViewBuilder
    private func guidedOverlay(_ glyph: StrokeGlyph, side: CGFloat) -> some View {
        // Strokes already traced.
        ForEach(0..<min(completed, glyph.strokes.count), id: \.self) { index in
            StrokeShape(stroke: glyph.strokes[index], side: side)
                .stroke(Theme.accent, style: .tracing(side))
        }
        // The stroke to draw next: a dotted guide and a dot where it starts.
        if demoStroke == nil, completed < glyph.strokes.count, let start = glyph.strokes[completed].first {
            StrokeShape(stroke: glyph.strokes[completed], side: side)
                .stroke(Theme.accent.opacity(0.45), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 9]))
            StartDot(diameter: side * 0.05)
                .position(x: start.x * side, y: start.y * side)
        }
        // The demonstration, drawn on top.
        if let demoStroke {
            ForEach(0..<demoStroke, id: \.self) { index in
                StrokeShape(stroke: glyph.strokes[index], side: side)
                    .stroke(Color.primary.opacity(0.75), style: .tracing(side))
            }
            StrokeShape(stroke: glyph.strokes[demoStroke], side: side)
                .trim(from: 0, to: demoTrim)
                .stroke(Color.primary.opacity(0.75), style: .tracing(side))
        }
    }

    private func check(_ drawn: [StrokePoint], against glyph: StrokeGlyph) {
        demoTask?.cancel()
        demoStroke = nil
        switch StrokeMatcher.compare(drawn: drawn, reference: glyph.strokes[completed]) {
        case .match:
            hint = nil
            withAnimation(Motion.quick) { completed += 1 }
        case .wrongDirection:
            hint = "Right shape — start from the other end."
            misses += 1
        case .miss:
            hint = "Follow the dotted line from the dot."
            misses += 1
        }
    }

    private func playDemo(_ glyph: StrokeGlyph) {
        demoTask?.cancel()
        demoTask = Task {
            for index in glyph.strokes.indices {
                demoTrim = 0
                demoStroke = index
                let duration = 0.35 + StrokeMatcher.length(of: glyph.strokes[index]) * 0.9
                withAnimation(.easeInOut(duration: duration)) { demoTrim = 1 }
                try? await Task.sleep(for: .seconds(duration + 0.2))
                if Task.isCancelled { return }
            }
            try? await Task.sleep(for: .seconds(0.5))
            if !Task.isCancelled { demoStroke = nil }
        }
    }
}

/// Where the next stroke begins: a dot with a ring that keeps rippling out of it, so the eye
/// finds the starting point without reading the instruction.
private struct StartDot: View {
    let diameter: CGFloat
    @State private var rippling = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.accent, lineWidth: 2)
                .scaleEffect(rippling ? 2.6 : 1)
                .opacity(rippling ? 0 : 0.7)
            Circle().fill(Theme.accent)
        }
        .frame(width: diameter, height: diameter)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.3).repeatForever(autoreverses: false)) { rippling = true }
        }
    }
}

#if DEBUG
/// Debug-only screen for recording stroke order. Draw each stroke of a letter in the right
/// order and direction, then save. Saved files are used by the app straight away and can be
/// shared out to be added to `Content/strokes`.
struct StrokeAuthoringView: View {
    @Environment(AppModel.self) private var model
    @State private var selected: Item?
    @State private var strokes: [[StrokePoint]] = []
    @State private var status: String?
    @State private var revision = 0

    private var letters: [Item] { model.course.allItems.filter { $0.kind == .letter } }

    var body: some View {
        List {
            if let selected {
                Section {
                    GlyphCanvas(tibetan: selected.tibetan, onStroke: { add($0) }) { side in
                        ForEach(strokes.indices, id: \.self) { index in
                            StrokeShape(stroke: strokes[index], side: side)
                                .stroke(Theme.accent, style: .tracing(side))
                            if let start = strokes[index].first {
                                Text("\(index + 1)")
                                    .font(.caption2.bold())
                                    .foregroundStyle(.white)
                                    .padding(5)
                                    .background(.black, in: .circle)
                                    .position(x: start.x * side, y: start.y * side)
                            }
                        }
                    }
                    .listRowInsets(EdgeInsets(top: 12, leading: 24, bottom: 12, trailing: 24))
                    HStack {
                        Button("Undo") { if !strokes.isEmpty { strokes.removeLast() } }
                        Spacer()
                        Button("Clear") { strokes = [] }
                        Spacer()
                        Button("Save") { save(selected) }.bold().disabled(strokes.isEmpty)
                    }
                    .buttonStyle(.borderless)
                    if let status { Text(status).font(.footnote).foregroundStyle(.secondary) }
                } header: {
                    Text("Draw \(selected.tibetan) (\(selected.id)), one stroke at a time")
                }
            }
            Section("Letters") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 52), spacing: 8)], spacing: 8) {
                    ForEach(letters) { letter in
                        Button {
                            selected = letter
                            strokes = model.strokes.glyph(for: letter.id)?.strokes ?? []
                            status = nil
                        } label: {
                            TibetanText(letter.tibetan, size: 24)
                                .frame(width: 52, height: 52)
                                .background(model.strokes.glyph(for: letter.id) == nil
                                            ? Color(.tertiarySystemFill) : Theme.correct.opacity(0.25),
                                            in: .rect(cornerRadius: 10))
                                .overlay {
                                    if selected?.id == letter.id {
                                        RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.accent, lineWidth: 2)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .id(revision)
            }
            Section {
                let files = model.strokes.authoredFiles()
                if !files.isEmpty {
                    ShareLink("Share \(files.count) saved files", items: files)
                }
                Text(StrokeLibrary.authoredDirectory.path)
                    .font(.caption2.monospaced())
                    .textSelection(.enabled)
            } header: {
                Text("Saved on this device")
            } footer: {
                Text("Copy these files into LearnTibetan/Content/strokes to ship them with the app.")
            }
        }
        .navigationTitle("Stroke order")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if selected == nil { selected = letters.first } }
    }

    /// Keeps the shape of the stroke but far fewer points than the finger produced.
    private func add(_ points: [StrokePoint]) {
        let length = StrokeMatcher.length(of: points)
        guard length > 0.02 else { return }
        strokes.append(StrokeMatcher.resample(points, count: max(6, Int(length / 0.025))))
    }

    private func save(_ item: Item) {
        do {
            let url = try model.strokes.save(StrokeGlyph(id: item.id, tibetan: item.tibetan, strokes: strokes))
            status = "Saved \(url.lastPathComponent)"
            revision += 1
        } catch {
            status = "Could not save: \(error.localizedDescription)"
        }
    }
}
#endif
