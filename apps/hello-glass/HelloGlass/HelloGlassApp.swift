import SwiftUI

@main
struct HelloGlassApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

/// Three tabs in iOS 26's floating glass tab bar: SwiftUI's glass APIs,
/// UIKit's, and glass navigation and bottom toolbars with a sheet.
struct ContentView: View {
    var body: some View {
        TabView {
            Tab("SwiftUI", systemImage: "swift") {
                SwiftUIGlassView()
            }
            Tab("UIKit", systemImage: "square.stack.3d.up") {
                UIKitGlassView()
                    .ignoresSafeArea()
            }
            Tab("Bars", systemImage: "menubar.rectangle") {
                BarsView()
            }
        }
    }
}

/// A busy, colourful backdrop, so that glass on top of it shows how it
/// blurs, refracts and tints what is behind it.
struct Backdrop: View {
    static let colors: [Color] = [.red, .orange, .yellow, .green, .teal, .blue, .indigo, .purple, .pink]

    var body: some View {
        ZStack {
            LinearGradient(colors: [.teal, .blue, .purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
            VStack(spacing: 6) {
                ForEach(0..<14, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(0..<9, id: \.self) { column in
                            Text(Self.word(row, column))
                                .font(.system(size: 20, weight: .heavy))
                                .foregroundStyle(Self.colors[(row + column) % Self.colors.count])
                                .fixedSize()
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .ignoresSafeArea()
    }

    static func word(_ row: Int, _ column: Int) -> String {
        ["Glass", "Aa", "42", "Liquid", "★", "iOS"][(row * 3 + column) % 6]
    }
}

#Preview {
    ContentView()
}
