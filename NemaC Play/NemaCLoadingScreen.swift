import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct NemaCLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        NemaCProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct NemaCBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct NemaCProgressBar: View {
    let value: Double
    @State private var scannerOffset: CGFloat = -1.0
    @State private var matrixOffset: CGFloat = 0.0
    @State private var glitchOffset: CGFloat = 0.0
    @State private var digitalBits: [DigitalBit] = []

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startScannerAnimation()
                    startMatrixAnimation()
                    startGlitchAnimation()
                    generateDigitalBits(width: geometry.size.width)
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
            scannerBeam(in: geometry)
            digitalOverlay(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0A0A0A"),
                        Color(hex: "#0D1421"),
                        Color(hex: "#1A1A2E"),
                        Color(hex: "#0A0A0A"),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                // Внутренняя граница с эффектом сканирования
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00FFD4").opacity(0.4),
                                Color(hex: "#FF0080").opacity(0.3),
                                Color(hex: "#00FFD4").opacity(0.4),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1
                    )
                    .offset(x: matrixOffset)
            )
            .overlay(
                // Внешняя граница
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(Color(hex: "#00D4FF").opacity(0.6), lineWidth: 0.5)
            )
            .shadow(color: Color.black.opacity(0.6), radius: 8, y: 4)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной прогресс с NemaC градиентом
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color(hex: "#00FFD4"), location: 0.0),
                            .init(color: Color(hex: "#00B4D8"), location: 0.3),
                            .init(color: Color(hex: "#0077B6"), location: 0.6),
                            .init(color: Color(hex: "#023E8A"), location: 0.8),
                            .init(color: Color(hex: "#FF0080"), location: 1.0),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .shadow(color: Color(hex: "#00FFD4").opacity(0.8), radius: 12, y: 0)
                .shadow(color: Color(hex: "#FF0080").opacity(0.4), radius: 20, y: 0)

            // Сканирующие линии
            ForEach(0..<3, id: \.self) { index in
                Rectangle()
                    .fill(Color(hex: "#FFFFFF").opacity(0.8))
                    .frame(width: 1, height: height * 0.8)
                    .offset(x: (width * 0.2 * Double(index + 1)) + glitchOffset)
                    .clipped()
                    .frame(width: width, height: height)
            }

            // Внутреннее голографическое свечение
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#FFFFFF").opacity(0.6),
                            Color(hex: "#00FFD4").opacity(0.3),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: height / 1.5
                    )
                )
                .frame(width: width, height: height * 0.7)
        }
        .clipped()
        .animation(.easeInOut(duration: 0.4), value: value)
    }

    private func scannerBeam(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной сканер-луч
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color(hex: "#00FFD4").opacity(0.9),
                            Color(hex: "#FFFFFF").opacity(1.0),
                            Color(hex: "#00FFD4").opacity(0.9),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 8, height: height + 4)
                .offset(x: scannerOffset * width)
                .clipped()
                .frame(width: width, height: height)

            // Дополнительные сканирующие лучи
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color(hex: "#FF0080").opacity(0.6),
                            Color.clear,
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 4, height: height + 2)
                .offset(x: (scannerOffset * width) - 12)
                .clipped()
                .frame(width: width, height: height)
        }
    }

    private func digitalOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width

        return ZStack {
            ForEach(digitalBits.indices, id: \.self) { index in
                if digitalBits[index].x <= width {
                    Text(digitalBits[index].character)
                        .font(.system(size: 6, weight: .medium, design: .monospaced))
                        .foregroundColor(Color(hex: "#00FFD4").opacity(digitalBits[index].opacity))
                        .position(x: digitalBits[index].x, y: digitalBits[index].y)
                        .shadow(color: Color(hex: "#00FFD4"), radius: 2)
                }
            }
        }
    }

    private func startScannerAnimation() {
        withAnimation(Animation.linear(duration: 1.8).repeatForever(autoreverses: false)) {
            scannerOffset = 1.2
        }
    }

    private func startMatrixAnimation() {
        withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: true)) {
            matrixOffset = 10.0
        }
    }

    private func startGlitchAnimation() {
        withAnimation(Animation.easeInOut(duration: 0.1).repeatForever(autoreverses: true)) {
            glitchOffset = CGFloat.random(in: -2...2)
        }
    }

    private func generateDigitalBits(width: CGFloat) {
        let characters = ["1", "0", "C", "N", "M", "A"]
        digitalBits = (0..<25).map { _ in
            DigitalBit(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: 1...9),
                character: characters.randomElement() ?? "1",
                opacity: Double.random(in: 0.2...0.8)
            )
        }
    }
}

private struct DigitalBit {
    let x: CGFloat
    let y: CGFloat
    let character: String
    let opacity: Double
}

// MARK: - Превью

#Preview("Vertical") {
    NemaCLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    NemaCLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
