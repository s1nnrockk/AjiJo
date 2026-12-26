import SwiftUI

/// AjiJo's lightweight custom vector icon set. Icons are drawn as paths,
/// keeping the interface crisp without emoji or external icon dependencies.
struct AjiIcon: View {
    let name: String
    var size: CGFloat = 18
    var lineWidth: CGFloat = 1.8
    var color: Color = .white

    var body: some View {
        Canvas { context, canvasSize in
            let s = min(canvasSize.width, canvasSize.height)
            let scale = s / 24
            var p = Path()
            func line(_ points: [CGPoint], close: Bool = false) {
                guard let first = points.first else { return }
                p.move(to: CGPoint(x: first.x * scale, y: first.y * scale))
                for point in points.dropFirst() { p.addLine(to: CGPoint(x: point.x * scale, y: point.y * scale)) }
                if close { p.closeSubpath() }
            }
            func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat = 2) {
                p.addRoundedRect(in: CGRect(x: x * scale, y: y * scale, width: w * scale, height: h * scale), cornerSize: CGSize(width: r * scale, height: r * scale))
            }
            func circle(_ x: CGFloat, _ y: CGFloat, _ d: CGFloat) {
                p.addEllipse(in: CGRect(x: x * scale, y: y * scale, width: d * scale, height: d * scale))
            }
            switch name {
            case "plus", "plus.square":
                line([CGPoint(x: 12,y: 4), CGPoint(x: 12,y: 20)])
                line([CGPoint(x: 4,y: 12), CGPoint(x: 20,y: 12)])
            case "play.fill":
                line([CGPoint(x: 7,y: 4), CGPoint(x: 20,y: 12), CGPoint(x: 7,y: 20)], close: true)
            case "pause.fill":
                rect(5,4,5,16,1); rect(14,4,5,16,1)
            case "chevron.left", "back":
                line([CGPoint(x: 15,y: 4), CGPoint(x: 7,y: 12), CGPoint(x: 15,y: 20)])
            case "arrow.right":
                line([CGPoint(x: 4,y: 12), CGPoint(x: 20,y: 12)])
                line([CGPoint(x: 14,y: 6), CGPoint(x: 20,y: 12), CGPoint(x: 14,y: 18)])
            case "photo", "photo.on.rectangle.angled":
                rect(3,4,18,16,2)
                circle(7,7,3)
                line([CGPoint(x: 4,y: 18), CGPoint(x: 10,y: 12), CGPoint(x: 14,y: 16), CGPoint(x: 17,y: 13), CGPoint(x: 21,y: 18)])
            case "textformat":
                line([CGPoint(x: 4,y: 6), CGPoint(x: 20,y: 6)])
                line([CGPoint(x: 12,y: 6), CGPoint(x: 12,y: 20)])
                line([CGPoint(x: 8,y: 20), CGPoint(x: 16,y: 20)])
            case "square", "square.on.circle", "square.stack.3d.up.fill", "plus.square":
                rect(4,4,16,16,2)
                if name.contains("stack") { line([CGPoint(x: 7,y: 2),CGPoint(x: 21,y: 2),CGPoint(x: 21,y: 16)]) }
                if name == "plus.square" {
                    line([CGPoint(x: 12,y: 8),CGPoint(x: 12,y: 16)])
                    line([CGPoint(x: 8,y: 12),CGPoint(x: 16,y: 12)])
                }
            case "square.grid.2x2":
                rect(3,3,8,8,1); rect(13,3,8,8,1)
                rect(3,13,8,8,1); rect(13,13,8,8,1)
            case "rectangle.fill", "dock.rectangle":
                rect(2,5,20,14,3)
                if name == "dock.rectangle" {
                    line([CGPoint(x: 5,y: 15),CGPoint(x: 19,y: 15)])
                    circle(6,7,2); circle(11,7,2); circle(16,7,2)
                }
            case "eye":
                line([CGPoint(x: 2,y: 12),CGPoint(x: 6,y: 7),CGPoint(x: 12,y: 5),CGPoint(x: 18,y: 7),CGPoint(x: 22,y: 12),CGPoint(x: 18,y: 17),CGPoint(x: 12,y: 19),CGPoint(x: 6,y: 17),CGPoint(x: 2,y: 12)])
                circle(9,9,6)
            case "lock":
                rect(4,10,16,11,2)
                p.addRoundedRect(in: CGRect(x: 7 * scale, y: 3 * scale, width: 10 * scale, height: 12 * scale), cornerSize: CGSize(width: 5 * scale, height: 5 * scale))
                p.addRect(CGRect(x: 9 * scale, y: 10 * scale, width: 6 * scale, height: 6 * scale))
            case "diamond.fill", "diamond":
                line([CGPoint(x: 12,y: 2),CGPoint(x: 22,y: 12),CGPoint(x: 12,y: 22),CGPoint(x: 2,y: 12)], close: true)
            case "clock.arrow.circlepath":
                circle(3,3,18)
                line([CGPoint(x: 12,y: 6),CGPoint(x: 12,y: 12),CGPoint(x: 17,y: 15)])
            case "slider.horizontal.3":
                line([CGPoint(x: 3,y: 6),CGPoint(x: 21,y: 6)])
                line([CGPoint(x: 3,y: 12),CGPoint(x: 21,y: 12)])
                line([CGPoint(x: 3,y: 18),CGPoint(x: 21,y: 18)])
                circle(7,3,6); circle(14,9,6); circle(5,15,6)
            case "square.and.arrow.up":
                rect(4,10,16,11,2)
                line([CGPoint(x: 12,y: 3),CGPoint(x: 12,y: 15)])
                line([CGPoint(x: 7,y: 8),CGPoint(x: 12,y: 3),CGPoint(x: 17,y: 8)])
            case "cursorarrow":
                line([CGPoint(x: 5,y: 3),CGPoint(x: 18,y: 15),CGPoint(x: 12,y: 16),CGPoint(x: 10,y: 22)], close: true)
            case "wand.and.stars", "sparkles":
                line([CGPoint(x: 5,y: 19),CGPoint(x: 18,y: 6)])
                line([CGPoint(x: 14,y: 4),CGPoint(x: 16,y: 2),CGPoint(x: 18,y: 4),CGPoint(x: 16,y: 6)], close: true)
                line([CGPoint(x: 5,y: 3),CGPoint(x: 6,y: 6),CGPoint(x: 9,y: 7),CGPoint(x: 6,y: 8),CGPoint(x: 5,y: 11),CGPoint(x: 4,y: 8),CGPoint(x: 1,y: 7),CGPoint(x: 4,y: 6),CGPoint(x: 5,y: 3)])
            case "waveform.path":
                line([CGPoint(x: 2,y: 12),CGPoint(x: 5,y: 12),CGPoint(x: 7,y: 6),CGPoint(x: 9,y: 18),CGPoint(x: 12,y: 3),CGPoint(x: 15,y: 20),CGPoint(x: 18,y: 8),CGPoint(x: 20,y: 12),CGPoint(x: 22,y: 12)])
            case "minus.magnifyingglass", "plus.magnifyingglass":
                circle(2,2,14)
                line([CGPoint(x: 16,y: 16),CGPoint(x: 22,y: 22)])
                line([CGPoint(x: 6,y: 9),CGPoint(x: 12,y: 9)])
                if name.hasPrefix("plus") { line([CGPoint(x: 9,y: 6),CGPoint(x: 9,y: 12)]) }
            case "backward.end.fill":
                line([CGPoint(x: 20,y: 4),CGPoint(x: 9,y: 12),CGPoint(x: 20,y: 20)], close: true)
                rect(4,4,2,16,1)
            case "forward.frame.fill":
                line([CGPoint(x: 4,y: 4),CGPoint(x: 15,y: 12),CGPoint(x: 4,y: 20)], close: true)
                rect(18,4,2,16,1)
            case "checkmark":
                line([CGPoint(x: 4,y: 12),CGPoint(x: 10,y: 18),CGPoint(x: 20,y: 6)])
            case "globe":
                circle(2,2,20)
                line([CGPoint(x: 2,y: 12),CGPoint(x: 22,y: 12)])
                line([CGPoint(x: 12,y: 2),CGPoint(x: 9,y: 7),CGPoint(x: 8,y: 12),CGPoint(x: 9,y: 17),CGPoint(x: 12,y: 22)])
                line([CGPoint(x: 12,y: 2),CGPoint(x: 15,y: 7),CGPoint(x: 16,y: 12),CGPoint(x: 15,y: 17),CGPoint(x: 12,y: 22)])
            case "ellipsis":
                circle(2,10,4); circle(10,10,4); circle(18,10,4)
            default:
                circle(3,3,18)
                line([CGPoint(x: 7,y: 12),CGPoint(x: 17,y: 12)])
                line([CGPoint(x: 12,y: 7),CGPoint(x: 12,y: 17)])
            }
            context.stroke(p, with: .foreground(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
