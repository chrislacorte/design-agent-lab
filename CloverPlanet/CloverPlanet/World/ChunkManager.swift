import RealityKit
import simd

final class ChunkManager {
    private let parent: Entity
    private(set) var chunks: [ChunkCoord: Chunk] = [:]
    private let ring = 2

    init(parent: Entity) {
        self.parent = parent
    }

    func update(around position: SIMD3<Float>) {
        let cx = Int(floor(Double(position.x / TerrainMesh.chunkSize)))
        let cz = Int(floor(Double(position.z / TerrainMesh.chunkSize)))
        var needed: Set<ChunkCoord> = []
        for dz in -ring...ring {
            for dx in -ring...ring {
                needed.insert(ChunkCoord(x: cx + dx, z: cz + dz))
            }
        }
        for key in chunks.keys where !needed.contains(key) {
            if let chunk = chunks.removeValue(forKey: key) {
                chunk.entity.removeFromParent()
            }
        }
        for coord in needed where chunks[coord] == nil {
            let chebyshev = max(abs(coord.x - cx), abs(coord.z - cz))
            let haze = Float(chebyshev) / Float(ring)
            let chunk = build(coord: coord, haze: haze)
            chunks[coord] = chunk
            parent.addChild(chunk.entity)
        }
    }

    func height(at x: Float, z: Float) -> Float {
        TerrainMesh.height(x: x, z: z)
    }

    func resolveCollision(position: SIMD3<Float>, radius: Float) -> SIMD3<Float> {
        var p = position
        for _ in 0..<3 {
            for chunk in nearbyChunks(to: p) {
                for tree in chunk.obstacles {
                    var dx = p.x - tree.x
                    var dz = p.z - tree.z
                    let minDist = tree.radius + radius
                    let len = sqrt(dx * dx + dz * dz)
                    if len < minDist {
                        if len < 0.0001 {
                            dx = minDist
                            dz = 0
                            p.x = tree.x + dx
                            p.z = tree.z + dz
                        } else {
                            let s = minDist / len
                            p.x = tree.x + dx * s
                            p.z = tree.z + dz * s
                        }
                    }
                }
            }
        }
        p.y = TerrainMesh.height(x: p.x, z: p.z)
        return p
    }

    func clovers(near point: SIMD3<Float>, radius: Float) -> [CloverInstance] {
        var result: [CloverInstance] = []
        let r2 = radius * radius
        for chunk in nearbyChunks(to: point) {
            for clover in chunk.clovers where !clover.picked {
                let wp = chunk.worldPosition(local: clover.localPosition)
                let dx = wp.x - point.x
                let dz = wp.z - point.z
                if dx * dx + dz * dz <= r2 {
                    result.append(clover)
                }
            }
        }
        return result
    }

    struct InspectHit {
        var id: UInt64
        var kind: CloverKind
        var worldPosition: SIMD3<Float>
        var entity: Entity
        var restScale: Float
        var distance: Float
    }

    func inspectHits(near point: SIMD3<Float>, radius: Float) -> [InspectHit] {
        var result: [InspectHit] = []
        let r2 = radius * radius
        for chunk in nearbyChunks(to: point) {
            for clover in chunk.clovers where !clover.picked {
                let wp = chunk.worldPosition(local: clover.localPosition)
                let dx = wp.x - point.x
                let dz = wp.z - point.z
                let d2 = dx * dx + dz * dz
                if d2 <= r2 {
                    result.append(
                        InspectHit(
                            id: clover.id,
                            kind: clover.isFourLeaf ? .four : .three,
                            worldPosition: wp,
                            entity: clover.entity,
                            restScale: clover.restScale,
                            distance: sqrt(d2)
                        )
                    )
                }
            }
        }
        result.sort { lhs, rhs in
            if lhs.kind != rhs.kind {
                return lhs.kind == .four && rhs.kind != .four
            }
            return lhs.distance < rhs.distance
        }
        return result
    }

    func pick(id: UInt64) -> CloverKind? {
        for chunk in chunks.values {
            guard let index = chunk.clovers.firstIndex(where: { $0.id == id && !$0.picked }) else { continue }
            let kind: CloverKind = chunk.clovers[index].isFourLeaf ? .four : .three
            chunk.clovers[index].picked = true
            chunk.clovers[index].entity.removeFromParent()
            return kind
        }
        return nil
    }

    func applyWind(time: Float) {
        for chunk in chunks.values {
            sway(entity: chunk.entity, time: time)
        }
    }

    private func sway(entity: Entity, time: Float) {
        if var wind = entity.components[WindSwayComponent.self] {
            let t = time * 1.6 + wind.phase
            let a = wind.amplitude
            let qz = simd_quatf(angle: sin(t) * a, axis: SIMD3(0, 0, 1))
            let qx = simd_quatf(angle: cos(t * 0.73) * a * 0.45, axis: SIMD3(1, 0, 0))
            entity.orientation = qz * qx * wind.baseOrientation
            entity.components.set(wind)
        }
        for child in entity.children {
            sway(entity: child, time: time)
        }
    }

    private func nearbyChunks(to position: SIMD3<Float>) -> [Chunk] {
        let cx = Int(floor(Double(position.x / TerrainMesh.chunkSize)))
        let cz = Int(floor(Double(position.z / TerrainMesh.chunkSize)))
        var list: [Chunk] = []
        for dz in -1...1 {
            for dx in -1...1 {
                if let chunk = chunks[ChunkCoord(x: cx + dx, z: cz + dz)] {
                    list.append(chunk)
                }
            }
        }
        return list
    }

