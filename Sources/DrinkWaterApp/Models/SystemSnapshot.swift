import Foundation

struct SystemSnapshot: Equatable {
    var capturedAt: Date
    var frontmostAppName: String
    var frontmostBundleID: String?
    var idleSeconds: Double
}
