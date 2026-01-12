import SwiftUI

struct QuickGraphView: View {
    @Binding var isPresented: Bool
    var onInsert: (GraphConfig) -> Void
    
    @State private var config = GraphConfig()
    private let tickOptions: [Double] = [0.5, 1, 2, 5, 10]
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Quick Graph")
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
            .background(Color(UIColor.secondarySystemBackground))
            
            Divider()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    Text("Drag endpoints to adjust range (Max ±20)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                    
                    // Interactive Preview
                    GraphPreviewInteractive(config: $config)
                        .frame(height: 250)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(UIColor.separator), lineWidth: 1)
                        )
                    
                    // Tick Increment
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tick Interval")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                        
                        Picker("Tick Interval", selection: $config.tickIncrement) {
                            ForEach(tickOptions, id: \.self) { option in
                                Text(formatTick(option)).tag(CGFloat(option))
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    
                    // Stats
                    HStack {
                        VStack(alignment: .leading) {
                            Text("X: \(Int(config.xMin)) to \(Int(config.xMax))")
                            Text("Y: \(Int(config.yMin)) to \(Int(config.yMax))")
                        }
                        .font(.caption.monospaced())
                        .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                }
                .padding(16)
            }
            
            Divider()
            
            // Insert Button
            Button(action: {
                onInsert(config)
                isPresented = false
            }) {
                Text("Insert Graph")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(16)
        }
        .frame(width: 340, height: 520)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 30, x: 0, y: 15)
    }
    
    private func formatTick(_ val: Double) -> String {
        return val.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", val) : String(val)
    }
}

struct GraphConfig: Equatable {
    var xMin: CGFloat = -10
    var xMax: CGFloat = 10
    var yMin: CGFloat = -10
    var yMax: CGFloat = 10
    var tickIncrement: CGFloat = 1
}

struct GraphPreviewInteractive: View {
    @Binding var config: GraphConfig
    
    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let height = geo.size.height
            
            let xRange = config.xMax - config.xMin
            let yRange = config.yMax - config.yMin
            let safeX = xRange == 0 ? 1 : xRange
            let safeY = yRange == 0 ? 1 : yRange
            
            let originX = width * ((0 - config.xMin) / safeX)
            let originY = height * ((config.yMax - 0) / safeY)
            
