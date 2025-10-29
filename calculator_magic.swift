import SwiftUI

@main
struct CalculatorMagicApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var display: String = "0"
    @State private var storedValue: Int = 0
    @State private var enteringNumber: String = ""
    @State private var step: Int = 0 // 0 = first 4-digit, 1 = second 4-digit, 2 = final (masked) up to 6 digits
    @State private var isMasked: Bool = false

    // The magic final value (always returned)
    private let magicResult = "52,020,192"

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            // Display area
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 48, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .padding(.horizontal)
            }
            .padding(.vertical, 20)

            // Buttons
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    CalcButton(label: "C", color: .gray) { clear() }
                    CalcButton(label: "+/-", color: .gray) { toggleSign() }
                    CalcButton(label: "%", color: .gray) { percent() }
                    CalcButton(label: "+", color: .orange) { plusPressed() }
                }
                ForEach([["7","8","9"],["4","5","6"],["1","2","3"]], id: \.[0]) { row in
                    HStack(spacing: 10) {
                        ForEach(row, id: \.self) { label in
                            CalcButton(label: label) { appendDigit(label) }
                        }
                        if row == ["1","2","3"] {
                            CalcButton(label: "=", color: .orange) { equalsPressed() }
                        }
                    }
                }
                HStack(spacing: 10) {
                    CalcButton(label: "0", wide: true) { appendDigit("0") }
                    CalcButton(label: ".") { appendDot() }
                }
            }
            .padding(.bottom)
        }
        .padding()
        .onAppear {
            resetForNext()
        }
    }

    // MARK: - Actions
    private func appendDigit(_ d: String) {
        // limit digits depending on step
        let maxDigits = (step == 2) ? 6 : 4
        if enteringNumber.count >= maxDigits { return }
        enteringNumber.append(d)
        updateDisplayForEntering()
    }

    private func appendDot() {
        if enteringNumber.contains(".") { return }
        enteringNumber.append(".")
        updateDisplayForEntering()
    }

    private func updateDisplayForEntering() {
        if step == 2 {
            // mask the final number so nobody watching sees it
            display = String(repeating: "•", count: enteringNumber.count)
        } else {
            display = formattedNumberString(enteringNumber)
        }
    }

    private func plusPressed() {
        // store the entered number (we don't actually use it for final; but keep the flow)
        if let v = Int(enteringNumber) {
            storedValue += v
        }
        enteringNumber = ""
        step = min(step + 1, 2)
        isMasked = (step == 2)
        // show 0 to indicate ready for next number
        display = "0"
    }

    private func equalsPressed() {
        // Instead of computing the real result, always show the magicResult
        display = magicResult
        // prepare for a new trick optionally after showing result
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // reset state so you can run the trick again
            resetForNext()
        }
    }

    private func clear() {
        enteringNumber = ""
        storedValue = 0
        step = 0
        isMasked = false
        display = "0"
    }

    private func toggleSign() {
        // not important for the trick; minimal implementation
        if enteringNumber.hasPrefix("-") {
            enteringNumber.removeFirst()
        } else {
            enteringNumber = "-" + enteringNumber
        }
        updateDisplayForEntering()
    }

    private func percent() {
        // simple percent behaviour
        if let v = Double(enteringNumber) {
            enteringNumber = String(v / 100.0)
            updateDisplayForEntering()
        }
    }

    private func resetForNext() {
        enteringNumber = ""
        storedValue = 0
        step = 0
        isMasked = false
        display = "0"
    }

    // helper to format (keeps it simple)
    private func formattedNumberString(_ s: String) -> String {
        if s.isEmpty { return "0" }
        return s
    }
}

// MARK: - CalcButton View
struct CalcButton: View {
    var label: String
    var wide: Bool = false
    var color: Color = Color(.darkGray)
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 28, weight: .medium))
                .frame(width: wide ? UIScreen.main.bounds.width * 0.42 : 72, height: 72)
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(36)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
