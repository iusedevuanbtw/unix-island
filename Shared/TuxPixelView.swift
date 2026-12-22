import SwiftUI

struct TuxPixelView: View {
    let mood: TuxMood
    var size: CGFloat = 24
    var faceOnly: Bool = false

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
        case "B": return Color(white: 0.14)
        case "W": return .white
        case "O": return Color.orange
        case "R": return Color.red
        case "C": return Color.cyan
        default:  return .clear
        }
    }

    var body: some View {
        let rows = grid.count
        let cols = grid.first?.count ?? 1
        let height = faceOnly ? size * 0.65 : size
        let cellW = size / CGFloat(cols)
        let cellH = height / CGFloat(rows)

        VStack(spacing: 0) {
            ForEach(0..<rows, id: \.self) { r in
                let rowChars = Array(grid[r])
                HStack(spacing: 0) {
                    ForEach(0..<rowChars.count, id: \.self) { c in
                        Rectangle()
                            .fill(color(for: rowChars[c]))
                            .frame(width: cellW, height: cellH)
                    }
                }
            }
        }
        .frame(width: size, height: height)
    }
}
