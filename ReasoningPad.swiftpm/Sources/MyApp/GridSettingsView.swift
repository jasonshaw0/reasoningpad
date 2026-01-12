import SwiftUI

struct GridSettingsView: View {
    @Binding var isPresented: Bool
    @Binding var gridSize: CGFloat
    @Binding var gridOpacity: Double
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Grid Settings")
                .font(.headline)
            
            VStack(alignment: .leading) {
                Text("Size: \(Int(gridSize))")
                Slider(value: $gridSize, in: 20...100, step: 5)
            }
            
            VStack(alignment: .leading) {
                Text("Opacity: \(Int(gridOpacity * 100))%")
                Slider(value: $gridOpacity, in: 0...1.0)
            }
            
            Button("Close") {
                isPresented = false
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .frame(width: 300)
        .shadow(radius: 10)
    }
}

struct GridBackground: View {
    let gridSize: CGFloat
    let opacity: Double
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                
                // Vertical lines
                for x in stride(from: 0, to: width, by: gridSize) {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: height))
                }
                
                // Horizontal lines
                for y in stride(from: 0, to: height, by: gridSize) {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: width, y: y))
                }
            }
            .stroke(Color.gray.opacity(opacity), lineWidth: 1)
        }
        .ignoresSafeArea()
    }
}
