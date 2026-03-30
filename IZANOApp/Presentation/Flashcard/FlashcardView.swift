import SwiftUI

struct FlashcardView: View {
    let card: SRSCard
    let showingBack: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28)
                .fill(
                    showingBack
                        ? LinearGradient(colors: [Color(hex: "2E4A3E"), Color(hex: "1E3A2E")], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [Color(hex: "3A2E2E"), Color(hex: "2E1E1E")], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .shadow(color: .black.opacity(0.3), radius: 25, y: 15)

            VStack(spacing: 20) {
                Text(showingBack ? "Verso" : "Frente")
                    .font(.headline)
                    .foregroundStyle(Color.white.opacity(0.5))

                Text(showingBack ? card.back : card.front)
                    .font(.system(size: showingBack ? 32 : 56, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                    .scaleEffect(x: showingBack ? -1 : 1, y: 1)

                if let reading = card.reading, !reading.isEmpty {
                    Text(reading)
                        .font(.title2)
                        .foregroundStyle(Color.white.opacity(0.6))
                        .scaleEffect(x: showingBack ? -1 : 1, y: 1)
                }

                Text(showingBack ? "Use as teclas 0–5 para registrar." : "Pressione ESPAÇO para revelar.")
                    .font(.callout)
                    .foregroundStyle(Color.white.opacity(0.4))
                    .scaleEffect(x: showingBack ? -1 : 1, y: 1)
            }
            .padding(40)
        }
        .frame(maxWidth: 700, minHeight: 400)
        .rotation3DEffect(.degrees(showingBack ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: showingBack)
    }
}