            ZStack {
                // Axes
                Path { p in
                    p.move(to: CGPoint(x: 0, y: originY))
                    p.addLine(to: CGPoint(x: width, y: originY))
                }.stroke(Color.black, lineWidth: 1.5)
                
                Path { p in
                    p.move(to: CGPoint(x: originX, y: 0))
                    p.addLine(to: CGPoint(x: originX, y: height))
                }.stroke(Color.black, lineWidth: 1.5)
                
                // Ticks
                drawTicks(width: width, height: height, originX: originX, originY: originY, safeX: safeX, safeY: safeY)
                
                // Handles
                // Right (X Max)
                DragPoint(position: CGPoint(x: width - 8, y: originY), space: "GraphPreview") { loc in
                    let newMax = mapToValue(x: loc.x, width: width, min: config.xMin, range: safeX)
                    config.xMax = clamp(newMax, min: 1, max: 20)
                }
                
                // Left (X Min)
                DragPoint(position: CGPoint(x: 8, y: originY), space: "GraphPreview") { loc in
                    // Logic update: dragging left handle towards right makes range smaller, towards left makes range larger (more negative).
                    // mapToValue returns the math value at that pixel.
                    // If pixel is 0, value should be new xMin.
                    // But mapToValue uses current config... creates loop?
                    // Correct approach: mapToValue uses CURRENT layout to interpret drag.
                    // If we update config, layout changes.
                    // If I drag left handle to x=20 pixels. 
                    // Current: x=0 is -10. x=width is 10.
                    // New xMin should be value at x=20?
                    // value = -10 + (20/width)*20 = -9.something.
                    // If xMin becomes -9, then x=0 becomes -9. 
                    // Then the handle at x=20 moves?
                    // Yes, handles move with graph.
                    // We want logic: "Limit min/max limit should be 20".
                    let newVal = mapToValue(x: loc.x, width: width, min: config.xMin, range: safeX)
                    config.xMin = clamp(newVal, min: -20, max: -1)
                }
                
                // Top (Y Max)
                DragPoint(position: CGPoint(x: originX, y: 8), space: "GraphPreview") { loc in
                    let newVal = mapToValueY(y: loc.y, height: height, max: config.yMax, range: safeY)
                    config.yMax = clamp(newVal, min: 1, max: 20)
                }
                
                // Bottom (Y Min)
                DragPoint(position: CGPoint(x: originX, y: height - 8), space: "GraphPreview") { loc in
                     let newVal = mapToValueY(y: loc.y, height: height, max: config.yMax, range: safeY)
                     config.yMin = clamp(newVal, min: -20, max: -1)
                }
            }
            .coordinateSpace(name: "GraphPreview")
            .clipped()
        }
    }
    
    // Helpers
    private func clamp(_ v: CGFloat, min: CGFloat, max: CGFloat) -> CGFloat {
        return Swift.min(Swift.max(v, min), max)
    }
    
    private func mapToValue(x: CGFloat, width: CGFloat, min: CGFloat, range: CGFloat) -> CGFloat {
        return (x / width) * range + min
    }
    
    private func mapToValueY(y: CGFloat, height: CGFloat, max: CGFloat, range: CGFloat) -> CGFloat {
        return max - (y / height) * range
    }
    
    private func drawTicks(width: CGFloat, height: CGFloat, originX: CGFloat, originY: CGFloat, safeX: CGFloat, safeY: CGFloat) -> some View {
         Group {
            // X Ticks
            ForEach(Array(stride(from: 0, through: config.xMax, by: Double(config.tickIncrement))), id: \.self) { x in
               if x != 0 { xTick(x, width: width, safeX: safeX, originY: originY) }
            }
            ForEach(Array(stride(from: 0, through: config.xMin, by: -Double(config.tickIncrement))), id: \.self) { x in
               if x != 0 { xTick(x, width: width, safeX: safeX, originY: originY) }
            }
             // Y Ticks
             ForEach(Array(stride(from: 0, through: config.yMax, by: Double(config.tickIncrement))), id: \.self) { y in
               if y != 0 { yTick(y, height: height, safeY: safeY, originX: originX) }
            }
             ForEach(Array(stride(from: 0, through: config.yMin, by: -Double(config.tickIncrement))), id: \.self) { y in
               if y != 0 { yTick(y, height: height, safeY: safeY, originX: originX) }
            }
        }
    }
    
    private func xTick(_ val: Double, width: CGFloat, safeX: CGFloat, originY: CGFloat) -> some View {
        let posX = width * ((CGFloat(val) - config.xMin) / safeX)
        return Path { p in
            p.move(to: CGPoint(x: posX, y: originY - 3))
            p.addLine(to: CGPoint(x: posX, y: originY + 3))
        }.stroke(Color.black, lineWidth: 1)
    }
    
    private func yTick(_ val: Double, height: CGFloat, safeY: CGFloat, originX: CGFloat) -> some View {
        let posY = height * ((config.yMax - CGFloat(val)) / safeY)
         return Path { p in
            p.move(to: CGPoint(x: originX - 3, y: posY))
            p.addLine(to: CGPoint(x: originX + 3, y: posY))
        }.stroke(Color.black, lineWidth: 1)
    }
}

struct DragPoint: View {
    var position: CGPoint
    var space: String
    var onDrag: (CGPoint) -> Void
    
    var body: some View {
        Circle()
            .fill(Color.blue)
            .frame(width: 14, height: 14)
            .overlay(Circle().stroke(Color.white, lineWidth: 2))
            .shadow(radius: 2)
            .position(position)
            .gesture(
                DragGesture(coordinateSpace: .named(space))
                    .onChanged { val in
                        onDrag(val.location)
                    }
            )
    }
}
