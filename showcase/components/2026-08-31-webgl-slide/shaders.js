export const vertexShader = `#version 300 es
in vec2 aPosition;
out vec2 vUv;

void main() {
  vUv = aPosition * 0.5 + 0.5;
  gl_Position = vec4(aPosition, 0.0, 1.0);
}
`;

export const fragmentShader = `#version 300 es
precision highp float;

in vec2 vUv;
out vec4 fragColor;

uniform sampler2D uCurrent;
uniform sampler2D uNext;
uniform vec2 uCurrentSize;
uniform vec2 uNextSize;
uniform vec2 uPlaneSize;
uniform float uProgress;
uniform float uAmplitude;
uniform float uDirection;
uniform float uReducedMotion;

const float PI = 3.14159265359;

vec2 coverUv(vec2 uv, vec2 imageSize, vec2 planeSize) {
  float planeAspect = planeSize.x / max(planeSize.y, 1.0);
  float imageAspect = imageSize.x / max(imageSize.y, 1.0);
  vec2 mapped = uv;

  if (imageAspect > planeAspect) {
    float scale = planeAspect / imageAspect;
    mapped.x = uv.x * scale + (1.0 - scale) * 0.5;
  } else {
    float scale = imageAspect / planeAspect;
    mapped.y = uv.y * scale + (1.0 - scale) * 0.5;
  }

  return mapped;
}

void main() {
  vec2 uv = vUv;
  float t = clamp(uProgress, 0.0, 1.0);
  vec4 currentColor = texture(uCurrent, coverUv(uv, uCurrentSize, uPlaneSize));
  vec4 nextColor = texture(uNext, coverUv(uv, uNextSize, uPlaneSize));

  if (uReducedMotion > 0.5) {
    fragColor = mix(currentColor, nextColor, t);
    return;
  }

  float wave = sin(uv.y * PI);
  float strength = sin(t * PI) * uAmplitude;
  float useNext;

  if (uDirection >= 0.0) {
    // Forward: next reveals from the left, current keeps a "(" clip.
    float edge = t - wave * strength;
    useNext = step(uv.x, edge);
  } else {
    // Backward: next reveals from the right, current keeps a ")" clip.
    float edge = (1.0 - t) + wave * strength;
    useNext = step(edge, uv.x);
  }

  fragColor = mix(currentColor, nextColor, useNext);
}
`;
