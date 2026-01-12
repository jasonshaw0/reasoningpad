import SwiftUI

/// Configuration popover for eraser tool
struct EraserConfigView: View {
    @Binding var config: EraserConfig
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            Text("Eraser Configuration")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundColor(.secondary)
            
            Divider()
            
            // Mode Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Mode")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                // Segmented Control
                HStack(spacing: 0) {
                    ForEach(EraserMode.allCases, id: \.self) { mode in
                        EraserModeButton(
                            mode: mode,
                            isSelected: config.mode == mode
                        ) {
                            config.mode = mode
                            triggerHaptic()
                        }
                    }
                }
                .background(Color(UIColor.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color(UIColor.separator), lineWidth: 0.5)
                )
                
                // Mode Description
                Text(modeDescription)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
            
            Divider()
            
            // Size Stepper
            DebouncedDragger(
                value: $config.size,
                range: 5...100,
                step: 5,
                format: "%.0f",
                label: "Size"
            )
        }
        .padding(16)
        .frame(width: 240)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
    }
    
    private var modeDescription: String {
        switch config.mode {
        case .pixel:
            return "Erases pixels within the brush area"
        case .object:
            return "Erases entire strokes on touch"
        }
    }
    
    private func triggerHaptic() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - Eraser Mode Button
struct EraserModeButton: View {
    let mode: EraserMode
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: mode.icon)
                    .font(.system(size: 14, weight: .medium))
                
                Text(mode.rawValue)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue : Color.clear)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
struct EraserConfigView_Previews: PreviewProvider {
    static var previews: some View {
        EraserConfigView(
            config: .constant(EraserConfig())
        )
        .padding()
        .background(Color.gray.opacity(0.3))
    }
}
