import ActivityKit
import SwiftUI

enum TuxMood: String, Codable, CaseIterable, Identifiable {
    case tux, beastie, puffy, glenda, voidLinux, devuan, arch, artix
    case debian, alpine, slackware, nixos, gentoo, fedora, macos

    var id: String { rawValue }

    var buttonLabel: String {
        switch self {
        case .tux:       return "Tux"
        case .beastie:   return "Beastie"
        case .puffy:     return "Puffy"
        case .glenda:    return "Glenda"
        case .voidLinux: return "Void"
        case .devuan:    return "Devuan"
        case .arch:      return "Arch"
        case .artix:     return "Artix"
        case .debian:    return "Debian"
        case .alpine:    return "Alpine"
        case .slackware: return "Slack"
        case .nixos:     return "NixOS"
        case .gentoo:    return "Gentoo"
        case .fedora:    return "Fedora"
        case .macos:     return "macOS"
        }
    }

    var shortTag: String {
        switch self {
        case .tux:       return "lnx"
        case .beastie:   return "bsd"
        case .puffy:     return "obsd"
        case .glenda:    return "p9"
        case .voidLinux: return "void"
        case .devuan:    return "dev"
        case .arch:      return "arch"
        case .artix:     return "artix"
        case .debian:    return "deb"
        case .alpine:    return "alp"
        case .slackware: return "slk"
        case .nixos:     return "nix"
        case .gentoo:    return "gen"
        case .fedora:    return "fed"
        case .macos:     return "mac"
        }
    }

    var title: String {
        switch self {
        case .tux:       return "Linux"
        case .beastie:   return "FreeBSD"
        case .puffy:     return "OpenBSD"
        case .glenda:    return "Plan 9"
        case .voidLinux: return "Void Linux"
        case .devuan:    return "Devuan"
        case .arch:      return "Arch Linux"
        case .artix:     return "Artix Linux"
        case .debian:    return "Debian"
        case .alpine:    return "Alpine"
        case .slackware: return "Slackware"
        case .nixos:     return "NixOS"
        case .gentoo:    return "Gentoo"
        case .fedora:    return "Fedora"
        case .macos:     return "macOS"
        }
    }

    var initSystem: String {
        switch self {
        case .tux:       return "kernel"
        case .beastie:   return "rc.d"
        case .puffy:     return "rc"
        case .glenda:    return "rc/9p"
        case .voidLinux: return "runit"
        case .devuan:    return "sysvinit"
        case .arch:      return "systemd"
        case .artix:     return "openrc"
        case .debian:    return "systemd"
        case .alpine:    return "openrc"
        case .slackware: return "bsd-init"
        case .nixos:     return "systemd"
        case .gentoo:    return "openrc"
        case .fedora:    return "systemd"
        case .macos:     return "launchd"
        }
    }

    var pkgManager: String {
        switch self {
        case .tux:       return "source"
        case .beastie:   return "pkg"
        case .puffy:     return "pkg_add"
        case .glenda:    return "mk"
        case .voidLinux: return "xbps"
        case .devuan:    return "apt"
        case .arch:      return "pacman"
        case .artix:     return "pacman"
        case .debian:    return "apt"
        case .alpine:    return "apk"
        case .slackware: return "slackpkg"
        case .nixos:     return "nix"
        case .gentoo:    return "emerge"
        case .fedora:    return "dnf"
        case .macos:     return "brew"
        }
    }

    var sfSymbol: String {
        switch self {
        case .tux:       return "terminal.fill"
        case .beastie:   return "flame.fill"
        case .puffy:     return "shield.lefthalf.filled"
        case .glenda:    return "hare.fill"
        case .voidLinux: return "circle.dashed"
        case .devuan:    return "arrow.trianglehead.2.counterclockwise.rotate.90"
        case .arch:      return "triangle.fill"
        case .artix:     return "triangle"
        case .debian:    return "hurricane"
        case .alpine:    return "mountain.2.fill"
        case .slackware: return "s.circle.fill"
        case .nixos:     return "snowflake"
        case .gentoo:    return "bolt.fill"
        case .fedora:    return "f.circle.fill"
        case .macos:     return "apple.logo"
        }
    }

