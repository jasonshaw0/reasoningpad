import SwiftUI
import PencilKit

struct PageContainerView: View {
    let page: NotePage
    @ObservedObject var noteManager: NoteManager
    @Binding var toolPicker: PKToolPicker
    var activeTool: PKTool
    
    // Page State
    @State private var canvasView = PKCanvasView()
    @State private var drawing = PKDrawing()
    @State private var stickers: [DraggableSticker] = []
    @State private var graphs: [DraggableGraph] = []
    
    // Zoom State (Local to page)
    @State private var minZoom: CGFloat = 0.5
    @State private var maxZoom: CGFloat = 5.0
    
    // Grid State (Local or Global? Usually per page from template)
    // NotePage has 'template'. Grid settings in SettingsModal are modifying the page.
    // We assume NotePage is the source of truth.
    // However, SettingsModal updates NoteManager which updates NotePage.
    // We need to react to changes.
    // Since 'page' is a let struct, we might not see updates if parent doesn't re-render.
    // But ContentView ForEach will re-render if notebooks change.
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                // Layer 0: Main Canvas
                // We use our existing CanvasView logic here directly or reuse struct?
                // Reuse CanvasView struct but adapt it?
                // CanvasView struct handles ZoomableScrollView + Background + Wrapper + Layers.
                // Perfect.
                
                CanvasView(
                    canvasView: $canvasView,
                    toolPicker: $toolPicker,
                    drawing: $drawing,
                    activeTool: activeTool,
                    onSaved: saveState,
                    template: page.template,
                    gridSize: 32, // Should come from settings/page
                    gridOpacity: 0.25, // Should come from settings
                    stickers: $stickers,
                    graphs: $graphs
                )
                .frame(width: geo.size.width) // Fluid width
                // We let CanvasView handle height/scroll.
                
                // Note: CanvasView internal size is fixed 1600x2400.
                // User wants "Fluid width".
                // If we pass geo.size.width to CanvasView, it will resize.
            }
        }
        .onAppear {
            loadState()
            setupToolPicker()
        }
        .onDisappear {
            saveState()
        }
        .onChange(of: stickers) { _ in saveState() }
        .onChange(of: graphs) { _ in saveState() }
        .onChange(of: page.graphs) { newGraphs in
            // reload graphs from model if changed externally (e.g. Added via TopBar)
            // But avoid overwrite loop if we just saved.
            // A simple check: if count differs or IDs differ.
            if newGraphs.count != graphs.count {
               reloadGraphs(from: newGraphs)
            }
        }
    }
    
    private func reloadGraphs(from pGraphs: [PersistedGraph]) {
         graphs = pGraphs.map { pGraph in
             DraggableGraph(
                id: pGraph.id,
                config: GraphConfig(
                    xMin: CGFloat(pGraph.xMin),
                    xMax: CGFloat(pGraph.xMax),
                    yMin: CGFloat(pGraph.yMin),
                    yMax: CGFloat(pGraph.yMax),
                    tickIncrement: CGFloat(pGraph.tickIncrement)
                ),
                position: CGPoint(x: pGraph.posX, y: pGraph.posY),
                size: CGSize(width: pGraph.width, height: pGraph.height)
            )
        }
    }
    
    private func loadState() {
        drawing = noteManager.loadDrawing(for: page)
        
        stickers = page.stickers.map {
            DraggableSticker(
                id: $0.id,
                imageName: $0.imageName,
                position: CGPoint(x: $0.posX, y: $0.posY),
                scale: CGFloat($0.scale)
            )
        }
        
        graphs = page.graphs.map { pGraph in
             DraggableGraph(
                id: pGraph.id,
                config: GraphConfig(
                    xMin: CGFloat(pGraph.xMin),
                    xMax: CGFloat(pGraph.xMax),
                    yMin: CGFloat(pGraph.yMin),
                    yMax: CGFloat(pGraph.yMax),
                    tickIncrement: CGFloat(pGraph.tickIncrement)
                ),
                position: CGPoint(x: pGraph.posX, y: pGraph.posY),
                size: CGSize(width: pGraph.width, height: pGraph.height)
            )
        }
    }
    
    private func saveState() {
        noteManager.saveDrawing(drawing, for: page)
        
        let pStickers = stickers.map {
             PersistedSticker(id: $0.id, imageName: $0.imageName, posX: $0.position.x, posY: $0.position.y, scale: Double($0.scale))
        }
        noteManager.saveStickers(pStickers, for: page.id, in: notebookId)
        
        let pGraphs = graphs.map { g in
            PersistedGraph(
                id: g.id,
                xMin: Double(g.config.xMin),
                xMax: Double(g.config.xMax),
                yMin: Double(g.config.yMin),
                yMax: Double(g.config.yMax),
                tickIncrement: Double(g.config.tickIncrement),
                posX: Double(g.position.x),
                posY: Double(g.position.y),
                width: Double(g.size.width),
                height: Double(g.size.height)
            )
        }
        noteManager.saveGraphs(pGraphs, for: page.id, in: notebookId)
    }
    
    private var notebookId: UUID {
        // Find notebook. Inefficient but safe.
        return noteManager.notebooks.first(where: { $0.pages.contains(where: { $0.id == page.id }) })?.id ?? UUID()
    }
    
    private func setupToolPicker() {
        toolPicker.setVisible(true, forFirstResponder: canvasView)
        toolPicker.addObserver(canvasView)
        canvasView.becomeFirstResponder()
    }
}