    private func build(coord: ChunkCoord, haze: Float) -> Chunk {
        let chunk = Chunk(coord: coord)
        let mesh = TerrainMesh.make(chunkX: coord.x, chunkZ: coord.z)
        let ground = ModelEntity(mesh: mesh, materials: [TerrainMesh.grassMaterial(chunkX: coord.x, chunkZ: coord.z)])
        chunk.entity.addChild(ground)

        let size = TerrainMesh.chunkSize
        let grid = 8
        var occupied: [SIMD2<Float>] = []
        var cloverCount = 0
        var fourCount = 0

        for gz in 0..<grid {
            for gx in 0..<grid {
                let index = gz * grid + gx
                let h = WorldSeed.hash(WorldSeed.value, chunkX: coord.x, chunkZ: coord.z, index: index + 40)
                let u = WorldSeed.unit(h)
                let lx = (Float(gx) + 0.5 + WorldSeed.signed(WorldSeed.hash(h, chunkX: 1, chunkZ: 0, index: 8)) * 0.28) * (size / Float(grid))
                let lz = (Float(gz) + 0.5 + WorldSeed.signed(WorldSeed.hash(h, chunkX: 0, chunkZ: 1, index: 9)) * 0.28) * (size / Float(grid))
                let ly = TerrainMesh.height(x: chunk.origin.x + lx, z: chunk.origin.z + lz)

                if u < 0.09 {
                    let tooClose = occupied.contains { length($0 - SIMD2(lx, lz)) < 2.15 }
                    if tooClose { continue }
                    if coord.x == 0 && coord.z == 0 {
                        let nearFour = length(SIMD2(lx, lz) - SIMD2(3.4, 2.6)) < 1.8
                        let nearThree = length(SIMD2(lx, lz) - SIMD2(1.55, 1.15)) < 1.4
                        if nearFour || nearThree { continue }
                    }
                    let treeHash = WorldSeed.hash(h, chunkX: coord.x, chunkZ: coord.z, index: 200 + index)
                    let tree = VegetationFactory.makeTree(hash: treeHash, haze: haze)
                    tree.entity.position = SIMD3(lx, ly, lz)
                    tree.entity.orientation = simd_quatf(angle: WorldSeed.range(treeHash, min: 0, max: 6.28), axis: SIMD3(0, 1, 0))
                    chunk.entity.addChild(tree.entity)
                    let world = chunk.worldPosition(local: SIMD3(lx, ly, lz))
                    chunk.obstacles.append(TreeObstacle(x: world.x, z: world.z, radius: tree.radius))
                    occupied.append(SIMD2(lx, lz))
                } else if u < 0.46 {
                    cloverCount += 1
                    let isFour = shouldBeFourLeaf(cloverCount: cloverCount, fourCount: &fourCount, hash: h, coord: coord)
                    placeClover(in: chunk, local: SIMD3(lx, ly, lz), isFour: isFour, hash: h)
                } else if u < 0.62 {
                    let tuft = VegetationFactory.makeGrassTuft(hash: h, haze: haze)
                    tuft.position = SIMD3(lx, ly, lz)
                    chunk.entity.addChild(tuft)
                }
            }
        }

        if coord.x == 0 && coord.z == 0 {
            let threeX: Float = 1.55
            let threeZ: Float = 1.15
            let threeY = TerrainMesh.height(x: chunk.origin.x + threeX, z: chunk.origin.z + threeZ)
            placeClover(
                in: chunk,
                local: SIMD3(threeX, threeY, threeZ),
                isFour: false,
                hash: WorldSeed.hash(WorldSeed.value, chunkX: 0, chunkZ: 0, index: 9002)
            )
            let gx: Float = 3.4
            let gz: Float = 2.6
            let gy = TerrainMesh.height(x: chunk.origin.x + gx, z: chunk.origin.z + gz)
            placeClover(
                in: chunk,
                local: SIMD3(gx, gy, gz),
                isFour: true,
                hash: WorldSeed.hash(WorldSeed.value, chunkX: 0, chunkZ: 0, index: 9001)
            )
        }

        return chunk
    }

    private func shouldBeFourLeaf(cloverCount: Int, fourCount: inout Int, hash: UInt64, coord: ChunkCoord) -> Bool {
        if coord.x == 0 && coord.z == 0 && cloverCount == 1 {
            fourCount += 1
            return true
        }
        // About one four-leaf per 80–120 three-leaf plants.
        let every = 80 + Int(WorldSeed.unit(hash) * 40)
        if cloverCount % every == 0 {
            fourCount += 1
            return true
        }
        return false
    }

    private func placeClover(in chunk: Chunk, local: SIMD3<Float>, isFour: Bool, hash: UInt64) {
        let entity = VegetationFactory.makeClover(isFour: isFour, hash: hash)
        entity.position = local
        let scale = isFour ? 1.15 : WorldSeed.range(hash, min: 0.85, max: 1.12)
        entity.scale = SIMD3(repeating: scale)
        chunk.entity.addChild(entity)
        chunk.clovers.append(
            CloverInstance(
                id: hash,
                isFourLeaf: isFour,
                localPosition: local,
                entity: entity,
                picked: false,
                restScale: scale
            )
        )
    }
}
