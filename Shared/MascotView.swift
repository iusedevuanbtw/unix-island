import SwiftUI
import UIKit

struct MascotView: View {
    let mood: TuxMood
    let size: CGFloat
    var customImageData: Data? = nil
    var theme: TerminalTheme = .native

    var body: some View {
        Group {
            if let data = customImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: size * 0.24))
            } else {
                TuxPixelView(mood: mood, size: size)
            }
        }
        .saturation(theme == .native ? 1.0 : 0.25)
    }
}
