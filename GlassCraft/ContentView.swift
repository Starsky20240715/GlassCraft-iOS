import SwiftUI

struct ContentView: View {
    @State private var backdrop: GlassBackdropStyle = .observatory
    @State private var motion = MotionManager()

    var body: some View {
        TabView {
            NativeGalleryTab(backdrop: $backdrop)
                .tabItem {
                    Label("原生展厅", systemImage: "sparkles")
                }

            MetalSandboxTab(backdrop: $backdrop, motion: motion)
                .tabItem {
                    Label("自研 Metal", systemImage: "drop.halffull")
                }

            SideBySidePKTab(backdrop: $backdrop, motion: motion)
                .tabItem {
                    Label("同屏 PK", systemImage: "rectangle.split.3x1")
                }

            WidgetCraftTab(backdrop: $backdrop, motion: motion)
                .tabItem {
                    Label("组件工坊", systemImage: "slider.horizontal.3")
                }
        }
    }
}

// MARK: - 顶部共享背景切换胶囊
private struct BackdropPickerBar: View {
    @Binding var backdrop: GlassBackdropStyle

    var body: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(GlassBackdropStyle.allCases) { style in
                    Button {
                        withAnimation(.snappy(duration: 0.28)) {
                            backdrop = style
                        }
                    } label: {
                        Text(style.rawValue)
                            .font(.system(size: 12, weight: backdrop == style ? .bold : .medium))
                            .foregroundStyle(backdrop == style ? .primary : .secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                    .glassEffect(
                        backdrop == style ? .regular.tint(.blue.opacity(0.28)).interactive() : .clear.interactive(),
                        in: .capsule
                    )
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
        }
    }
}

// MARK: - Tab 1：苹果原生自由组件展厅（彻底打破 UITabBar 限制的 GlassEffectContainer + .glassEffect）
private struct NativeGalleryTab: View {
    @Binding var backdrop: GlassBackdropStyle

    @State private var petalExpanded = false
    @State private var slimHeight: CGFloat = 42
    @State private var selectedSlimIdx = 0
    @State private var isPlaying = true
    @State private var liked = false
    @Namespace private var petalNS
    @Namespace private var slimBarNS

    private let slimTabs: [(String, String)] = [
        ("首页", "house.fill"),
        ("动态", "circle.circle.fill"),
        ("发现", "safari.fill"),
        ("我的", "person.fill")
    ]

