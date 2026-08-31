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

uniform sampler2D uImage;
uniform vec2 uImageSize;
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
  vec4 color = texture(uImage, coverUv(uv, uImageSize, uPlaneSize));

  if (uReducedMotion > 0.5 || abs(uDirection) < 0.01 || t < 0.001) {
    fragColor = color;
    return;
  }

  float wave = sin(uv.y * PI);
  float strength = t * uAmplitude;
  float inset = t * 0.04;
  float visible = 1.0;

  if (uDirection > 0.0) {
    // "(" clip on the left: middle sticks out, top/bottom cut in.
    float left = inset + (1.0 - wave) * strength;
    visible = step(left, uv.x);
  } else {
    // ")" clip on the right.
    float right = 1.0 - inset - (1.0 - wave) * strength;
    visible = step(uv.x, right);
  }

  fragColor = color * visible;
}
`;
