import DequeModule
import PLGreeting
import UIKit

class ViewController: UIViewController {
    // A ring of recent languages from the SwiftPM package (swift-collections).
    private var recent: Deque<String> = ["CocoaPods", "SwiftPM"]

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        recent.prepend("Swift")

        let label = UILabel(frame: view.bounds)
        // From the Objective-C pod.
        label.text = PLGreeting.greeting(forName: "HelloDeps")
        label.textAlignment = .center
        label.font = .boldSystemFont(ofSize: 28)
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(label)

        let subtitle = UILabel(frame: CGRect(x: 0, y: view.bounds.midY + 30, width: view.bounds.width, height: 30))
        subtitle.text = recent.joined(separator: " + ")
        subtitle.textAlignment = .center
        subtitle.font = .systemFont(ofSize: 17)
        subtitle.autoresizingMask = [.flexibleWidth, .flexibleTopMargin, .flexibleBottomMargin]
        view.addSubview(subtitle)
    }
}
