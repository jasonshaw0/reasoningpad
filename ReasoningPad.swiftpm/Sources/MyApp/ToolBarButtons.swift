import SwiftUI

// MARK: - Ink Slot Button
struct InkSlotButton: View {
    let slot: InkSlotConfig
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 2) {
                ZStack {
                    Image(systemName: slot.inkType.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(slot.color.color)
                    
                    // Size Badge
                    Text(String(format: "%.0f", slot.size))
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.black.opacity(0.6))
                        .clipShape(Capsule())
                        .offset(x: 12, y: 12)
                }
                .frame(width: 44, height: 44)
                .background(isActive ? slot.color.color.opacity(0.15) : Color(UIColor.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isActive ? slot.color.color : Color.clear, lineWidth: 2)
                )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Eraser Slot Button
struct EraserSlotButton: View {
    let config: EraserConfig
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Image(systemName: "eraser.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                
                // Mode Badge
                if config.mode == .object {
                    Image(systemName: "lasso")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.white)
                        .offset(x: 10, y: -10)
                }
            }
            .frame(width: 44, height: 44)
            .background(isActive ? Color.blue.opacity(0.15) : Color(UIColor.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isActive ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Generic Tool Slot Button
struct ToolSlotButton: View {
    let icon: String
    let isActive: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 44, height: 44)
                .background(isActive ? Color.blue.opacity(0.15) : Color(UIColor.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isActive ? Color.blue : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Undo/Redo Palette (Detached)
struct UndoRedoPalette: View {
    @Binding var position: CGPoint
    @Binding var isDetached: Bool
    var onUndo: () -> Void
    var onRedo: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            DragHandle(position: $position)
                .padding(.trailing, 4)
            
            Button(action: onUndo) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 18))
                    .frame(width: 44, height: 44)
                    .foregroundColor(.primary)
            }
            .buttonStyle(.plain)
            
            Button(action: onRedo) {
                Image(systemName: "arrow.uturn.forward")
                    .font(.system(size: 18))
                    .frame(width: 44, height: 44)
                    .foregroundColor(.primary)
            }
            .buttonStyle(.plain)
        }
        .padding(4)
        .background(.thinMaterial)
        .clipShape(Capsule())
        .shadow(radius: 6)
    }
}