    var body: some View {
        ZStack {
            BackdropStageView(style: backdrop)

            VStack(spacing: 0) {
                BackdropPickerBar(backdrop: $backdrop)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 22) {
                        // 1. 自由调细度的原生液态胶囊底栏
                        VStack(spacing: 12) {
                            HStack {
                                Text("自由细度原生液态胶囊底栏")
                                    .font(.headline)
                                Spacer()
                                Text("\(Int(slimHeight)) pt")
                                    .font(.system(.subheadline, design: .monospaced).bold())
                            }
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.45), radius: 4, y: 1)

                            GlassEffectContainer(spacing: 14) {
                                HStack(spacing: 4) {
                                    ForEach(0..<slimTabs.count, id: \.self) { idx in
                                        let active = selectedSlimIdx == idx
                                        Button {
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                            withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) {
                                                selectedSlimIdx = idx
                                            }
                                        } label: {
                                            HStack(spacing: 5) {
                                                Image(systemName: slimTabs[idx].1)
                                                    .font(.system(size: max(12, slimHeight * 0.34), weight: .semibold))
                                                if active || slimHeight >= 46 {
                                                    Text(slimTabs[idx].0)
                                                        .font(.system(size: max(11, slimHeight * 0.28), weight: .bold))
                                                }
                                            }
                                            .frame(maxWidth: .infinity)
                                            .frame(height: max(30, slimHeight - 8))
                                            .background {
                                                if active {
                                                    Capsule()
                                                        .fill(.white.opacity(0.24))
                                                        .matchedGeometryEffect(id: "slimIndicator", in: slimBarNS)
                                                }
                                            }
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 6)
                                .frame(height: slimHeight)
                                .glassEffect(.regular.interactive(), in: .capsule)
                            }

                            HStack(spacing: 10) {
                                Text("极细 36pt").font(.caption2.bold()).foregroundStyle(.white.opacity(0.85))
                                Slider(value: $slimHeight, in: 36...64, step: 1)
                                    .tint(.white)
                                Text("标准 64pt").font(.caption2.bold()).foregroundStyle(.white.opacity(0.85))
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .glassEffect(.clear, in: .capsule)
                        }

                        // 2. 一键液态水滴裂变花瓣菜单（GlassEffectContainer 真实融合变形）
                        VStack(spacing: 12) {
                            Text("一键水滴裂变 / 融合（点中心球试试）")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.45), radius: 4, y: 1)

                            GlassEffectContainer(spacing: 28) {
                                HStack(spacing: petalExpanded ? 14 : -20) {
                                    if petalExpanded {
                                        ForEach(["camera.fill", "music.note", "heart.fill", "star.fill"], id: \.self) { icon in
                                            Button {
                                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                            } label: {
                                                Image(systemName: icon)
                                                    .font(.system(size: 18, weight: .semibold))
                                                    .frame(width: 48, height: 48)
                                            }
                                            .glassEffect(.regular.interactive(), in: .circle)
                                            .glassEffectID(icon, in: petalNS)
                                        }
                                    }

                                    Button {
                                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                                        withAnimation(.spring(response: 0.44, dampingFraction: 0.72)) {
                                            petalExpanded.toggle()
                                        }
                                    } label: {
                                        Image(systemName: petalExpanded ? "xmark" : "plus")
                                            .font(.system(size: 22, weight: .bold))
                                            .frame(width: 56, height: 56)
                                    }
                                    .glassEffect(.regular.tint(.pink.opacity(0.28)).interactive(), in: .circle)
                                    .glassEffectID("centerHub", in: petalNS)
                                }
                                .padding(.vertical, 8)
                            }
                        }

                        // 3. 悬浮迷你播放器（原生圆角矩形液态玻璃）
                        HStack(spacing: 14) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(colors: [.indigo, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 48, height: 48)
                                .overlay(
                                    Image(systemName: "waveform")
                                        .font(.title3.bold())
                                        .foregroundStyle(.white)
                                )
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Starlight Nocturne")
                                    .font(.subheadline.bold())
                                Text("StarVision Sound Lab · 无损母带")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            GlassEffectContainer(spacing: 10) {
                                HStack(spacing: 8) {
                                    Button {
                                        liked.toggle()
                                    } label: {
                                        Image(systemName: liked ? "heart.fill" : "heart")
                                            .foregroundStyle(liked ? .pink : .primary)
                                            .frame(width: 36, height: 36)
                                    }
                                    .glassEffect(.clear.interactive(), in: .circle)

                                    Button {
                                        isPlaying.toggle()
                                    } label: {
                                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                            .frame(width: 36, height: 36)
                                    }
                                    .glassEffect(.regular.interactive(), in: .circle)
                                }
                            }
                        }
                        .padding(14)
                        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 24))

                        // 4. 原生三种材质直出对照：Clear / Regular / Tinted
                        VStack(alignment: .leading, spacing: 10) {
                            Text("原生三种光学材质变体")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.45), radius: 4, y: 1)

                            GlassEffectContainer(spacing: 12) {
                                HStack(spacing: 10) {
                                    VStack(spacing: 4) {
                                        Image(systemName: "drop")
                                            .font(.title3)
                                        Text(".clear")
                                            .font(.caption.bold())
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .glassEffect(.clear.interactive(), in: .rect(cornerRadius: 20))

                                    VStack(spacing: 4) {
                                        Image(systemName: "sparkles")
                                            .font(.title3)
                                        Text(".regular")
                                            .font(.caption.bold())
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 20))

                                    VStack(spacing: 4) {
                                        Image(systemName: "paintpalette")
                                            .font(.title3)
                                        Text(".tint")
                                            .font(.caption.bold())
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .glassEffect(.regular.tint(.cyan.opacity(0.32)).interactive(), in: .rect(cornerRadius: 20))
                                }
                            }

                            HStack(spacing: 12) {
                                Button("原生 .glass 按钮") {}
                                    .buttonStyle(.glass)
                                Button("强调 .glassProminent") {}
                                    .buttonStyle(.glassProminent)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 100)
                }
            }
        }
    }
}

