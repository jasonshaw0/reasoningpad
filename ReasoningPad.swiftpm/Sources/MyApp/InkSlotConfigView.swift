import SwiftUI

/// Configuration popover for ink tool slots
struct InkSlotConfigView: View {
    @Binding var config: InkSlotConfig
    @State private var showAdvancedPicker = false
    var onDelete: (() -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Text("Ink Configuration")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .textCase(.uppercase)
                    .tracking(1)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let onDelete = onDelete {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Divider()
            
            // Tool Type Grid
            VStack(alignment: .leading, spacing: 8) {
                Text("Type")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(InkType.allCases, id: \.self) { inkType in
                        InkTypeButton(
                            inkType: inkType,
                            isSelected: config.inkType == inkType
                        ) {
                            config.inkType = inkType
                            triggerHaptic()
                        }
                    }
                }
            }
            
            Divider()
            
            // Color Selection
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Color")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                    
                    Spacer()
                    
                    Button(action: { showAdvancedPicker.toggle() }) {
                        HStack(spacing: 4) {
                            Text(showAdvancedPicker ? "Simple" : "Advanced")
                                .font(.system(size: 11))
                            Image(systemName: showAdvancedPicker ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10))
                        }
                        .foregroundColor(.blue)
                    }
                    .buttonStyle(.plain)
                }
                
                // Quick Swatches
                HStack(spacing: 10) {
                    ForEach(QuickColorPalette.engineering, id: \.self) { color in
                        ColorSwatch(
                            color: color,
                            isSelected: config.color.color == color
                        ) {
                            config.color = CodableColor(color)
                            triggerHaptic()
                        }
                    }
                }
                
                // Advanced Color Picker
                if showAdvancedPicker {
                    ColorPicker("Custom Color", selection: Binding(
                        get: { config.color.color },
                        set: { config.color = CodableColor($0) }
                    ))
                    .labelsHidden()
                    .frame(height: 36)
                }
            }
            
            Divider()
            
            // Size Stepper
            HStack {
                DebouncedDragger(
                    value: $config.size,
                    range: 1.0...50.0,
                    step: 0.5,
                    format: "%.1f",
                    label: "Size"
                )
                
                // Size Preview
                Circle()
                    .fill(config.color.color)
                    .frame(width: config.size, height: config.size)
                    .frame(width: 50, height: 50) // Container
                    .background(Color(UIColor.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(16)
        .frame(width: 260)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
    }
    
    private func triggerHaptic() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - Ink Type Button
struct InkTypeButton: View {
    let inkType: InkType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: inkType.icon)
                    .font(.system(size: 16, weight: .medium))
                
                Text(inkType.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isSelected ? Color.blue : Color(UIColor.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(isSelected ? Color.blue : Color(UIColor.separator), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Color Swatch
struct ColorSwatch: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 28, height: 28)
                .overlay(
                    Circle()
                        .stroke(Color.white, lineWidth: isSelected ? 3 : 1)
                )
                .shadow(color: color.opacity(0.4), radius: isSelected ? 4 : 0)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
struct InkSlotConfigView_Previews: PreviewProvider {
    static var previews: some View {
        InkSlotConfigView(
            config: .constant(InkSlotConfig()),
            onDelete: {}
        )
        .padding()
        .background(Color.gray.opacity(0.3))
    }
}
