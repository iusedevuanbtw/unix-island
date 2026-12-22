import SwiftUI
import UIKit

struct TuxPixelView: View {
    let mood: TuxMood
    var size: CGFloat = 24
    var faceOnly: Bool = false

    var body: some View {
        if UIImage(named: mood.rawValue) != nil {
            Image(mood.rawValue)
                .resizable()
                .interpolation(.high)
                .antialiased(true)
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: mood.sfSymbol)
                .resizable()
                .scaledToFit()
                .foregroundStyle(mood.tintColor)
                .frame(width: size * 0.85, height: size * 0.85)
        }
    }
}
