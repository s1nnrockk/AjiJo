import SwiftUI
import Combine
import PhotosUI
import UIKit
import UniformTypeIdentifiers
import AVKit

struct EditorView: View {
    let project: MotionProject
    @StateObject private var locale = LanguageStore.shared
    @AppStorage("ajijo.reduceMotion") private var reduceMotion = false
    @State private var selectedEffect = "Off"
    @State private var effectAmount: Double = 0.55
    @Environment(\.dismiss) private var dismiss
    @State private var isPlaying = false
    @State private var playhead: Double = 0
    @State private var selectedLayer = 0
    @State private var selectedTool = "Move"
    @State private var showLayerPicker = false
    @State private var showInspector = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showVideoImporter = false
    @State private var showAudioImporter = false
    @State private var exportURL: URL?
    @State private var isExporting = false
    @State private var exportProgress: Double = 0
    @State private var mediaError: String?
    @State private var layers: [EditorLayer] = [
        .init(name: "Shape 01", kind: .shape, color: EditorPalette.orange, visible: true, locked: false),
        .init(name: "Text layer", kind: .text, color: .white, visible: true, locked: false),
        .init(name: "Background", kind: .background, color: Color(red: 0.12, green: 0.12, blue: 0.12), visible: true, locked: true)
    ]

    private let duration: Double = 10
    private var frameRate: Int {
        let value = project.dimensions.components(separatedBy: " · ").last?.components(separatedBy: " ").first
        return max(1, Int(value ?? "30") ?? 30)
    }
    private let ticker = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    private let tools = [
        ("Move", "cursorarrow"), ("Shape", "square.on.circle"),
        ("Text", "textformat"), ("Image", "photo"), ("Effects", "wand.and.stars")
    ]