    var tintColor: Color {
        switch self {
        case .tux:       return .orange
        case .beastie:   return Color(red: 0.90, green: 0.18, blue: 0.18)
        case .puffy:     return Color(red: 0.95, green: 0.80, blue: 0.25)
        case .glenda:    return Color(red: 0.96, green: 0.78, blue: 0.84)
        case .voidLinux: return Color(red: 0.30, green: 0.62, blue: 0.42)
        case .devuan:    return Color(red: 0.42, green: 0.48, blue: 0.88)
        case .arch:      return Color(red: 0.09, green: 0.58, blue: 0.82)
        case .artix:     return Color(red: 0.12, green: 0.67, blue: 0.86)
        case .debian:    return Color(red: 0.84, green: 0.03, blue: 0.32)
        case .alpine:    return Color(red: 0.16, green: 0.42, blue: 0.68)
        case .slackware: return Color(red: 0.48, green: 0.52, blue: 0.80)
        case .nixos:     return Color(red: 0.32, green: 0.49, blue: 0.77)
        case .gentoo:    return Color(red: 0.58, green: 0.52, blue: 0.88)
        case .fedora:    return Color(red: 0.24, green: 0.43, blue: 0.71)
        case .macos:     return Color(white: 0.85)
        }
    }
}

enum DisplayMode: String, Codable, CaseIterable, Identifiable {
    case neofetch, fastfetch, uname
    var id: String { rawValue }
    var label: String {
        switch self {
        case .neofetch:  return "neofetch"
        case .fastfetch: return "fastfetch"
        case .uname:     return "uname -a"
        }
    }
}

enum TerminalTheme: String, Codable, CaseIterable, Identifiable {
    case native, crtGreen, amber, gruvbox, catppuccin, nord, tokyoNight, dracula
    var id: String { rawValue }
    var label: String {
        switch self {
        case .native:     return "native"
        case .crtGreen:   return "CRT green"
        case .amber:      return "amber"
        case .gruvbox:    return "Gruvbox"
        case .catppuccin: return "Catppuccin"
        case .nord:       return "Nord"
        case .tokyoNight: return "Tokyo Night"
        case .dracula:    return "Dracula"
        }
    }

    func accent(for mood: TuxMood) -> Color {
        switch self {
        case .native:     return mood.tintColor
        case .crtGreen:   return Color(red: 0.20, green: 0.96, blue: 0.35)
        case .amber:      return Color(red: 1.00, green: 0.70, blue: 0.12)
        case .gruvbox:    return Color(red: 0.98, green: 0.74, blue: 0.18)
        case .catppuccin: return Color(red: 0.80, green: 0.65, blue: 0.97)
        case .nord:       return Color(red: 0.53, green: 0.75, blue: 0.82)
        case .tokyoNight: return Color(red: 0.48, green: 0.64, blue: 0.97)
        case .dracula:    return Color(red: 1.00, green: 0.47, blue: 0.78)
        }
    }

    func textColor() -> Color {
        switch self {
        case .native:     return .white
        case .crtGreen:   return Color(red: 0.72, green: 1.00, blue: 0.78)
        case .amber:      return Color(red: 1.00, green: 0.88, blue: 0.62)
        case .gruvbox:    return Color(red: 0.92, green: 0.86, blue: 0.70)
        case .catppuccin: return Color(red: 0.80, green: 0.84, blue: 0.96)
        case .nord:       return Color(red: 0.90, green: 0.91, blue: 0.94)
        case .tokyoNight: return Color(red: 0.75, green: 0.79, blue: 0.96)
        case .dracula:    return Color(red: 0.97, green: 0.97, blue: 0.95)
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var mood: TuxMood
        var statusText: String
        var osName: String
        var initName: String
        var startedAt: Date
        var userHost: String
        var mode: DisplayMode
        var theme: TerminalTheme
        var batteryPercent: Int
        var customImageData: Data?
        var pcURL: String?
        var pcLine: String?
        var isExpanded: Bool?
    }

    var petName: String
}
