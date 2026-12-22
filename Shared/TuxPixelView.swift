import SwiftUI

struct TuxPixelView: View {
    let mood: TuxMood
    var size: CGFloat = 24
    var faceOnly: Bool = false

    // Легенда:
    // . = прозрачный, B = чёрный, W = белый, O = оранжевый, R = красный (sudo), C = циан (терминал)
    private var grid: [String] {
        if faceOnly {
            return [
                "...BBBBBB...",
                "..BBBBBBBB..",
                ".BBWWBBWWBB.",
                ".BBWBBBBWBB.",
                "..BBOOOOBB..",
                "..BBOOOOBB..",
                "...BBBBBB..."
            ]
        }

        switch mood {
        case .wave:
            return [
                "....BBBB....",
                "...BBBBBB...",
                "..BBWBBWBB..",
                "..BBOOOOBB..",
                ".B.BWWWWB.B.",
                "B.BBWWWWBBBB",
                "..BBWWWWBB..",
                "..BBWWWWBB..",
                "..BBWWWWBB..",
                "...BB..BB...",
                "..OOO..OOO..",
                "..OOO..OOO.."
            ]
        case .sleep:
            return [
                "....BBBB....",
                "...BBBBBB...",
                "..BBBBBBBB..",
                "..BBOOOOBB..",
                "..BBWWWWBB..",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                "..BBWWWWBB..",
                "...BB..BB...",
                "..OOO..OOO..",
                "..OOO..OOO.."
            ]
        case .sudo:
            return [
                "....BBBB....",
                "...BBBBBB...",
                "..BBRBBRBB..",
                "..BBOOOOBB..",
                "..BBWWWWBB..",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                "..BBWWWWBB..",
                "...BB..BB...",
                "..OOO..OOO..",
                "..OOO..OOO.."
            ]
        case .terminal:
            return [
                "....BBBB....",
                "...BBBBBB...",
                "..BBCBBCBB..",
                "..BBOOOOBB..",
                "..BBWWWWBB..",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                "..BBWWWWBB..",
                "...BB..BB...",
                "..OOO..OOO..",
                "..OOO..OOO.."
            ]
        case .idle, .coffee:
            return [
                "....BBBB....",
                "...BBBBBB...",
                "..BBWBBWBB..",
                "..BBOOOOBB..",
                "..BBWWWWBB..",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                ".BBBWWWWBBB.",
                "..BBWWWWBB..",
                "...BB..BB...",
                "..OOO..OOO..",
                "..OOO..OOO.."
            ]
        }
    }

    private func color(for char: Character) -> Color {
        switch char {
        case "B": return Color(white: 0.14) // чуть светлее #000, чтобы Tux не сливался с чёрной таблеткой
        case "W": return .white
        case "O": return Color.orange
        case "R": return Color.red
        case "C": return Color.cyan
        default:  return .clear
        }
    }

    var body: some View {
        Canvas { context, canvasSize in
            let rows = grid.count
            let cols = grid.first?.count ?? 1
            let cellW = canvasSize.width / CGFloat(cols)
            let cellH = canvasSize.height / CGFloat(rows)

            for (r, row) in grid.enumerated() {
                for (c, ch) in row.enumerated() where ch != "." {
                    let rect = CGRect(
                        x: CGFloat(c) * cellW,
                        y: CGFloat(r) * cellH,
                        width: cellW + 0.3,
                        height: cellH + 0.3
                    )
                    context.fill(Path(rect), with: .color(color(for: ch)))
                }
            }
        }
        .frame(width: size, height: faceOnly ? size * 0.65 : size)
    }
}

