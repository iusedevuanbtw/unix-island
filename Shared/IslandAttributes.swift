import ActivityKit
import SwiftUI

enum TuxMood: String, Codable, CaseIterable, Identifiable {
    case tux
    case beastie
    case puffy
    case arch
    case voidLinux
    case debian
    case nixos
    case gentoo
    case fedora

    var id: String { rawValue }

    var buttonLabel: String {
        switch self {
        case .tux:       return "Tux"
        case .beastie:   return "Beastie"
        case .puffy:     return "Puffy"
        case .arch:      return "Arch"
        case .voidLinux: return "Void"
        case .debian:    return "Debian"
        case .nixos:     return "NixOS"
        case .gentoo:    return "Gentoo"
        case .fedora:    return "Fedora"
        }
    }

    var title: String {
        switch self {
        case .tux:       return "Linux • Tux"
        case .beastie:   return "FreeBSD • Beastie"
        case .puffy:     return "OpenBSD • Puffy"
        case .arch:      return "Arch Linux"
        case .voidLinux: return "Void Linux"
        case .debian:    return "Debian"
        case .nixos:     return "NixOS"
        case .gentoo:    return "Gentoo"
        case .fedora:    return "Fedora"
        }
    }

    var sfSymbol: String {
        switch self {
        case .tux:       return "terminal.fill"
        case .beastie:   return "flame.fill"
        case .puffy:     return "shield.lefthalf.filled"
        case .arch:      return "triangle.fill"
        case .voidLinux: return "circle.dashed"
        case .debian:    return "hurricane"
        case .nixos:     return "snowflake"
        case .gentoo:    return "bolt.fill"
        case .fedora:    return "f.circle.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .tux:       return .orange
        case .beastie:   return Color(red: 0.90, green: 0.18, blue: 0.18)
        case .puffy:     return Color(red: 0.95, green: 0.80, blue: 0.25)
        case .arch:      return Color(red: 0.09, green: 0.58, blue: 0.82)
        case .voidLinux: return Color(red: 0.28, green: 0.50, blue: 0.36)
        case .debian:    return Color(red: 0.84, green: 0.03, blue: 0.32)
        case .nixos:     return Color(red: 0.32, green: 0.49, blue: 0.77)
        case .gentoo:    return Color(red: 0.33, green: 0.30, blue: 0.56)
        case .fedora:    return Color(red: 0.24, green: 0.43, blue: 0.71)
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var mood: TuxMood
        var statusText: String
    }

    var petName: String
}
