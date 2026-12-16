import SwiftUI
import UIKit

struct FloatingMerit: Identifiable {
    let id = UUID()
    let xOffset: CGFloat
}

struct ContentView: View {
    @AppStorage("meritCount") private var meritCount = 0
    @State private var scale: CGFloat = 1
    @State private var floating: [FloatingMerit] = []
    @State private var autoKnock = false
    @State private var showResetConfirm = false
    private let autoTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.13, green: 0.10, blue: 0.08),
                                    Color(red: 0.23, green: 0.16, blue: 0.11)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("电子木鱼")
                    .font(.system(size: 34, weight: .bold, design: .serif))
                    .foregroundStyle(Color(red: 0.93, green: 0.85, blue: 0.68))
                    .padding(.top, 48)

                Text("功德 \(meritCount)")
                    .font(.system(size: 22, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.9))

                Spacer()

                ZStack {
                    WoodenFishView()
                        .scaleEffect(scale)
                    ForEach(floating) { item in
                        FloatingText()
                            .offset(x: item.xOffset, y: -150)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture { knock() }

                Spacer()

                HStack(spacing: 16) {
                    Toggle("自动敲", isOn: $autoKnock)
                        .tint(Color(red: 0.85, green: 0.62, blue: 0.30))
                        .foregroundStyle(.white)
                        .frame(width: 130)
                    Button("清零") { showResetConfirm = true }
                        .foregroundStyle(.white.opacity(0.8))
                }
                .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)
        }
        .onReceive(autoTimer) { _ in
            if autoKnock { knock() }
        }
        .confirmationDialog("功德清零?", isPresented: $showResetConfirm, titleVisibility: .visible) {
            Button("清零", role: .destructive) { meritCount = 0 }
            Button("算了", role: .cancel) {}
        }
    }

    private func knock() {
        meritCount += 1
        SoundManager.shared.knock()
        haptic.impactOccurred()
        withAnimation(.spring(response: 0.12, dampingFraction: 0.45)) { scale = 0.92 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) { scale = 1 }
        }
        let item = FloatingMerit(xOffset: CGFloat.random(in: -50...50))
        floating.append(item)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            floating.removeAll { $0.id == item.id }
        }
    }
}

/// 上飘的功德加一
struct FloatingText: View {
    @State private var risen = false
    var body: some View {
        Text("功德 +1")
            .font(.system(size: 20, weight: .bold))
            .foregroundStyle(Color(red: 0.98, green: 0.85, blue: 0.45))
            .opacity(risen ? 0 : 1)
            .offset(y: risen ? -70 : 0)
            .onAppear {
                withAnimation(.easeOut(duration: 1)) { risen = true }
            }
    }
}

/// 纯 SwiftUI 画的木鱼
struct WoodenFishView: View {
    var body: some View {
        ZStack {
            // 鱼身
            Ellipse()
                .fill(LinearGradient(colors: [Color(red: 0.72, green: 0.48, blue: 0.26),
                                              Color(red: 0.45, green: 0.28, blue: 0.14)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 260, height: 210)
                .shadow(color: .black.opacity(0.5), radius: 24, y: 14)
            // 鱼背高光
            Ellipse()
                .fill(Color.white.opacity(0.18))
                .frame(width: 170, height: 70)
                .offset(x: -25, y: -55)
                .blur(radius: 8)
            // 鱼鳞纹
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 14) {
                    ForEach(0..<4, id: \.self) { _ in
                        Circle()
                            .stroke(Color.black.opacity(0.18), lineWidth: 3)
                            .frame(width: 34, height: 34)
                    }
                }
                .offset(y: CGFloat(row * 38 - 10))
            }
            // 鱼口缝
            Capsule()
                .fill(Color.black.opacity(0.45))
                .frame(width: 150, height: 10)
                .offset(y: 62)
            // 鱼眼
            Circle()
                .fill(Color.black.opacity(0.55))
                .frame(width: 16, height: 16)
                .offset(x: -88, y: -38)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 5, height: 5)
                .offset(x: -91, y: -41)
        }
        .frame(width: 280, height: 240)
    }
}

#Preview {
    ContentView()
}
