import SwiftUI
import PencilKit

enum TemplateType: String, Codable, Hashable, CaseIterable {
    case blank
    case lined
    case grid
}

struct PersistedSticker: Identifiable, Codable, Hashable {
    let id: UUID
    var imageName: String
    var posX: Double
    var posY: Double
    var scale: Double
}

struct PersistedGraph: Identifiable, Codable, Hashable {
    let id: UUID
    var xMin: Double
    var xMax: Double
    var yMin: Double
    var yMax: Double
    var tickIncrement: Double
    var posX: Double
    var posY: Double
    var width: Double
    var height: Double
}


struct NotePage: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var dateCreated: Date
    var template: TemplateType
    var stickers: [PersistedSticker]
    var graphs: [PersistedGraph]
    
    init(id: UUID, title: String, dateCreated: Date, template: TemplateType = .blank, stickers: [PersistedSticker] = [], graphs: [PersistedGraph] = []) {
        self.id = id
        self.title = title
        self.dateCreated = dateCreated
        self.template = template
        self.stickers = stickers
        self.graphs = graphs
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        dateCreated = try container.decode(Date.self, forKey: .dateCreated)
        template = try container.decodeIfPresent(TemplateType.self, forKey: .template) ?? .blank
        stickers = try container.decodeIfPresent([PersistedSticker].self, forKey: .stickers) ?? []
        graphs = try container.decodeIfPresent([PersistedGraph].self, forKey: .graphs) ?? []
    }
}

struct Notebook: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var pages: [NotePage]
}

class NoteManager: ObservableObject {
    @Published var notebooks: [Notebook] = []
    
    init() {
        loadNotebooks()
        if notebooks.isEmpty {
            // Create default notebook
            let defaultPage = NotePage(id: UUID(), title: "Page 1", dateCreated: Date())
            let defaultNotebook = Notebook(id: UUID(), title: "My Notes", pages: [defaultPage])
            notebooks.append(defaultNotebook)
            saveNotebooks()
        }
    }
    
    // MARK: - Persistence Paths
    
    private var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private var notebooksFile: URL {
        documentsDirectory.appendingPathComponent("notebooks.json")
    }
    
    private func drawingURL(for pageId: UUID) -> URL {
        documentsDirectory.appendingPathComponent("\(pageId.uuidString).data")
    }
    
    // MARK: - Notebook Management
    
    func saveNotebooks() {
        do {
            let data = try JSONEncoder().encode(notebooks)
            try data.write(to: notebooksFile)
        } catch {
            print("Error saving notebooks: \(error)")
        }
    }
    
    func loadNotebooks() {
        do {
            if FileManager.default.fileExists(atPath: notebooksFile.path) {
                let data = try Data(contentsOf: notebooksFile)
                notebooks = try JSONDecoder().decode([Notebook].self, from: data)
            }
        } catch {
            print("Error loading notebooks: \(error)")
        }
    }
    
    @discardableResult
    func addPage(to notebookId: UUID) -> NotePage? {
        guard let index = notebooks.firstIndex(where: { $0.id == notebookId }) else { return nil }
        let newPage = NotePage(id: UUID(), title: "Page \(notebooks[index].pages.count + 1)", dateCreated: Date())
        notebooks[index].pages.append(newPage)
        saveNotebooks()
        return newPage
    }
    
    func movePage(in notebookId: UUID, fromOffsets: IndexSet, toOffset: Int) {
        guard let index = notebooks.firstIndex(where: { $0.id == notebookId }) else { return }
        notebooks[index].pages.move(fromOffsets: fromOffsets, toOffset: toOffset)
        saveNotebooks()
    }
    
    func deletePage(_ page: NotePage, from notebookId: UUID) {
        if let index = notebooks.firstIndex(where: { $0.id == notebookId }) {
            notebooks[index].pages.removeAll(where: { $0.id == page.id })
            // Also delete the drawing file
            try? FileManager.default.removeItem(at: drawingURL(for: page.id))
            saveNotebooks()
        }
    }
    
    // MARK: - Drawing Persistence
    
    func saveDrawing(_ drawing: PKDrawing, for page: NotePage) {
        do {
            let data = drawing.dataRepresentation()
            try data.write(to: drawingURL(for: page.id))
        } catch {
            print("Error saving drawing: \(error)")
        }
    }
    
    func updateTemplate(for pageId: UUID, in notebookId: UUID, template: TemplateType) {
        guard let notebookIndex = notebooks.firstIndex(where: { $0.id == notebookId }),
              let pageIndex = notebooks[notebookIndex].pages.firstIndex(where: { $0.id == pageId }) else { return }
        notebooks[notebookIndex].pages[pageIndex].template = template
        saveNotebooks()
    }
    
    func saveStickers(_ stickers: [PersistedSticker], for pageId: UUID, in notebookId: UUID) {
        guard let notebookIndex = notebooks.firstIndex(where: { $0.id == notebookId }),
              let pageIndex = notebooks[notebookIndex].pages.firstIndex(where: { $0.id == pageId }) else { return }
        notebooks[notebookIndex].pages[pageIndex].stickers = stickers
        saveNotebooks()
    }
    
    func addGraph(_ graph: PersistedGraph, to pageId: UUID, in notebookId: UUID) {
        guard let notebookIndex = notebooks.firstIndex(where: { $0.id == notebookId }),
              let pageIndex = notebooks[notebookIndex].pages.firstIndex(where: { $0.id == pageId }) else { return }
        notebooks[notebookIndex].pages[pageIndex].graphs.append(graph)
        saveNotebooks()
    }
    
    func saveGraphs(_ graphs: [PersistedGraph], for pageId: UUID, in notebookId: UUID) {
        guard let notebookIndex = notebooks.firstIndex(where: { $0.id == notebookId }),
              let pageIndex = notebooks[notebookIndex].pages.firstIndex(where: { $0.id == pageId }) else { return }
        notebooks[notebookIndex].pages[pageIndex].graphs = graphs
        saveNotebooks()
    }
    
    func loadDrawing(for page: NotePage) -> PKDrawing {
        do {
            let url = drawingURL(for: page.id)
            if FileManager.default.fileExists(atPath: url.path) {
                let data = try Data(contentsOf: url)
                return try PKDrawing(data: data)
            }
        } catch {
            print("Error loading drawing: \(error)")
        }
        return PKDrawing()
    }
}
