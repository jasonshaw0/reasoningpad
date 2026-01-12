import SwiftUI

struct DebouncedDragger: View {
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    let step: CGFloat
    let format: String
    var label: String? = nil
    var onEditingChanged: ((Bool) -> Void)? = nil
    
    @State private var dragOffset: CGFloat = 0
    @State private var initialValue: CGFloat = 0
    @State private var isDragging = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let label = label {
                Text(label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)
            }
            
            ZStack {
                // Background Track
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(UIColor.secondarySystemBackground))
                    .frame(height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(isDragging ? Color.blue : Color(UIColor.separator), lineWidth: isDragging ? 2 : 0.5)
                    )
                
                // Content
                HStack {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(String(format: format, Double(value)))
                        .font(.system(size: 15, weight: .medium, design: .monospaced))
                        .foregroundColor(.primary)
                        .contentShape(Rectangle())
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 12)
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if !isDragging {
                            isDragging = true
                            initialValue = self.value
                            onEditingChanged?(true)
                        }
                        
                        // Calculate delta
                        // Sensitivity: 1 pixel = 1 step? Too fast. 
                        // 10 pixels = 1 step?
                        let translation = value.translation.width
                        let steps = round(translation / 10.0) // 1 step per 10px
                        
                        let newValue = initialValue + (steps * step)
                        self.value = min(max(newValue, range.lowerBound), range.upperBound)
                        
                        // Feedback
                        if steps != 0 {
                            // Haptic?
                        }
                    }
                    .onEnded { _ in
                        isDragging = false
                        onEditingChanged?(false)
                    }
            )
        }
        .buttonStyle(.plain)
    }
}
