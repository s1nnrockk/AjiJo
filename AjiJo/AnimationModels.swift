import SwiftUI

struct LayerPose: Equatable, Codable {
    var x: CGFloat = 0.5
    var y: CGFloat = 0.42
    var scale: CGFloat = 1
    var rotation: CGFloat = 0
    var opacity: CGFloat = 1

    static func interpolate(_ a: LayerPose, _ b: LayerPose, progress raw: CGFloat) -> LayerPose {
        let linear = min(1, max(0, raw))
        let t = linear * linear * (3 - 2 * linear)
        return LayerPose(
            x: a.x + (b.x - a.x) * t,
            y: a.y + (b.y - a.y) * t,
            scale: a.scale + (b.scale - a.scale) * t,
            rotation: a.rotation + (b.rotation - a.rotation) * t,
            opacity: a.opacity + (b.opacity - a.opacity) * t
        )
    }
}

struct LayerKeyframe: Identifiable, Equatable, Codable {
    let id = UUID()
    var time: Double
    var pose: LayerPose
}

struct EditorLayer: Identifiable {
    enum Kind: Equatable {
        case shape, text, image, video, audio, background

        var icon: String {
            switch self {
            case .shape: return "square"
            case .text: return "textformat"
            case .image: return "photo"
            case .video: return "video"
            case .audio: return "waveform"
            case .background: return "rectangle.fill"
            }
        }

        var clipName: String {
            switch self {
            case .shape: return "Shape"
            case .text: return "Text"
            case .image: return "Image"
            case .video: return "Video"
            case .audio: return "Audio"
            case .background: return "Background"
            }
        }
    }

    let id = UUID()
    var name: String
    var kind: Kind
    var color: Color
    var visible: Bool
    var locked: Bool
    var basePose = LayerPose()
    var keyframes: [LayerKeyframe] = []
    var assetName: String? = nil
    var sourceIn: Double = 0
    var sourceOut: Double = 10
    var effectName: String = "Off"
    var effectAmount: Double = 0.55

    func pose(at time: Double) -> LayerPose {
        guard !keyframes.isEmpty else { return basePose }
        let frames = keyframes.sorted { $0.time < $1.time }
        guard let first = frames.first, let last = frames.last else { return basePose }
        if time <= first.time { return first.pose }
        if time >= last.time { return last.pose }

        for index in 0..<(frames.count - 1) {
            let left = frames[index]
            let right = frames[index + 1]
            if time >= left.time && time <= right.time {
                let span = max(0.0001, right.time - left.time)
                return LayerPose.interpolate(left.pose, right.pose, progress: CGFloat((time - left.time) / span))
            }
        }
        return basePose
    }

    mutating func setKeyframe(at time: Double, pose: LayerPose) {
        if let index = keyframes.firstIndex(where: { abs($0.time - time) < 0.025 }) {
            keyframes[index].pose = pose
        } else {
            keyframes.append(LayerKeyframe(time: time, pose: pose))
            keyframes.sort { $0.time < $1.time }
        }
    }
}
