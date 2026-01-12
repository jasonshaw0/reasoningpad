import SwiftUI
import PencilKit

struct ModularToolDock: View {
    // MARK: - Bindings
    @Binding var inkSlots: [InkSlotConfig]
    @Binding var eraserConfig: EraserConfig
    @Binding var activeTool: ActiveToolType
    
    // Actions
    var onUndo: () -> Void
    var onRedo: () -> Void
    var onAddPage: () -> Void
    
    // Toggles
    var onToggleCalculator: () -> Void
    var onToggleGrid: () -> Void
    var onToggleStickers: () -> Void
    var onToggleGraph: () -> Void
    
    // Toolbar State
    @Binding var position: CGPoint
    @Binding var isUndoRedoDetached: Bool
    
    var forceOrientation: Axis.Set? = nil
    
    // Local State
    @State private var isExpanded = true
    @State private var showingInkConfig: UUID? = nil
    @State private var showingEraserConfig = false
    @State private var showingLassoConfig = false
    
    // Constants
    private let maxInkSlots = 5
    
    // Computed Orientation based on position
    private var orientation: Axis.Set {
        if let force = forceOrientation { return force }
        
        let screen = UIScreen.main.bounds
        let edgeThreshold: CGFloat = 80
        
        if position.x < edgeThreshold || position.x > screen.width - edgeThreshold {
            return .vertical
        }
        return .horizontal
    }
    
    var body: some View {
        mainContainer
            .onChange(of: position) { newPos in
                handleSnapping(newPos)
            }
    }
    
    @ViewBuilder
    private var mainContainer: some View {
        if orientation == .horizontal {
            HStack(spacing: 8) {
                DragHandle(position: $position, onDragEnd: { finalPos in
                    withAnimation(.spring()) {
                        snapToEdge(finalPos)
                    }
                })
                
                expandButton
                
                if isExpanded {
                    Divider().frame(height: 24)
                    toolsScroll
                    
                    if !isUndoRedoDetached {
                        Divider().frame(height: 24)
                        undoRedoSection
                    }
                }
            }
            .padding(8)
            .background(.thinMaterial)
            .clipShape(Capsule())
            .shadow(radius: 8)
        } else {
            VStack(spacing: 8) {
                DragHandle(position: $position, onDragEnd: { finalPos in
                    withAnimation(.spring()) {
                        snapToEdge(finalPos)
                    }
                })
                    .rotationEffect(.degrees(90))
                
                expandButton
                
                if isExpanded {
                    Divider().frame(width: 24)
                    toolsScroll
                    
                    if !isUndoRedoDetached {
                        Divider().frame(width: 24)
                        undoRedoSection
                    }
                }
            }
            .padding(8)
            .background(.thinMaterial)
            .clipShape(Capsule())
            .shadow(radius: 8)
        }
    }
    
    // MARK: - Components
    
    private var expandButton: some View {
        Button(action: { withAnimation { isExpanded.toggle() } }) {
            Group {
                if !isExpanded {
                    // Show active tool icon when collapsed
                   activeToolIcon
                } else {
                    Image(systemName: "chevron.backward") // Should rotate based on state
                        .rotationEffect(orientation == .horizontal ? .degrees(0) : .degrees(90))
                }
            }
            .frame(width: 36, height: 36)
            .background(Color.white.opacity(0.2))
            .clipShape(Circle())
        }
    }
    
    private var activeToolIcon: some View {
        switch activeTool {
        case .ink(let index):
             if index < inkSlots.count {
                 return AnyView(Image(systemName: inkSlots[index].inkType.icon).foregroundColor(inkSlots[index].color.color))
             }
        case .eraser:
             return AnyView(Image(systemName: "eraser.fill"))
        case .lasso:
             return AnyView(Image(systemName: "lasso"))
        }
        return AnyView(Image(systemName: "pencil"))
    }
    
    private var toolsScroll: some View {
        ScrollView(orientation == .horizontal ? .horizontal : .vertical, showsIndicators: false) {
            Group {
                if orientation == .horizontal {
                    HStack(spacing: 8) { toolButtons }
                } else {
                    VStack(spacing: 8) { toolButtons }
                }
            }
            .padding(4)
        }
        .frame(
            maxWidth: orientation == .horizontal ? 280 : 50,
            maxHeight: orientation == .horizontal ? 50 : 280
        )
    }
    