// MARK: - Tab 2：纯自研 Metal GPU 着色器实验室（0 行苹果玻璃 API，双球拖拽拉丝融合 + 陀螺仪光影）
private struct MetalSandboxTab: View {
    @Binding var backdrop: GlassBackdropStyle
    let motion: MotionManager

    @State private var drop1 = CGPoint(x: 135, y: 310)
    @State private var drop2 = CGPoint(x: 255, y: 318)
    @State private var pillCenter = CGPoint(x: 195, y: 465)

    @State private var refract: Float = 1.12
    @State private var chroma: Float = 1.25
    @State private var blendK: Float = 34.0
    @State private var frost: Float = 0.24
    @State private var pillH: CGFloat = 44
    @State private var showControls = true

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                // 底层画布直接挂载我们的纯自研 Metal 实时片元着色器（120Hz 零桥接，与拖动手势严格同坐标系）
                BackdropStageView(style: backdrop)
                    .layerEffect(
                        ShaderLibrary.liquidGlassSandbox(
                            .float4(Float(drop1.x), Float(drop1.y), 54, 0),
                            .float4(Float(drop2.x), Float(drop2.y), 44, 0),
                            .float4(Float(pillCenter.x), Float(pillCenter.y), Float(min(150, w * 0.36)), Float(pillH * 0.5)),
                            .float4(refract, chroma, blendK, frost),
                            .float2(motion.lightX, motion.lightY)
                        ),
                        maxSampleOffset: CGSize(width: 48, height: 48)
                    )

                // 透明拖拽热区 + 表面标签（与 Metal 坐标系 1:1 像素对齐）
                VStack(spacing: 2) {
                    Text("拖我融合")
                        .font(.system(size: 13, weight: .bold))
                    Text("Metal 水滴 A")
                        .font(.system(size: 10, weight: .medium))
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.5), radius: 3)
                .frame(width: 112, height: 112)
                .contentShape(Circle())
                .position(drop1)
                .gesture(
                    DragGesture(coordinateSpace: .named("metalStage")).onChanged { val in
                        drop1 = val.location
                    }
                )

                Text("水滴 B")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.5), radius: 3)
                    .frame(width: 96, height: 96)
                    .contentShape(Circle())
                    .position(drop2)
                    .gesture(
                        DragGesture(coordinateSpace: .named("metalStage")).onChanged { val in
                            drop2 = val.location
                        }
                    )

                HStack(spacing: 16) {
                    Image(systemName: "house.fill")
                    Image(systemName: "sparkles")
                    Text("自研超细胶囊 \(Int(pillH))pt")
                        .font(.system(size: 12, weight: .bold))
                    Image(systemName: "person.fill")
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.45), radius: 3)
                .frame(width: min(300, w * 0.72), height: pillH)
                .contentShape(Capsule())
                .position(pillCenter)
                .gesture(
                    DragGesture(coordinateSpace: .named("metalStage")).onChanged { val in
                        pillCenter = val.location
                    }
                )

                // 顶栏背景切换 + 折叠调参面板
                VStack {
                    BackdropPickerBar(backdrop: $backdrop)
                        .padding(.top, max(geo.safeAreaInsets.top, 56))

                    HStack {
                        Text("0 行苹果 API · 晃动手机看陀螺仪高光")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.38), in: Capsule())
                        Spacer()
                        Button {
                            withAnimation(.snappy) { showControls.toggle() }
                        } label: {
                            Image(systemName: showControls ? "chevron.down.circle.fill" : "slider.horizontal.3")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .padding(8)
                                .background(.black.opacity(0.42), in: Circle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                    Spacer()

                    if showControls {
                        VStack(spacing: 8) {
                            sliderRow("折射强度", value: $refract, range: 0.2...2.2, fmt: "%.2f")
                            sliderRow("RGB 色散", value: $chroma, range: 0.0...2.4, fmt: "%.2f")
                            sliderRow("融合粘性", value: $blendK, range: 4...60, fmt: "%.0f")
                            sliderRow("微磨砂雾", value: $frost, range: 0.0...0.9, fmt: "%.2f")
                            HStack {
                                Text("胶囊细度")
                                    .font(.caption.bold())
                                    .frame(width: 64, alignment: .leading)
                                Slider(value: $pillH, in: 34...64)
                                    .tint(.cyan)
                                Text("\(Int(pillH))pt")
                                    .font(.system(.caption, design: .monospaced))
                                    .frame(width: 40, alignment: .trailing)
                            }
                        }
                        .foregroundStyle(.white)
                        .padding(14)
                        .background(.black.opacity(0.56), in: RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 92)
                    }
                }
            }
            .coordinateSpace(name: "metalStage")
            .onAppear {
                drop1 = CGPoint(x: w * 0.35, y: 290)
                drop2 = CGPoint(x: w * 0.65, y: 300)
                pillCenter = CGPoint(x: w * 0.5, y: 425)
            }
        }
        .ignoresSafeArea()
    }

    private func sliderRow(_ title: String, value: Binding<Float>, range: ClosedRange<Float>, fmt: String) -> some View {
        HStack {
            Text(title)
                .font(.caption.bold())
                .frame(width: 64, alignment: .leading)
            Slider(value: value, in: range)
                .tint(.cyan)
            Text(String(format: fmt, value.wrappedValue))
                .font(.system(.caption, design: .monospaced))
                .frame(width: 40, alignment: .trailing)
        }
    }
}

