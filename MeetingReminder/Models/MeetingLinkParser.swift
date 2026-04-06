import Foundation

enum MeetingLinkParser {

    private static let patterns: [(name: String, regex: String)] = [
        ("Google Meet", #"https://meet\.google\.com/[a-z\-]+"#),
        ("Zoom", #"https://[\w\-]*\.?zoom\.us/j/[0-9]+(\?[^\s\"<>)]*)?+"#),
    ]

    static func extractLink(description: String?, location: String?) -> URL? {
        for text in [description, location] {
            guard let text else { continue }
            if let url = findFirstMatch(in: text) {
                return url
            }
        }
        return nil
    }

    private static func findFirstMatch(in text: String) -> URL? {
        for (_, pattern) in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range) {
                let matchRange = Range(match.range, in: text)!
                let urlString = String(text[matchRange])
                return URL(string: urlString)
            }
        }
        return nil
    }
}
