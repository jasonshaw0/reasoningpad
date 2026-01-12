import SwiftUI
import Foundation

struct FloatingCalculator: View {
    @Binding var isScientific: Bool
    @Binding var size: CGSize
    var onClose: () -> Void
    @Binding var position: CGPoint
    
    @State private var engine = CalculatorEngine()
    @State private var resizeStart: CGSize = .zero
    @State private var isMinimized = false
    @State private var expandedSize: CGSize = CGSize(width: 280, height: 380)
    
    var body: some View {
        Group {
            if isMinimized {
                minimizedView
            } else {
                expandedView
            }
        }
        .frame(width: isMinimized ? 60 : size.width, height: isMinimized ? 60 : size.height)
        .position(position)
        .onChange(of: isMinimized) { minimized in
            withAnimation(.spring()) {
                if minimized {
                    expandedSize = size
                } else {
                    size = expandedSize
                }
            }
        }
    }
    
    private var minimizedView: some View {
        Button(action: { withAnimation { isMinimized = false } }) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .shadow(radius: 4)
                    .overlay(
                        Circle().stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                    )
                
                Image(systemName: "function")
                    .font(.title2)
                    .foregroundColor(.primary)
            }
            .frame(width: 60, height: 60)
        }
        .buttonStyle(.plain)
        .gesture(
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    position = value.location
                }
        )
    }
    
    private var expandedView: some View {
        VStack(spacing: 8) {
            header
            display
            keyboard
        }
        .padding(8)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .shadow(radius: 12)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 0.5)
        )
        .overlay(resizeHandle, alignment: .bottomTrailing)
    }
    
    private var header: some View {
        HStack {
            DragHandle(position: $position)
            
            Text("Calculator")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.secondary)
            
            Spacer()
            
            // Scientific Toggle
            Button(action: { withAnimation { isScientific.toggle() } }) {
                Text(isScientific ? "Sci" : "Std")
                    .font(.system(size: 10, weight: .bold))
                    .padding(4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(4)
            }
            
            // Minimize
            Button(action: { withAnimation { isMinimized = true } }) {
                Image(systemName: "arrow.down.right.and.arrow.up.left")
                    .font(.system(size: 12))
                    .foregroundColor(.primary)
                    .padding(4)
                    .contentShape(Rectangle())
            }
            
            // Close
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(4)
                    .contentShape(Rectangle())
            }
        }
        .padding(.top, 4)
        .padding(.horizontal, 4)
    }
    
    private var display: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(engine.expressionPreview.isEmpty ? " " : engine.expressionPreview)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
            
            // Auto-scale font based on length
            ViewThatFits(in: .horizontal) {
                Text(engine.displayText)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                Text(engine.displayText)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text(engine.displayText)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
            }
            .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(8)
        .background(Color.secondary.opacity(0.08))
        .cornerRadius(8)
    }
    
    private var keyboard: some View {
        let cols = isScientific && size.width > 400 ? 8 : 4
        
        return VStack(spacing: 6) {
            if cols == 8 {
                // Side by Side
                HStack(alignment: .top, spacing: 8) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(standardKeys, id: \.self) { key in
                            CalculatorKeyButton(key: key, action: handle)
                        }
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(scientificKeys, id: \.self) { key in
                            CalculatorKeyButton(key: key, action: handle)
                        }
                    }
                }
            } else {
                // Stacked
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                    ForEach(standardKeys, id: \.self) { key in
                        CalculatorKeyButton(key: key, action: handle)
                    }
                }
                if isScientific {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                        ForEach(scientificKeys, id: \.self) { key in
                            CalculatorKeyButton(key: key, action: handle)
                        }
                    }
                }
            }
        }
    }
    
    private var resizeHandle: some View {
        Image(systemName: "arrow.up.left.and.arrow.down.right")
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.secondary)
            .padding(8)
            .background(.regularMaterial)
            .clipShape(Circle())
            .offset(x: 6, y: 6)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        if value.translation == .zero {
                            resizeStart = size
                        }
                        let newW = max(240, resizeStart.width + value.translation.width)
                        let newH = max(300, resizeStart.height + value.translation.height)
                        size = CGSize(width: newW, height: newH)
                    }
                    .onEnded { _ in
                        resizeStart = size
                    }
            )
    }
    
    // MARK: - Logic
    private func handle(_ key: CalculatorKey) {
        switch key {
        case .digit(let value): engine.inputDigit(value)
        case .decimal: engine.inputDecimal()
        case .operation(let op): engine.inputOperator(op)
        case .function(let fn): engine.inputFunction(fn)
        case .constant(let constant): engine.inputConstant(constant)
        case .parenthesis(let side): side == .left ? engine.openParen() : engine.closeParen()
        case .sign: engine.toggleSign()
        case .backspace: engine.backspace()
        case .clear: engine.clear()
        case .ans: engine.useAnswer()
        case .equals: _ = engine.evaluate()
        }
    }

    private var standardKeys: [CalculatorKey] {
        [
            .clear, .backspace, .sign, .operation(.divide),
            .digit("7"), .digit("8"), .digit("9"), .operation(.multiply),
            .digit("4"), .digit("5"), .digit("6"), .operation(.subtract),
            .digit("1"), .digit("2"), .digit("3"), .operation(.add),
            .parenthesis(.left), .digit("0"), .decimal, .equals
        ]
    }
    
    private var scientificKeys: [CalculatorKey] {
        [
            .function(.sine), .function(.cosine), .function(.tangent), .function(.sqrt),
            .function(.log10), .function(.ln), .operation(.power), .constant(.pi),
            .function(.exp), .ans, .parenthesis(.right), .constant(.e)
        ]
    }
}

