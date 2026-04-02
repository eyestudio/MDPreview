import Foundation

enum BuildInfo {
    static let version = "1.0"

    static var buildTime: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let execURL = Bundle.main.executableURL!
        if let attrs = try? FileManager.default.attributesOfItem(atPath: execURL.path),
           let date = attrs[.modificationDate] as? Date
        {
            return fmt.string(from: date)
        }
        return "unknown"
    }
}
