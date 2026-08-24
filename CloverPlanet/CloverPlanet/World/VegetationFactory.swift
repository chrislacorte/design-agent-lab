import RealityKit
import UIKit

enum VegetationFactory {
    static func makeTree(hash: UInt64, haze: Float) -> (entity: Entity, radius: Float) {
        let root = Entity()
        let trunkRadius = WorldSeed.range(hash, min: 0.14, max: 0.22)
        let trunkHeight = WorldSeed.range(WorldSeed.hash(hash, chunkX: 1, chunkZ: 0, index: 2), min: 1.15, max: 1.85)

        var trunkMat = PhysicallyBasedMaterial()
        trunkMat.baseColor = .init(tint: fade(Palette.trunk, haze: haze))
        trunkMat.roughness = .init(float: 0.92)

        let trunk = ModelEntity(
            mesh: .generateCylinder(height: trunkHeight, radius: trunkRadius),
            materials: [trunkMat]
        )
        trunk.position = SIMD3(0, trunkHeight * 0.5, 0)
        root.addChild(trunk)

        let foliageCount = 2 + Int(hash % 3)
        let greens = [Palette.foliageA, Palette.foliageB, Palette.foliageC]
        for i in 0..<foliageCount {
            let fh = WorldSeed.hash(hash, chunkX: i, chunkZ: 4, index: i + 7)
            var mat = PhysicallyBasedMaterial()
            mat.baseColor = .init(tint: fade(greens[i % greens.count], haze: haze * 0.7))
            mat.roughness = .init(float: 0.78)
            let radius = WorldSeed.range(fh, min: 0.42, max: 0.78)
            let ball = ModelEntity(mesh: .generateSphere(radius: radius), materials: [mat])
            let ox = WorldSeed.signed(WorldSeed.hash(fh, chunkX: 2, chunkZ: 1, index: 1)) * 0.38
            let oz = WorldSeed.signed(WorldSeed.hash(fh, chunkX: 3, chunkZ: 2, index: 2)) * 0.38
            let oy = trunkHeight + WorldSeed.range(fh, min: -0.15, max: 0.35) + Float(i) * 0.12
            ball.position = SIMD3(ox, oy, oz)
            ball.scale = SIMD3(1.05, 0.82, 1.05)
            root.addChild(ball)
        }

        root.components.set(WindSwayComponent(
            phase: WorldSeed.unit(hash) * 6.28,
            amplitude: WorldSeed.range(hash, min: 0.025, max: 0.06),
            baseOrientation: simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        ))
        return (root, trunkRadius + 0.12)
    }

    static func makeClover(isFour: Bool, hash: UInt64) -> Entity {
        let root = Entity()
        let stemH: Float = 0.07
        var stemMat = UnlitMaterial(color: Palette.foliageA)
        let stem = ModelEntity(
            mesh: .generateCylinder(height: stemH, radius: 0.008),
            materials: [stemMat]
        )
        stem.position = SIMD3(0, stemH * 0.5, 0)
        root.addChild(stem)

        let leaflets = isFour ? 4 : 3
        let color: UIColor = isFour ? Palette.fourLeaf : Palette.clover
        var leafMat = UnlitMaterial(color: color)
        let angleStep = (Float.pi * 2) / Float(leaflets)
        let radius: Float = isFour ? 0.055 : 0.048

        for i in 0..<leaflets {
            let leaf = ModelEntity(mesh: .generateSphere(radius: radius), materials: [leafMat])
            leaf.scale = SIMD3(1.35, 0.22, 1.0)
            let angle = angleStep * Float(i) - Float.pi / 2
            let dist: Float = isFour ? 0.046 : 0.04
            leaf.position = SIMD3(cos(angle) * dist, stemH + 0.012, sin(angle) * dist)
            leaf.orientation = simd_quatf(angle: angle, axis: SIMD3(0, 1, 0))
            leaf.name = "leaflet-\(i)"
            root.addChild(leaf)
        }

        var ringMat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(0))
        ringMat.blending = .transparent(opacity: .init(scale: 0))
        let ring = ModelEntity(mesh: .generateSphere(radius: 0.09), materials: [ringMat])
        ring.scale = SIMD3(1.0, 0.08, 1.0)
        ring.position = SIMD3(0, 0.01, 0)
        ring.name = "select-ring"
        root.addChild(ring)

        if isFour {
            var rim = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(0.0))
            rim.blending = .transparent(opacity: .init(scale: 0))
            let glint = ModelEntity(mesh: .generateSphere(radius: 0.02), materials: [rim])
            glint.position = SIMD3(0, stemH + 0.04, 0)
            glint.name = "glint"
            root.addChild(glint)
        }

        root.components.set(WindSwayComponent(
            phase: WorldSeed.unit(hash) * 6.28,
            amplitude: 0.04,
            baseOrientation: simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        ))
        return root
    }

    static func setInspected(_ entity: Entity, fourLeaf: Bool, magnified: Bool, selected: Bool) {
        let leaflets = fourLeaf ? 4 : 3
        let leafScale: SIMD3<Float>
        if selected {
            leafScale = SIMD3(1.62, 0.28, 1.18)
        } else if magnified {
            leafScale = SIMD3(1.42, 0.24, 1.06)
        } else {
            leafScale = SIMD3(1.35, 0.22, 1.0)
        }
        for i in 0..<leaflets {
            if let leaf = entity.findEntity(named: "leaflet-\(i)") {
                leaf.scale = leafScale
            }
        }
        if let glint = entity.findEntity(named: "glint") as? ModelEntity {
            let glow: Float = selected ? 0.9 : (magnified && fourLeaf ? 0.55 : 0)
            var mat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(CGFloat(glow)))
            mat.blending = .transparent(opacity: .init(scale: glow))
            glint.model?.materials = [mat]
        }
        if let ring = entity.findEntity(named: "select-ring") as? ModelEntity {
            let alpha: Float = selected ? 0.55 : 0
            var mat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(CGFloat(alpha)))
            mat.blending = .transparent(opacity: .init(scale: alpha))
            ring.model?.materials = [mat]
        }
    }

    private static func fade(_ color: UIColor, haze: Float) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        var fr: CGFloat = 0, fg: CGFloat = 0, fb: CGFloat = 0, fa: CGFloat = 0
        Palette.fog.getRed(&fr, green: &fg, blue: &fb, alpha: &fa)
        let k = CGFloat(max(0, min(0.55, haze)))
        return UIColor(
            red: r + (fr - r) * k,
            green: g + (fg - g) * k,
            blue: b + (fb - b) * k,
            alpha: 1
        )
    }
}

struct WindSwayComponent: Component {
    var phase: Float
    var amplitude: Float
    var baseOrientation: simd_quatf
}
