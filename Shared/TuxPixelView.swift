import SwiftUI

struct TuxPixelView: View {
    let mood: TuxMood
    var size: CGFloat = 24
    var faceOnly: Bool = false

    // Палитра:
    // . = прозрачный, D = контур, B = тело, S = блик на голове
    // W = белый, G = тень на пузе, O = оранжевый, A = тёмно-оранжевый, Y = блик клюва
    // R = красный (sudo), C = циан (terminal/sleep), M = матричный зелёный, K = кофе
    private var grid: [String] {
        if faceOnly {
            switch mood {
            case .sudo:
                return [
                    "...DDDDDD...",
                    "..DBBBBBBD..",
                    ".DBRRBBWRBD.",
                    ".DBRBBBBRBD.",
                    "..DBOYYOBD..",
                    "..DBOOOOBD..",
                    "...DBBBBD...",
                    "....DDDD...."
                ]
            case .terminal:
                return [
                    "...DDDDDD...",
                    "..DBBBBBBD..",
                    ".DCCCCCCCCD.",
                    ".DCWWCCWWCD.",
                    "..DBOYYOBD..",
                    "..DBOOOOBD..",
                    "...DBBBBD...",
                    "....DDDD...."
                ]
            default:
                return [
                    "...DDDDDD...",
                    "..DBBBBBBD..",
                    ".DBWWBBWWBD.",
                    ".DBWBBBBWBD.",
                    "..DBOYYOBD..",
                    "..DBOOOOBD..",
                    "...DBBBBD...",
                    "....DDDD...."
                ]
            }
        }

        switch mood {
        case .wave:
            return [
                "......DDDD......",
                "....DDBBBBDD....",
                "...DBBBSBBBBD...",
                "...DBWWWWWWBD..D",
                "..DBBWWBBWWBBDDB",
                "..DBBWBBBBWBBDB.",
                "..DBBBOYYOBBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBBD..",
                "DBBBGWWWWWWGBD..",
                "DBBBGWWWWWWGBD..",
                ".DBBGGWWWWGGBD..",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        case .sleep:
            return [
                "......DDDD...CCC",
                "....DDBBBBDD..C.",
                "...DBBBSBBBBDCCC",
                "...DBWWWWWWBD...",
                "..DBBBBBBBBBBD..",
                "..DBBBBBBBBBBD..",
                "..DBBBOYYOBBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBBDD.",
                "DBBBGWWWWWWGBBBD",
                "DBBBGWWWWWWGBBBD",
                ".DBBGGWWWWGGBBD.",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        case .sudo:
            return [
                "......DDDD......",
                "....DDRRRRDD....",
                "...DBBRSBRBBD...",
                "...DBWWWWWWBD...",
                "..DBBRRBBRRBBD..",
                "..DBBRBBBBRBBD..",
                "..DBBBOYYOBBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBBDD.",
                "DBBBGWWWWWWGBBBD",
                "DBBBGWWWWWWGBBBD",
                ".DBBGGWWWWGGBBD.",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        case .terminal:
            return [
                "......DDDD......",
                "....DDBBBBDD....",
                "...DBBBSBBBBD...",
                "...DBWWWWWWBD...",
                "..DCCCCCCCCCCD..",
                "..DCWWCCCCWWCD..",
                "..DBBMOYYOMBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBBDD.",
                "DBBBGWWWWWWGBBBD",
                "DBBBGWWWWWWGBBBD",
                ".DBBGGWWWWGGBBD.",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        case .coffee:
            return [
                "......DDDD...W..",
                "....DDBBBBDD.W..",
                "...DBBBSBBBBD...",
                "...DBWWWWWWBD...",
                "..DBBWWBBWWBBD..",
                "..DBBWBBBBWBBD..",
                "..DBBBOYYOBBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBKWW.",
                "DBBBGWWWWWWGKWKW",
                "DBBBGWWWWWWGKWW.",
                ".DBBGGWWWWGGKDD.",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        case .idle:
            return [
                "......DDDD......",
                "....DDBBBBDD....",
                "...DBBBSBBBBD...",
                "...DBWWWWWWBD...",
                "..DBBWWBBWWBBD..",
                "..DBBWBBBBWBBD..",
                "..DBBBOYYOBBBD..",
                "..DBBBOOOOBBBD..",
                ".DDBBWWWWWWBBDD.",
                "DBBBGWWWWWWGBBBD",
                "DBBBGWWWWWWGBBBD",
                ".DBBGGWWWWGGBBD.",
                "..DBBGGGGGGBBD..",
                "..DBBD.DD.DBBD..",
                ".DOOOAD..DAOOOD.",
                "..AAAA....AAAA.."
            ]
        }
    }

    private func color(for char: Character) -> Color {
        switch char {
        case "D": return Color(red: 0.08, green: 0.08, blue: 0.10)
        case "B": return Color(red: 0.18, green: 0.18, blue: 0.22)
        case "S": return Color(red: 0.30, green: 0.30, blue: 0.36)
        case "W": return .white
        case "G": return Color(red: 0.80, green: 0.82, blue: 0.86)
        case "O": return Color(red: 1.00, green: 0.58, blue: 0.00)
        case "A": return Color(red: 0.80, green: 0.40, blue: 0.00)
        case "Y": return Color(red: 1.00, green: 0.84, blue: 0.04)
        case "R": return Color(red: 1.00, green: 0.23, blue: 0.19)
        case "C": return Color(red: 0.20, green: 0.68, blue: 0.90)
        case "M": return Color(red: 0.19, green: 0.82, blue: 0.35)
        case "K": return Color(red: 0.55, green: 0.35, blue: 0.17)
        default:  return .clear
        }
    }

    var body: some View {
        let rows = grid.count
        let cols = grid.first?.count ?? 1
        let height = faceOnly ? size * 0.67 : size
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
