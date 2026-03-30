import SwiftUI
import SwiftData

struct SidebarView: View {
    @Environment(AppRouter.self) private var router
    @Binding var selection: SidebarItem
    @State private var hoveredItem: SidebarItem?
    
    private var dueCardsCount: Int {
        guard let cards = ProfileManager.shared.currentProfile?.srsCards else { return 0 }
        let now = Date()
        return cards.filter { $0.scheduledReview <= now }.count
    }
    
    private var currentProgress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
                .padding(.horizontal, 16)
            
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(SidebarItem.mainItems) { item in
                        SidebarItemRow(
                            item: item,
                            dueCardsCount: item == .flashcards ? dueCardsCount : 0,
                            isSelected: selection == item,
                            isHovered: hoveredItem == item
                        )
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selection = item
                            }
                        }
                        .onHover { hovering in
                            withAnimation(.easeInOut(duration: 0.15)) {
                                hoveredItem = hovering ? item : nil
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                
                Divider()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                
                VStack(spacing: 4) {
                    SidebarItemRow(
                        item: .settings,
                        dueCardsCount: 0,
                        isSelected: selection == .settings,
                        isHovered: hoveredItem == .settings
                    )
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection = .settings
                        }
                    }
                    .onHover { hovering in
                        withAnimation(.easeInOut(duration: 0.15)) {
                            hoveredItem = hovering ? .settings : nil
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            
            Divider()
            
            xpFooter
        }
        .background(Color(hex: "1C1C1E"))
    }
    
    func profileRow(profile: UserProfile) -> some View {
        Button {
            switchToProfileSelector()
        } label: {
            HStack(spacing: 8) {
                Text(profile.avatar)
                    .font(.system(size: 20))
                Text(profile.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "person.crop.circle.badgechevron.down")
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }
    
    private func switchToProfileSelector() {
        NotificationCenter.default.post(name: .showProfileSelector, object: nil)
    }
    
    var headerSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 36, height: 36)
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                }
                
                VStack(alignment: .leading, spacing: 1) {
                    Text("IZANO")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Método Japonês")
                        .font(.system(size: 10))
                        .foregroundStyle(.gray)
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            
            if let profile = ProfileManager.shared.currentProfile {
                profileRow(profile: profile)
            }
            
            if let progress = currentProgress {
                VStack(spacing: 4) {
                    HStack {
                        Text("Nível \(progress.level)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(progress.totalXP) XP")
                            .font(.system(size: 10))
                            .foregroundStyle(.gray)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 3)
                                .fill(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geometry.size.width * CGFloat(progress.xpInCurrentLevel) / 100, height: 6)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.bottom, 12)
    }
    
    var xpFooter: some View {
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
                .font(.system(size: 12))
                .foregroundStyle(.orange)
            Text("\(currentProgress?.currentStreak ?? 0) dias")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white)
            
            Spacer()
            
            Image(systemName: "trophy.fill")
                .font(.system(size: 12))
                .foregroundStyle(.yellow)
            Text("\(currentProgress?.longestStreak ?? 0)")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

struct SidebarItemRow: View {
    let item: SidebarItem
    let dueCardsCount: Int
    let isSelected: Bool
    let isHovered: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: item.icon)
                    .font(.system(size: 15, weight: .medium))
                    .frame(width: 22, height: 22)
                    .foregroundStyle(isSelected ? item.color : (isHovered ? .white : .gray))
                    .scaleEffect(isHovered ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 0.15), value: isHovered)
                
                if item == .flashcards && dueCardsCount > 0 {
                    Text("\(dueCardsCount)")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.red)
                        .clipShape(Capsule())
                        .offset(x: 6, y: -4)
                }
            }
            
            Text(item.rawValue)
                .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? .white : .gray)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? item.color.opacity(0.2) : (isHovered ? Color.white.opacity(0.05) : Color.clear))
        )
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

extension SidebarItem {
    static var mainItems: [SidebarItem] {
        [.start, .study, .lessons, .flashcards, .kanji, .progress, .focus]
    }
}
