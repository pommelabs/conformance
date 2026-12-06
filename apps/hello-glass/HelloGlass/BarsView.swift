import SwiftUI

/// iOS 26's glass bars: a navigation bar whose buttons sit in glass
/// capsules, a bottom toolbar, content scrolling under both, and a button
/// that presents a sheet at a medium detent.
struct BarsView: View {
    @State private var showsSheet = false

    var body: some View {
        NavigationStack {
            Rows()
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
                    InfoSheet(isPresented: $showsSheet)
                }
        }
    }
}

/// The list that scrolls under the bars.
///
/// The list and the sheet are views of their own, not closures in
/// `BarsView.body`, so that the body's opaque type stays shallow: nested
/// in one type, it crashes Swift 6.4.3's Windows compiler (an assertions
/// build) while it mangles debug info for `NavigationStack<NavigationPath,
/// some View>`.
struct Rows: View {
    static let symbols = ["sun.max", "cloud", "moon", "star", "leaf", "flame"]

    var body: some View {
        List(0..<30, id: \.self) { i in
            Label("Row \(i + 1)", systemImage: Self.symbols[i % Self.symbols.count])
                .foregroundStyle(Backdrop.colors[i % Backdrop.colors.count])
        }
    }
}

/// A sheet at a medium detent, with its own navigation bar and a Done
/// button.
struct InfoSheet: View {
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            Text("A sheet at a medium detent")
                .navigationTitle("Info")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            isPresented = false
                        }
                    }
                }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    BarsView()
}
