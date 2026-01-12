import SwiftUI

struct DoubleSlider: View {
    @Binding var lowerValue: CGFloat
    @Binding var upperValue: CGFloat
    let range: ClosedRange<CGFloat>
    var thumbColor: Color = .blue
    var trackColor: Color = Color(UIColor.secondarySystemBackground)
    
    @State private var width: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background Track
                Capsule()
                    .fill(trackColor)
                    .frame(height: 4)
                
                // Active Track
                Capsule()
                    .fill(thumbColor.opacity(0.3))
                    .frame(width: max(0, offset(for: upperValue, in: geometry.size.width) - offset(for: lowerValue, in: geometry.size.width)), height: 4)
                    .offset(x: offset(for: lowerValue, in: geometry.size.width))
                
                // Lower Thumb
                Circle()
                    .fill(Color.white)
                    .frame(width: 24, height: 24)
                    .shadow(radius: 2)
                    .offset(x: offset(for: lowerValue, in: geometry.size.width) - 12)
                    .gesture(
                        DragGesture()
                            .onChanged { dragVal in
                                let newValue = value(for: dragVal.location.x, in: geometry.size.width)
                                lowerValue = min(max(range.lowerBound, newValue), upperValue)
                            }
                    )
                
                // Upper Thumb
                Circle()
                    .fill(Color.white)
                    .frame(width: 24, height: 24)
                    .shadow(radius: 2)
                    .offset(x: offset(for: upperValue, in: geometry.size.width) - 12)
                    .gesture(
                        DragGesture()
                            .onChanged { dragVal in
                                let newValue = value(for: dragVal.location.x, in: geometry.size.width)
                                upperValue = max(min(range.upperBound, newValue), lowerValue)
                            }
                    )
            }
            .frame(height: 24)
            .onAppear { width = geometry.size.width }
        }
        .frame(height: 24)
    }
    
    private func offset(for value: CGFloat, in totalWidth: CGFloat) -> CGFloat {
        let rangeLength = range.upperBound - range.lowerBound
        let normalized = (value - range.lowerBound) / rangeLength
        return normalized * totalWidth
    }
    
    private func value(for x: CGFloat, in totalWidth: CGFloat) -> CGFloat {
        let rangeLength = range.upperBound - range.lowerBound
        let normalized = x / totalWidth
        return range.lowerBound + (normalized * rangeLength)
    }
}
