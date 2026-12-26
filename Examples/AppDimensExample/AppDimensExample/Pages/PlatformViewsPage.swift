import AppDimensDynamic
import SwiftUI

/// The library without SwiftUI: a UIKit view controller on iOS and an AppKit view on macOS.
struct PlatformViewsPage: View {
    var body: some View {
        PlatformExample()
    }
}

#if canImport(UIKit)
private struct PlatformExample: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> ProfileViewController { ProfileViewController() }
    func updateUIViewController(_ controller: ProfileViewController, context: Context) {}
}

/// In an app without SwiftUI, call `AppDimens.startAutomaticUpdates()` once when the scene connects.
/// Here `.appDimens()` already keeps the window up to date.
final class ProfileViewController: UIViewController {
    private let badge = UIView()
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let stack = UIStackView()
    private var badgeSize: NSLayoutConstraint?
    private var observation: AppDimensObservation?

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLabel.text = "UIKit"
        titleLabel.accessibilityIdentifier = "platform.title"
        detailLabel.numberOfLines = 0
        detailLabel.textColor = .secondaryLabel
        detailLabel.accessibilityIdentifier = "platform.detail"
        badge.backgroundColor = .tintColor

        stack.axis = .vertical
        stack.alignment = .leading
        stack.isLayoutMarginsRelativeArrangement = true
        stack.translatesAutoresizingMaskIntoConstraints = false
        [badge, titleLabel, detailLabel].forEach(stack.addArrangedSubview)
        view.addSubview(stack)

        let size = badge.widthAnchor.constraint(equalToConstant: 0)
        badgeSize = size
        NSLayoutConstraint.activate([
            size,
            badge.heightAnchor.constraint(equalTo: badge.widthAnchor),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
        applyDimensions()
        // Rotation, Split View and Dynamic Type.
        observation = AppDimens.observe { [weak self] _ in
            DispatchQueue.main.async { self?.applyDimensions() }
        }
    }

    private func applyDimensions() {
        titleLabel.font = .ssp(22, weight: .semibold)
        detailLabel.font = .ssp(13)
        detailLabel.text = "UIFont.ssp(22) = \(Double(titleLabel.font.pointSize).pointsText)\n72.sdp = \(Double(72.sdp).pointsText)"
        stack.spacing = 10.sdp
        stack.layoutMargins = UIEdgeInsets(top: 16.sdp, left: 16.sdp, bottom: 16.sdp, right: 16.sdp)
        badgeSize?.constant = 72.sdp
        badge.layer.cornerRadius = 20.sdpMode(8, .car)
    }
}
#else
private struct PlatformExample: NSViewRepresentable {
    func makeNSView(context: Context) -> ProfileView { ProfileView() }
    func updateNSView(_ view: ProfileView, context: Context) {}
}

/// In an app without SwiftUI, call `AppDimens.startAutomaticUpdates()` once at launch.
/// Here `.appDimens()` already keeps the window up to date.
final class ProfileView: NSView {
    private let titleLabel = NSTextField(labelWithString: "AppKit")
    private let detailLabel = NSTextField(wrappingLabelWithString: "")
    private let stack = NSStackView()
    private var observation: AppDimensObservation?

    init() {
        super.init(frame: .zero)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false
        [titleLabel, detailLabel].forEach(stack.addArrangedSubview)
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor)
        ])
        applyDimensions()
        observation = AppDimens.observe { [weak self] _ in
            DispatchQueue.main.async { self?.applyDimensions() }
        }
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("Not created from a nib") }

    private func applyDimensions() {
        titleLabel.font = .ssp(22, weight: .semibold)
        detailLabel.font = .ssp(13)
        detailLabel.stringValue = "NSFont.ssp(22) = \(Double(22.ssp).pointsText)\n16.sdp = \(Double(16.sdp).pointsText)"
        stack.spacing = 10.sdp
        stack.edgeInsets = NSEdgeInsets(top: 16.sdp, left: 16.sdp, bottom: 16.sdp, right: 16.sdp)
    }
}
#endif
