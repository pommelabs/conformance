import UIKit

struct Greeting {
    var name: String
    var languages: [String]

    var text: String {
        "Hello from \(name)"
    }

    var subtitle: String {
        languages.sorted().joined(separator: " + ")
    }
}

class ViewController: UIViewController {
    private let greeting = Greeting(name: "Swift", languages: ["Swift", "UIKit"])

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        let label = UILabel(frame: view.bounds)
        label.text = greeting.text
        label.textAlignment = .center
        label.font = .boldSystemFont(ofSize: 28)
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)

        let subtitle = UILabel(frame: CGRect(x: 0, y: view.bounds.midY + 30, width: view.bounds.width, height: 30))
        subtitle.text = greeting.subtitle
        subtitle.textAlignment = .center
        subtitle.font = .systemFont(ofSize: 17)
        subtitle.autoresizingMask = [.flexibleWidth, .flexibleTopMargin, .flexibleBottomMargin]
        view.addSubview(subtitle)
    }
}
