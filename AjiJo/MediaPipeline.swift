import SwiftUI
import AVFoundation
import AVKit
import CoreVideo
import CoreGraphics
import UIKit

struct AjiAudioClip {
    let url: URL
    let sourceIn: Double
    let sourceOut: Double
}

struct ExportedMedia: Identifiable {
    let id = UUID()
    let url: URL
}

struct ActivityShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

enum MediaAssetStore {
    static func thumbnail(for url: URL) -> UIImage? {
        thumbnail(for: url, at: 0)
    }

    static func thumbnail(for url: URL, at seconds: Double) -> UIImage? {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 1280, height: 1280)
        let time = CMTime(seconds: max(0, seconds), preferredTimescale: 600)
        guard let frame = try? generator.copyCGImage(at: time, actualTime: nil) else { return nil }
        return UIImage(cgImage: frame)
    }

    static func duration(for url: URL) -> Double {
        let value = AVURLAsset(url: url).duration.seconds
        return value.isFinite ? max(0.1, value) : 10
    }
}


struct TimelineVideoPreview: View {
    let url: URL
    let playhead: Double
    let isPlaying: Bool
    let sourceIn: Double
    let sourceOut: Double
    @State private var player: AVPlayer

    init(url: URL, playhead: Double, isPlaying: Bool, sourceIn: Double, sourceOut: Double) {
        self.url = url
        self.playhead = playhead
        self.isPlaying = isPlaying
        self.sourceIn = sourceIn
        self.sourceOut = sourceOut
        _player = State(initialValue: AVPlayer(url: url))
    }

    var body: some View {
        PlayerLayerHost(player: player)
            .onAppear { synchronize() }
            .onChange(of: isPlaying) { _ in synchronize() }
            .onChange(of: playhead) { _ in if !isPlaying { synchronize() } }
            .onChange(of: sourceIn) { _ in synchronize() }
            .onChange(of: sourceOut) { _ in synchronize() }
            .onDisappear { player.pause() }
    }

    private func synchronize() {
        player.currentItem?.forwardPlaybackEndTime = CMTime(seconds: max(sourceIn + 0.05, sourceOut), preferredTimescale: 600)
        let local = sourceIn + playhead
        if isPlaying {
            let current = player.currentTime().seconds
            if !current.isFinite || current < sourceIn || current >= sourceOut || abs(current - local) > 0.65 {
                player.seek(to: CMTime(seconds: min(sourceOut, max(sourceIn, local)), preferredTimescale: 600),
                            toleranceBefore: .zero, toleranceAfter: .zero)
            }
            player.play()
        } else {
            player.pause()
            player.seek(to: CMTime(seconds: min(sourceOut, max(sourceIn, local)), preferredTimescale: 600),
                        toleranceBefore: .zero, toleranceAfter: .zero)
        }
    }
}

struct TimelineAudioPreview: View {
    let url: URL
    let playhead: Double
    let isPlaying: Bool
    let sourceIn: Double
    let sourceOut: Double
    @State private var player: AVPlayer

    init(url: URL, playhead: Double, isPlaying: Bool, sourceIn: Double, sourceOut: Double) {
        self.url = url
        self.playhead = playhead
        self.isPlaying = isPlaying
        self.sourceIn = sourceIn
        self.sourceOut = sourceOut
        _player = State(initialValue: AVPlayer(url: url))
    }

    var body: some View {
        Color.clear.frame(width: 1, height: 1).opacity(0.001)
            .onAppear { synchronize() }
            .onChange(of: isPlaying) { _ in synchronize() }
            .onChange(of: playhead) { _ in if !isPlaying { synchronize() } }
            .onChange(of: sourceIn) { _ in synchronize() }
            .onChange(of: sourceOut) { _ in synchronize() }
            .onDisappear { player.pause() }
    }

    private func synchronize() {
        player.currentItem?.forwardPlaybackEndTime = CMTime(seconds: max(sourceIn + 0.05, sourceOut), preferredTimescale: 600)
        let local = sourceIn + playhead
        if isPlaying {
            let current = player.currentTime().seconds
            if !current.isFinite || current < sourceIn || current >= sourceOut || abs(current - local) > 0.65 {
                player.seek(to: CMTime(seconds: min(sourceOut, max(sourceIn, local)), preferredTimescale: 600),
                            toleranceBefore: .zero, toleranceAfter: .zero)
            }
            player.play()
        } else {
            player.pause()
            player.seek(to: CMTime(seconds: min(sourceOut, max(sourceIn, local)), preferredTimescale: 600),
                        toleranceBefore: .zero, toleranceAfter: .zero)
        }
    }
}

private struct PlayerLayerHost: UIViewRepresentable {
    let player: AVPlayer
    func makeUIView(context: Context) -> PlayerLayerView {
        let view = PlayerLayerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspect
        return view
    }
    func updateUIView(_ uiView: PlayerLayerView, context: Context) {
        if uiView.playerLayer.player !== player { uiView.playerLayer.player = player }
    }
}

private final class PlayerLayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

