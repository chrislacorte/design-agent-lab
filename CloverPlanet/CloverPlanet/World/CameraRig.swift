import RealityKit

final class CameraRig {
    let camera = PerspectiveCamera()
    private var yaw: Float = 0
    private var magnify: Float = 0
    private var specimen: Float = 0
    private var position = SIMD3<Float>(0, 4.8, 7.2)

    init() {
        camera.name = "play-camera"
        camera.camera.fieldOfViewInDegrees = 46
    }

    var currentYaw: Float { yaw }

    func update(
        dt: Float,
        characterPosition: SIMD3<Float>,
        characterYaw: Float,
        magnifying: Bool,
        focusPoint: SIMD3<Float>?
    ) {
        let targetMag: Float = magnifying ? 1 : 0
        let magSpeed = 1 / 0.35
        magnify += (targetMag - magnify) * (1 - exp(-dt * magSpeed * 3.2))

        let targetSpecimen: Float = focusPoint == nil ? 0 : 1
        specimen += (targetSpecimen - specimen) * (1 - exp(-dt * 4.4))

        let yawLag = 1 - exp(-dt * 3.4)
        yaw = lerpAngle(yaw, characterYaw, yawLag)

        let restHeight: Float = 4.6
        let restBack: Float = 7.0
        let inspectHeight: Float = 2.05
        let inspectBack: Float = 2.55
        let closeHeight: Float = 0.82
        let closeBack: Float = 1.15

        let height = restHeight
            + (inspectHeight - restHeight) * magnify
            + (closeHeight - inspectHeight) * specimen * magnify
        let back = restBack
            + (inspectBack - restBack) * magnify
            + (closeBack - inspectBack) * specimen * magnify

        let behind = SIMD3(sin(yaw) * back, height, cos(yaw) * back)
        let desired = characterPosition + behind
        let posLag = 1 - exp(-dt * 4.2)
        position += (desired - position) * posLag

        let lookAhead = SIMD3(-sin(yaw), 0, -cos(yaw))
        let lookY: Float = 0.42 - 0.55 * magnify
        let lookDist: Float = 0.35 + 1.05 * magnify
        var lookAt = characterPosition + lookAhead * lookDist + SIMD3(0, lookY, 0)
        if let focusPoint {
            let plantLook = focusPoint + SIMD3(0, 0.06, 0)
            lookAt += (plantLook - lookAt) * specimen
        }

        camera.camera.fieldOfViewInDegrees = 46 - 10 * specimen
        camera.look(at: lookAt, from: position, relativeTo: nil)
    }

    private func lerpAngle(_ a: Float, _ b: Float, _ t: Float) -> Float {
        var delta = b - a
        while delta > Float.pi { delta -= 2 * Float.pi }
        while delta < -Float.pi { delta += 2 * Float.pi }
        return a + delta * min(1, max(0, t))
    }
}
