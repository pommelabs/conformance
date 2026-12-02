import SwiftUI

struct ContentView: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            Image(.logo)
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello from SwiftUI")
                .font(.title)
            Text("Tapped \(taps) times")
                .foregroundStyle(.secondary)
            Button("Tap me") {
                taps += 1
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.brand).opacity(0.2))
    }
}

#Preview {
    ContentView()
}