// MARK: - Tab 3：终极同屏 PK（同一滑动背景上并排对比 苹果原生 vs 自研 Metal vs 传统毛玻璃）
private struct SideBySidePKTab: View {
    @Binding var backdrop: GlassBackdropStyle
    let motion: MotionManager

    @State private var bgDragOffset: CGFloat = 0
    @State private var lastDragOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let cardW = min(320.0, w - 40.0)
            let cardH: CGFloat = 76
            let metalCenterY = geo.size.height * 0.50

            ZStack {
                // 背景 + 第二块（中间）自研 Metal 玻璃直接通过 layerEffect 实时着色
                BackdropStageView(style: backdrop, scrollOffset: bgDragOffset)
                    .layerEffect(
                        ShaderLibrary.liquidGlassSingle(
                            .float4(Float(w * 0.5), Float(metalCenterY), Float(cardW * 0.5), Float(cardH * 0.5)),
                            .float4(1.15, 1.20, Float(cardH * 0.5), 0.24),
                            .float2(motion.lightX, motion.lightY)
                        ),
                        maxSampleOffset: CGSize(width: 48, height: 48)
                    )
                    .gesture(
                        DragGesture()
                            .onChanged { val in
                                bgDragOffset = lastDragOffset + val.translation.height
                            }
                            .onEnded { _ in
                                lastDragOffset = bgDragOffset
                            }
                    )

                VStack {
                    BackdropPickerBar(backdrop: $backdrop)
                        .padding(.top, max(geo.safeAreaInsets.top, 56))

                    Text("上下滑动背景画布，逐像素对比三种玻璃边缘折射")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.42), in: Capsule())
                        .padding(.top, 6)

