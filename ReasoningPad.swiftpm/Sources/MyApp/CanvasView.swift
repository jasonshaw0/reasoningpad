import SwiftUI
import PencilKit

struct CanvasView: View {
    @Binding var canvasView: PKCanvasView
    @Binding var toolPicker: PKToolPicker
    @Binding var drawing: PKDrawing
    var activeTool: PKTool
    var onSaved: () -> Void
    
    // Page State
    var template: TemplateType
    var gridSize: CGFloat
    var gridOpacity: Double
    @Binding var stickers: [DraggableSticker]
    @Binding var graphs: [DraggableGraph]
    
    // Selection State
    @State private var selectedGraphId: UUID? = nil
    
    // Zoom State
    @State private var minZoom: CGFloat = 0.5
    @State private var maxZoom: CGFloat = 5.0
    
    // Fixed Canvas Size (approx iPad Pro 12.9" at 2x or ample scrolling space)
    // In a real app, this might be dynamic per page.
    private let canvasSize = CGSize(width: 1600, height: 2400)
    
    var body: some View {
        ZoomableScrollView(contentSize: canvasSize, minZoomScale: $minZoom, maxZoomScale: $maxZoom) {
            ZStack(alignment: .topLeading) {
                // Layer 0: Template Background
                CanvasBackground(template: template, gridSize: gridSize, size: canvasSize)
                    .allowsHitTesting(false)
                
                // Optional overlay grid adjustment
                if gridOpacity > 0 && template != .grid {
                    GridBackground(gridSize: gridSize, opacity: gridOpacity)
                        .frame(width: canvasSize.width, height: canvasSize.height)
                        .allowsHitTesting(false)
                }
                
                // Layer 1: PencilKit Canvas
                // We disable scroll on PKCanvasView so gesture passes to parent ZoomableScrollView
                // BUT PKCanvasView needs to handle drawing.
                // PKCanvasView eats touches.
                // To allow zooming, ZoomableScrollView uses 2 fingers. PKCanvasView standard behavior allows 2-finger pan/zoom if allowed.
                // Since we wrap it, we want PKCanvasView to NOT handle zoom/pan itself, but let the parent do it.
                // Setting isScrollEnabled = false usually achieves this.
                PKCanvasWrapper(
                    canvasView: $canvasView,
                    toolPicker: $toolPicker,
                    drawing: $drawing,
                    activeTool: activeTool,
                    onSaved: onSaved
                )
                .frame(width: canvasSize.width, height: canvasSize.height)
                
                // Layer 2: Stickers
                ForEach($stickers) { $sticker in
                    StickerView(sticker: $sticker)
                }

                // Layer 3: Graphs
                ForEach($graphs) { $graph in
                    GraphStickerView(
                        graph: $graph,
                        isSelected: Binding(
                            get: { selectedGraphId == graph.id },
                            set: { isSel in 
                                if isSel { selectedGraphId = graph.id }
                                else if selectedGraphId == graph.id { selectedGraphId = nil }
                            }
                        )
                    )
                }
            }
            .frame(width: canvasSize.width, height: canvasSize.height)
            .background(Color.white)
            .onTapGesture {
                // Deselect graphs on background tap
                selectedGraphId = nil
            }
        }
        .background(Color(UIColor.systemGroupedBackground)) // App background outside page
    }
}

struct PKCanvasWrapper: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    @Binding var toolPicker: PKToolPicker
    @Binding var drawing: PKDrawing
    var activeTool: PKTool
    var onSaved: () -> Void
    
    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput // Allow finger drawing if tool is set, or .pencilOnly
        // Ideally .pencilOnly for note taking apps to avoid accidental finger marks, but user might want finger.
        // Let's stick to .pencilOnly as per previous code, BUT previous code said:
        canvasView.drawingPolicy = .pencilOnly
        
        canvasView.isOpaque = false
        canvasView.backgroundColor = .clear
        canvasView.delegate = context.coordinator
        
        // Disable internal scrolling/zooming to defer to parent ScrollView
        canvasView.isScrollEnabled = false
        
        // Set initial drawing
        canvasView.drawing = drawing
        
        canvasView.tool = activeTool
        
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if uiView.drawing != drawing {
            uiView.drawing = drawing
        }
        uiView.tool = activeTool
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        var parent: PKCanvasWrapper
        private var saveWorkItem: DispatchWorkItem?
        
        init(_ parent: PKCanvasWrapper) {
            self.parent = parent
        }
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            saveWorkItem?.cancel()
            let work = DispatchWorkItem { [weak self] in
                guard let self = self else { return }
                if self.parent.drawing != canvasView.drawing {
                    self.parent.drawing = canvasView.drawing
                    self.parent.onSaved()
                }
            }
            saveWorkItem = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
        }
    }
}

struct CanvasBackground: View {
    let template: TemplateType
    let gridSize: CGFloat
    let size: CGSize
    
    var body: some View {
        ZStack {
            switch template {
            case .blank:
                Color.white
            case .lined:
                Path { path in
                    for y in stride(from: 0, to: size.height, by: gridSize) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                    }
                }
                .stroke(Color.blue.opacity(0.15), lineWidth: 1)
            case .grid:
                GridBackground(gridSize: gridSize, opacity: 0.15)
            }
        }
    }
}
