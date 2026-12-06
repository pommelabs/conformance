import SwiftUI

/// SwiftUI's Liquid Glass: `glassEffect` in its variants and shapes, a
/// `GlassEffectContainer` whose shapes blend, and the glass button styles.
struct SwiftUIGlassView: View {
    var body: some View {
        ZStack {
            Backdrop()
            VStack(spacing: 18) {
                HStack(spacing: 12) {
                    Text("Regular")
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .glassEffect()
                    Text("Clear")
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .glassEffect(.clear)
                }
                HStack(spacing: 12) {
                    Text("Tinted")
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .glassEffect(.regular.tint(.orange))
                    Text("Interactive")
                        .font(.headline)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .glassEffect(.regular.interactive())
                }
                HStack(spacing: 12) {
                    Image(systemName: "star.fill")
                        .font(.title2)
                        .frame(width: 56, height: 56)
                        .glassEffect(.regular, in: .circle)
                    Text("Rounded rectangle")
                        .font(.headline)
                        .padding(16)
                        .glassEffect(.regular, in: .rect(cornerRadius: 16))
                }
                GlassEffectContainer(spacing: 24) {
                    HStack(spacing: 4) {
                        Image(systemName: "pencil")
                            .font(.title2)
                            .frame(width: 56, height: 56)
                            .glassEffect()
                        Image(systemName: "eraser")
                            .font(.title2)
                            .frame(width: 56, height: 56)
                            .glassEffect()
                        Image(systemName: "scribble")
                            .font(.title2)
                            .frame(width: 56, height: 56)
                            .glassEffect()
                    }
                }
                HStack(spacing: 12) {
                    Button("Glass") {}
                        .buttonStyle(.glass)
                    Button("Prominent") {}
                        .buttonStyle(.glassProminent)
                    Button {
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                }
                .controlSize(.large)
            }
        }
    }
}

#Preview {
    SwiftUIGlassView()
}
