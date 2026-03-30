import SwiftData
import SwiftUI

struct KanjiGridView: View {
    @Environment(AppRouter.self) private var router
    @Query(sort: \KanjiEntry.reviewRank) private var kanjiEntries: [KanjiEntry]
    @Query private var progressItems: [UserProgress]

    @State private var searchText = ""
    
    private var progress: UserProgress? { progressItems.first }

    private let columns = [
        GridItem(.adaptive(minimum: 74, maximum: 88), spacing: 12),
    ]

    var body: some View {
        HStack(spacing: 0) {
            leftPanel
                .frame(minWidth: 380)
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            if let selectedKanji {
                KanjiDetailView(kanji: selectedKanji)
                    .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "character.textbox")
                        .font(.system(size: 60))
                        .foregroundStyle(.gray)
                    Text("Selecione um kanji")
                        .font(.title3)
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: "2C2C2E"))
            }
        }
        .background(Color(hex: "2C2C2E"))
        .searchable(text: $searchText, prompt: "Filtrar por caractere ou nível")
        .onAppear {
            if router.selectedKanjiID == nil {
                router.selectedKanjiID = kanjiEntries.first?.id
            }
        }
    }
    
    var leftPanel: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(filteredKanji) { kanji in
                        Button {
                            router.selectedKanjiID = kanji.id
                        } label: {
                            VStack(spacing: 6) {
                                Text(kanji.character)
                                    .font(.system(size: 34, weight: .regular, design: .serif))
                                    .foregroundStyle(.white)
                                Text(kanji.jlptLevel)
                                    .font(.caption2)
                                    .foregroundStyle(.gray)
                            }
                            .frame(maxWidth: .infinity, minHeight: 72)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(router.selectedKanjiID == kanji.id 
                                          ? Color.red.opacity(0.2) 
                                          : Color(hex: "3A3A3C"))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(router.selectedKanjiID == kanji.id 
                                                    ? Color.red.opacity(0.5) 
                                                    : Color.white.opacity(0.05), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
        }
        .background(Color(hex: "1C1C1E"))
    }
    
    var headerSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    Image(systemName: "character.textbox")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .shadow(color: .red.opacity(0.4), radius: 10, x: 0, y: 4)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Kanji")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("\(kanjiEntries.count) caracteres")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
                
                Spacer()
                
                if let progress = progress {
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .foregroundStyle(.purple)
                            Text("\(progress.totalXP) XP")
                                .font(.caption)
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color(hex: "1C1C1E"))
    }

    private var filteredKanji: [KanjiEntry] {
        guard !searchText.isEmpty else { return Array(kanjiEntries.prefix(2000)) }
        return kanjiEntries.filter {
            $0.character.localizedCaseInsensitiveContains(searchText)
            || $0.jlptLevel.localizedCaseInsensitiveContains(searchText)
            || $0.meanings.joined(separator: " ").localizedCaseInsensitiveContains(searchText)
        }
    }

    private var selectedKanji: KanjiEntry? {
        if let selectedID = router.selectedKanjiID,
           let entry = kanjiEntries.first(where: { $0.id == selectedID }) {
            return entry
        }
        return kanjiEntries.first
    }
}
