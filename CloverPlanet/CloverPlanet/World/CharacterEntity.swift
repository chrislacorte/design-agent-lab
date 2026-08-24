import QuartzCore
import RealityKit
import UIKit

final class Wanderer {
    let root = Entity()
    private let wobble = Entity()
    private var walkPhase: Float = 0

    init() {
        root.name = "wanderer"
        wobble.name = "wobble"
        root.addChild(wobble)

        var cloth = PhysicallyBasedMaterial()
        cloth.baseColor = .init(tint: Palette.cloth)
        cloth.roughness = .init(float: 0.86)

        var rust = PhysicallyBasedMaterial()
        rust.baseColor = .init(tint: Palette.scarf)
        rust.roughness = .init(float: 0.8)

        let body = ModelEntity(mesh: .generateSphere(radius: 0.28), materials: [cloth])
        body.scale = SIMD3(1.0, 1.12, 0.92)
        body.position = SIMD3(0, 0.30, 0)
        wobble.addChild(body)

        let head = ModelEntity(mesh: .generateSphere(radius: 0.15), materials: [cloth])
        head.position = SIMD3(0, 0.58, 0.02)
        wobble.addChild(head)

        let collar = ModelEntity(mesh: .generateBox(size: SIMD3(0.22, 0.055, 0.28)), materials: [rust])
        collar.position = SIMD3(0, 0.44, 0.02)
        wobble.addChild(collar)

        let tail = ModelEntity(mesh: .generateBox(size: SIMD3(0.08, 0.22, 0.05)), materials: [rust])
        tail.position = SIMD3(0.08, 0.32, -0.12)
        tail.orientation = simd_quatf(angle: 0.4, axis: SIMD3(1, 0, 0.2))
        wobble.addChild(tail)

        let hat = ModelEntity(mesh: .generateSphere(radius: 0.09), materials: [rust])
        hat.scale = SIMD3(1.15, 0.45, 1.15)
        hat.position = SIMD3(0, 0.70, 0.01)
        wobble.addChild(hat)

        var eyeMat = UnlitMaterial(color: UIColor(white: 0.18, alpha: 1))
        let left = ModelEntity(mesh: .generateSphere(radius: 0.025), materials: [eyeMat])
        left.position = SIMD3(-0.05, 0.60, 0.13)
        let right = ModelEntity(mesh: .generateSphere(radius: 0.025), materials: [eyeMat])
        right.position = SIMD3(0.05, 0.60, 0.13)
        wobble.addChild(left)
        wobble.addChild(right)

        var blob = UnlitMaterial(color: UIColor(red: 0.2, green: 0.28, blue: 0.16, alpha: 0.28))
        blob.blending = .transparent(opacity: .init(scale: 0.28))
        let shadow = ModelEntity(mesh: .generateSphere(radius: 0.22), materials: [blob])
        shadow.scale = SIMD3(1.1, 0.08, 1.1)
        shadow.position = SIMD3(0, 0.02, 0)
        root.addChild(shadow)
    }

    func update(dt: Float, speed: Float, facing: Float, lean: SIMD3<Float>) {
        root.orientation = simd_quatf(angle: facing, axis: SIMD3(0, 1, 0))
        if speed > 0.08 {
            walkPhase += dt * (7.5 + speed * 1.4)
            let bounce = abs(sin(walkPhase)) * 0.05
            wobble.position = SIMD3(0, bounce, 0)
            let leanAmt = min(0.18, speed * 0.08)
            let axis = SIMD3(-lean.z, 0, lean.x)
            let axisLen = length(axis)
            if axisLen > 0.001 {
                wobble.orientation = simd_quatf(angle: leanAmt, axis: axis / axisLen)
            }
        } else {
            walkPhase = 0
            let bob = sin(Float(CACurrentMediaTime()) * 2.1) * 0.018
            wobble.position = SIMD3(0, bob, 0)
            wobble.orientation = simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        }
    }
}
