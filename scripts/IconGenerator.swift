import SwiftUI
import AppKit

@MainActor
struct AppIcon: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FF6B35"), Color(hex: "F7931E")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            Circle()
                .fill(.white.opacity(0.15))
                .frame(width: 180, height: 180)
                .offset(x: 30, y: -30)
            
            Circle()
                .fill(.white.opacity(0.1))
                .frame(width: 100, height: 100)
                .offset(x: -40, y: 40)
            
            VStack(spacing: 2) {
                Text("学")
                    .font(.system(size: 65, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("IZANO")
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .foregroundColor(.white.opacity(0.9))
                    .tracking(2)
            }
        }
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

func generateIcon(size: Int, basePath: String) {
    MainActor.assumeIsolated {
        let view = AppIcon().frame(width: CGFloat(size), height: CGFloat(size))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1.0
        
        if let image = renderer.cgImage {
            let bitmapRep = NSBitmapImageRep(cgImage: image)
            if let pngData = bitmapRep.representation(using: .png, properties: [:]) {
                let url = URL(fileURLWithPath: "\(basePath)/icon_\(size).png")
                try? pngData.write(to: url)
                print("Created: icon_\(size).png")
            }
        }
    }
}

let basePath = CommandLine.arguments[1]

generateIcon(size: 16, basePath: basePath)
generateIcon(size: 32, basePath: basePath)
generateIcon(size: 64, basePath: basePath)
generateIcon(size: 128, basePath: basePath)
generateIcon(size: 256, basePath: basePath)
generateIcon(size: 512, basePath: basePath)
generateIcon(size: 1024, basePath: basePath)

print("Icon generation complete!")
