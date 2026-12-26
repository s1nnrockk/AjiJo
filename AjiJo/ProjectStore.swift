import SwiftUI
import UIKit

struct SavedProject: Codable, Identifiable {
    var id: UUID
    var name: String
    var dimensions: String
    var updated: String
    var tintHex: String
}

struct SavedLayer: Codable {
    var id: UUID
    var name: String
    var kind: String
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double
    var visible: Bool
    var locked: Bool
    var basePose: LayerPose
    var keyframes: [LayerKeyframe]
    var assetName: String?
    var sourceIn: Double?
    var sourceOut: Double?
    var effectName: String?
    var effectAmount: Double?

    init(_ layer: EditorLayer) {
        id = layer.id
        name = layer.name
        switch layer.kind {
        case .shape: kind = "shape"
        case .text: kind = "text"
        case .image: kind = "image"
        case .video: kind = "video"
        case .audio: kind = "audio"
        case .background: kind = "background"
        }
        var r: CGFloat = 1, g: CGFloat = 1, b: CGFloat = 1, a: CGFloat = 1
        UIColor(layer.color).getRed(&r, green: &g, blue: &b, alpha: &a)
        red = Double(r); green = Double(g); blue = Double(b); alpha = Double(a)
        visible = layer.visible
        locked = layer.locked
        basePose = layer.basePose
        keyframes = layer.keyframes
        assetName = layer.assetName
        sourceIn = layer.sourceIn
        sourceOut = layer.sourceOut
        effectName = layer.effectName
        effectAmount = layer.effectAmount
    }

    func restore() -> EditorLayer {
        let layerKind: EditorLayer.Kind
        switch kind {
        case "text": layerKind = .text
        case "image": layerKind = .image
        case "video": layerKind = .video
        case "audio": layerKind = .audio
        case "background": layerKind = .background
        default: layerKind = .shape
        }
        var layer = EditorLayer(name: name, kind: layerKind,
            color: Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha),
            visible: visible, locked: locked)
        layer.basePose = basePose
        layer.keyframes = keyframes
        layer.assetName = assetName
        layer.sourceIn = sourceIn ?? 0
        layer.sourceOut = sourceOut ?? 10
        layer.effectName = effectName ?? "Off"
        layer.effectAmount = effectAmount ?? 0.55
        return layer
    }
}

struct SavedEditorDocument: Codable {
    var projectName: String
    var dimensions: String
    var layers: [SavedLayer]
}

enum ProjectStore {
    private static let encoder = JSONEncoder()
    private static let decoder = JSONDecoder()

    private static var root: URL {
        let url = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("AjiJo", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    private static func safeName(_ name: String) -> String {
        let cleaned = name.lowercased().map { $0.isLetter || $0.isNumber ? $0 : "-" }
        return String(cleaned).trimmingCharacters(in: CharacterSet(charactersIn: "-")).prefix(48).description
    }

    static func saveProjects(_ projects: [SavedProject]) {
        guard let data = try? encoder.encode(projects) else { return }
        try? data.write(to: root.appendingPathComponent("projects.json"), options: .atomic)
    }

    static func loadProjects() -> [SavedProject]? {
        let url = root.appendingPathComponent("projects.json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode([SavedProject].self, from: data)
    }

    static func saveDocument(name: String, dimensions: String, layers: [EditorLayer]) {
        let document = SavedEditorDocument(projectName: name, dimensions: dimensions, layers: layers.map(SavedLayer.init))
        guard let data = try? encoder.encode(document) else { return }
        try? data.write(to: root.appendingPathComponent("\(safeName(name)).ajijo"), options: .atomic)
    }

    static func loadDocument(name: String) -> SavedEditorDocument? {
        let url = root.appendingPathComponent("\(safeName(name)).ajijo")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(SavedEditorDocument.self, from: data)
    }

    static func saveImage(_ data: Data) -> String? {
        let filename = "media-\(UUID().uuidString).jpg"
        let url = root.appendingPathComponent(filename)
        guard let image = UIImage(data: data), let jpeg = image.jpegData(compressionQuality: 0.94) else { return nil }
        do { try jpeg.write(to: url, options: .atomic); return filename } catch { return nil }
    }

    static func saveMedia(_ source: URL, ext: String) -> String? {
        let filename = "media-\(UUID().uuidString).\(ext)"
        let destination = root.appendingPathComponent(filename)
        do { try FileManager.default.copyItem(at: source, to: destination); return filename } catch { return nil }
    }

    static func mediaURL(named filename: String) -> URL { root.appendingPathComponent(filename) }

    static func imageURL(named filename: String) -> URL {
        root.appendingPathComponent(filename)
    }
}
