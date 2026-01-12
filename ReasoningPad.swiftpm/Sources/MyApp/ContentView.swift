import SwiftUI
import PencilKit
import UIKit

struct ContentView: View {
    @StateObject private var noteManager = NoteManager()
    @State private var toolPicker = PKToolPicker()
    @State private var columnVisibility = NavigationSplitViewVisibility.all
    
    // Page Selection State (ID based for TabView)
    @State private var selectedPageID: UUID?
    
    // Modular Toolbar State (Global)
    @State private var isToolbarDocked = true
    @State private var toolbarPosition = CGPoint(x: 400, y: 100)
    @State private var inkSlots: [InkSlotConfig] = InkSlotConfig.defaultSlots()
    @State private var eraserConfig = EraserConfig()
    @State private var activeTool: ActiveToolType = .ink(index: 0)
    @State private var currentPKTool: PKTool = PKInkingTool(.pen, color: .black, width: 2)
    
    // Detachable Undo/Redo
    @State private var isUndoRedoDetached = false
    @State private var undoRedoPosition = CGPoint(x: 100, y: 150)
    
    // Overlay States
    @State private var showCalculator = false
    @State private var showSettingsModal = false
    @State private var showQuickGraph = false
    @State private var isScientificMode = false
    
    // Grid State (Global override or per page?)
    // Settings modal updates current page specific settings, but we store temp values here?
    // SettingsModalView takes bindings.
    // If we want to support editing the *active* page settings:
    @State private var tempGridSize: CGFloat = 32
    @State private var tempGridOpacity: Double = 0.25
    
