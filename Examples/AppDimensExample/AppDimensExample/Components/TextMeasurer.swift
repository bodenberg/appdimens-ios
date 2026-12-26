import Foundation
#if canImport(UIKit)
import UIKit
private typealias PlatformFont = UIFont
#else
import AppKit
private typealias PlatformFont = NSFont
#endif

/// Measures system text without drawing it.
enum TextMeasurer {
    /// Height that `text` takes when it wraps at `width`, or infinity when a word is wider than that.
    static func height(of text: String, size: Double, width: Double) -> Double {
        let attributes: [NSAttributedString.Key: Any] = [.font: PlatformFont.systemFont(ofSize: CGFloat(size))]
        for word in text.split(separator: " ") where (String(word) as NSString).size(withAttributes: attributes).width > CGFloat(width) {
            return .infinity
        }
        let bounds = (text as NSString).boundingRect(
            with: CGSize(width: CGFloat(width), height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attributes, context: nil)
        return Double(bounds.height.rounded(.up))
    }
}
