import SwiftUI

/// iOS 26's glass bars: a navigation bar whose buttons sit in glass
/// capsules, a bottom toolbar, content scrolling under both, and a button
/// that presents a sheet at a medium detent.
struct BarsView: View {
    @State private var showsSheet = false

    var body: some View {
        NavigationStack {
            List(0..<30, id: \.self) { i in
                Label("Row \(i + 1)", systemImage: Self.symbols[i % Self.symbols.count])
                    .foregroundStyle(Backdrop.colors[i % Backdrop.colors.count])
            }
            .navigationTitle("Bars")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    Button {
                        showsSheet = true
                    } label: {
                        Image(systemName: "info")
                    }
                }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button {
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease")
                    }
                    Spacer()
                    Button {
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            .sheet(isPresented: $showsSheet) {
                NavigationStack {
                    Text("A sheet at a medium detent")
                        .navigationTitle("Info")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Done") {
                                    showsSheet = false
                                }
                            }
                        }
                }
                .presentationDetents([.medium])
            }
        }
    }

    static let symbols = ["sun.max", "cloud", "moon", "star", "leaf", "flame"]
}

#Preview {
    BarsView()
}
