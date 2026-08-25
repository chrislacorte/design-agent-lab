import RealityKit
import UIKit

enum VegetationFactory {
    static func makeTree(hash: UInt64, haze: Float) -> (entity: Entity, radius: Float) {
        let root = Entity()
        let trunkRadius = WorldSeed.range(hash, min: 0.15, max: 0.24)
        let trunkHeight = WorldSeed.range(WorldSeed.hash(hash, chunkX: 1, chunkZ: 0, index: 2), min: 1.25, max: 2.05)

        var trunkMat = PhysicallyBasedMaterial()
        trunkMat.baseColor = .init(tint: fade(Palette.trunk, haze: haze))
        trunkMat.roughness = .init(float: 0.94)

        let base = ModelEntity(
            mesh: .generateCylinder(height: trunkHeight * 0.55, radius: trunkRadius),
            materials: [trunkMat]
        )
        base.position = SIMD3(0, trunkHeight * 0.28, 0)
        root.addChild(base)

        let top = ModelEntity(
            mesh: .generateCylinder(height: trunkHeight * 0.55, radius: trunkRadius * 0.72),
            materials: [trunkMat]
        )
        top.position = SIMD3(0, trunkHeight * 0.68, 0)
        root.addChild(top)

        let foliageCount = 3 + Int(hash % 3)
        let greens = [Palette.foliageA, Palette.foliageB, Palette.foliageC]
        for i in 0..<foliageCount {
            let fh = WorldSeed.hash(hash, chunkX: i, chunkZ: 4, index: i + 7)
            var mat = PhysicallyBasedMaterial()
            mat.baseColor = .init(tint: fade(greens[i % greens.count], haze: haze * 0.65))
            mat.roughness = .init(float: 0.82)
            let radius = WorldSeed.range(fh, min: 0.38, max: 0.86)
            let ball = ModelEntity(mesh: .generateSphere(radius: radius), materials: [mat])
            let ox = WorldSeed.signed(WorldSeed.hash(fh, chunkX: 2, chunkZ: 1, index: 1)) * 0.52
            let oz = WorldSeed.signed(WorldSeed.hash(fh, chunkX: 3, chunkZ: 2, index: 2)) * 0.52
            let oy = trunkHeight + WorldSeed.range(fh, min: -0.22, max: 0.42) + Float(i) * 0.16
            ball.position = SIMD3(ox, oy, oz)
            ball.scale = SIMD3(
                WorldSeed.range(fh, min: 0.95, max: 1.18),
                WorldSeed.range(WorldSeed.hash(fh, chunkX: 8, chunkZ: 1, index: 3), min: 0.72, max: 0.92),
                WorldSeed.range(WorldSeed.hash(fh, chunkX: 5, chunkZ: 2, index: 4), min: 0.95, max: 1.18)
            )
            root.addChild(ball)
        }

        root.components.set(WindSwayComponent(
            phase: WorldSeed.unit(hash) * 6.28,
            amplitude: WorldSeed.range(hash, min: 0.03, max: 0.07),
            baseOrientation: simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        ))
        return (root, trunkRadius + 0.14)
    }

    static func makeClover(isFour: Bool, hash: UInt64) -> Entity {
        let root = Entity()
        let stemH: Float = 0.08
        let stemMat = UnlitMaterial(color: Palette.foliageA)
        let stem = ModelEntity(
            mesh: .generateCylinder(height: stemH, radius: 0.007),
            materials: [stemMat]
        )
        stem.position = SIMD3(0, stemH * 0.5, 0)
        root.addChild(stem)

        let leaflets = isFour ? 4 : 3
        let color: UIColor = isFour ? Palette.fourLeaf : Palette.clover
        let angleStep = (Float.pi * 2) / Float(leaflets)
        let dist: Float = isFour ? 0.042 : 0.038

        for i in 0..<leaflets {
            let leaf = heartLeaflet(color: color)
            leaf.name = "leaflet-\(i)"
            let angle = angleStep * Float(i) - Float.pi / 2
            let dir = SIMD3(cos(angle), 0, sin(angle))
            leaf.position = SIMD3(dir.x * dist, stemH + 0.016, dir.z * dist)
            leaf.orientation = simd_quatf(from: SIMD3(0, 0, -1), to: dir)
            root.addChild(leaf)
        }

        var ringMat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(0))
        ringMat.blending = .transparent(opacity: .init(scale: 0))
        let ring = ModelEntity(mesh: .generateSphere(radius: 0.1), materials: [ringMat])
        ring.scale = SIMD3(1.05, 0.07, 1.05)
        ring.position = SIMD3(0, 0.012, 0)
        ring.name = "select-ring"
        root.addChild(ring)

