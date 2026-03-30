import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    
    @State private var currentPage = 0
    @State private var dontShowAgain = false
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "graduationcap.fill",
            color: .blue,
            title: "Bem-vindo ao Método IZANO",
            description: "Sua jornada de aprendizado de japonês começa aqui. Um método estruturado para dominar o idioma."
        ),
        OnboardingPage(
            icon: "book.closed.fill",
            color: .green,
            title: "150 Lições Estruturadas",
            description: "Das bases até a fluência, seguindo o mapa original do curso. Aprenda hiragana, katakana, kanji e gramática."
        ),
        OnboardingPage(
            icon: "rectangle.stack.fill",
            color: .purple,
            title: "Flashcards SRS",
            description: "Sistema de repetição espaçada para memorização eficiente. Revisões automáticas no momento ideal."
        ),
        OnboardingPage(
            icon: "brain.head.profile",
            color: .red,
            title: "Modo Foco com Pomodoro",
            description: "Técnica cientificamente comprovada para manter o foco. Ciclos de 25min de estudo + pausas estratégicas."
        ),
        OnboardingPage(
            icon: "chart.bar.xaxis",
            color: .orange,
            title: "Acompanhe Seu Progresso",
            description: "Streak diário, lições concluídas e métricas de vocabulário. Tudo para manter sua motivação."
        )
    ]
    
    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            
            TabView(selection: $currentPage) {
                ForEach(0..<pages.count, id: \.self) { index in
                    OnboardingPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.automatic)
            .frame(height: 420)
            
            HStack(spacing: 12) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(currentPage == index ? Color.primary : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.top, 24)
            
            Spacer()
            
            VStack(spacing: 16) {
                Toggle("Não mostrar novamente", isOn: $dontShowAgain)
                    .toggleStyle(.checkbox)
                    .padding(.bottom, 8)
                
                if currentPage < pages.count - 1 {
                    HStack(spacing: 16) {
                        Button("Pular") {
                            completeOnboarding()
                        }
                        .buttonStyle(.bordered)
                        .keyboardShortcut(.escape)
                        
                        Button("Próximo") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .keyboardShortcut(.space)
                    }
                } else {
                    Button("Começar a Estudar") {
                        completeOnboarding()
                    }
                    .buttonStyle(.borderedProminent)
                    .font(.headline)
                    .keyboardShortcut(.return)
                }
            }
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    private func completeOnboarding() {
        if dontShowAgain {
            UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        }
        hasSeenOnboarding = true
    }
}

struct OnboardingPage {
    let icon: String
    let color: Color
    let title: String
    let description: String
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 120, height: 120)
                
                Image(systemName: page.icon)
                    .font(.system(size: 48))
                    .foregroundStyle(page.color)
            }
            
            VStack(spacing: 12) {
                Text(page.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 400)
            }
            
            Spacer()
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    OnboardingView(hasSeenOnboarding: .constant(false))
}
