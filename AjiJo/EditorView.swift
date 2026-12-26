import SwiftUI

struct EditorView: View {
    let project: MotionProject
    @Environment(\.dismiss) private var dismiss
    @State private var isPlaying = false
    @State private var playhead: Double = 1.8
    @State private var selectedLayer = 0
    @State private var selectedTool = "Move"
    @State private var showLayerPicker = false
    @State private var showInspector = false
    @State private var showExportNotice = false
    @State private var layers: [EditorLayer] = [
        .init(name: "Shape 01", kind: .shape, color: Color(red: 1, green: 0.39, blue: 0.08), visible: true, locked: false),
        .init(name: "Text layer", kind: .text, color: .white, visible: true, locked: false),
        .init(name: "Background", kind: .background, color: Color(red: 0.12, green: 0.12, blue: 0.12), visible: true, locked: true)
    ]

    private let duration: Double = 10
    private let tools = [
        ("Move", "cursorarrow"), ("Shape", "square.on.circle"),
        ("Text", "textformat"), ("Image", "photo"), ("Effects", "wand.and.stars")
    ]

    var body: some View {
        ZStack {
            Color(red: 0.015, green: 0.015, blue: 0.015).ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                previewStage
                    .frame(maxHeight: .infinity)
                transport
                timeline
                toolBar
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showLayerPicker) { addLayerSheet }
        .sheet(isPresented: $showInspector) { inspectorSheet }
        .alert("Export is coming soon", isPresented: $showExportNotice) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("The editor workspace is ready. Rendering and export will arrive in a later update.")
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 13))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(project.name).font(.system(size: 14, weight: .bold)).lineLimit(1)
                Text(project.dimensions).font(.system(size: 10)).foregroundStyle(EditorPalette.muted)
            }
            Spacer(minLength: 4)
            Button { showInspector = true } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(EditorPalette.orange)
                    .frame(width: 40, height: 40)
                    .background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 13))
            }
            Button { showExportNotice = true } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(width: 40, height: 40)
                    .background(EditorPalette.orange, in: RoundedRectangle(cornerRadius: 13))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var previewStage: some View {
        GeometryReader { proxy in
            VStack(spacing: 10) {
                Spacer(minLength: 4)
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                    if layers.contains(where: { $0.kind == .background && $0.visible }) {
                        LinearGradient(colors: [Color(red: 0.14, green: 0.14, blue: 0.14), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                    }
                    if layers.contains(where: { $0.kind == .shape && $0.visible }) {
                        RoundedRectangle(cornerRadius: 22)
                            .fill(EditorPalette.orange.gradient)
                            .frame(width: proxy.size.width * 0.34, height: proxy.size.width * 0.34)
                            .rotationEffect(.degrees(-14))
                            .shadow(color: EditorPalette.orange.opacity(0.35), radius: 25, y: 10)
                    }
                    if layers.contains(where: { $0.kind == .text && $0.visible }) {
                        VStack(spacing: 5) {
                            Text("MAKE")
                            Text("IT MOVE.")
                                .foregroundStyle(EditorPalette.orange)
                        }
                        .font(.system(size: max(19, proxy.size.width * 0.105), weight: .black, design: .rounded))
                        .tracking(-1.5)
                        .offset(y: proxy.size.width * 0.22)
                    }
                    if selectedTool == "Move" {
                        RoundedRectangle(cornerRadius: 2)
                            .stroke(EditorPalette.orange.opacity(0.9), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                            .frame(width: proxy.size.width * 0.66, height: proxy.size.width * 0.66)
                    }
                }
                .aspectRatio(canvasAspect, contentMode: .fit)
                .frame(maxWidth: proxy.size.width * 0.82)
                .clipShape(RoundedRectangle(cornerRadius: 5))
                .overlay(alignment: .topLeading) {
                    Text("PREVIEW").font(.system(size: 8, weight: .bold)).tracking(1.5)
                        .foregroundStyle(.white.opacity(0.45)).padding(9)
                }
                HStack(spacing: 7) {
                    Circle().fill(EditorPalette.orange).frame(width: 5, height: 5)
                    Text("CANVAS").font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.muted)
                    Text("·").foregroundStyle(EditorPalette.muted)
                    Text(project.dimensions.components(separatedBy: " · ").first ?? "1080 × 1920")
                        .font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(EditorPalette.muted)
                }
                Spacer(minLength: 4)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, 12)
    }

    private var canvasAspect: CGFloat {
        let dimensions = project.dimensions.components(separatedBy: " · ").first ?? "1080 × 1920"
        let values = dimensions.components(separatedBy: " × ")
        guard values.count == 2, let width = Double(values[0]), let height = Double(values[1]), height > 0 else { return 9.0 / 16.0 }
        return CGFloat(width / height)
    }

    private var transport: some View {
        HStack(spacing: 18) {
            Button { playhead = 0 } label: { Image(systemName: "backward.end.fill") }
            Button { isPlaying.toggle() } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 43, height: 43)
                    .background(EditorPalette.orange, in: Circle())
            }
            Button { playhead = min(duration, playhead + 0.1) } label: { Image(systemName: "forward.end.fill") }
            Spacer()
            Text(timecode).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(.white)
            Text("/ 00:10").font(.system(size: 11, design: .monospaced)).foregroundStyle(EditorPalette.muted)
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(.white.opacity(0.8))
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
    }

    private var timecode: String {
        let frames = Int(playhead * 30)
        return String(format: "%02d:%02d", frames / 30, frames % 30)
    }

    private var timeline: some View {
        VStack(spacing: 0) {
            HStack {
                Text("TIMELINE").font(.system(size: 9, weight: .bold)).tracking(1.6).foregroundStyle(EditorPalette.muted)
                Spacer()
                Button { showLayerPicker = true } label: {
                    Label("Add layer", systemImage: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(EditorPalette.orange)
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)

            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(layers.enumerated()), id: \.element.id) { index, layer in
                        Button { selectedLayer = index } label: {
                            HStack(spacing: 6) {
                                Image(systemName: layer.kind.icon).font(.system(size: 11))
                                Text(layer.name).font(.system(size: 9, weight: .medium)).lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .foregroundStyle(selectedLayer == index ? EditorPalette.orange : .white.opacity(0.72))
                            .padding(.horizontal, 9)
                            .frame(height: 39)
                            .background(selectedLayer == index ? EditorPalette.orange.opacity(0.10) : .clear)
                        }
                    }
                }
                .frame(width: 112)

                GeometryReader { geo in
                    let width = max(geo.size.width, 240)
                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                ForEach(0..<6, id: \.self) { tick in
                                    Text(tick == 0 ? "0s" : "\(tick * 2)s")
                                        .font(.system(size: 8, design: .monospaced))
                                        .foregroundStyle(EditorPalette.muted)
                                        .frame(width: width / 5, alignment: .leading)
                                }
                            }
                            .frame(height: 22)
                            ForEach(Array(layers.enumerated()), id: \.element.id) { index, layer in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.035))
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(layer.color.opacity(selectedLayer == index ? 0.85 : 0.42))
                                        .frame(width: width * (index == 2 ? 0.98 : 0.63), height: 25)
                                        .overlay(alignment: .leading) {
                                            Text(layer.kind == .shape ? "Shape clip" : layer.kind == .text ? "Text clip" : "BG")
                                                .font(.system(size: 8, weight: .semibold)).foregroundStyle(.black.opacity(0.8)).padding(.horizontal, 7)
                                        }
                                }
                                .frame(height: 39)
                                .padding(.vertical, 0)
                            }
                        }
                        .frame(width: width, alignment: .leading)
                        .overlay(alignment: .topLeading) {
                            Rectangle().fill(EditorPalette.orange).frame(width: 2)
                                .frame(height: CGFloat(layers.count * 39 + 22))
                                .offset(x: width * playhead / duration)
                        }
                    }
                }
            }
            .frame(height: CGFloat(layers.count * 39 + 22))
            .background(EditorPalette.panel)
            .overlay(alignment: .bottom) { Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1) }

            HStack(spacing: 10) {
                Image(systemName: "minus.magnifyingglass").font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
                Slider(value: $playhead, in: 0...duration).tint(EditorPalette.orange)
                Image(systemName: "plus.magnifyingglass").font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .background(EditorPalette.panel.opacity(0.72))
    }

    private var toolBar: some View {
        HStack(spacing: 0) {
            ForEach(tools, id: \.0) { tool in
                Button { selectedTool = tool.0 } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tool.1).font(.system(size: 17, weight: .semibold))
                        Text(tool.0).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(selectedTool == tool.0 ? EditorPalette.orange : EditorPalette.muted)
                    .frame(maxWidth: .infinity).frame(height: 57)
                    .background(selectedTool == tool.0 ? EditorPalette.orange.opacity(0.10) : .clear, in: RoundedRectangle(cornerRadius: 13))
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(Color.black)
    }

    private var addLayerSheet: some View {
        NavigationStack {
            ZStack {
                EditorPalette.background.ignoresSafeArea()
                VStack(spacing: 10) {
                    addLayerButton("Shape layer", icon: "square", kind: .shape)
                    addLayerButton("Text layer", icon: "textformat", kind: .text)
                    addLayerButton("Image layer", icon: "photo", kind: .image)
                    addLayerButton("Background", icon: "rectangle.fill", kind: .background)
                }
                .padding(20)
            }
            .navigationTitle("Add to timeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { showLayerPicker = false }.foregroundStyle(EditorPalette.orange)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addLayerButton(_ title: String, icon: String, kind: EditorLayer.Kind) -> some View {
        Button {
            let layer = EditorLayer(name: title, kind: kind, color: kind == .shape ? EditorPalette.orange : .white, visible: true, locked: false)
            layers.insert(layer, at: 0)
            selectedLayer = 0
            showLayerPicker = false
        } label: {
            HStack(spacing: 13) {
                Image(systemName: icon).foregroundStyle(EditorPalette.orange).frame(width: 24)
                Text(title).foregroundStyle(.white).font(.system(size: 14, weight: .semibold))
                Spacer()
                Image(systemName: "plus").foregroundStyle(EditorPalette.muted)
            }
            .padding(15).background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var inspectorSheet: some View {
        NavigationStack {
            ZStack {
                EditorPalette.background.ignoresSafeArea()
                VStack(alignment: .leading, spacing: 18) {
                    Text("Selected layer").font(.system(size: 22, weight: .bold, design: .rounded))
                    if layers.indices.contains(selectedLayer) {
                        Text(layers[selectedLayer].name).font(.system(size: 14, weight: .semibold)).foregroundStyle(EditorPalette.orange)
                        HStack {
                            Label("Visible", systemImage: "eye")
                            Spacer()
                            Toggle("Visible", isOn: $layers[selectedLayer].visible).labelsHidden().tint(EditorPalette.orange)
                        }
                        HStack {
                            Label("Locked", systemImage: "lock")
                            Spacer()
                            Toggle("Locked", isOn: $layers[selectedLayer].locked).labelsHidden().tint(EditorPalette.orange)
                        }
                        Divider().overlay(Color.white.opacity(0.1))
                        Text("Transform controls and keyframe animation will be added in the next editor milestone.")
                            .font(.system(size: 12)).foregroundStyle(EditorPalette.muted).lineSpacing(4)
                    }
                    Spacer()
                }
                .padding(22)
            }
            .navigationTitle("Inspector")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { showInspector = false }.foregroundStyle(EditorPalette.orange)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

private struct EditorLayer: Identifiable {
    enum Kind: Equatable {
        case shape, text, image, background
        var icon: String {
            switch self {
            case .shape: return "square"
            case .text: return "textformat"
            case .image: return "photo"
            case .background: return "rectangle.fill"
            }
        }
    }
    let id = UUID()
    var name: String
    var kind: Kind
    var color: Color
    var visible: Bool
    var locked: Bool
}

private enum EditorPalette {
    static let background = Color(red: 0.018, green: 0.018, blue: 0.018)
    static let panel = Color(red: 0.075, green: 0.075, blue: 0.075)
    static let orange = Color(red: 1, green: 0.40, blue: 0.08)
    static let muted = Color.white.opacity(0.46)
}