struct AjiLayerEffectModifier: ViewModifier {
    let effect: String
    let amount: Double
    func body(content: Content) -> some View {
        switch effect {
        case "Soft Blur": content.blur(radius: 9 * amount)
        case "Glow": content.shadow(color: Color.orange.opacity(amount * 0.9), radius: 28 * amount)
        case "Monochrome": content.saturation(1 - amount)
        case "Warm": content.saturation(1 + amount * 0.35).hueRotation(.degrees(-18 * amount)).brightness(0.04 * amount)
        case "Dream": content.blur(radius: 4 * amount).saturation(1 + amount * 0.25).brightness(0.08 * amount)
        case "Sepia": content.colorMultiply(Color(red: 1, green: 0.78, blue: 0.52)).saturation(1 - amount * 0.65)
        case "Invert": content.colorInvert().opacity(amount).overlay(content.opacity(1 - amount))
        case "Vignette": content.overlay(RadialGradient(colors: [.clear, .black.opacity(amount * 0.78)], center: .center, startRadius: 30, endRadius: 700))
        case "Sharpen": content.contrast(1 + amount * 0.8)
        case "Contrast": content.contrast(1 + amount * 1.4)
        case "Fade": content.opacity(1 - amount * 0.22).brightness(amount * 0.12).saturation(1 - amount * 0.4)
        case "Cool": content.colorMultiply(Color(red: 0.72, green: 0.86, blue: 1)).saturation(1 + amount * 0.2)
        case "Vintage": content.saturation(1 - amount * 0.45).contrast(1 + amount * 0.25).brightness(amount * 0.06).hueRotation(.degrees(-12 * amount))
        default: content
        }
    }
}

