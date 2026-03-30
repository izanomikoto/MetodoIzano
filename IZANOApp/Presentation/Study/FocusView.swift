import SwiftUI

struct FocusView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 40) {
                VStack(spacing: 8) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 48))
                        .foregroundStyle(.red)
                    
                    Text("Modo Foco")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Técnica Pomodoro para aprendizado de idiomas")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                PomodoroView()
                    .frame(width: 280)
                
                VStack(spacing: 24) {
                    Text("Por que usar o Pomodoro para japonês?")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    
                    VStack(alignment: .leading, spacing: 16) {
                        FocusReasonView(
                            icon: "clock.fill",
                            title: "Estudos curtos são mais eficazes",
                            description: "25 minutos é o tempo ideal para manter o foco sem cansar a mente. O cérebro retém melhor informações em sessões curtas."
                        )
                        
                        FocusReasonView(
                            icon: "repeat",
                            title: "Repetição espaçada",
                            description: "As pausas permitem que o cérebro consolide a memória. Voltar aos estudos com a mente fresca melhora a retenção."
                        )
                        
                        FocusReasonView(
                            icon: "flame.fill",
                            title: "Mantenha a motivação",
                            description: "Ver os ciclos completados dá senso de progresso. Isso é crucial no aprendizado de idiomas, que é uma maratona."
                        )
                        
                        FocusReasonView(
                            icon: "book.fill",
                            title: "Qualidade sobre quantidade",
                            description: "É melhor estudar 2 horas com pausas do que 3 horas seguidas. A produtividade real é maior com o Pomodoro."
                        )
                    }
                    .padding(.horizontal, 40)
                }
                
                VStack(spacing: 16) {
                    Text("Como funciona:")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        FocusTipView(number: 1, title: "Foco (25 min)", description: "Trabalhe em uma única tarefa sem interrupções")
                        FocusTipView(number: 2, title: "Pausa Curta (5 min)", description: "Descanse e alongue-se brevemente")
                        FocusTipView(number: 3, title: "Pausa Longa (15 min)", description: "Após 4 ciclos, faça uma pausa maior")
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 40)
                
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

struct FocusTipView: View {
    let number: Int
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.red.opacity(0.2))
                    .frame(width: 32, height: 32)
                
                Text("\(number)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.red)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                
                Text(description)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct FocusReasonView: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(.red)
                .frame(width: 28)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                
                Text(description)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(12)
        .background(Color.red.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    FocusView()
}
