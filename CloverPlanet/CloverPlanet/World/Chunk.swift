import RealityKit

struct ChunkCoord: Hashable {
    var x: Int
    var z: Int
}

struct TreeObstacle {
    var x: Float
    var z: Float
    var radius: Float
}

struct CloverInstance {
    var id: UInt64
    var isFourLeaf: Bool
    var localPosition: SIMD3<Float>
    var entity: Entity
    var picked: Bool
    var restScale: Float
}

final class Chunk {
    let coord: ChunkCoord
    let origin: SIMD3<Float>
    let entity = Entity()
    var obstacles: [TreeObstacle] = []
    var clovers: [CloverInstance] = []

    init(coord: ChunkCoord) {
        self.coord = coord
        origin = SIMD3(Float(coord.x) * TerrainMesh.chunkSize, 0, Float(coord.z) * TerrainMesh.chunkSize)
        entity.name = "chunk-\(coord.x)-\(coord.z)"
        entity.position = origin
    }

    func worldPosition(local: SIMD3<Float>) -> SIMD3<Float> {
        origin + local
    }
}
