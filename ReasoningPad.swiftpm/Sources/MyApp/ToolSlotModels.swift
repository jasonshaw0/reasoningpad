import SwiftUI
import PencilKit

// MARK: - Ink Types
enum InkType: String, CaseIterable, Codable {
    case technicalPen = "Technical Pen"
    case ballpoint = "Ballpoint"
    case highlighter = "Highlighter"
    case pencil = "Pencil"
    
    var icon: String {
        switch self {
        case .technicalPen: return "pencil.tip"
        case .ballpoint: return "pencil"
        case .highlighter: return "highlighter"
        case .pencil: return "pencil.line"
        }
    }
    
    func toPKInkType() -> PKInkingTool.InkType {
        switch self {
        case .technicalPen: return .pen
        case .ballpoint: return .pen
        case .highlighter: return .marker
        case .pencil: return .pencil
        }
    }
}

// MARK: - Eraser Modes
enum EraserMode: String, CaseIterable, Codable {
    case pixel = "Pixel"
    case object = "Object"
    
    var icon: String {
        switch self {
        case .pixel: return "square.dashed"
        case .object: return "lasso"
        }
    }
}

// MARK: - Codable Color Wrapper
struct CodableColor: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double
    
    init(_ color: Color) {
        let uiColor = UIColor(color)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.red = Double(r)
        self.green = Double(g)
        self.blue = Double(b)
        self.alpha = Double(a)
    }
    
    var color: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }
    
    var uiColor: UIColor {
        UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - Ink Slot Configuration
struct InkSlotConfig: Identifiable, Codable, Equatable {
    let id: UUID
    var inkType: InkType
    var color: CodableColor
    var size: CGFloat  // Range: 1.0 to 50.0
    
    init(id: UUID = UUID(), inkType: InkType = .technicalPen, color: Color = .black, size: CGFloat = 2.0) {
        self.id = id
        self.inkType = inkType
        self.color = CodableColor(color)
        self.size = size
    }
    
    static func defaultSlots() -> [InkSlotConfig] {
        [
            InkSlotConfig(inkType: .technicalPen, color: .black, size: 2.0)
        ]
    }
}

// MARK: - Eraser Configuration
struct EraserConfig: Codable, Equatable {
    var mode: EraserMode
    var size: CGFloat  // Range: 5 to 100
    
    init(mode: EraserMode = .pixel, size: CGFloat = 20) {
        self.mode = mode
        self.size = size
    }
}

// MARK: - Lasso Types
enum LassoType: String, CaseIterable, Codable {
    case free = "Freeform"
    case rectangle = "Rectangle"
    
    var icon: String {
        switch self {
        case .free: return "lasso"
        case .rectangle: return "rectangle.dashed"
        }
    }
}

// MARK: - Active Tool State
enum ActiveToolType: Equatable {
    case ink(index: Int)
    case eraser
    case lasso(type: LassoType)
    
    static let lassoDefault = ActiveToolType.lasso(type: .free)
    
    var isInk: Bool {
        if case .ink = self { return true }
        return false
    }
}

// MARK: - Quick Color Palette
struct QuickColorPalette {
    static let engineering: [Color] = [
        Color(hex: "222222"),  // Charcoal Black
        Color(hex: "E53935"),  // Error Red
        Color(hex: "1E88E5"),  // Blueprint Blue
        Color(hex: "43A047"),  // Circuit Green
        Color(hex: "FB8C00"),  // Warning Orange
        Color(hex: "8E24AA")   // Highlight Purple
    ]
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
