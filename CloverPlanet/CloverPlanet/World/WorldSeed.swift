import Foundation

enum WorldSeed {
    static let value: UInt64 = 2_026_08_24

    /// SplitMix-style mix so a seed plus chunk coordinates always yield the same world.
    static func hash(_ seed: UInt64, chunkX: Int, chunkZ: Int, index: Int) -> UInt64 {
        var z = seed
            &+ (UInt64(bitPattern: Int64(chunkX)) &* 0x9E3779B97F4A7C15)
            &+ (UInt64(bitPattern: Int64(chunkZ)) &* 0xBF58476D1CE4E5B9)
            &+ (UInt64(bitPattern: Int64(index)) &* 0x94D049BB133111EB)
        z = (z ^ (z &>> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z &>> 27)) &* 0x94D049BB133111EB
        return z ^ (z &>> 31)
    }

    static func unit(_ hash: UInt64) -> Float {
        Float(hash &>> 40) / Float(1 << 24)
    }

    static func signed(_ hash: UInt64) -> Float {
        unit(hash) * 2 - 1
    }

    static func range(_ hash: UInt64, min: Float, max: Float) -> Float {
        min + unit(hash) * (max - min)
    }
}
