import SwiftUI
import WebKit

struct KanjiDetailView: View {
    let kanji: KanjiEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                
                strokeOrderSection
                
                readingsSection
                
                linksSection
            }
            .padding(24)
        }
        .background(Color(hex: "2C2C2E"))
    }
    
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 20) {
                Text(kanji.character)
                    .font(.system(size: 100, weight: .regular, design: .serif))
                    .foregroundStyle(.white)
                    .shadow(color: .red.opacity(0.3), radius: 20, x: 0, y: 8)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(kanji.jlptLevel)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.red.opacity(0.3))
                        .clipShape(Capsule())
                    
                    Text(kanji.meanings.joined(separator: ", "))
                        .font(.title3)
                        .foregroundStyle(.white)
                }
                
                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "3A3A3C"))
        )
    }
    
    var strokeOrderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "hand.draw.fill")
                    .foregroundStyle(.red)
                Text("Stroke Order")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            
            if let url = KanjiStrokeAssetLoader.assetURL(for: kanji.strokeAssetID) {
                KanjiSVGWebView(url: url)
                    .frame(height: 320)
                    .background(Color(hex: "3A3A3C"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                HStack {
                    Image(systemName: "scribble.variable")
                        .foregroundStyle(.gray)
                    Text("Stroke asset indisponível")
                        .foregroundStyle(.gray)
                }
                .frame(height: 200)
                .frame(maxWidth: .infinity)
                .background(Color(hex: "3A3A3C"))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    var readingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "textformat.abc")
                    .foregroundStyle(.blue)
                Text("Leituras")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Onyomi:")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                    Text(kanji.onyomi.isEmpty ? "—" : kanji.onyomi.joined(separator: ", "))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                }
                
                HStack {
                    Text("Kunyomi:")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                    Text(kanji.kunyomi.isEmpty ? "—" : kanji.kunyomi.joined(separator: ", "))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "3A3A3C"))
            )
        }
    }
    
    var linksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "link")
                    .foregroundStyle(.green)
                Text("Informações")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("ID:")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                    Text(kanji.id)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
                
                HStack {
                    Text("Assets:")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                    Text("\(kanji.strokeAssetID).svg")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
                
                HStack {
                    Text("Lições:")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                    Text("\(kanji.lessonIDs.count) lições")
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "3A3A3C"))
            )
        }
    }
}

private struct KanjiSVGWebView: NSViewRepresentable {
    let url: URL

    func makeNSView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.setValue(false, forKey: "drawsBackground")
        return view
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {
        nsView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }
}
