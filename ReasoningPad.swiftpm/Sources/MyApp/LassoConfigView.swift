import SwiftUI

struct LassoConfigView: View {
    @Binding var currentType: LassoType
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Lasso Selection")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .textCase(.uppercase)
                .tracking(1)
                .foregroundColor(.secondary)
            
            Divider()
            
            VStack(spacing: 8) {
                ForEach(LassoType.allCases, id: \.self) { type in
                    Button(action: { currentType = type }) {
                        HStack {
                            Image(systemName: type.icon)
                            Text(type.rawValue)
                            Spacer()
                            if currentType == type {
                                Image(systemName: "checkmark")
                                    .font(.caption)
                            }
                        }
                        .foregroundColor(currentType == type ? .white : .primary)
                        .padding(10)
                        .background(currentType == type ? Color.blue : Color(UIColor.secondarySystemBackground))
                        .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .frame(width: 200)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .shadow(radius: 10)
    }
}
