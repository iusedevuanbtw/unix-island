import ActivityKit
import SwiftUI

enum TuxMood: String, Codable, CaseIterable, Identifiable {
    case idle
    case wave
    case sleep
    case terminal
    case sudo
    case coffee

    var id: String { rawValue }

    var title: String {
        switch self {
        case .idle:     return "Kernel OK"
        case .wave:     return "Hello, World!"
        case .sleep:    return "suspend_to_ram"
        case .terminal: return "Compiling..."
        case .sudo:     return "sudo rm -rf?"
        case .coffee:   return "Fueling dev"
        }
    }

    var buttonLabel: String {
        switch self {
        case .idle:     return "Сидит"
        case .wave:     return "Машет"
        case .sleep:    return "Спит"
        case .terminal: return "Терминал"
        case .sudo:     return "sudo"
        case .coffee:   return "Кофе"
        }
    }

    var sfSymbol: String {
        switch self {
        case .idle:     return "checkmark.shield.fill"
        case .wave:     return "hand.wave.fill"
        case .sleep:    return "moon.zzz.fill"
        case .terminal: return "terminal.fill"
        case .sudo:     return "flame.fill"
        case .coffee:   return "cup.and.saucer.fill"
        }
    }

    var tintColor: Color {
        switch self {
        case .idle:     return .green
        case .wave:     return .cyan
        case .sleep:    return .indigo
        case .terminal: return .mint
        case .sudo:     return .red
        case .coffee:   return .orange
        }
    }
}

struct IslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var mood: TuxMood
        var statusText: String
    }

    var petName: String = "Tux"
}