    @ViewBuilder
    private var toolButtons: some View {
        // Ink Slots
        ForEach(Array(inkSlots.enumerated()), id: \.element.id) { index, slot in
            InkSlotButton(slot: slot, isActive: activeTool == .ink(index: index)) {
               activeTool = .ink(index: index)
            }
            .onLongPressGesture { showingInkConfig = slot.id }
            .popover(isPresented: Binding(
                get: { showingInkConfig == slot.id },
                set: { if !$0 { showingInkConfig = nil } }
            )) {
                InkSlotConfigView(config: $inkSlots[index])
            }
        }
        
        if inkSlots.count < maxInkSlots {
            Button(action: {
                let defaultSlot = InkSlotConfig.defaultSlots()[0]
                let newSlot = InkSlotConfig(id: UUID(), inkType: defaultSlot.inkType, color: defaultSlot.color.color, size: defaultSlot.size)
                inkSlots.append(newSlot)
            }) {
                Image(systemName: "plus.circle")
                    .frame(width: 36, height: 36)
                    .foregroundColor(.secondary)
            }
        }
        
        // Eraser
        EraserSlotButton(config: eraserConfig, isActive: activeTool == .eraser) {
            activeTool = .eraser
        }
        .onLongPressGesture { showingEraserConfig = true }
        .popover(isPresented: $showingEraserConfig) {
             EraserConfigView(config: $eraserConfig)
        }
        
        // Lasso
        ToolSlotButton(icon: "lasso", isActive: isLassoActive) {
            // Preserve current type if already lasso? or default to free?
            if case .lasso = activeTool { } else {
                activeTool = .lasso(type: .free)
            }
        }
        .onLongPressGesture { showingLassoConfig = true }
        .popover(isPresented: $showingLassoConfig) {
            LassoConfigView(currentType: Binding(
                get: { 
                    if case .lasso(let t) = activeTool { return t }
                    return .free
                },
                set: { activeTool = .lasso(type: $0) }
            ))
        }
        

    }
    
    // Helper to check lasso activity nicely
    private var isLassoActive: Bool {
        if case .lasso = activeTool { return true }
        return false
    }
    
    private var undoRedoSection: some View {
        Group {
            if orientation == .horizontal {
                HStack(spacing: 8) {
                    UndoRedoDragHandle(isDetached: $isUndoRedoDetached)
                    Button(action: onUndo) { Image(systemName: "arrow.uturn.backward") }
                    Button(action: onRedo) { Image(systemName: "arrow.uturn.forward") }
                }
            } else {
                VStack(spacing: 8) {
                    UndoRedoDragHandle(isDetached: $isUndoRedoDetached)
                    Button(action: onUndo) { Image(systemName: "arrow.uturn.backward") }
                    Button(action: onRedo) { Image(systemName: "arrow.uturn.forward") }
                }
            }
        }
    }
    
    private func snapToEdge(_ pos: CGPoint) {
        let screen = UIScreen.main.bounds
        let dockY: CGFloat = 80 // Top area height approx
        let margin: CGFloat = 40
        
        // 1. Check Top Dock
        if pos.y < 120 {
            // Snap to Top Center (Docked)
            position = CGPoint(x: screen.width / 2, y: dockY)
            return
        }
        
        // 2. Check Edges
        let distLeft = pos.x
        let distRight = screen.width - pos.x
        let distBottom = screen.height - pos.y
        
        let minDist = min(distLeft, distRight, distBottom)
        
        if minDist == distLeft {
            // Snap Left
            position.x = margin
        } else if minDist == distRight {
            // Snap Right
            position.x = screen.width - margin
        } else if minDist == distBottom {
            // Snap Bottom
            position.y = screen.height - margin
        }
        // Else keep floating? Or strict snapping? 
        // User: "Snaps to predefined positions". Implies strictness or sticky zones.
        // Let's implement strict snapping to nearest edge if released?
        // Or just leave floating if in middle. "Can drag onto canvas" implies floating is allowed.
        // But "Snaps to (top, left...)" implies it prefers edges.
        // I'll leave it floating if in center, but snap if close to edges.
        else if minDist < 100 {
            // Snap if close
            if minDist == distLeft { position.x = margin }
            else if minDist == distRight { position.x = screen.width - margin }
            else if minDist == distBottom { position.y = screen.height - margin }
        }
    }
    
    private func handleSnapping(_ newPos: CGPoint) {
        // Live updates if needed (e.g. preview orientation)
        // Orientation is already computed based on position.
    }
}

struct UndoRedoDragHandle: View {
    @Binding var isDetached: Bool
    
    var body: some View {
        Image(systemName: "ellipsis")
            .font(.caption)
            .padding(4)
            .background(Color.secondary.opacity(0.1))
            .clipShape(Circle())
            .gesture(
                DragGesture()
                    .onChanged { val in
                        if val.translation.width > 20 || val.translation.height > 20 {
                            withAnimation { isDetached = true }
                        }
                    }
            )
    }
}


