import SwiftUI


enum DrawingTool {
    case pen, eraser, lasso, rectangle
}

struct FloatingToolbar: View {
    @Binding var isExpanded: Bool
    @Binding var isUndoRedoDetached: Bool
    @Binding var activeTool: DrawingTool
    @Binding var penColor: Color
    @Binding var penWidth: CGFloat
    @Binding var penOpacity: CGFloat
    var currentTemplate: TemplateType
    var onTemplateChange: (TemplateType) -> Void
    var onUndo: () -> Void
    var onRedo: () -> Void
    var onAddPage: () -> Void
    var onToggleCalculator: () -> Void
    var onToggleGrid: () -> Void
    var onToggleStickers: () -> Void
    
    private let palette: [Color] = [.black, .blue, .red, .green, .orange, .brown, .purple, .gray]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button(action: { withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) { isExpanded.toggle() } }) {
                    Image(systemName: isExpanded ? "xmark" : "line.3.horizontal.decrease")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                }
                Spacer()
                Button(action: onAddPage) {
                    Image(systemName: "doc.badge.plus")
                }
                .buttonStyle(.borderless)
            }
            
            if isExpanded {
                Divider()
                
                toolRow
                colorRow
                widthRow
                opacityRow
                
                Divider()
                
                HStack(spacing: 10) {
                    toolbarButton("arrow.uturn.backward", action: onUndo)
                    toolbarButton("arrow.uturn.forward", action: onRedo)
                    toolbarButton(isUndoRedoDetached ? "dock.arrow.down.rectangle" : "arrow.up.right.square") {
                        isUndoRedoDetached.toggle()
                    }
                    templateMenu
                }
                
                HStack(spacing: 10) {
                    toolbarButton("function", action: onToggleCalculator)
                    toolbarButton("grid", action: onToggleGrid)
                    toolbarButton("star", action: onToggleStickers)
                }
            }
        }
        .padding(12)
        .frame(width: 320)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
    }
    
    private var toolRow: some View {
        HStack(spacing: 12) {
            SelectableIcon(systemName: "pencil.tip", label: "Pen", isActive: activeTool == .pen) { activeTool = .pen }
            SelectableIcon(systemName: "eraser", label: "Eraser", isActive: activeTool == .eraser) { activeTool = .eraser }
            SelectableIcon(systemName: "lasso", label: "Lasso", isActive: activeTool == .lasso) { activeTool = .lasso }
            SelectableIcon(systemName: "rectangle.dashed", label: "Rect", isActive: activeTool == .rectangle) { activeTool = .rectangle }
        }
    }
    
    private var colorRow: some View {
        HStack {
            ForEach(palette, id: \.self) { color in
                Circle()
                    .fill(color)
                    .frame(width: 26, height: 26)
                    .overlay(
                        Circle().stroke(Color.white, lineWidth: penColor == color ? 3 : 1)
                    )
                    .onTapGesture { penColor = color }
            }
        }
    }
    
    private var widthRow: some View {
        HStack {
            Image(systemName: "line.weight")
            Slider(value: $penWidth, in: 1...20)
            Text("\(Int(penWidth))")
                .font(.caption)
                .frame(width: 32)
        }
    }
    
    private var opacityRow: some View {
        HStack {
            Image(systemName: "drop.degreesign")
            Slider(value: $penOpacity, in: 0.1...1.0)
            Text("\(Int(penOpacity * 100))%")
                .font(.caption)
                .frame(width: 44)
        }
    }
    
    private var templateMenu: some View {
        Menu {
            ForEach(TemplateType.allCases, id: \.self) { template in
                Button(action: { onTemplateChange(template) }) {
                    HStack {
                        if currentTemplate == template { Image(systemName: "checkmark") }
                        Text(templateLabel(template))
                    }
                }
            }
        } label: {
            Image(systemName: "doc.plaintext")
        }
    }
    
    private func templateLabel(_ template: TemplateType) -> String {
        switch template {
        case .blank: return "Blank"
        case .lined: return "Lined"
        case .grid: return "Grid"
        }
    }
    
    private func toolbarButton(_ systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .frame(width: 36, height: 36)
        }
        .buttonStyle(.borderless)
        .padding(6)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct SelectableIcon: View {
    let systemName: String
    let label: String
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: 18, weight: .semibold))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(isActive ? .blue : .primary)
            .padding(8)
            .frame(width: 64)
            .background(isActive ? Color.blue.opacity(0.15) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