// MARK: - Components & Models
struct CalculatorKeyButton: View {
    let key: CalculatorKey
    var action: (CalculatorKey) -> Void
    
    private var background: Color {
        switch key {
        case .operation, .equals: return Color.orange.opacity(0.9)
        case .function, .constant: return Color.blue.opacity(0.8)
        case .clear, .backspace: return Color.red.opacity(0.8)
        default: return Color.gray.opacity(0.2)
        }
    }
    
    private var foreground: Color {
        switch key {
        case .digit, .decimal: return .primary
        default: return .white
        }
    }
    
    private var label: String {
        switch key {
        case .digit(let v): return v
        case .decimal: return "."
        case .operation(let op): return op.symbol
        case .function(let fn): return fn.label
        case .constant(let c): return c.label
        case .parenthesis(let s): return s == .left ? "(" : ")"
        case .sign: return "+/-"
        case .backspace: return "⌫"
        case .clear: return "AC"
        case .ans: return "Ans"
        case .equals: return "="
        }
    }
    
    var body: some View {
        Button(action: { action(key) }) {
            Text(label)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(background)
                .foregroundColor(foreground)
                .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
}

enum CalculatorKey: Hashable {
    case digit(String), decimal, operation(CalculatorOperator), function(CalculatorFunction)
    case constant(CalculatorConstant), parenthesis(ParenthesisSide), sign, backspace, clear, ans, equals
}
enum ParenthesisSide: Hashable { case left, right }
enum CalculatorOperator: String, Hashable {
    case add = "+", subtract = "-", multiply = "*", divide = "/", power = "^"
    var precedence: Int {
        switch self {
        case .add, .subtract: return 1
        case .multiply, .divide: return 2
        case .power: return 3
        }
    }
    var isRightAssociative: Bool { self == .power }
    var symbol: String {
        switch self {
        case .multiply: return "×"
        case .divide: return "÷"
        case .subtract: return "−"
        case .add: return "+"
        default: return rawValue
        }
    }
}
enum CalculatorFunction: Hashable {
    case sine, cosine, tangent, log10, ln, sqrt, exp
    var label: String {
        switch self {
        case .sine: return "sin"
        case .cosine: return "cos"
        case .tangent: return "tan"
        case .log10: return "log"
        case .ln: return "ln"
        case .sqrt: return "√"
        case .exp: return "exp"
        }
    }
    func apply(_ value: Double) -> Double {
        switch self {
        case .sine: return Foundation.sin(value)
        case .cosine: return Foundation.cos(value)
        case .tangent: return Foundation.tan(value)
        case .log10: return Foundation.log10(value)
        case .ln: return Foundation.log(value)
        case .sqrt: return Foundation.sqrt(value)
        case .exp: return Foundation.exp(value)
        }
    }
}
enum CalculatorConstant: Hashable {
    case pi, e
    var value: Double {
        switch self {
        case .pi: return Double.pi
        case .e: return exp(1)
        }
    }
    var label: String {
        switch self {
        case .pi: return "π"
        case .e: return "e"
        }
    }
}

struct CalculatorEngine {
    enum Token {
        case number(Double), op(CalculatorOperator), function(CalculatorFunction), leftParen, rightParen
    }
    private(set) var tokens: [Token] = []
    private(set) var currentNumber: String = "0"
    private var enteringNumber = false
    private var openParens = 0
    private(set) var lastAnswer: Double?
    
    var displayText: String {
        if enteringNumber { return currentNumber }
        if let lastAnswer { return format(lastAnswer) }
        return currentNumber
    }
    var expressionPreview: String {
        tokens.map { token in
            switch token {
            case .number(let v): return format(v)
            case .op(let o): return o.symbol
            case .function(let f): return f.label
            case .leftParen: return "("
            case .rightParen: return ")"
            }
        }.joined(separator: " ") + (enteringNumber ? " " + currentNumber : "")
    }
    
    mutating func inputDigit(_ d: String) {
        if enteringNumber { currentNumber = currentNumber == "0" ? d : currentNumber + d }
        else { currentNumber = d; enteringNumber = true }
    }
    mutating func inputDecimal() {
        if !currentNumber.contains(".") {
            if !enteringNumber { currentNumber = "0"; enteringNumber = true }
            currentNumber.append(".")
        }
    }
    mutating func inputOperator(_ op: CalculatorOperator) { commit(); tokens.append(.op(op)) }
    mutating func inputFunction(_ fn: CalculatorFunction) { commit(); tokens.append(.function(fn)); tokens.append(.leftParen); openParens+=1 }
    mutating func inputConstant(_ c: CalculatorConstant) { commit(); tokens.append(.number(c.value)) }
    mutating func openParen() { tokens.append(.leftParen); openParens+=1; enteringNumber=false }
    mutating func closeParen() { commit(); if openParens>0 { tokens.append(.rightParen); openParens-=1 } }
    mutating func toggleSign() {
        if enteringNumber { currentNumber = (currentNumber.hasPrefix("-") ? String(currentNumber.dropFirst()) : "-" + currentNumber) }
        else if let last = lastAnswer { currentNumber = format(-last); enteringNumber = true }
        else { currentNumber = "-0"; enteringNumber = true }
    }
    mutating func backspace() {
        guard enteringNumber else { return }
        currentNumber = String(currentNumber.dropLast())
        if currentNumber.isEmpty || currentNumber == "-" { currentNumber = "0"; enteringNumber = false }
    }
    mutating func clear() { tokens.removeAll(); currentNumber="0"; enteringNumber=false; openParens=0 }
    mutating func useAnswer() { commit(); if let lastAnswer { tokens.append(.number(lastAnswer)) } }
    mutating func evaluate() -> Double? {
        commit(); while openParens > 0 { tokens.append(.rightParen); openParens-=1 }
        guard let res = ExpressionEvaluator.evaluate(tokens) else { return nil }
        lastAnswer = res; tokens.removeAll(); currentNumber = format(res); enteringNumber = false
        return res
    }
    private mutating func commit() {
        guard enteringNumber else { return }
        if let val = Double(currentNumber) { tokens.append(.number(val)) }
        enteringNumber = false
    }
    private func format(_ v: Double) -> String {
        v.truncatingRemainder(dividingBy: 1) == 0 ? String(format: "%.0f", v) : String(format: "%.6g", v)
    }
}

enum ExpressionEvaluator {
    static func evaluate(_ tokens: [CalculatorEngine.Token]) -> Double? {
        evaluateRPN(shuntingYard(tokens))
    }
    private static func shuntingYard(_ tokens: [CalculatorEngine.Token]) -> [CalculatorEngine.Token] {
        var out:[CalculatorEngine.Token]=[], stack:[CalculatorEngine.Token]=[]
        for t in tokens {
            switch t {
            case .number: out.append(t)
            case .function, .leftParen: stack.append(t)
            case .op(let o1):
                while let last=stack.last, case .op(let o2)=last, (o2.precedence>o1.precedence || (o2.precedence==o1.precedence && !o1.isRightAssociative)) { out.append(stack.removeLast()) }
                stack.append(t)
            case .rightParen:
                while let last=stack.last { if case .leftParen=last { _=stack.removeLast(); break }; out.append(stack.removeLast()) }
                if let last=stack.last, case .function=last { out.append(stack.removeLast()) }
            }
        }
        return out + stack.reversed()
    }
    private static func evaluateRPN(_ rpn: [CalculatorEngine.Token]) -> Double? {
        var s:[Double]=[]
        for t in rpn {
            switch t {
            case .number(let v): s.append(v)
            case .op(let o):
                if s.count<2 { return nil }
                let r=s.removeLast(), l=s.removeLast()
                switch o { case .add: s.append(l+r); case .subtract: s.append(l-r); case .multiply: s.append(l*r); case .divide: s.append(l/r); case .power: s.append(pow(l,r)) }
            case .function(let f): if let v=s.popLast() { s.append(f.apply(v)) }
            default: break
            }
        }
        return s.last
    }
}
