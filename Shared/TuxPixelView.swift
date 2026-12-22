import SwiftUI

struct TuxPixelView: View {
    let mood: TuxMood
    var size: CGFloat = 24
    var faceOnly: Bool = false

    private var grid: [String] {
        switch mood {
        case .tux:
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
        case .beastie:
            return [
                ".YY..YY......M..",
                "..YRRRY....M.M.M",
                "..RRRRRR...MMMMM",
                ".RRWBRWBR...MM..",
                ".RRWBRWBR...M...",
                ".RRRRRRRR...M...",
                ".RRWWWWWRR..M...",
                "..RRRRRRR..MMM..",
                ".RRKKRRKKR..M...",
                "RRKRRRRRRKR.M...",
                "RRRRRRRRRRRRM...",
                ".RRRRRRRRRR.M...",
                "..RRRRRRRR..M...",
                "..RRR..RRR..M...",
                ".RRRR..RRRR.....",
                ".DDDD..DDDD....."
            ]
        case .puffy:
            return [
                "...Y..Y..Y..Y...",
                "..Y.YYYYYYYY.Y..",
                ".Y.YLLLLLLLLY.Y.",
                "..YLLLBBBBLLLY..",
                ".YLLLBWBBWBLLLY.",
                "YLLLLBBBBBBLLLLY",
                ".YLLLYYYYYYLLLY.",
                "YLLLYWWWWWWYLLLY",
                "YLLLYWWWWWWYLLLY",
                ".YLLLYYYYYYLLLY.",
                "YLLLLYYYYYYLLLLY",
                ".YLLLYYYYYYLLLY.",
                "..YLLLLLLLLLLY..",
                ".Y.YLLLLLLLLY.Y.",
                "..Y.YYYYYYYY.Y..",
                "...Y..Y..Y..Y..."
            ]
        case .arch:
            return [
                ".......AA.......",
                ".......AA.......",
                "......AAAA......",
                "......AAAA......",
                ".....AAAAAA.....",
                ".....AAccAA.....",
                "....AAAAccAA....",
                "....AAccccAA....",
                "...AAAA..AAAA...",
                "...AAA....AAA...",
                "..AAAA....AAAA..",
                "..AAA..AA..AAA..",
                ".AAA..AAAA..AAA.",
                ".AA...AAAA...AA.",
                "AA............AA",
                "A..............A"
            ]
        case .voidLinux:
            return [
                ".....VVVVVV.....",
                "...VVVVVVVVVV...",
                "..VVVV....VVVV..",
                ".VVV..WWWW..VVV.",
                ".VV..WW..WW..VV.",
                "VVV.WW....WW.VVV",
                "VV..W..VV..W..VV",
                "VV..W.VVVV.W..VV",
                "VV..W.VVVV.W..VV",
                "VV..W..VV..W..VV",
                "VVV.WW....WW.VVV",
                ".VV..WW..WW..VV.",
                ".VVV..WWWW..VVV.",
                "..VVVV....VVVV..",
                "...VVVVVVVVVV...",
                ".....VVVVVV....."
            ]
        case .debian:
            return [
                ".....EEEEEE.....",
                "...EEEEEEEEEE...",
                "..EEE......EEE..",
                ".EE..EEEEEE..EE.",
                ".EE.EE....EE.EE.",
                "EE..E..EE..E..EE",
                "EE.EE.EEEE.E..EE",
                "EE.EE.E..E.EE.EE",
                "EE.EE.EEEE.EE.EE",
                ".EE.EE....EE..EE",
                ".EE..EEEEEE..EE.",
                "..EE........EE..",
                "...EEE..........",
                ".....EEE........",
                ".......EE.......",
                "................"
            ]
        case .nixos:
            return [
                "....NN....cc....",
                "....NN....cc....",
                "..NN..cc..NN....",
                "NNNNcccc..NNNN..",
                "..NN..cc..cc..cc",
                "....cc..NN..cc..",
                "cc..cc..NN..cccc",
                "cccc......cc..cc",
                "cc..cc......cccc",
                "cccc..NN..cc..cc",
                "..cc..NN..cc....",
                "cc..cc..cc..NN..",
                "..NNNN..ccccNNNN",
                "....NN..cc..NN..",
                "....cc....NN....",
                "....cc....NN...."
            ]
        case .gentoo:
            return [
                "....PPPPPPPP....",
                "..PPPPPPPPPPPP..",
                ".PPPPPPWWPPPPPP.",
                ".PPPPWWWWWWPPPP.",
                "PPPPWWPPPPWWPPPP",
                "PPPPWWPPPPWWPPPP",
                ".PPPPWWWWWWPPPP.",
                "..PPPPWWWWPPPP..",
                "...PPPPPPPPPP...",
                "..PPPPPPPPPP....",
                ".PPPPPP..PP.....",
                ".PPPPP..........",
                "..PPPP..........",
                "...PP...........",
                "................",
                "................"
            ]
        case .fedora:
            return [
                ".....FFFFFF.....",
                "...FFFFFFFFFF...",
                "..FFFFFWWWFFFF..",
                ".FFFFFWWWWWFFFF.",
                ".FFFFWW...WWFFF.",
                "FFFFFWW.....FFFF",
                "FFFFWWWWW...FFFF",
                "FFFWWWWWWW..FFFF",
                "FFFFWW......FFFF",
                "FFFFWW..WW..FFFF",
                ".FFFFWW.WW.FFFF.",
                ".FFFFWWWWWWFFFF.",
                "..FFFFWWWWFFFF..",
                "...FFFFFFFFFF...",
                ".....FFFFFF.....",
                "................"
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
        case "R": return Color(red: 0.88, green: 0.14, blue: 0.14)
        case "K": return Color(red: 0.55, green: 0.08, blue: 0.08)
        case "M": return Color(red: 0.78, green: 0.82, blue: 0.88)
        case "L": return Color(red: 0.90, green: 0.68, blue: 0.15)
        case "c": return Color(red: 0.49, green: 0.73, blue: 0.91)
        case "a": return Color(red: 0.09, green: 0.58, blue: 0.82)
        case "V": return Color(red: 0.28, green: 0.50, blue: 0.36)
        case "E": return Color(red: 0.84, green: 0.03, blue: 0.32)
        case "N": return Color(red: 0.32, green: 0.49, blue: 0.77)
        case "P": return Color(red: 0.45, green: 0.40, blue: 0.75)
        case "F": return Color(red: 0.24, green: 0.43, blue: 0.71)
        default:  return .clear
        }
    }

    var body: some View {
        let rows = grid.count
        let cols = grid.first?.count ?? 1
        let cellW = size / CGFloat(cols)
        let cellH = size / CGFloat(rows)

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
        .frame(width: size, height: size)
    }
}
