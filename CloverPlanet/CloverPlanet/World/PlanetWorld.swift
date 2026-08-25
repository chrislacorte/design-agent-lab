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
    private var inspectHits: [ChunkManager.InspectHit] = []
    private var inspectCursor = 0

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

    func collectFocused() {
        guard let session, inspectHits.indices.contains(inspectCursor) else { return }
        let id = inspectHits[inspectCursor].id
        guard let kind = chunks?.pick(id: id) else { return }
        inspectHits.removeAll { $0.id == id }
        if inspectCursor >= inspectHits.count {
            inspectCursor = 0
        }
        session.collect(kind)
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
        sun.look(at: SIMD3(0, 0, 0), from: SIMD3(22, 11, 10), relativeTo: nil)
        sceneRoot.addChild(sun)

        let fill = DirectionalLight()
        fill.light.color = Palette.skyFill
        fill.light.intensity = 420
        fill.look(at: SIMD3(0, 0, 0), from: SIMD3(-12, 10, -8), relativeTo: nil)
        sceneRoot.addChild(fill)
    }

    private func buildSky() {
        let zenith = UnlitMaterial(color: Palette.skyZenith)
        let dome = ModelEntity(mesh: .generateSphere(radius: 1), materials: [zenith])
        dome.scale = SIMD3(-240, 240, 240)
        dome.name = "sky-dome"
        sceneRoot.addChild(dome)

        var horizon = UnlitMaterial(color: Palette.skyHorizon.withAlphaComponent(0.62))
        horizon.blending = .transparent(opacity: .init(scale: 0.62))
        let band = ModelEntity(mesh: .generateSphere(radius: 1), materials: [horizon])
        band.scale = SIMD3(-190, 62, -190)
        band.position = SIMD3(0, 6, 0)
        band.name = "horizon-band"
        sceneRoot.addChild(band)

        var haze = UnlitMaterial(color: Palette.fog.withAlphaComponent(0.18))
        haze.blending = .transparent(opacity: .init(scale: 0.18))
        let fogShell = ModelEntity(mesh: .generateSphere(radius: 1), materials: [haze])
        fogShell.scale = SIMD3(-72, 26, -72)
        fogShell.position = SIMD3(0, 5, 0)
        fogShell.name = "fog-shell"
        sceneRoot.addChild(fogShell)

        var farHaze = UnlitMaterial(color: Palette.fog.withAlphaComponent(0.12))
        farHaze.blending = .transparent(opacity: .init(scale: 0.12))
        let farShell = ModelEntity(mesh: .generateSphere(radius: 1), materials: [farHaze])
        farShell.scale = SIMD3(-110, 36, -110)
        farShell.position = SIMD3(0, 8, 0)
        farShell.name = "fog-far"
        sceneRoot.addChild(farShell)
    }

    private func buildClouds() {
        var mat = UnlitMaterial(color: Palette.cloud)
        mat.blending = .transparent(opacity: .init(scale: 0.52))
        for i in 0..<12 {
            let h = WorldSeed.hash(WorldSeed.value, chunkX: i, chunkZ: 11, index: 70)
            let puff = Entity()
            puff.name = "cloud-\(i)"
            let w = WorldSeed.range(h, min: 12, max: 24)
            let ht = WorldSeed.range(h, min: 6, max: 11)
            let card = ModelEntity(mesh: .generatePlane(width: w, height: ht), materials: [mat])
            puff.addChild(card)
            let side = ModelEntity(
                mesh: .generatePlane(width: w * 0.55, height: ht * 0.7),
                materials: [mat]
            )
            side.position = SIMD3(w * 0.22, ht * 0.08, 0.4)
            puff.addChild(side)
            puff.position = SIMD3(
                WorldSeed.signed(h) * 52,
                WorldSeed.range(h, min: 16, max: 30),
                WorldSeed.signed(WorldSeed.hash(h, chunkX: 2, chunkZ: 0, index: 1)) * 52
            )
            sceneRoot.addChild(puff)
            clouds.append(puff)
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
                if !session.movementLocked {
                    move = dir * speed * dt
                    yaw = atan2(-dir.x, -dir.z)
                }
            }
        }

        if session.controlMode == .walk, !session.movementLocked, session.walkHardwareAvailable {
            let sample = session.walk.consume()
            if sample.stepped {
                session.noteStep()
            }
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
        wanderer.update(dt: dt, speed: session.movementLocked ? 0 : speed, facing: yaw, lean: leanDir)

        chunks.update(around: position)
        chunks.applyWind(time: time)
        updateClouds(around: position, dt: dt)
        updateInspect(session: session, chunks: chunks, position: position)

        var focusPoint: SIMD3<Float>?
        if session.isMagnifying, !session.isShowingSpecimen, inspectHits.indices.contains(inspectCursor) {
            focusPoint = inspectHits[inspectCursor].worldPosition
        }
        cameraRig.update(
            dt: dt,
            characterPosition: position + SIMD3(0, 0.45, 0),
            characterYaw: yaw,
            magnifying: session.isMagnifying && !session.isPaused,
            focusPoint: focusPoint
        )
        session.cameraYaw = cameraRig.currentYaw

        if let fog = sceneRoot.findEntity(named: "fog-shell") {
            fog.position = SIMD3(position.x, 5, position.z)
        }
        if let far = sceneRoot.findEntity(named: "fog-far") {
            far.position = SIMD3(position.x, 8, position.z)
        }
        if let sky = sceneRoot.findEntity(named: "sky-dome") {
            sky.position = SIMD3(position.x, 0, position.z)
        }
        if let band = sceneRoot.findEntity(named: "horizon-band") {
            band.position = SIMD3(position.x, 6, position.z)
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
        if session.isShowingSpecimen {
            session.pickAvailable = false
            return
        }

        let forward = SIMD3(-sin(yaw), 0, -cos(yaw))
        let focus = position + forward * 0.9
        let radius: Float = session.isMagnifying ? 1.25 : 0

        let hits = radius > 0 ? chunks.inspectHits(near: focus, radius: radius) : []
        let previousID = inspectHits.indices.contains(inspectCursor) ? inspectHits[inspectCursor].id : session.focusedClover?.id
        inspectHits = hits

        if session.cycleInspectRequested {
            session.cycleInspectRequested = false
            if inspectHits.isEmpty {
                inspectCursor = 0
            } else if let previousID, let current = inspectHits.firstIndex(where: { $0.id == previousID }) {
                inspectCursor = (current + 1) % inspectHits.count
            } else {
                inspectCursor = 0
            }
        } else if let previousID, let kept = inspectHits.firstIndex(where: { $0.id == previousID }) {
            inspectCursor = kept
        } else {
            inspectCursor = 0
        }

        var seen: Set<ObjectIdentifier> = []
        for (index, hit) in inspectHits.enumerated() {
            let id = ObjectIdentifier(hit.entity)
            seen.insert(id)
            let selected = index == inspectCursor
            let scale = hit.restScale * (selected ? 1.7 : 1.28)
            hit.entity.scale = SIMD3(repeating: scale)
            VegetationFactory.setInspected(
                hit.entity,
                fourLeaf: hit.kind == .four,
                magnified: true,
                selected: selected
            )
        }

        for chunk in chunks.chunks.values {
            for clover in chunk.clovers {
                let id = ObjectIdentifier(clover.entity)
                if !seen.contains(id) {
                    clover.entity.scale = SIMD3(repeating: clover.restScale)
                    VegetationFactory.setInspected(
                        clover.entity,
                        fourLeaf: clover.isFourLeaf,
                        magnified: false,
                        selected: false
                    )
                }
            }
        }
        highlighted = highlighted.filter { seen.contains($0.key) }

        if inspectHits.indices.contains(inspectCursor) {
            let hit = inspectHits[inspectCursor]
            session.focusedClover = FocusedClover(id: hit.id, kind: hit.kind)
            session.pickAvailable = true
            session.nearbyInspectCount = inspectHits.count
        } else {
            session.focusedClover = nil
            session.pickAvailable = false
            session.nearbyInspectCount = 0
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