        if isFour {
            var rim = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(0))
            rim.blending = .transparent(opacity: .init(scale: 0))
            let glint = ModelEntity(mesh: .generateSphere(radius: 0.018), materials: [rim])
            glint.position = SIMD3(0, stemH + 0.045, 0)
            glint.name = "glint"
            root.addChild(glint)
        }

        root.components.set(WindSwayComponent(
            phase: WorldSeed.unit(hash) * 6.28,
            amplitude: 0.045,
            baseOrientation: simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        ))
        return root
    }

    static func makeGrassTuft(hash: UInt64, haze: Float) -> Entity {
        let root = Entity()
        let blades = 3 + Int(hash % 3)
        for i in 0..<blades {
            let bh = WorldSeed.hash(hash, chunkX: i, chunkZ: 2, index: 11)
            var mat = UnlitMaterial(color: fade(i.isMultiple(of: 2) ? Palette.grassDark : Palette.grassLight, haze: haze * 0.4))
            let blade = ModelEntity(
                mesh: .generateBox(size: SIMD3(0.018, WorldSeed.range(bh, min: 0.08, max: 0.16), 0.008)),
                materials: [mat]
            )
            blade.position = SIMD3(
                WorldSeed.signed(bh) * 0.06,
                WorldSeed.range(bh, min: 0.04, max: 0.08),
                WorldSeed.signed(WorldSeed.hash(bh, chunkX: 1, chunkZ: 0, index: 2)) * 0.06
            )
            blade.orientation = simd_quatf(angle: WorldSeed.signed(bh) * 0.35, axis: SIMD3(0, 0, 1))
            root.addChild(blade)
        }
        root.components.set(WindSwayComponent(
            phase: WorldSeed.unit(hash) * 6.28,
            amplitude: 0.08,
            baseOrientation: simd_quatf(angle: 0, axis: SIMD3(0, 1, 0))
        ))
        return root
    }

    static func setInspected(_ entity: Entity, fourLeaf: Bool, magnified: Bool, selected: Bool) {
        let leaflets = fourLeaf ? 4 : 3
        let scale: Float
        if selected {
            scale = 1.55
        } else if magnified {
            scale = 1.22
        } else {
            scale = 1.0
        }
        for i in 0..<leaflets {
            if let leaf = entity.findEntity(named: "leaflet-\(i)") {
                leaf.scale = SIMD3(repeating: scale)
            }
        }
        if let glint = entity.findEntity(named: "glint") as? ModelEntity {
            let glow: Float = selected ? 0.92 : (magnified && fourLeaf ? 0.5 : 0)
            var mat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(CGFloat(glow)))
            mat.blending = .transparent(opacity: .init(scale: glow))
            glint.model?.materials = [mat]
        }
        if let ring = entity.findEntity(named: "select-ring") as? ModelEntity {
            let alpha: Float = selected ? 0.6 : 0
            var mat = UnlitMaterial(color: Palette.fourLeafRim.withAlphaComponent(CGFloat(alpha)))
            mat.blending = .transparent(opacity: .init(scale: alpha))
            ring.model?.materials = [mat]
        }
    }

    private static func heartLeaflet(color: UIColor) -> Entity {
        let leaf = Entity()
        var mat = UnlitMaterial(color: color)
        let left = ModelEntity(mesh: .generateSphere(radius: 0.026), materials: [mat])
        left.scale = SIMD3(1.15, 0.32, 0.95)
        left.position = SIMD3(-0.015, 0, 0.01)
        let right = ModelEntity(mesh: .generateSphere(radius: 0.026), materials: [mat])
        right.scale = SIMD3(1.15, 0.32, 0.95)
        right.position = SIMD3(0.015, 0, 0.01)
        let tip = ModelEntity(mesh: .generateSphere(radius: 0.022), materials: [mat])
        tip.scale = SIMD3(0.82, 0.26, 1.45)
        tip.position = SIMD3(0, 0, -0.02)
        leaf.addChild(left)
        leaf.addChild(right)
        leaf.addChild(tip)
        return leaf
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
