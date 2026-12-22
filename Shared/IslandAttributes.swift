import ActivityKit
import Foundation

struct IslandAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var iconName: String
        var label: String
    }

    var title: String
}
