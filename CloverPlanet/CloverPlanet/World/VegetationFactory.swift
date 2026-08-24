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

    static func setMagnified(_ entity: Entity, fourLeaf: Bool, active: Bool) {
        if let glint = entity.findEntity(named: "glint") as? ModelEntity {
            var mat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(active ? 0.85 : 0))
            if active {
                mat.blending = .transparent(opacity: .init(scale: 0.85))
            } else {
                mat.blending = .transparent(opacity: .init(scale: 0))
            }
            glint.model?.materials = [mat]
        }
        if fourLeaf && active {
            for i in 0..<4 {
                if let leaf = entity.findEntity(named: "leaflet-\(i)") {
                    leaf.scale = SIMD3(1.5, 0.26, 1.12)
                }
            }
        } else if fourLeaf {
            for i in 0..<4 {
                if let leaf = entity.findEntity(named: "leaflet-\(i)") {
                    leaf.scale = SIMD3(1.35, 0.22, 1.0)
                }
            }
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