struct AjiExportCanvas: View {
    let layers: [EditorLayer]
    let time: Double
    let effect: String
    let amount: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                ForEach(layers) { layer in
                    if layer.visible {
                        layerContent(layer, size: proxy.size)
                            .modifier(AjiLayerEffectModifier(effect: layer.effectName, amount: layer.effectAmount))
                            .opacity(layer.pose(at: time).opacity)
                            .scaleEffect(layer.pose(at: time).scale)
                            .rotationEffect(.degrees(layer.pose(at: time).rotation))
                            .offset(x: (layer.pose(at: time).x - 0.5) * proxy.size.width,
                                    y: (layer.pose(at: time).y - 0.5) * proxy.size.height)
                    }
                }
            }
            .modifier(AjiExportEffect(effect: effect, amount: amount))
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .background(Color.black)
    }

    @ViewBuilder
    private func layerContent(_ layer: EditorLayer, size: CGSize) -> some View {
        switch layer.kind {
        case .background:
            LinearGradient(colors: [Color(red: 0.14, green: 0.14, blue: 0.14), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        case .shape:
            RoundedRectangle(cornerRadius: size.width * 0.055)
                .fill(layer.color.gradient)
                .frame(width: size.width * 0.34, height: size.width * 0.34)
                .shadow(color: layer.color.opacity(0.35), radius: 25, y: 10)
        case .text:
            VStack(spacing: 5) {
                Text("MAKE")
                Text("IT MOVE.").foregroundStyle(Color(red: 1, green: 0.36, blue: 0.08))
            }
            .font(.system(size: max(19, size.width * 0.105), weight: .black, design: .rounded))
            .tracking(-1.5)
        case .image:
            if let name = layer.assetName, let image = UIImage(contentsOfFile: ProjectStore.imageURL(named: name).path) {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(maxWidth: size.width * 0.82, maxHeight: size.height * 0.82)
            }
        case .video:
            if let name = layer.assetName, time <= layer.sourceOut - layer.sourceIn,
               let image = MediaAssetStore.thumbnail(for: ProjectStore.mediaURL(named: name), at: layer.sourceIn + time) {
                Image(uiImage: image).resizable().scaledToFit()
                    .frame(maxWidth: size.width * 0.82, maxHeight: size.height * 0.82)
            }
        case .audio:
            EmptyView()
        }
    }
}

private struct AjiExportEffect: ViewModifier {
    let effect: String
    let amount: Double
    func body(content: Content) -> some View {
        switch effect {
        case "Soft Blur": content.blur(radius: 9 * amount)
        case "Glow": content.shadow(color: Color.orange.opacity(amount * 0.9), radius: 28 * amount)
        case "Monochrome": content.saturation(1 - amount)
        case "Warm": content.saturation(1 + amount * 0.35).hueRotation(.degrees(-18 * amount)).brightness(0.04 * amount)
        case "Dream": content.blur(radius: 4 * amount).saturation(1 + amount * 0.25).brightness(0.08 * amount)
        case "Sepia": content.colorMultiply(Color(red: 1, green: 0.78, blue: 0.52)).saturation(1 - amount * 0.65)
        case "Invert": content.colorInvert().opacity(amount).overlay(content.opacity(1 - amount))
        case "Vignette": content.overlay(RadialGradient(colors: [.clear, .black.opacity(amount * 0.78)], center: .center, startRadius: 30, endRadius: 700))
        case "Sharpen": content.contrast(1 + amount * 0.8)
        case "Contrast": content.contrast(1 + amount * 1.4)
        case "Fade": content.opacity(1 - amount * 0.22).brightness(amount * 0.12).saturation(1 - amount * 0.4)
        case "Cool": content.colorMultiply(Color(red: 0.72, green: 0.86, blue: 1)).saturation(1 + amount * 0.2)
        case "Vintage": content.saturation(1 - amount * 0.45).contrast(1 + amount * 0.25).brightness(amount * 0.06).hueRotation(.degrees(-12 * amount))
        default: content
        }
    }
}

enum AjiVideoExporter {
    static func export(width: Int, height: Int, fps: Int, frameCount: Int, audioClips: [AjiAudioClip],
                       frameProvider: @MainActor (Int) -> UIImage?) async throws -> URL {
        let silentURL = FileManager.default.temporaryDirectory.appendingPathComponent("ajijo-video-\(UUID().uuidString).mp4")
        let writer = try AVAssetWriter(outputURL: silentURL, fileType: .mp4)
        let settings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: max(2_000_000, width * height * 4)]
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
        input.expectsMediaDataInRealTime = false
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: input,
            sourcePixelBufferAttributes: [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
                kCVPixelBufferWidthKey as String: width,
                kCVPixelBufferHeightKey as String: height,
                kCVPixelBufferCGImageCompatibilityKey as String: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
            ])
        guard writer.canAdd(input) else { throw ExportError.writerSetup }
        writer.add(input)
        guard writer.startWriting() else { throw writer.error ?? ExportError.writerStart }
        writer.startSession(atSourceTime: .zero)

        for index in 0..<frameCount {
            while !input.isReadyForMoreMediaData {
                if writer.status == .failed { throw writer.error ?? ExportError.frameWrite }
                try await Task.sleep(nanoseconds: 2_000_000)
            }
            guard let image = await frameProvider(index), let buffer = makePixelBuffer(image, width: width, height: height) else {
                throw ExportError.frameRender
            }
            let time = CMTime(value: Int64(index), timescale: Int32(fps))
            guard adaptor.append(buffer, withPresentationTime: time) else {
                throw writer.error ?? ExportError.frameWrite
            }
        }
        input.markAsFinished()
        await withCheckedContinuation { continuation in
            writer.finishWriting { continuation.resume() }
        }
        guard writer.status == .completed else { throw writer.error ?? ExportError.writerFinish }

        guard !audioClips.isEmpty else { return silentURL }
        return try await muxAudio(videoURL: silentURL, audioClips: audioClips)
    }

    private static func makePixelBuffer(_ image: UIImage, width: Int, height: Int) -> CVPixelBuffer? {
        var optionalBuffer: CVPixelBuffer?
        let attributes = [kCVPixelBufferCGImageCompatibilityKey: true,
                          kCVPixelBufferCGBitmapContextCompatibilityKey: true] as CFDictionary
        guard CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attributes, &optionalBuffer) == kCVReturnSuccess,
              let buffer = optionalBuffer,
              let cgImage = image.cgImage else { return nil }
        CVPixelBufferLockBaseAddress(buffer, [])
        defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
        guard let context = CGContext(data: CVPixelBufferGetBaseAddress(buffer),
                                      width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
        context.interpolationQuality = .high
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return buffer
    }

    private static func muxAudio(videoURL: URL, audioClips: [AjiAudioClip]) async throws -> URL {
        let composition = AVMutableComposition()
        let videoAsset = AVURLAsset(url: videoURL)
        guard let sourceVideo = try await videoAsset.loadTracks(withMediaType: .video).first,
              let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            throw ExportError.audioMux
        }
        let videoDuration = try await videoAsset.load(.duration)
        try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceVideo, at: .zero)
        for clip in audioClips {
            let audioAsset = AVURLAsset(url: clip.url)
            guard let sourceAudio = try await audioAsset.loadTracks(withMediaType: .audio).first,
                  let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else { continue }
            let audioDuration = try await audioAsset.load(.duration)
            let sourceStart = CMTime(seconds: max(0, clip.sourceIn), preferredTimescale: 600)
            let requestedDuration = CMTime(seconds: max(0.05, clip.sourceOut - clip.sourceIn), preferredTimescale: 600)
            let availableDuration = CMTimeSubtract(audioDuration, sourceStart)
            let clipDuration = CMTimeMinimum(videoDuration, CMTimeMinimum(requestedDuration, availableDuration))
            guard CMTimeCompare(clipDuration, .zero) > 0 else { continue }
            try audioTrack.insertTimeRange(CMTimeRange(start: sourceStart, duration: clipDuration), of: sourceAudio, at: .zero)
        }
        let output = FileManager.default.temporaryDirectory.appendingPathComponent("AjiJo-\(UUID().uuidString).mp4")
        guard let session = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            throw ExportError.audioMux
        }
        session.outputURL = output
        session.outputFileType = .mp4
        await withCheckedContinuation { continuation in
            session.exportAsynchronously { continuation.resume() }
        }
        guard session.status == .completed else { throw session.error ?? ExportError.audioMux }
        return output
    }

    enum ExportError: Error {
        case writerSetup, writerStart, writerFinish, frameWrite, frameRender, audioMux
    }
}