    // Widget Positions
    @State private var calculatorPosition = CGPoint(x: 300, y: 400)
    @State private var calculatorSize = CGSize(width: 320, height: 420)
    
    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView(noteManager: noteManager, selection: $selectedPageID, onAddPage: {
                if let notebook = noteManager.notebooks.first {
                    addPageAndSelect(in: notebook)
                }
            })
            .navigationTitle("Notes")
        } detail: {
            ZStack(alignment: .topLeading) {
                // Layer 0: Page Pager (TabView)
                if let notebook = noteManager.notebooks.first {
                    TabView(selection: $selectedPageID) {
                        ForEach(notebook.pages) { page in
                            PageContainerView(
                                page: page,
                                noteManager: noteManager,
                                toolPicker: $toolPicker,
                                activeTool: currentPKTool
                            )
                            .tag(Optional(page.id)) // Tag matches selection type
                            .ignoresSafeArea()
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never)) // Swipe enabled, no dots
                    .background(Color(UIColor.systemGroupedBackground))
                } else {
                    Text("No Notebooks")
                }
                
                // Layer 1: Top Bar
                VStack(spacing: 0) {
                    TopControlBar(
                        onToggleSidebar: {
                            withAnimation {
                                columnVisibility = (columnVisibility == .all) ? .detailOnly : .all
                            }
                        },
                        onToggleSettings: { showSettingsModal = true },
                        onAddPage: {
                            if let notebook = noteManager.notebooks.first {
                                addPageAndSelect(in: notebook)
                            }
                        },
                        onToggleGraph: { showQuickGraph.toggle() },
                        onToggleCalculator: { showCalculator.toggle() },
                        toolbarContent: {
                            if isToolbarDocked {
                                ModularToolDock(
                                    inkSlots: $inkSlots,
                                    eraserConfig: $eraserConfig,
                                    activeTool: $activeTool,
                                    onUndo: undo,
                                    onRedo: redo,
                                    onAddPage: {}, 
                                    onToggleCalculator: {}, 
                                    onToggleGrid: {}, 
                                    onToggleStickers: {}, 
                                    onToggleGraph: {}, 
                                    position: Binding(
                                        get: { CGPoint(x: UIScreen.main.bounds.width / 2, y: 30) },
                                        set: { newPos in
                                            if newPos.y > 80 {
                                                toolbarPosition = newPos
                                                withAnimation(.spring()) {
                                                    isToolbarDocked = false
                                                }
                                            }
                                        }
                                    ),
                                    isUndoRedoDetached: $isUndoRedoDetached,
                                    forceOrientation: .horizontal
                                )
                                .transition(.identity)
                            }
                        }
                    )
                    .frame(height: 60)
                    
                    Spacer()
                }
                .zIndex(100)
                
                // Layer 2: Floating Toolbar
                if !isToolbarDocked {
                    ModularToolDock(
                        inkSlots: $inkSlots,
                        eraserConfig: $eraserConfig,
                        activeTool: $activeTool,
                        onUndo: undo,
                        onRedo: redo,
                        onAddPage: {},
                        onToggleCalculator: {},
                        onToggleGrid: {},
                        onToggleStickers: {},
                        onToggleGraph: {},
                        position: $toolbarPosition,
                        isUndoRedoDetached: $isUndoRedoDetached
                    )
                    .position(toolbarPosition)
                    .transition(.scale)
                    .onChange(of: toolbarPosition) { newPos in
                        let screen = UIScreen.main.bounds
                        let dockZone = CGRect(x: 0, y: 0, width: screen.width, height: 80)
                        if dockZone.contains(newPos) {
                            withAnimation(.spring()) {
                                isToolbarDocked = true
                            }
                        }
                    }
                }
                
                // Layer 2.5: Detached Undo/Redo
                if isUndoRedoDetached {
                    UndoRedoPalette(
                        position: $undoRedoPosition,
                        isDetached: $isUndoRedoDetached,
                        onUndo: undo,
                        onRedo: redo
                    )
                    .position(undoRedoPosition)
                    .modifier(DraggableModifier(position: $undoRedoPosition))
                    .onChange(of: undoRedoPosition) { newPos in
                         let target = isToolbarDocked ? CGPoint(x: UIScreen.main.bounds.width/2, y: 30) : toolbarPosition
                         let dist = hypot(newPos.x - target.x, newPos.y - target.y)
                         if dist < 100 {
                             withAnimation { isUndoRedoDetached = false }
                         }
                    }
                }
                
                // Layer 3: Overlays
                if showCalculator {
                    FloatingCalculator(
                        isScientific: $isScientificMode,
                        size: $calculatorSize,
                        onClose: { showCalculator = false },
                        position: $calculatorPosition
                    )
                    .modifier(DraggableModifier(position: $calculatorPosition))
                }
                
                if showQuickGraph {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                        .onTapGesture { showQuickGraph = false }
                    
                    QuickGraphView(
                        isPresented: $showQuickGraph,
                        onInsert: { config in
                            insertGraph(config)
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                if showSettingsModal {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture { showSettingsModal = false }
                        
                    SettingsModalView(
                        isPresented: $showSettingsModal,
                        currentTemplate: Binding(get: { currentTemplate }, set: { updateTemplate($0) }),
                        gridSize: $tempGridSize, // Need to bind to real page settings?
                        gridOpacity: $tempGridOpacity
                    )
                }
                // Bottom Page Indicator (Overlay)
                VStack {
                    Spacer()
                    if let notebook = noteManager.notebooks.first, let selID = selectedPageID,
                       let index = notebook.pages.firstIndex(where: { $0.id == selID }) {
                        Text("\(index + 1) / \(notebook.pages.count)")
                            .font(.caption.monospacedDigit())
                            .padding(6)
                            .background(.thinMaterial)
                            .clipShape(Capsule())
                            .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("")
            .toolbar(.hidden, for: .navigationBar)
            .onAppear {
                primeSelectionIfNeeded()
            }
            .onChange(of: inkSlots) { _ in updateTool() }
            .onChange(of: eraserConfig) { _ in updateTool() }
            .onChange(of: activeTool) { _ in updateTool() }
            .onAppear {
                updateTool()
            }
        }
    }
    
    // MARK: - Logic
    private func primeSelectionIfNeeded() {
        if selectedPageID == nil {
            if let first = noteManager.notebooks.first?.pages.first {
                selectedPageID = first.id
            }
        }
    }
    
    private func addPageAndSelect(in notebook: Notebook) {
        if let newPage = noteManager.addPage(to: notebook.id) {
            selectedPageID = newPage.id
        }
    }
    
    private func insertGraph(_ config: GraphConfig) {
        guard let pageID = selectedPageID,
              let notebook = noteManager.notebooks.first else { return }
        
        let pGraph = PersistedGraph(
            id: UUID(),
            xMin: Double(config.xMin),
            xMax: Double(config.xMax),
            yMin: Double(config.yMin),
            yMax: Double(config.yMax),
            tickIncrement: Double(config.tickIncrement),
            posX: 400.0,
            posY: 400.0,
            width: 300.0,
            height: 200.0
        )
        
        noteManager.addGraph(pGraph, to: pageID, in: notebook.id)
    }
    
    private func updateTool() {
        switch activeTool {
        case .ink(let index):
            guard index < inkSlots.count else { return }
            let slot = inkSlots[index]
            let inkType = slot.inkType.toPKInkType()
            let color = slot.color.uiColor
            currentPKTool = PKInkingTool(inkType, color: color, width: slot.size)
        case .eraser:
             switch eraserConfig.mode {
             case .pixel:
                 if #available(iOS 16.4, *) {
                     currentPKTool = PKEraserTool(.bitmap, width: eraserConfig.size)
                 } else {
                     currentPKTool = PKEraserTool(.bitmap)
                 }
             case .object:
                 currentPKTool = PKEraserTool(.vector)
             }
        case .lasso:
             currentPKTool = PKLassoTool()
        }
    }
    
    private var currentTemplate: TemplateType {
        guard let pageID = selectedPageID,
              let notebook = noteManager.notebooks.first,
              let page = notebook.pages.first(where: { $0.id == pageID }) else { return .blank }
        return page.template
    }
    
    private func updateTemplate(_ template: TemplateType) {
        guard let pageID = selectedPageID,
              let notebook = noteManager.notebooks.first else { return }
        noteManager.updateTemplate(for: pageID, in: notebook.id, template: template)
    }
    
    private func undo() {
        UIApplication.shared.sendAction(#selector(UndoManager.undo), to: nil, from: nil, for: nil)
    }
    
    private func redo() {
        UIApplication.shared.sendAction(#selector(UndoManager.redo), to: nil, from: nil, for: nil)
    }
}


// MARK: - Top Control Bar (Same as before)
struct TopControlBar<ToolbarContent: View>: View {
    var onToggleSidebar: () -> Void
    var onToggleSettings: () -> Void
    var onAddPage: () -> Void
    var onToggleGraph: () -> Void
    var onToggleCalculator: () -> Void
    @ViewBuilder var toolbarContent: () -> ToolbarContent
    
    var body: some View {
        HStack(spacing: 16) {
            // Left Group
            HStack(spacing: 8) {
                Button(action: onToggleSidebar) {
                    Image(systemName: "sidebar.left")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
                
                Button(action: onToggleSettings) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
            }
            .padding(.leading, 16)
            
            Spacer()
            
            // Center Dock
            toolbarContent()
            
            Spacer()
            
            // Right Group
            HStack(spacing: 8) {
                Button(action: onToggleGraph) {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
                
                Button(action: onToggleCalculator) {
                    Image(systemName: "function")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
                
                Button(action: onAddPage) {
                    Image(systemName: "doc.badge.plus")
                        .font(.system(size: 20))
                        .foregroundColor(.primary)
                }
            }
            .padding(.trailing, 16)
        }
        .frame(height: 60)
        .background(.ultraThinMaterial)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color(UIColor.separator)),
            alignment: .bottom
        )
    }
}

// Updated Sidebar to support selection by ID
struct SidebarView: View {
    @ObservedObject var noteManager: NoteManager
    @Binding var selection: UUID?
    var onAddPage: () -> Void
    
    var body: some View {
        List(selection: $selection) {
            ForEach(noteManager.notebooks) { notebook in
                Section(header: Text(notebook.title)) {
                    ForEach(notebook.pages) { page in
                        // Tag for selection by ID
                        NavigationLink(value: page.id) {
                            Text(page.title)
                        }
                    }
                    .onMove { indices, newOffset in
                        noteManager.movePage(in: notebook.id, fromOffsets: indices, toOffset: newOffset)
                    }
                    Button(action: onAddPage) {
                        Label("Add Page", systemImage: "plus")
                    }
                }
            }
        }
        .listStyle(.sidebar)
    }
}
