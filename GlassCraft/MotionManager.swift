import CoreMotion
import SwiftUI

/// 读取 iPhone 陀螺仪/重力矢量，驱动自研 Metal 液态玻璃边缘高光随手机倾斜实时流动
@Observable
final class MotionManager {
    var lightX: Float = -0.62
    var lightY: Float = -0.78

    private let manager = CMMotionManager()

    init() {
        start()
    }

    func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let g = motion?.gravity else { return }
            let targetX = Float(max(-1.0, min(1.0, g.x * 1.45 - 0.35)))
            let targetY = Float(max(-1.0, min(1.0, -g.y * 1.15 - 0.45)))
            self.lightX += (targetX - self.lightX) * 0.16
            self.lightY += (targetY - self.lightY) * 0.16
        }
    }

    deinit {
        manager.stopDeviceMotionUpdates()
    }
}