                    Spacer()
                }

                // 1. 顶部：苹果原生 iOS 26/27 UIGlassEffect
                pkLabelContent(
                    badge: "方案 1 · 苹果原生",
                    title: ".glassEffect(.regular.interactive())",
                    subtitle: "系统 WindowServer 零拷贝折射 + 原生色散"
                )
                .frame(width: cardW, height: cardH)
                .glassEffect(.regular.interactive(), in: .capsule)
                .position(x: w * 0.5, y: metalCenterY - 108)

                // 2. 中间：自研 Metal GPU 着色器（视觉由下方 layerEffect 渲染，此处只叠文字）
                pkLabelContent(
                    badge: "方案 2 · 纯自研 Metal",
                    title: "手写 SDF 折射 + RGB 棱镜色散",
                    subtitle: "0 行苹果玻璃 API · 尺寸形态 100% 自由"
                )
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.45), radius: 3)
                .frame(width: cardW, height: cardH)
                .allowsHitTesting(false)
                .position(x: w * 0.5, y: metalCenterY)

                // 3. 底部：传统高斯毛玻璃（对照组）
                pkLabelContent(
                    badge: "对照组 · 传统毛玻璃",
                    title: ".ultraThinMaterial（旧版模糊）",
                    subtitle: "仅有模糊雾化，无边缘透镜折射与彩虹色散"
                )
                .frame(width: cardW, height: cardH)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.white.opacity(0.35), lineWidth: 0.8))
                .position(x: w * 0.5, y: metalCenterY + 108)
            }
        }
        .ignoresSafeArea()
    }

    private func pkLabelContent(badge: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 3) {
            Text(badge)
                .font(.system(size: 11, weight: .black))
                .opacity(0.85)
            Text(title)
                .font(.system(size: 14, weight: .bold))
            Text(subtitle)
                .font(.system(size: 11, weight: .medium))
                .opacity(0.80)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Tab 4：花样炫技组件工坊（液态放大镜滑块 + 旋钮 + 展开动态药丸 + 自由巡航放大水滴）
private struct WidgetCraftTab: View {
    @Binding var backdrop: GlassBackdropStyle
    let motion: MotionManager

    @State private var magProgress: CGFloat = 0.55
    @State private var magActive = false
    @State private var dialAngle: Double = 42
    @State private var islandExpanded = false
    @State private var jellyToggle = true
    @State private var magnifierPos = CGPoint(x: 290, y: 210)
    @State private var showMagnifier = true
    @Namespace private var islandNS

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack {
                // 底层画布 + 巡航放大球 Metal 着色器（同坐标系 1:1 对齐）
                BackdropStageView(style: backdrop)
                    .layerEffect(
                        ShaderLibrary.liquidGlassSingle(
                            .float4(
                                Float(magnifierPos.x),
                                Float(magnifierPos.y),
                                showMagnifier ? 58 : 0,
                                showMagnifier ? 58 : 0
                            ),
                            .float4(1.45, 1.55, 58, 0.06),
                            .float2(motion.lightX, motion.lightY)
                        ),
                        maxSampleOffset: CGSize(width: 48, height: 48)
                    )

                VStack(spacing: 0) {
                    BackdropPickerBar(backdrop: $backdrop)
                        .padding(.top, max(geo.safeAreaInsets.top, 56))

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 22) {
                            // 1. 液态展开通知药丸
                            GlassEffectContainer(spacing: 16) {
                                Button {
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) {
                                        islandExpanded.toggle()
                                    }
                                } label: {
                                    if islandExpanded {
                                        VStack(alignment: .leading, spacing: 10) {
                                            HStack {
                                                Image(systemName: "sparkles")
                                                    .foregroundStyle(.cyan)
                                                Text("StarVision 液态胶囊通知")
                                                    .font(.subheadline.bold())
                                                Spacer()
                                                Text("收起").font(.caption).foregroundStyle(.secondary)
                                            }
                                            Text("点击即可在紧凑药丸与完整卡片之间丝滑液态变形，背后光线实时跟随折射。")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                                .multilineTextAlignment(.leading)
                                        }
                                        .padding(16)
                                        .frame(maxWidth: .infinity)
                                    } else {
                                        HStack(spacing: 8) {
                                            Image(systemName: "bell.badge.fill")
                                                .foregroundStyle(.pink)
                                            Text("点我展开液态通知药丸")
                                                .font(.subheadline.bold())
                                        }
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 10)
                                    }
                                }
                                .buttonStyle(.plain)
                                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: islandExpanded ? 24 : 999))
                                .glassEffectID("islandPill", in: islandNS)
                            }

                            // 2. 液态放大镜滑块（按住时圆钮膨大为透明水滴透镜）
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("液态放大镜滑块（按住拖动看膨大）")
                                        .font(.subheadline.bold())
                                    Spacer()
                                    Text("\(Int(magProgress * 100))%")
                                        .font(.system(.subheadline, design: .monospaced).bold())
                                }
                                .foregroundStyle(.white)
                                .shadow(color: .black.opacity(0.45), radius: 3)

                                GeometryReader { sg in
                                    let trackW = sg.size.width
                                    let x = max(24, min(trackW - 24, magProgress * trackW))
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(.white.opacity(0.28))
                                            .frame(height: 10)
                                        Capsule()
                                            .fill(.cyan)
                                            .frame(width: x, height: 10)

                                        Text("\(Int(magProgress * 100))")
                                            .font(.system(size: magActive ? 16 : 12, weight: .black, design: .monospaced))
                                            .frame(width: magActive ? 64 : 44, height: magActive ? 46 : 32)
                                            .glassEffect(.clear.interactive(), in: .capsule)
                                            .position(x: x, y: 26)
                                            .animation(.spring(response: 0.25, dampingFraction: 0.65), value: magActive)
                                    }
                                    .contentShape(Rectangle())
                                    .gesture(
                                        DragGesture(minimumDistance: 0)
                                            .onChanged { val in
                                                magActive = true
                                                magProgress = max(0, min(1, val.location.x / trackW))
                                            }
                                            .onEnded { _ in
                                                magActive = false
                                            }
                                    )
                                }
                                .frame(height: 52)
                            }

                            // 3. 液态旋转旋钮 + 果冻开关
                            HStack(spacing: 14) {
                                // 旋转玻璃旋钮
                                VStack(spacing: 8) {
                                    Text("液态旋钮")
                                        .font(.caption.bold())
                                    ZStack {
                                        Circle()
                                            .stroke(.white.opacity(0.25), lineWidth: 6)
                                            .frame(width: 96, height: 96)
                                        Circle()
                                            .trim(from: 0, to: CGFloat(dialAngle / 360.0))
                                            .stroke(.pink, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                            .rotationEffect(.degrees(-90))
                                            .frame(width: 96, height: 96)
                                        VStack(spacing: 2) {
                                            Image(systemName: "dial.medium.fill")
                                                .font(.title3)
                                            Text("\(Int(dialAngle))°")
                                                .font(.system(.caption, design: .monospaced).bold())
                                        }
                                        .frame(width: 74, height: 74)
                                        .glassEffect(.clear.interactive(), in: .circle)
                                    }
                                    .gesture(
                                        DragGesture()
                                            .onChanged { val in
                                                let dx = val.location.x - 48
                                                let dy = val.location.y - 48
                                                var deg = atan2(dy, dx) * 180 / .pi + 90
                                                if deg < 0 { deg += 360 }
                                                dialAngle = deg
                                            }
                                    )
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .glassEffect(.regular, in: .rect(cornerRadius: 24))

                                // 果冻开关 + 水晶放大球开关
                                VStack(spacing: 14) {
                                    Text("液态果冻开关")
                                        .font(.caption.bold())

                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(.spring(response: 0.34, dampingFraction: 0.62)) {
                                            jellyToggle.toggle()
                                        }
                                    } label: {
                                        ZStack(alignment: jellyToggle ? .trailing : .leading) {
                                            Capsule()
                                                .fill(jellyToggle ? Color.green.opacity(0.45) : Color.white.opacity(0.18))
                                                .frame(width: 78, height: 38)
                                            Circle()
                                                .fill(.clear)
                                                .frame(width: 34, height: 34)
                                                .glassEffect(.clear.interactive(), in: .circle)
                                                .padding(2)
                                        }
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation(.snappy) { showMagnifier.toggle() }
                                    } label: {
                                        Text(showMagnifier ? "隐藏巡航放大球" : "开启巡航放大球")
                                            .font(.caption2.bold())
                                    }
                                    .buttonStyle(.glass)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .glassEffect(.regular, in: .rect(cornerRadius: 24))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 14)
                        .padding(.bottom, 100)
                    }
                }

                // 4. 自由巡航全屏水晶放大水滴（纯自研 Metal 高折射球）
                if showMagnifier {
                    VStack(spacing: 2) {
                        Image(systemName: "magnifyingglass")
                            .font(.caption.bold())
                        Text("拖我放大")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.5), radius: 3)
                    .frame(width: 116, height: 116)
                    .contentShape(Circle())
                    .position(magnifierPos)
                    .gesture(
                        DragGesture(coordinateSpace: .named("widgetStage")).onChanged { val in
                            magnifierPos = val.location
                        }
                    )
                }
            }
            .coordinateSpace(name: "widgetStage")
            .onAppear {
                magnifierPos = CGPoint(x: w - 76, y: 220)
            }
        }
        .ignoresSafeArea()
    }
}
