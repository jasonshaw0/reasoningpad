import SwiftUI

struct DraggableGraph: Identifiable, Equatable {
    let id: UUID
    var config: GraphConfig
    var position: CGPoint
    var size: CGSize
}

struct GraphStickerView: View {
    @Binding var graph: DraggableGraph
    @Binding var isSelected: Bool
    
    // Internal state for drag/resize
    @State private var dragOffset: CGSize = .zero
    @State private var curSize: CGSize? = nil
    
    var body: some View {
        ZStack {
            // The Graph Content
            StaticGraphView(config: graph.config)
                .frame(width: curSize?.width ?? graph.size.width, 
                       height: curSize?.height ?? graph.size.height)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? Color.blue : Color(UIColor.separator), lineWidth: isSelected ? 2 : 1)
                )
                // Drag move
                .gesture(
                    DragGesture()
                        .onChanged { val in
                            // Select on interaction
                            if !isSelected { isSelected = true }
                            dragOffset = val.translation
                        }
                        .onEnded { val in
                            graph.position.x += val.translation.width
                            graph.position.y += val.translation.height
                            dragOffset = .zero
                        }
                )
                .onTapGesture {
                    isSelected.toggle()
                }
            
            // Resize Handles (only if selected)
            if isSelected {
                resizeHandles
            }
        }
        .position(x: graph.position.x + dragOffset.width, 
                  y: graph.position.y + dragOffset.height)
    }
    
    var resizeHandles: some View {
        // Bottom Right Handle for now
        GeometryReader { geo in
            Circle()
                .fill(Color.blue)
                .frame(width: 16, height: 16)
                .overlay(Circle().stroke(Color.white, lineWidth: 2))
                .position(x: (curSize?.width ?? graph.size.width), 
                          y: (curSize?.height ?? graph.size.height))
                .gesture(
                    DragGesture()
                        .onChanged { val in
                           let newW = max(100, graph.size.width + val.translation.width)
                           let newH = max(100, graph.size.height + val.translation.height)
                           curSize = CGSize(width: newW, height: newH)
                        }
                        .onEnded { _ in
                            if let s = curSize {
                                graph.size = s
                                curSize = nil
                            }
                        }
                )
        }
        // Offset GeometryReader to match frame?
        // GeometryReader fills the parent (ZStack).
        // Since ZStack has no fixed frame (it takes child frame), this works.
        .frame(width: curSize?.width ?? graph.size.width, 
               height: curSize?.height ?? graph.size.height)
    }
}

struct StaticGraphView: View {
    let config: GraphConfig
    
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
            }
            .clipped()
        }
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
        return Group {
            Path { p in
                p.move(to: CGPoint(x: posX, y: originY - 3))
                p.addLine(to: CGPoint(x: posX, y: originY + 3))
            }.stroke(Color.black, lineWidth: 1)
            
            // Labels for Static View
            Text(formatTick(val))
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(.black)
                .position(x: posX, y: originY + 12)
        }
    }
    
    private func yTick(_ val: Double, height: CGFloat, safeY: CGFloat, originX: CGFloat) -> some View {
        let posY = height * ((config.yMax - CGFloat(val)) / safeY)
         return Group {
            Path { p in
                p.move(to: CGPoint(x: originX - 3, y: posY))
                p.addLine(to: CGPoint(x: originX + 3, y: posY))
            }.stroke(Color.black, lineWidth: 1)
             
            Text(formatTick(val))
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(.black)
                .position(x: originX - 15, y: posY)
         }
    }
    
    private func formatTick(_ val: Double) -> String {
        return val.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", val) : String(format: "%.1f", val)
    }
}
