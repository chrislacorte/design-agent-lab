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
        cloth.roughness = .init(float: 0.9)

        var rust = PhysicallyBasedMaterial()
        rust.baseColor = .init(tint: Palette.scarf)
        rust.roughness = .init(float: 0.82)

        var sack = PhysicallyBasedMaterial()
        sack.baseColor = .init(tint: Palette.trunk)
        sack.roughness = .init(float: 0.95)

        let body = ModelEntity(mesh: .generateSphere(radius: 0.3), materials: [cloth])
        body.scale = SIMD3(1.02, 1.18, 0.9)
        body.position = SIMD3(0, 0.32, 0)
        wobble.addChild(body)

        let head = ModelEntity(mesh: .generateSphere(radius: 0.155), materials: [cloth])
        head.position = SIMD3(0, 0.62, 0.03)
        wobble.addChild(head)

        let collar = ModelEntity(mesh: .generateSphere(radius: 0.12), materials: [rust])
        collar.scale = SIMD3(1.35, 0.38, 1.15)
        collar.position = SIMD3(0, 0.46, 0.04)
        wobble.addChild(collar)

        let tail = ModelEntity(mesh: .generateSphere(radius: 0.07), materials: [rust])
        tail.scale = SIMD3(0.55, 1.6, 0.45)
        tail.position = SIMD3(0.1, 0.34, -0.14)
        tail.orientation = simd_quatf(angle: 0.55, axis: SIMD3(1, 0.15, 0))
        wobble.addChild(tail)

        let hat = ModelEntity(mesh: .generateSphere(radius: 0.1), materials: [rust])
        hat.scale = SIMD3(1.2, 0.42, 1.2)
        hat.position = SIMD3(0, 0.74, 0.02)
        wobble.addChild(hat)

        let pack = ModelEntity(mesh: .generateSphere(radius: 0.1), materials: [sack])
        pack.scale = SIMD3(0.85, 1.05, 0.7)
        pack.position = SIMD3(0, 0.36, -0.2)
        wobble.addChild(pack)

        var eyeMat = UnlitMaterial(color: UIColor(white: 0.16, alpha: 1))
        let left = ModelEntity(mesh: .generateSphere(radius: 0.028), materials: [eyeMat])
        left.position = SIMD3(-0.052, 0.635, 0.14)
        let right = ModelEntity(mesh: .generateSphere(radius: 0.028), materials: [eyeMat])
        right.position = SIMD3(0.052, 0.635, 0.14)
        wobble.addChild(left)
        wobble.addChild(right)

        var blob = UnlitMaterial(color: UIColor(red: 0.18, green: 0.26, blue: 0.14, alpha: 0.3))
        blob.blending = .transparent(opacity: .init(scale: 0.3))
        let shadow = ModelEntity(mesh: .generateSphere(radius: 0.24), materials: [blob])
        shadow.scale = SIMD3(1.15, 0.07, 1.15)
        shadow.position = SIMD3(0, 0.02, 0)
        root.addChild(shadow)
    }

    func update(dt: Float, speed: Float, facing: Float, lean: SIMD3<Float>) {
        root.orientation = simd_quatf(angle: facing, axis: SIMD3(0, 1, 0))
        if speed > 0.08 {
            walkPhase += dt * (7.5 + speed * 1.4)
            let bounce = abs(sin(walkPhase)) * 0.055
            wobble.position = SIMD3(0, bounce, 0)
            let leanAmt = min(0.2, speed * 0.085)
            let axis = SIMD3(-lean.z, 0, lean.x)
            let axisLen = length(axis)
            if axisLen > 0.001 {
                wobble.orientation = simd_quatf(angle: leanAmt, axis: axis / axisLen)
            }
        } else {
            walkPhase = 0
            let bob = sin(Float(CACurrentMediaTime()) * 2.05) * 0.02
            wobble.position = SIMD3(0, bob, 0)
            wobble.orientation = simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        }
    }
}