    var body: some View {
        ZStack {
            EditorPalette.background.ignoresSafeArea()
            VStack(spacing: 0) {
                topBar
                previewStage.frame(maxHeight: .infinity)
                ForEach(layers.filter { $0.visible && $0.kind == .audio }, id: \.id) { layer in
                    if let name = layer.assetName {
                        TimelineAudioPreview(url: ProjectStore.mediaURL(named: name), playhead: playhead,
                                             isPlaying: isPlaying, sourceIn: layer.sourceIn, sourceOut: layer.sourceOut)
                    }
                }
                transport
                timeline
                toolBar
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { restoreDocument() }
        .onChange(of: selectedPhoto) { item in
            guard let item else { return }
            Task {
                do {
                    if let data = try await item.loadTransferable(type: Data.self),
                       let filename = ProjectStore.saveImage(data) {
                        await MainActor.run {
                            addLayer(kind: .image, assetName: filename)
                            persistDocument()
                            selectedPhoto = nil
                        }
                    }
                } catch {
                    await MainActor.run { selectedPhoto = nil }
                }
            }
        }
        .onChange(of: layers.map(\.visible)) { _ in persistDocument() }
        .onChange(of: layers.map(\.locked)) { _ in persistDocument() }
        .onChange(of: layers.map(\.basePose)) { _ in persistDocument() }
        .onChange(of: layers.map(\.keyframes)) { _ in persistDocument() }
        .onChange(of: layers.map(\.sourceIn)) { _ in persistDocument() }
        .onChange(of: layers.map(\.sourceOut)) { _ in persistDocument() }
        .onChange(of: layers.map(\.effectName)) { _ in persistDocument() }
        .onChange(of: layers.map(\.effectAmount)) { _ in persistDocument() }
        .animation(.spring(response: 0.34, dampingFraction: 0.84), value: selectedLayer)
        .sheet(isPresented: $showLayerPicker) { addLayerSheet }
        .sheet(isPresented: $showInspector) { inspectorSheet }
        .sheet(item: Binding(get: { exportURL.map { ExportedMedia(url: $0) } }, set: { exportURL = $0?.url })) { item in
            ActivityShareSheet(items: [item.url]).ignoresSafeArea()
        }
        .fileImporter(isPresented: $showVideoImporter, allowedContentTypes: [.movie, .mpeg4Movie]) { result in importFile(result, kind: .video) }
        .fileImporter(isPresented: $showAudioImporter, allowedContentTypes: [.audio]) { result in importFile(result, kind: .audio) }
        .alert("AjiJo", isPresented: Binding(get: { mediaError != nil }, set: { if !$0 { mediaError = nil } })) { Button("OK", role: .cancel) { mediaError = nil } } message: { Text(mediaError ?? "") }
        .onReceive(ticker) { _ in
            guard isPlaying else { return }
            if playhead + 1.0 / 60.0 >= duration {
                playhead = 0
            } else {
                playhead += 1.0 / 60.0
            }
        }
        .onChange(of: selectedLayer) { _ in
            if !layers.indices.contains(selectedLayer) { selectedLayer = max(0, layers.count - 1) }
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button { dismiss() } label: {
                AjiIcon(name: "chevron.left", size: 16)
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
                AjiIcon(name: "slider.horizontal.3", size: 16, color: EditorPalette.orange)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(EditorPalette.orange)
                    .frame(width: 40, height: 40)
                    .background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 13))
            }
            Button { Task { await exportComposition() } } label: {
                Group {
                    if isExporting {
                        ProgressView().tint(.black).frame(width: 40, height: 40)
                    } else {
                        AjiIcon(name: "square.and.arrow.up", size: 16, color: .black)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(width: 40, height: 40)
                    }
                }
                .background(EditorPalette.orange, in: RoundedRectangle(cornerRadius: 13))
            }
            .disabled(isExporting)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private var previewStage: some View {
        GeometryReader { proxy in
            let canvasWidth = proxy.size.width * 0.82
            let canvasHeight = canvasWidth / canvasAspect
            VStack(spacing: 10) {
                Spacer(minLength: 4)
                ZStack {
                    ForEach(Array(layers.enumerated()), id: \.element.id) { index, layer in
                        if layer.visible {
                            layerPreview(layer, pose: layer.pose(at: playhead), canvasWidth: canvasWidth, canvasHeight: canvasHeight)
                                .overlay {
                                    if selectedLayer == index && selectedTool == "Move" && layer.kind != .background {
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(EditorPalette.orange.opacity(0.9), style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
                                            .frame(width: canvasWidth * 0.52, height: canvasHeight * 0.34)
                                    }
                                }
                        }
                    }
                }
                .modifier(EffectPreviewModifier(effect: selectedEffect, amount: effectAmount))
                .frame(width: canvasWidth, height: canvasHeight)
                .background(Color(red: 0.08, green: 0.08, blue: 0.08))
                .clipShape(RoundedRectangle(cornerRadius: 5))
                .overlay(alignment: .topLeading) {
                    Text(aj("PREVIEW")).font(.system(size: 8, weight: .bold)).tracking(1.5)
                        .foregroundStyle(.white.opacity(0.45)).padding(9)
                }
                HStack(spacing: 7) {
                    Circle().fill(EditorPalette.orange).frame(width: 5, height: 5)
                    Text(aj("CANVAS")).font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.muted)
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

    @ViewBuilder
    private func layerPreview(_ layer: EditorLayer, pose: LayerPose, canvasWidth: CGFloat, canvasHeight: CGFloat) -> some View {
        Group {
            switch layer.kind {
            case .background:
                LinearGradient(colors: [Color(red: 0.14, green: 0.14, blue: 0.14), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(width: canvasWidth, height: canvasHeight)
            case .shape:
                RoundedRectangle(cornerRadius: 22)
                    .fill(layer.color.gradient)
                    .frame(width: canvasWidth * 0.34, height: canvasWidth * 0.34)
                    .shadow(color: layer.color.opacity(0.35), radius: 25, y: 10)
            case .text:
                VStack(spacing: 5) {
                    Text(aj("MAKE"))
                    Text(aj("IT MOVE.")).foregroundStyle(EditorPalette.orange)
                }
                .font(.system(size: max(19, canvasWidth * 0.105), weight: .black, design: .rounded))
                .tracking(-1.5)
            case .video:
                if let assetName = layer.assetName, playhead <= layer.sourceOut - layer.sourceIn {
                    TimelineVideoPreview(url: ProjectStore.mediaURL(named: assetName), playhead: playhead,
                                         isPlaying: isPlaying, sourceIn: layer.sourceIn, sourceOut: layer.sourceOut)
                        .frame(maxWidth: canvasWidth * 0.82, maxHeight: canvasHeight * 0.82)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else { AjiIcon(name: "video", size: 32, color: EditorPalette.orange) }
            case .audio:
                VStack(spacing: 8) { AjiIcon(name: "waveform", size: 30, color: EditorPalette.orange); Text(layer.name).font(.system(size: 10, weight: .semibold)).foregroundStyle(.white) }
            case .image:
                if let assetName = layer.assetName,
                   let image = UIImage(contentsOfFile: ProjectStore.imageURL(named: assetName).path) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: canvasWidth * 0.72, maxHeight: canvasHeight * 0.72)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16).fill(EditorPalette.panel)
                        AjiIcon(name: "photo", size: 30, color: EditorPalette.orange)
                        Text(aj("ADD PHOTO")).font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(EditorPalette.muted).offset(y: 27)
                    }
                    .frame(width: canvasWidth * 0.42, height: canvasWidth * 0.32)
                }
            }
        }
        .modifier(AjiLayerEffectModifier(effect: layer.effectName, amount: layer.effectAmount))
        .opacity(pose.opacity)
        .scaleEffect(pose.scale)
        .rotationEffect(.degrees(pose.rotation))
        .offset(x: (pose.x - 0.5) * canvasWidth, y: (pose.y - 0.5) * canvasHeight)
        .animation(.linear(duration: 0.03), value: playhead)
    }

    private var canvasAspect: CGFloat {
        let dimensions = project.dimensions.components(separatedBy: " · ").first ?? "1080 × 1920"
        let values = dimensions.components(separatedBy: " × ")
        guard values.count == 2, let width = Double(values[0]), let height = Double(values[1]), height > 0 else { return 9.0 / 16.0 }
        return CGFloat(width / height)
    }

    private var transport: some View {
        HStack(spacing: 18) {
            Button { playhead = 0 } label: { AjiIcon(name: "backward.end.fill", size: 15) }
            Button { withAnimation(.easeInOut(duration: 0.18)) { isPlaying.toggle() } } label: {
                AjiIcon(name: isPlaying ? "pause.fill" : "play.fill", size: 16, color: .black)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 43, height: 43)
                    .background(EditorPalette.orange, in: Circle())
            }
            Button { playhead = min(duration, playhead + 1.0 / Double(frameRate)) } label: { AjiIcon(name: "forward.frame.fill", size: 15) }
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
        let frames = Int((playhead * Double(frameRate)).rounded())
        return String(format: "%02d:%02d", frames / frameRate, frames % frameRate)
    }

    private var timeline: some View {
        VStack(spacing: 0) {
            HStack {
                Text(aj("TIMELINE")).font(.system(size: 9, weight: .bold)).tracking(1.6).foregroundStyle(EditorPalette.muted)
                Spacer()
                Text("\(layers.reduce(0) { $0 + $1.keyframes.count }) KEYFRAMES")
                    .font(.system(size: 8, weight: .bold, design: .monospaced)).foregroundStyle(EditorPalette.orange)
                Button { showLayerPicker = true } label: {
                    HStack(spacing: 4) { AjiIcon(name: "plus", size: 11, color: EditorPalette.orange); Text(aj("Add")).font(.system(size: 10, weight: .bold)) }.foregroundStyle(EditorPalette.orange)
                }
                .padding(.leading, 10)
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 12)

            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    ForEach(Array(layers.enumerated()), id: \.element.id) { index, layer in
                        Button { selectedLayer = index } label: {
                            HStack(spacing: 6) {
                                AjiIcon(name: layer.kind.icon, size: 11, color: selectedLayer == index ? EditorPalette.orange : .white).font(.system(size: 11))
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
                                        .fill(layer.color.opacity(selectedLayer == index ? 0.78 : 0.34))
                                        .frame(width: width * ((layer.kind == .video || layer.kind == .audio) ? max(0.06, min(0.98, (layer.sourceOut - layer.sourceIn) / duration)) : 0.98), height: 25)
                                        .overlay(alignment: .leading) {
                                            Text(layer.kind.clipName)
                                                .font(.system(size: 8, weight: .semibold)).foregroundStyle(.black.opacity(0.8)).padding(.horizontal, 7)
                                        }
                                    ForEach(layer.keyframes) { keyframe in
                                        Diamond()
                                            .fill(EditorPalette.orange)
                                            .frame(width: 8, height: 8)
                                            .position(x: max(5, width * keyframe.time / duration), y: 19)
                                    }
                                }
                                .frame(height: 39)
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
                AjiIcon(name: "minus.magnifyingglass", size: 11, color: EditorPalette.muted).font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
                Slider(value: $playhead, in: 0...duration, onEditingChanged: { editing in
                    if editing { isPlaying = false }
                })
                .tint(EditorPalette.orange)
                AjiIcon(name: "plus.magnifyingglass", size: 11, color: EditorPalette.muted).font(.system(size: 11)).foregroundStyle(EditorPalette.muted)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .background(EditorPalette.panel.opacity(0.72))
    }

    private var toolBar: some View {
        HStack(spacing: 0) {
            ForEach(tools, id: \.0) { tool in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) { selectedTool = tool.0 }
                    if tool.0 == "Shape" { addLayer(kind: .shape) }
                    if tool.0 == "Text" { addLayer(kind: .text) }
                    if tool.0 == "Image" { addLayer(kind: .image) }
                    if tool.0 == "Effects" { showInspector = true }
                } label: {
                    VStack(spacing: 6) {
                        AjiIcon(name: tool.1, size: 17, color: selectedTool == tool.0 ? EditorPalette.orange : EditorPalette.muted).font(.system(size: 17, weight: .semibold))
                        Text(aj(tool.0)).font(.system(size: 9, weight: .semibold))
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
                    addLayerButton(aj("Shape layer"), icon: "square", kind: .shape)
                    addLayerButton(aj("Text layer"), icon: "textformat", kind: .text)
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack(spacing: 13) {
                            AjiIcon(name: "photo", size: 20, color: EditorPalette.orange).frame(width: 24)
                            Text(aj("Import photo")).foregroundStyle(.white).font(.system(size: 14, weight: .semibold))
                            Spacer()
                            AjiIcon(name: "plus", size: 15, color: EditorPalette.muted)
                        }
                        .padding(15).background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    addLayerButton(aj("Image placeholder"), icon: "photo", kind: .image)
                    Button { showLayerPicker = false; showVideoImporter = true } label: {
                        HStack(spacing: 13) { AjiIcon(name: "video", size: 20, color: EditorPalette.orange).frame(width: 24); Text(aj("Import video")).foregroundStyle(.white).font(.system(size: 14, weight: .semibold)); Spacer(); AjiIcon(name: "plus", size: 15, color: EditorPalette.muted) }.padding(15).background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    Button { showLayerPicker = false; showAudioImporter = true } label: {
                        HStack(spacing: 13) { AjiIcon(name: "waveform", size: 20, color: EditorPalette.orange).frame(width: 24); Text(aj("Import audio")).foregroundStyle(.white).font(.system(size: 14, weight: .semibold)); Spacer(); AjiIcon(name: "plus", size: 15, color: EditorPalette.muted) }.padding(15).background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    addLayerButton(aj("Background"), icon: "rectangle.fill", kind: .background)
                }
                .padding(20)
            }
            .navigationTitle("Add to timeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(aj("Done")) { showLayerPicker = false }.foregroundStyle(EditorPalette.orange)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func addLayerButton(_ title: String, icon: String, kind: EditorLayer.Kind) -> some View {
        Button {
            addLayer(kind: kind)
            showLayerPicker = false
        } label: {
            HStack(spacing: 13) {
                AjiIcon(name: icon, size: 18, color: EditorPalette.orange).foregroundStyle(EditorPalette.orange).frame(width: 24)
                Text(title).foregroundStyle(.white).font(.system(size: 14, weight: .semibold))
                Spacer()
                AjiIcon(name: "plus", size: 15, color: EditorPalette.muted).foregroundStyle(EditorPalette.muted)
            }
            .padding(15).background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private func addLayer(kind: EditorLayer.Kind, assetName: String? = nil, sourceDuration: Double? = nil) {
        var layer = EditorLayer(
            name: "\(kind.clipName) \(layers.filter { $0.kind == kind }.count + 1)",
            kind: kind,
            color: kind == .shape ? EditorPalette.orange : .white,
            visible: true,
            locked: false
        )
        layer.assetName = assetName
        layer.sourceOut = sourceDuration ?? duration
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            layers.insert(layer, at: 0)
            selectedLayer = 0
        }
        persistDocument()
        showInspector = kind == .shape || kind == .text
    }

    private var inspectorSheet: some View {
        NavigationStack {
            ZStack {
                EditorPalette.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 19) {
                        effectsSection
                        Divider().overlay(Color.white.opacity(0.10))
                        VStack(alignment: .leading, spacing: 5) {
                            Text(aj("LAYER CONTROLS")).font(.system(size: 9, weight: .bold)).tracking(1.6).foregroundStyle(EditorPalette.orange)
                            Text(layers.indices.contains(selectedLayer) ? layers[selectedLayer].name : "Layer")
                                .font(.system(size: 23, weight: .bold, design: .rounded))
                        }

                        if layers.indices.contains(selectedLayer) {
                            layerEffectsSection
                            if layers[selectedLayer].kind == .video || layers[selectedLayer].kind == .audio {
                                clipTrimSection
                            }
                            HStack {
                                HStack(spacing: 8) { AjiIcon(name: "eye", size: 16); Text(aj("Visible")) }
                                Spacer()
                                Toggle("Visible", isOn: $layers[selectedLayer].visible).labelsHidden().tint(EditorPalette.orange)
                            }
                            HStack {
                                HStack(spacing: 8) { AjiIcon(name: "lock", size: 16); Text(aj("Locked")) }
                                Spacer()
                                Toggle("Locked", isOn: $layers[selectedLayer].locked).labelsHidden().tint(EditorPalette.orange)
                            }
                            Divider().overlay(Color.white.opacity(0.1))
                            poseControl(aj("Position X"), value: poseBinding(\.x), range: 0...1, display: { "\(Int($0 * 100))%" })
                            poseControl(aj("Position Y"), value: poseBinding(\.y), range: 0...1, display: { "\(Int($0 * 100))%" })
                            poseControl(aj("Scale"), value: poseBinding(\.scale), range: 0.2...2.5, display: { String(format: "%.2fx", $0) })
                            poseControl(aj("Rotation"), value: poseBinding(\.rotation), range: -180...180, display: { "\(Int($0))°" })
                            poseControl(aj("Opacity"), value: poseBinding(\.opacity), range: 0...1, display: { "\(Int($0 * 100))%" })
                            Button(action: addKeyframe) {
                                HStack(spacing: 8) {
                                    AjiIcon(name: "diamond.fill", size: 15, color: .black)
                                    Text("\(aj("Add keyframe")) · \(timecode)")
                                }
                                .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(.black)
                                    .frame(maxWidth: .infinity).padding(14)
                                    .background(EditorPalette.orange, in: RoundedRectangle(cornerRadius: 13))
                            }
                            Text("\(layers[selectedLayer].keyframes.count) keyframes on this layer")
                                .font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(EditorPalette.muted)
                        }
                    }
                    .padding(22)
                }
            }
            .navigationTitle("Properties")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(aj("Done")) { showInspector = false }.foregroundStyle(EditorPalette.orange)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }



    private let availableEffects = ["Off", "Soft Blur", "Glow", "Monochrome", "Warm", "Dream", "Sepia", "Invert", "Vignette", "Sharpen", "Contrast", "Fade", "Cool", "Vintage"]

    private var selectedLayerMediaDuration: Double {
        guard layers.indices.contains(selectedLayer),
              let name = layers[selectedLayer].assetName else { return duration }
        return max(0.1, MediaAssetStore.duration(for: ProjectStore.mediaURL(named: name)))
    }

    private var layerEffectsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("LAYER EFFECT").font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.orange)
            Menu {
                ForEach(availableEffects, id: \.self) { effect in
                    Button(effect) {
                        layers[selectedLayer].effectName = effect
                        persistDocument()
                    }
                }
            } label: {
                HStack {
                    Text(layers[selectedLayer].effectName).font(.system(size: 13, weight: .semibold))
                    Spacer()
                    AjiIcon(name: "chevron.down", size: 12, color: EditorPalette.orange)
                }
                .foregroundStyle(.white)
                .padding(13)
                .background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 12))
            }
            HStack {
                Text("Intensity").font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.75))
                Spacer()
                Text("\(Int(layers[selectedLayer].effectAmount * 100))%")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(EditorPalette.orange)
            }
            Slider(value: $layers[selectedLayer].effectAmount, in: 0...1).tint(EditorPalette.orange)
        }
        .padding(14)
        .background(EditorPalette.panel.opacity(0.7), in: RoundedRectangle(cornerRadius: 15))
    }

    private var clipTrimSection: some View {
        let maxDuration = selectedLayerMediaDuration
        return VStack(alignment: .leading, spacing: 12) {
            Text("SOURCE TRIM").font(.system(size: 9, weight: .bold)).tracking(1.4).foregroundStyle(EditorPalette.orange)
            VStack(spacing: 6) {
                HStack {
                    Text("IN").font(.system(size: 10, weight: .bold)).foregroundStyle(EditorPalette.muted)
                    Spacer()
                    Text(String(format: "%.2fs", layers[selectedLayer].sourceIn))
                        .font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(.white)
                }
                Slider(value: $layers[selectedLayer].sourceIn,
                       in: 0...max(0.01, min(maxDuration - 0.1, layers[selectedLayer].sourceOut - 0.1)))
                    .tint(EditorPalette.orange)
                    HStack {
                        Text("OUT").font(.system(size: 10, weight: .bold)).foregroundStyle(EditorPalette.muted)
                        Spacer()
                        Text(String(format: "%.2fs", layers[selectedLayer].sourceOut))
                            .font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(.white)
                    }
                    Slider(value: $layers[selectedLayer].sourceOut,
                           in: min(maxDuration, layers[selectedLayer].sourceIn + 0.1)...maxDuration)
                        .tint(EditorPalette.orange)
                }
            Text("Trim points are saved with this project.")
                .font(.system(size: 9)).foregroundStyle(EditorPalette.muted)
        }
        .padding(14)
        .background(EditorPalette.panel.opacity(0.7), in: RoundedRectangle(cornerRadius: 15))
    }

    private var effectsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(aj("Effects")).font(.system(size: 17, weight: .bold))
                    Text(aj("Effect preview")).font(.system(size: 10)).foregroundStyle(EditorPalette.muted)
                }
                Spacer()
                Text(selectedEffect.uppercased()).font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(EditorPalette.orange)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(["Off", "Soft Blur", "Glow", "Monochrome", "Warm", "Dream", "Sepia", "Invert", "Vignette", "Sharpen", "Contrast", "Fade", "Cool", "Vintage"], id: \.self) { effect in
                        Button {
                            withAnimation(.easeInOut(duration: reduceMotion ? 0.05 : 0.28)) { selectedEffect = effect }
                        } label: {
                            VStack(spacing: 7) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10).fill(Color(red: 0.10, green: 0.10, blue: 0.10))
                                    Circle().fill(LinearGradient(colors: [EditorPalette.orange, Color(red: 0.9, green: 0.25, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 26, height: 26)
                                        .modifier(EffectPreviewModifier(effect: effect, amount: 0.75))
                                }
                                .frame(width: 58, height: 48)
                                Text(aj(effect)).font(.system(size: 9, weight: .semibold)).foregroundStyle(selectedEffect == effect ? EditorPalette.orange : .white.opacity(0.72))
                            }
                            .padding(7)
                            .background(selectedEffect == effect ? EditorPalette.orange.opacity(0.12) : EditorPalette.panel, in: RoundedRectangle(cornerRadius: 13))
                            .overlay(RoundedRectangle(cornerRadius: 13).stroke(selectedEffect == effect ? EditorPalette.orange.opacity(0.7) : .clear, lineWidth: 1))
                        }.buttonStyle(.plain)
                    }
                }
            }
            HStack {
                Text(aj("Intensity")).font(.system(size: 11, weight: .semibold)).foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text("\(Int(effectAmount * 100))%").font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(EditorPalette.orange)
            }
            Slider(value: $effectAmount, in: 0...1).tint(EditorPalette.orange)
        }
        .padding(15)
        .background(EditorPalette.panel, in: RoundedRectangle(cornerRadius: 17))
    }

    private func poseControl(_ title: String, value: Binding<CGFloat>, range: ClosedRange<CGFloat>, display: @escaping (CGFloat) -> String) -> some View {
        VStack(spacing: 7) {
            HStack {
                Text(title).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.86))
                Spacer()
                Text(display(value.wrappedValue)).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(EditorPalette.orange)
            }
            Slider(value: value, in: range).tint(EditorPalette.orange)
        }
    }

    private func poseBinding(_ keyPath: WritableKeyPath<LayerPose, CGFloat>) -> Binding<CGFloat> {
        Binding(
            get: {
                guard layers.indices.contains(selectedLayer) else { return 0 }
                return layers[selectedLayer].pose(at: playhead)[keyPath: keyPath]
            },
            set: { newValue in
                guard layers.indices.contains(selectedLayer), !layers[selectedLayer].locked else { return }
                var pose = layers[selectedLayer].pose(at: playhead)
                pose[keyPath: keyPath] = newValue
                layers[selectedLayer].basePose = pose
                if !layers[selectedLayer].keyframes.isEmpty {
                    layers[selectedLayer].setKeyframe(at: playhead, pose: pose)
                }
                persistDocument()
            }
        )
    }

    private func addKeyframe() {
        guard layers.indices.contains(selectedLayer), !layers[selectedLayer].locked else { return }
        isPlaying = false
        var layer = layers[selectedLayer]
        let pose = layer.pose(at: playhead)
        if layer.keyframes.isEmpty && playhead > 0 {
            layer.setKeyframe(at: 0, pose: pose)
        }
        layer.basePose = pose
        layer.setKeyframe(at: playhead, pose: pose)
        layers[selectedLayer] = layer
        persistDocument()
    }


    private func importFile(_ result: Result<URL, Error>, kind: EditorLayer.Kind) {
        do {
            let source = try result.get()
            let access = source.startAccessingSecurityScopedResource()
            defer { if access { source.stopAccessingSecurityScopedResource() } }
            let ext = source.pathExtension.isEmpty ? (kind == .video ? "mp4" : "m4a") : source.pathExtension
            guard let name = ProjectStore.saveMedia(source, ext: ext) else { throw CocoaError(.fileWriteUnknown) }
            let mediaDuration = MediaAssetStore.duration(for: ProjectStore.mediaURL(named: name))
            addLayer(kind: kind, assetName: name, sourceDuration: mediaDuration)
            persistDocument()
        } catch { mediaError = error.localizedDescription }
    }

    @MainActor
    private func exportComposition() async {
        guard !isExporting else { return }
        isPlaying = false
        isExporting = true
        exportProgress = 0
        defer { isExporting = false }
        let dimensions = project.dimensions.components(separatedBy: " · ").first ?? "1080 × 1920"
        let parts = dimensions.components(separatedBy: " × ")
        let width = min(1280, max(480, Int(parts.first ?? "1080") ?? 1080))
        let height = min(1280, max(480, Int(parts.last ?? "1920") ?? 1920))
        let fps = min(30, max(24, frameRate))
        let totalFrames = Int(duration * Double(fps))
        do {
            let url = try await AjiVideoExporter.export(width: width, height: height, fps: fps, frameCount: totalFrames, audioClips: layers.filter { ($0.kind == .audio || $0.kind == .video) && $0.assetName != nil }.compactMap { layer in
                guard let name = layer.assetName else { return nil }
                return AjiAudioClip(url: ProjectStore.mediaURL(named: name), sourceIn: layer.sourceIn, sourceOut: layer.sourceOut)
            }) { frame in
                let time = Double(frame) / Double(fps)
                let canvas = AjiExportCanvas(layers: layers, time: time, effect: selectedEffect, amount: effectAmount)
                    .frame(width: CGFloat(width), height: CGFloat(height))
                let renderer = ImageRenderer(content: canvas)
                renderer.scale = 1
                let image = renderer.uiImage
                exportProgress = Double(frame + 1) / Double(totalFrames)
                return image
            }
            exportURL = url
        } catch { mediaError = error.localizedDescription }
    }

    private func restoreDocument() {
        guard let document = ProjectStore.loadDocument(name: project.name), !document.layers.isEmpty else { return }
        layers = document.layers.map { $0.restore() }
        selectedLayer = 0
    }

    private func persistDocument() {
        ProjectStore.saveDocument(name: project.name, dimensions: project.dimensions, layers: layers)
    }
}

private struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        path.closeSubpath()
        return path
    }
}


private struct EffectPreviewModifier: ViewModifier {
    let effect: String
    let amount: Double

    func body(content: Content) -> some View {
        switch effect {
        case "Soft Blur":
            content.blur(radius: 9 * amount)
        case "Glow":
            content.shadow(color: Color(red: 1, green: 0.34, blue: 0.08).opacity(amount * 0.9), radius: 28 * amount)
        case "Monochrome":
            content.saturation(1 - amount)
        case "Warm":
            content.saturation(1 + amount * 0.35).hueRotation(.degrees(-18 * amount)).brightness(0.04 * amount)
        case "Dream":
            content.blur(radius: 4 * amount).saturation(1 + amount * 0.25).brightness(0.08 * amount)
        case "Sepia":
            content.colorMultiply(Color(red: 1, green: 0.78, blue: 0.52)).saturation(1 - amount * 0.65)
        case "Invert":
            content.colorInvert().opacity(amount).overlay(content.opacity(1 - amount))
        case "Vignette":
            content.overlay(RadialGradient(colors: [.clear, .black.opacity(amount * 0.78)], center: .center, startRadius: 30, endRadius: 380))
        case "Sharpen":
            content.contrast(1 + amount * 0.8)
        case "Contrast":
            content.contrast(1 + amount * 1.4)
        case "Fade":
            content.opacity(1 - amount * 0.22).brightness(amount * 0.12).saturation(1 - amount * 0.4)
        case "Cool":
            content.colorMultiply(Color(red: 0.72, green: 0.86, blue: 1)).saturation(1 + amount * 0.2)
        case "Vintage":
            content.saturation(1 - amount * 0.45).contrast(1 + amount * 0.25).brightness(amount * 0.06).hueRotation(.degrees(-12 * amount))
        default:
            content
        }
    }
}

private enum EditorPalette {
    static let background = Color(red: 0.018, green: 0.018, blue: 0.018)
    static let panel = Color(red: 0.075, green: 0.075, blue: 0.075)
    static let orange = Color(red: 1, green: 0.40, blue: 0.08)
    static let muted = Color.white.opacity(0.46)
}
