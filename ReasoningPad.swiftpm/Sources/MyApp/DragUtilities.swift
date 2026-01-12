import SwiftUI

struct DragHandle: View {
    @Binding var position: CGPoint
    var onDragChanged: ((CGPoint) -> Void)? = nil
    var onDragEnd: ((CGPoint) -> Void)? = nil
    var axis: Axis.Set = [.horizontal, .vertical]
    
    @State private var dragStartWindowPos: CGPoint? = nil
    @State private var dragStartViewPos: CGPoint? = nil
    
    var body: some View {
        // Grid of dots visual
        HStack(spacing: 2) {
            VStack(spacing: 2) {
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
            }
            VStack(spacing: 2) {
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
                Circle().fill(Color.secondary).frame(width: 2, height: 2)
            }
        }
        .padding(8)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    if dragStartWindowPos == nil {
                        dragStartWindowPos = value.startLocation
                        dragStartViewPos = position
                    }
                    
                    guard let startView = dragStartViewPos,
                          let startWindow = dragStartWindowPos else { return }
                    
                    let deltaX = value.location.x - startWindow.x
                    let deltaY = value.location.y - startWindow.y
                    
                    var newX = startView.x
                    var newY = startView.y
                    
                    if axis.contains(.horizontal) {
                        newX += deltaX
                    }
                    if axis.contains(.vertical) {
                        newY += deltaY
                    }
                    
                    // Clamping to screen
                    let screen = UIScreen.main.bounds
                    let margin: CGFloat = 20
                    newX = min(max(margin, newX), screen.width - margin)
                    newY = min(max(margin + 50, newY), screen.height - margin) // Avoid top bar area approx 50
                    
                    let newPos = CGPoint(x: newX, y: newY)
                    position = newPos
                    onDragChanged?(newPos)
                }
                .onEnded { _ in
                    dragStartWindowPos = nil
                    dragStartViewPos = nil
                    onDragEnd?(position)
                }
        )
    }
}

struct DraggableModifier: ViewModifier {
    @Binding var position: CGPoint
    var onDragEnd: ((CGPoint) -> Void)?
    
    func body(content: Content) -> some View {
        content
            .position(position)
            // This modifier expects the View to include its own DragHandle or gesture
            // effectively just positioning it.
            // But if we want the *whole* view to be draggable, we add gesture here.
            // User request: "Standardize 'Handle-Only' dragging". 
            // So this modifier is likely just for positioning, 
            // and the Handle inside the view allows dragging.
    }
}
