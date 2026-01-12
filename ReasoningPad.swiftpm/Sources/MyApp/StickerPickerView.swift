import SwiftUI

struct StickerPickerView: View {
    @Binding var isPresented: Bool
    var onSelectSticker: (String) -> Void
    
    let stickers = [
        "arrow.right", "arrow.left", "arrow.up", "arrow.down",
        "star", "heart", "circle", "square",
        "triangle", "hexagon", "bolt", "flame"
    ]
    
    var body: some View {
        VStack {
            Text("Stickers")
                .font(.headline)
                .padding(.top)
            
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 20) {
                    ForEach(stickers, id: \.self) { sticker in
                        Button(action: {
                            onSelectSticker(sticker)
                            isPresented = false
                        }) {
                            Image(systemName: sticker)
                                .font(.system(size: 30))
                                .frame(width: 60, height: 60)
                                .background(Color.white.opacity(0.5))
                                .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            
            Button("Close") {
                isPresented = false
            }
            .padding(.bottom)
        }
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .frame(width: 320, height: 400)
        .shadow(radius: 10)
    }
}

struct DraggableSticker: Identifiable, Equatable {
    let id: UUID
    let imageName: String
    var position: CGPoint
    var scale: CGFloat
    
    init(id: UUID = UUID(), imageName: String, position: CGPoint, scale: CGFloat = 1.0) {
        self.id = id
        self.imageName = imageName
        self.position = position
        self.scale = scale
    }
}

struct StickerView: View {
    @Binding var sticker: DraggableSticker
    @State private var dragOffset: CGSize = .zero
    @State private var liveScale: CGFloat = 1.0
    
    var body: some View {
        Image(systemName: sticker.imageName)
            .font(.system(size: 50))
            .scaleEffect(sticker.scale * liveScale)
            .position(
                x: sticker.position.x + dragOffset.width,
                y: sticker.position.y + dragOffset.height
            )
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragOffset = value.translation
                    }
                    .onEnded { value in
                        sticker.position.x += value.translation.width
                        sticker.position.y += value.translation.height
                        dragOffset = .zero
                    }
                    .simultaneously(with:
                        MagnificationGesture()
                            .onChanged { value in
                                liveScale = value
                            }
                            .onEnded { value in
                                sticker.scale *= value
                                liveScale = 1.0
                            }
                    )
            )
    }
}
