import Combine
import QuartzCore
import RealityKit
import SwiftUI
import UIKit
import simd

@MainActor
final class PlanetWorld {
    private let sceneRoot = Entity()
    private let cameraAnchor = AnchorEntity()
    private let worldAnchor = AnchorEntity()
    private let wanderer = Wanderer()
    private let cameraRig = CameraRig()
    private var chunks: ChunkManager?
    private var clouds: [Entity] = []
    private var updateToken: (any Cancellable)?
    private weak var arView: ARView?
    private weak var session: GameSession?

    private var yaw: Float = 0
    private var time: Float = 0
    private var lastMediaTime: Double = 0
    private var highlighted: [ObjectIdentifier: Float] = [:]
    private var pendingPick: (chunk: Chunk, index: Int)?

    func bind(session: GameSession) {
        self.session = session
    }

    func attach(to view: ARView) {
        WindSwayComponent.registerComponent()
        arView = view
        configure(view)

        if sceneRoot.parent == nil {
            worldAnchor.addChild(sceneRoot)
            view.scene.addAnchor(worldAnchor)

            cameraAnchor.addChild(cameraRig.camera)
            view.scene.addAnchor(cameraAnchor)

            buildLighting()
            buildSky()
            buildClouds()

            let chunkManager = ChunkManager(parent: sceneRoot)
            chunks = chunkManager
            sceneRoot.addChild(wanderer.root)

            let spawnY = TerrainMesh.height(x: 0, z: 0)
            wanderer.root.position = SIMD3(0, spawnY, 0)
            chunkManager.update(around: wanderer.root.position)
        }

        updateToken?.cancel()
        updateToken = view.scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in
            self?.tick(deltaTime: Float(event.deltaTime))
        }
    }

    func detach() {
        updateToken?.cancel()
        updateToken = nil
    }

    func pickIfAvailable() {
        guard let pendingPick, let session else { return }
        chunks?.pick(in: pendingPick.chunk, index: pendingPick.index)
        self.pendingPick = nil
        session.pickAvailable = false
        session.presentFoundMoment()
    }

    private func configure(_ view: ARView) {
        view.cameraMode = .nonAR
        view.automaticallyConfigureSession = false
        view.environment.background = .color(Palette.skyHorizon)
        view.renderOptions.insert(.disableCameraGrain)
        view.renderOptions.insert(.disableMotionBlur)
        view.renderOptions.insert(.disableDepthOfField)
        view.renderOptions.insert(.disablePersonOcclusion)
        view.contentScaleFactor = min(view.contentScaleFactor, 2)
    }

    private func buildLighting() {
        let sun = DirectionalLight()
        sun.light.color = Palette.sun
        sun.light.intensity = 1_800
        sun.shadow = DirectionalLightComponent.Shadow()
        sun.look(at: SIMD3(0, 0, 0), from: SIMD3(18, 14, 9), relativeTo: nil)
        sceneRoot.addChild(sun)

        let fill = DirectionalLight()
        fill.light.color = Palette.skyFill
        fill.light.intensity = 420
        fill.look(at: SIMD3(0, 0, 0), from: SIMD3(-12, 10, -8), relativeTo: nil)
        sceneRoot.addChild(fill)
    }

    private func buildSky() {
        var zenith = UnlitMaterial(color: Palette.skyZenith)
        let dome = ModelEntity(mesh: .generateSphere(radius: 1), materials: [zenith])
        dome.scale = SIMD3(-220, 220, 220)
        dome.name = "sky-dome"
        sceneRoot.addChild(dome)

        var horizon = UnlitMaterial(color: Palette.skyHorizon.withAlphaComponent(0.55))
        horizon.blending = .transparent(opacity: .init(scale: 0.55))
        let band = ModelEntity(mesh: .generateSphere(radius: 1), materials: [horizon])
        band.scale = SIMD3(-180, 70, -180)
        band.position = SIMD3(0, 8, 0)
        sceneRoot.addChild(band)

        var haze = UnlitMaterial(color: Palette.fog.withAlphaComponent(0.16))
        haze.blending = .transparent(opacity: .init(scale: 0.16))
        let fogShell = ModelEntity(mesh: .generateSphere(radius: 1), materials: [haze])
        fogShell.scale = SIMD3(-70, 28, -70)
        fogShell.position = SIMD3(0, 6, 0)
        fogShell.name = "fog-shell"
        sceneRoot.addChild(fogShell)
    }

    private func buildClouds() {
        var mat = UnlitMaterial(color: Palette.cloud)
        mat.blending = .transparent(opacity: .init(scale: 0.5))
        for i in 0..<10 {
            let h = WorldSeed.hash(WorldSeed.value, chunkX: i, chunkZ: 11, index: 70)
            let cloud = ModelEntity(
                mesh: .generatePlane(width: WorldSeed.range(h, min: 14, max: 26), height: WorldSeed.range(h, min: 7, max: 13)),
                materials: [mat]
            )
            cloud.position = SIMD3(
                WorldSeed.signed(h) * 48,
                WorldSeed.range(h, min: 18, max: 28),
                WorldSeed.signed(WorldSeed.hash(h, chunkX: 2, chunkZ: 0, index: 1)) * 48
            )
            cloud.name = "cloud-\(i)"
            sceneRoot.addChild(cloud)
            clouds.append(cloud)
        }
    }

    private func tick(deltaTime: Float) {
        let dt = min(deltaTime, 0.05)
        time += dt
        guard let session, let chunks else { return }

        session.tickHUD()

        var move = SIMD3<Float>.zero
        let stick = session.joystick
        let stickMag = min(1, length(stick))

        if stickMag > 0.06 {
            let yawRef = cameraRig.currentYaw
            let forward = SIMD3(-sin(yawRef), 0, -cos(yawRef))
            let right = SIMD3(cos(yawRef), 0, -sin(yawRef))
            let desired = right * stick.x + forward * (-stick.y)
            let dlen = length(desired)
            if dlen > 0.001 {
                let dir = desired / dlen
                let speed: Float = 1.6 + 0.8 * stickMag
                if !session.isPaused {
                    move = dir * speed * dt
                    yaw = atan2(-dir.x, -dir.z)
                }
            }
        }

        if session.controlMode == .walk, !session.isPaused, session.walkHardwareAvailable {
            let sample = session.walk.consume()
            if sample.meters > 0 {
                yaw = sample.heading
                let dir = SIMD3(-sin(yaw), 0, -cos(yaw))
                move += dir * sample.meters
            }
        }

        var position = wanderer.root.position + move
        position = chunks.resolveCollision(position: position, radius: 0.24)
        wanderer.root.position = position

        let speed = length(move) / max(dt, 0.0001)
        let leanDir = length(move) > 0.0001 ? normalize(move) : SIMD3(0, 0, -1)
        wanderer.update(dt: dt, speed: session.isPaused ? 0 : speed, facing: yaw, lean: leanDir)

        cameraRig.update(
            dt: dt,
            characterPosition: position + SIMD3(0, 0.45, 0),
            characterYaw: yaw,
            magnifying: session.isMagnifying && !session.isPaused
        )
        session.cameraYaw = cameraRig.currentYaw

        chunks.update(around: position)
        chunks.applyWind(time: time)
        updateClouds(around: position, dt: dt)
        updateInspect(session: session, chunks: chunks, position: position)

        if let fog = sceneRoot.findEntity(named: "fog-shell") {
            fog.position = SIMD3(position.x, 6, position.z)
        }
        if let sky = sceneRoot.findEntity(named: "sky-dome") {
            sky.position = SIMD3(position.x, 0, position.z)
        }
    }

    private func updateClouds(around position: SIMD3<Float>, dt: Float) {
        let camPos = cameraRig.camera.position(relativeTo: nil)
        for (i, cloud) in clouds.enumerated() {
            var p = cloud.position
            p.x += 0.35 * dt * (i.isMultiple(of: 2) ? 1 : -0.6)
            if p.x > position.x + 60 { p.x -= 120 }
            if p.x < position.x - 60 { p.x += 120 }
            cloud.position = p
            cloud.look(at: camPos, from: cloud.position, relativeTo: nil)
        }
    }

    private func updateInspect(session: GameSession, chunks: ChunkManager, position: SIMD3<Float>) {
        let forward = SIMD3(-sin(yaw), 0, -cos(yaw))
        let focus = position + forward * 0.9
        let radius: Float = session.isMagnifying ? 1.2 : 0

        var seen: Set<ObjectIdentifier> = []
        if radius > 0 {
            for clover in chunks.clovers(near: focus, radius: radius) {
                let id = ObjectIdentifier(clover.entity)
                seen.insert(id)
                highlighted[id] = clover.restScale
                let boosted = clover.restScale * 1.32
                clover.entity.scale = SIMD3(repeating: boosted)
                VegetationFactory.setMagnified(clover.entity, fourLeaf: clover.isFourLeaf, active: true)
            }
        }

        for chunk in chunks.chunks.values {
            for clover in chunk.clovers {
                let id = ObjectIdentifier(clover.entity)
                if !seen.contains(id) {
                    clover.entity.scale = SIMD3(repeating: clover.restScale)
                    VegetationFactory.setMagnified(clover.entity, fourLeaf: clover.isFourLeaf, active: false)
                }
            }
        }
        highlighted = highlighted.filter { seen.contains($0.key) }

        if session.isMagnifying, let hit = chunks.fourLeaf(near: focus, radius: 1.2) {
            pendingPick = hit
            session.pickAvailable = true
        } else {
            pendingPick = nil
            session.pickAvailable = false
        }
    }
}

struct PlanetARView: UIViewRepresentable {
    let world: PlanetWorld

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        world.attach(to: view)
        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {}

    static func dismantleUIView(_ uiView: ARView, coordinator: ()) {
        uiView.removeFromSuperview()
    }
}
