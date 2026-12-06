import SwiftUI
import UIKit

/// UIKit's Liquid Glass, hosted in a SwiftUI tab.
struct UIKitGlassView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> GlassViewController {
        GlassViewController()
    }

    func updateUIViewController(_ controller: GlassViewController, context: Context) {}
}

/// `UIVisualEffectView`s with `UIGlassEffect` (regular, clear, tinted and
/// interactive), a `UIGlassContainerEffect` whose glass views blend, and
/// the four glass `UIButton.Configuration`s, over a busy backdrop.
final class GlassViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addBackdrop()

        let tinted = UIGlassEffect(style: .regular)
        tinted.tintColor = .systemOrange
        let interactive = UIGlassEffect(style: .regular)
        interactive.isInteractive = true

        let stack = UIStackView(arrangedSubviews: [
            row([glassLabel("Regular", effect: UIGlassEffect(style: .regular)),
                 glassLabel("Clear", effect: UIGlassEffect(style: .clear))]),
            row([glassLabel("Tinted", effect: tinted),
                 glassLabel("Interactive", effect: interactive)]),
            container(),
            row([button("Glass", .glass()), button("Clear", .clearGlass())]),
            row([button("Prominent", .prominentGlass()), button("Prominent clear", .prominentClearGlass())]),
        ])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    /// The same kind of backdrop as SwiftUI's tab: a gradient under rows
    /// of heavy, coloured words.
    private func addBackdrop() {
        let gradient = GradientView()
        gradient.frame = view.bounds
        gradient.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(gradient)

        let colors: [UIColor] = [.systemRed, .systemOrange, .systemYellow, .systemGreen, .systemTeal,
                                 .systemBlue, .systemIndigo, .systemPurple, .systemPink]
        let words = ["Glass", "Aa", "42", "Liquid", "★", "iOS"]
        let lines = UIStackView()
        lines.axis = .vertical
        lines.spacing = 6
        lines.alignment = .center
        for r in 0..<18 {
            let text = NSMutableAttributedString()
            for c in 0..<9 {
                text.append(NSAttributedString(string: words[(r * 3 + c) % 6] + " ", attributes: [
                    .font: UIFont.systemFont(ofSize: 20, weight: .heavy),
                    .foregroundColor: colors[(r + c) % colors.count],
                ]))
            }
            let label = UILabel()
            label.attributedText = text
            lines.addArrangedSubview(label)
        }
        lines.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(lines)
        view.clipsToBounds = true
        NSLayoutConstraint.activate([
            lines.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            lines.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func row(_ views: [UIView]) -> UIStackView {
        let row = UIStackView(arrangedSubviews: views)
        row.spacing = 12
        row.alignment = .center
        return row
    }

    /// A capsule of glass with a label in it.
    private func glassLabel(_ title: String, effect: UIVisualEffect) -> UIView {
        let glass = UIVisualEffectView(effect: effect)
        glass.cornerConfiguration = .capsule()
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .headline)
        label.translatesAutoresizingMaskIntoConstraints = false
        glass.contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: glass.contentView.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: glass.contentView.trailingAnchor, constant: -20),
            label.topAnchor.constraint(equalTo: glass.contentView.topAnchor, constant: 12),
            label.bottomAnchor.constraint(equalTo: glass.contentView.bottomAnchor, constant: -12),
        ])
        return glass
    }

    /// Three glass circles close together in a glass container, which
    /// blends neighbouring glass into one shape.
    private func container() -> UIView {
        let effect = UIGlassContainerEffect()
        effect.spacing = 24
        let container = UIVisualEffectView(effect: effect)
        let circles = ["pencil", "eraser", "scribble"].map { name -> UIView in
            let glass = UIVisualEffectView(effect: UIGlassEffect(style: .regular))
            glass.cornerConfiguration = .capsule()
            let image = UIImageView(image: UIImage(systemName: name))
            image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(textStyle: .title2)
            image.translatesAutoresizingMaskIntoConstraints = false
            glass.contentView.addSubview(image)
            NSLayoutConstraint.activate([
                glass.widthAnchor.constraint(equalToConstant: 56),
                glass.heightAnchor.constraint(equalToConstant: 56),
                image.centerXAnchor.constraint(equalTo: glass.contentView.centerXAnchor),
                image.centerYAnchor.constraint(equalTo: glass.contentView.centerYAnchor),
            ])
            return glass
        }
        let row = UIStackView(arrangedSubviews: circles)
        row.spacing = 4
        row.translatesAutoresizingMaskIntoConstraints = false
        container.contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: container.contentView.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: container.contentView.trailingAnchor),
            row.topAnchor.constraint(equalTo: container.contentView.topAnchor),
            row.bottomAnchor.constraint(equalTo: container.contentView.bottomAnchor),
        ])
        return container
    }

    private func button(_ title: String, _ base: UIButton.Configuration) -> UIButton {
        var configuration = base
        configuration.title = title
        return UIButton(configuration: configuration)
    }
}

/// A view drawn with a diagonal teal-to-pink gradient.
final class GradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [UIColor.systemTeal, .systemBlue, .systemPurple, .systemPink].map(\.cgColor)
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not used")
    }
}
