import Foundation

enum ControlMode: String, CaseIterable, Identifiable {
    case manual
    case walk

    var id: String { rawValue }

    var title: String {
        switch self {
        case .manual: return "Manual"
        case .walk: return "Walk"
        }
    }
}
