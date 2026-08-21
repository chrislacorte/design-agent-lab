const viewer = new Cesium.Viewer('viewer', {
  animation: false,
  timeline: false,
  baseLayerPicker: false,
  geocoder: false,
  homeButton: false,
  sceneModePicker: false,
  navigationHelpButton: false,
  fullscreenButton: false,
  infoBox: false,
  selectionIndicator: false,
  terrainProvider: new Cesium.EllipsoidTerrainProvider(),
  skyBox: false
});

viewer.scene.backgroundColor = Cesium.Color.fromCssColorString('#050810');
viewer.scene.globe.enableLighting = true;
viewer.scene.globe.baseColor = Cesium.Color.fromCssColorString('#0c1220');
viewer.scene.postProcessStages.bloom.enabled = true;

const palette = ['#00E5A0', '#5EEAD4', '#A78BFA', '#FF6B6B', '#FBBF24'];

function hashHue(id) {
  let h = 0;
  for (let i = 0; i < id.length; i++) h = (h * 31 + id.charCodeAt(i)) >>> 0;
  return Cesium.Color.fromCssColorString(palette[h % palette.length]);
}

function generateLoop(centerLon, centerLat, seed) {
  const coords = [];
  for (let i = 0; i < 24; i++) {
    const angle = (i / 24) * Math.PI * 2;
    const radius = 0.0018 + (i % 5) * 0.00015 + seed * 0.0002;
    coords.push([
      centerLon + Math.cos(angle) * radius * 1.4,
      centerLat + Math.sin(angle) * radius,
      (i + seed * 3) * 2 + 8
    ]);
  }
  return coords;
}

function renderTrack(payload) {
  viewer.entities.removeAll();
  const coords = payload.coordinates || [];
  if (coords.length < 2) return;

  const positions = coords.map(c => Cesium.Cartesian3.fromDegrees(c[0], c[1], c[2] || 8));
  const accent = hashHue(payload.id || 'track');

  viewer.entities.add({
    polyline: {
      positions,
      width: 14,
      material: new Cesium.PolylineGlowMaterialProperty({ glowPower: 0.25, color: accent.withAlpha(0.85) })
    }
  });

  viewer.entities.add({
    corridor: {
      positions,
      width: 28,
      height: 40,
      material: accent.withAlpha(0.35)
    }
  });

  viewer.flyTo(viewer.entities, {
    duration: 1.8,
    offset: new Cesium.HeadingPitchRange(0, Cesium.Math.toRadians(-45), 0)
  });
}

function renderGallery(sessions) {
  viewer.entities.removeAll();
  sessions.forEach((session, index) => {
    const coords = session.coordinates || [];
    if (coords.length < 2) return;
    const positions = coords.map(c => Cesium.Cartesian3.fromDegrees(c[0], c[1], c[2] || 8));
    const accent = hashHue(session.id || String(index));
    viewer.entities.add({
      polyline: {
        positions,
        width: 8,
        material: new Cesium.PolylineGlowMaterialProperty({ glowPower: 0.15, color: accent.withAlpha(0.75) })
      }
    });
  });
  viewer.flyTo(viewer.entities, { duration: 2.2, offset: new Cesium.HeadingPitchRange(0, Cesium.Math.toRadians(-55), 0) });
}

const demoTrack = {
  id: 'demo-berlin',
  coordinates: generateLoop(13.405, 52.52, 0)
};

const demoGallery = [
  { id: 'day-1', coordinates: generateLoop(13.405, 52.52, 0) },
  { id: 'day-2', coordinates: generateLoop(13.42, 52.515, 1) },
  { id: 'day-3', coordinates: generateLoop(13.39, 52.525, 2) }
];

document.getElementById('btnTrack').addEventListener('click', () => renderTrack(demoTrack));
document.getElementById('btnGallery').addEventListener('click', () => renderGallery(demoGallery));

renderTrack(demoTrack);
