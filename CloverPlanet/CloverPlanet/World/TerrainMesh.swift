import RealityKit
import UIKit

enum TerrainMesh {
    static let chunkSize: Float = 20
    static let resolution = 16

    /// Soft rolling meadow. World-space so chunk edges match.
    static func height(x: Float, z: Float) -> Float {
        0.38 * sin(x * 0.071) * cos(z * 0.063)
            + 0.16 * sin(x * 0.029 + z * 0.033)
            + 0.07 * sin(x * 0.13 - z * 0.11)
    }

    static func make(chunkX: Int, chunkZ: Int) -> MeshResource {
        let size = chunkSize
        let res = resolution
        let originX = Float(chunkX) * size
        let originZ = Float(chunkZ) * size
        let verts = res + 1
        var positions: [SIMD3<Float>] = []
        var normals: [SIMD3<Float>] = []
        positions.reserveCapacity(verts * verts)
        normals.reserveCapacity(verts * verts)

        let eps: Float = 0.35
        for iz in 0..<verts {
            for ix in 0..<verts {
                let u = Float(ix) / Float(res)
                let v = Float(iz) / Float(res)
                let wx = originX + u * size
                let wz = originZ + v * size
                let y = height(x: wx, z: wz)
                positions.append(SIMD3(u * size, y, v * size))

                let dx = height(x: wx + eps, z: wz) - height(x: wx - eps, z: wz)
                let dz = height(x: wx, z: wz + eps) - height(x: wx, z: wz - eps)
                normals.append(normalize(SIMD3(-dx, 2 * eps, -dz)))
            }
        }

        var indices: [UInt32] = []
        indices.reserveCapacity(res * res * 6)
        for iz in 0..<res {
            for ix in 0..<res {
                let i0 = UInt32(iz * verts + ix)
                let i1 = i0 + 1
                let i2 = i0 + UInt32(verts)
                let i3 = i2 + 1
                indices.append(contentsOf: [i0, i2, i1, i1, i2, i3])
            }
        }

        var descriptor = MeshDescriptor(name: "meadow")
        descriptor.positions = .init(positions)
        descriptor.normals = .init(normals)
        descriptor.primitives = .triangles(indices)

        if let mesh = try? MeshResource.generate(from: [descriptor]) {
            return mesh
        }
        return MeshResource.generatePlane(width: size, depth: size)
    }

    static func grassMaterial(chunkX: Int, chunkZ: Int) -> PhysicallyBasedMaterial {
        var mat = PhysicallyBasedMaterial()
        let h = WorldSeed.hash(WorldSeed.value, chunkX: chunkX, chunkZ: chunkZ, index: 19)
        let t = WorldSeed.unit(h)
        let tint = lerpColor(Palette.grassDark, Palette.grassLight, 0.25 + t * 0.55)
        if let texture = grassTexture(seed: h) {
            mat.baseColor = .init(tint: tint, texture: .init(texture))
        } else {
            mat.baseColor = .init(tint: tint)
        }
        mat.roughness = .init(float: 0.88)
        mat.metallic = .init(float: 0)
        return mat
    }

    private static func grassTexture(seed: UInt64) -> TextureResource? {
        let dim = 48
        var pixels = [UInt8](repeating: 0, count: dim * dim * 4)
        for y in 0..<dim {
            for x in 0..<dim {
                let n = WorldSeed.hash(seed, chunkX: x, chunkZ: y, index: 3)
                let n2 = WorldSeed.hash(seed, chunkX: y, chunkZ: x, index: 9)
                let blotch = sin(Float(x) * 0.41) * cos(Float(y) * 0.33) * 0.5 + 0.5
                let t = WorldSeed.unit(n) * 0.55 + WorldSeed.unit(n2) * 0.2 + blotch * 0.25
                let c = lerpColor(Palette.grassDark, Palette.grassLight, t)
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                c.getRed(&r, green: &g, blue: &b, alpha: &a)
                let i = (y * dim + x) * 4
                pixels[i] = UInt8(r * 255)
                pixels[i + 1] = UInt8(g * 255)
                pixels[i + 2] = UInt8(b * 255)
                pixels[i + 3] = 255
            }
        }
        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        guard let image = CGImage(
            width: dim,
            height: dim,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: dim * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        ) else { return nil }
        return try? TextureResource.generate(from: image, options: .init(semantic: .color))
    }

    private static func lerpColor(_ a: UIColor, _ b: UIColor, _ t: Float) -> UIColor {
        var ar: CGFloat = 0, ag: CGFloat = 0, ab: CGFloat = 0, aa: CGFloat = 0
        var br: CGFloat = 0, bg: CGFloat = 0, bb: CGFloat = 0, ba: CGFloat = 0
        a.getRed(&ar, green: &ag, blue: &ab, alpha: &aa)
        b.getRed(&br, green: &bg, blue: &bb, alpha: &ba)
        let k = CGFloat(max(0, min(1, t)))
        return UIColor(
            red: ar + (br - ar) * k,
            green: ag + (bg - ag) * k,
            blue: ab + (bb - ab) * k,
            alpha: 1
        )
    }
}
