import SwiftUI

struct SettingsModalView: View {
    @Binding var isPresented: Bool
    
    // Page Settings Bindings
    @Binding var currentTemplate: TemplateType
    @Binding var gridSize: CGFloat
    @Binding var gridOpacity: Double
    
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Settings")
                    .font(.system(size: 20, weight: .bold))
                Spacer()
                Button(action: { isPresented = false }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            
            // Tabs
            HStack {
                TabButton(title: "Page", isSelected: selectedTab == 0) { selectedTab = 0 }
                TabButton(title: "App", isSelected: selectedTab == 1) { selectedTab = 1 }
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            
            Divider()
            
            // Content
            ScrollView {
                VStack(spacing: 24) {
                    if selectedTab == 0 {
                        pageSettings
                    } else {
                        appSettings
                    }
                }
                .padding()
            }
        }
        .frame(width: 500, height: 600)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 20)
    }
    
    private var pageSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            SettingsSection(title: "Template") {
                Picker("Template", selection: $currentTemplate) {
                    ForEach(TemplateType.allCases, id: \.self) { type in
                        Text(typeLabel(type)).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            if currentTemplate != .blank {
                SettingsSection(title: "Grid / Line Adjustments") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Size/Spacing")
                            Spacer()
                            Text("\(Int(gridSize))")
                        }
                        Slider(value: $gridSize, in: 20...100, step: 5)
                        
                        HStack {
                            Text("Opacity")
                            Spacer()
                            Text("\(Int(gridOpacity * 100))%")
                        }
                        Slider(value: $gridOpacity, in: 0.05...1.0)
                    }
                }
            }
            
            SettingsSection(title: "Page Dimensions") {
                HStack {
                    Text("Size")
                    Spacer()
                    Text("iPad Pro 12.9\"")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Orientation")
                    Spacer()
                    Text("Portrait")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    private var appSettings: some View {
        VStack(alignment: .leading, spacing: 20) {
            SettingsSection(title: "Appearance") {
                Toggle("Dark Mode", isOn: .constant(false)) // Placeholder
            }
            
            SettingsSection(title: "Behavior") {
                Toggle("Auto-Save", isOn: .constant(true))
                Toggle("Pencil Only Drawing", isOn: .constant(true))
            }
            
            SettingsSection(title: "About") {
                Text("ReasoningPad v1.0")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private func typeLabel(_ type: TemplateType) -> String {
        switch type {
        case .blank: return "Blank"
        case .lined: return "Lined"
        case .grid: return "Grid"
        }
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .primary : .secondary)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(isSelected ? Color.white : Color.clear)
                .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            
            VStack(spacing: 0) {
                content()
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
        }
    }
}
