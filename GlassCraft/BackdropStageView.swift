import SwiftUI

enum GlassBackdropStyle: String, CaseIterable, Identifiable {
    case observatory = "星空观测厅"
    case magazine = "高对比杂志"
    case aurora = "流动极光"
    case grid = "光学网格"

    var id: String { rawValue }
}

/// 4 套高反差动态背景舞台（让折射弯曲、RGB 棱镜色散与边缘高光一览无余）
struct BackdropStageView: View {
    let style: GlassBackdropStyle
    var scrollOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            switch style {
            case .observatory:
                ZStack {
                    Image("observatory")
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height + 240)
                        .offset(y: scrollOffset * 0.35)
                        .clipped()
                    VStack(alignment: .leading, spacing: 10) {
                        Text("STARVISION")
                            .font(.system(size: 42, weight: .black, design: .serif))
                            .foregroundStyle(.white.opacity(0.92))
                        Text("LIQUID GLASS OPTICS · 120Hz")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.84))
                        Text("拖动上方玻璃组件或水滴经过文字，观察实时 Snell 折射与边缘彩虹色散。")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.82))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .offset(y: -40 + scrollOffset)
                }

            case .magazine:
                ZStack {
                    Color(red: 0.925, green: 0.890, blue: 0.843)
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.07, green: 0.18, blue: 0.54))
                                .frame(height: 150)
                                .overlay(
                                    Text("OCEAN")
                                        .font(.system(size: 32, weight: .black, design: .serif))
                                        .foregroundStyle(Color(red: 0.98, green: 0.95, blue: 0.90))
                                )
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color(red: 0.90, green: 0.22, blue: 0.49))
                                .frame(height: 150)
                                .overlay(
                                    Text("PRISM")
                                        .font(.system(size: 32, weight: .black, design: .serif))
                                        .foregroundStyle(.white)
                                )
                        }
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color(red: 0.50, green: 0.0, blue: 0.13))
                            .frame(height: 110)
                            .overlay(
                                Text("BURGUNDY · 液态光学折射检验")
                                    .font(.system(size: 22, weight: .bold, design: .serif))
                                    .foregroundStyle(Color(red: 0.98, green: 0.95, blue: 0.90))
                            )
                        VStack(alignment: .leading, spacing: 8) {
                            Text("THE PHYSICS OF LIQUID GLASS")
                                .font(.system(size: 22, weight: .black, design: .serif))
                                .foregroundStyle(Color(red: 0.07, green: 0.11, blue: 0.22))
                            ForEach(0..<6, id: \.self) { idx in
                                Text("0\(idx + 1) · Signed Distance Field · Snell Refraction · Chromatic Dispersion · Fresnel Rim")
                                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                                    .foregroundStyle(Color(red: 0.28, green: 0.33, blue: 0.44))
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 18)
                    .offset(y: scrollOffset)
                }

            case .aurora:
                TimelineView(.animation) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    Canvas { ctx, size in
                        ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.03, green: 0.04, blue: 0.09)))
                        let blobs: [(CGPoint, CGFloat, Color)] = [
                            (CGPoint(x: size.width * (0.3 + 0.25 * sin(t * 0.7)), y: size.height * (0.28 + 0.16 * cos(t * 0.5)) + scrollOffset * 0.5), 180, .blue),
                            (CGPoint(x: size.width * (0.72 + 0.22 * cos(t * 0.6)), y: size.height * (0.42 + 0.18 * sin(t * 0.8)) + scrollOffset * 0.5), 190, .pink),
                            (CGPoint(x: size.width * (0.48 + 0.28 * sin(t * 0.9)), y: size.height * (0.68 + 0.14 * cos(t * 0.6)) + scrollOffset * 0.5), 170, .cyan),
                            (CGPoint(x: size.width * (0.25 + 0.18 * cos(t * 0.8)), y: size.height * (0.76 + 0.12 * sin(t * 0.7)) + scrollOffset * 0.5), 150, .orange),
                        ]
                        ctx.blendMode = .screen
                        for (pt, rad, col) in blobs {
                            let grad = Gradient(colors: [col, col.opacity(0)])
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: pt.x - rad, y: pt.y - rad, width: rad * 2, height: rad * 2)),
                                with: .radialGradient(grad, center: pt, startRadius: 8, endRadius: rad)
                            )
                        }
                    }
                    .overlay(
                        VStack(spacing: 8) {
                            Text("LIQUID 120Hz")
                                .font(.system(size: 46, weight: .black, design: .rounded))
                                .foregroundStyle(.white.opacity(0.92))
                            Text("实时流动光球 · 光学折射检验场")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.80))
                        }
                        .offset(y: scrollOffset)
                    )
                }

            case .grid:
                Canvas { ctx, size in
                    let stripeColors: [Color] = [.red, .orange, .yellow, .green, .cyan, .blue, .purple, .pink]
                    let stripeW = size.width / CGFloat(stripeColors.count)
                    for i in 0..<stripeColors.count {
                        let rect = CGRect(x: CGFloat(i) * stripeW, y: 0, width: stripeW - 2, height: size.height)
                        ctx.fill(Path(rect), with: .color(stripeColors[i].opacity(0.85)))
                    }
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(.black.opacity(0.36)))

                    let step: CGFloat = 28
                    var gridPath = Path()
                    var x: CGFloat = 0
                    while x <= size.width {
                        gridPath.move(to: CGPoint(x: x, y: 0))
                        gridPath.addLine(to: CGPoint(x: x, y: size.height))
                        x += step
                    }
                    var y: CGFloat = scrollOffset.truncatingRemainder(dividingBy: step)
                    while y <= size.height {
                        gridPath.move(to: CGPoint(x: 0, y: y))
                        gridPath.addLine(to: CGPoint(x: size.width, y: y))
                        y += step
                    }
                    ctx.stroke(gridPath, with: .color(.white.opacity(0.82)), lineWidth: 1.4)
                }
            }
        }
        .ignoresSafeArea()
    }
}
