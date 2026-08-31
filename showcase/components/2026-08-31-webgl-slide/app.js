import { vertexShader, fragmentShader } from "./shaders.js";

const PANELS = [
  {
    src: "./images/slide-01.jpg",
    title: "Residenz",
    direction: 0,
  },
  {
    src: "./images/slide-02.jpg",
    title: "Balkone",
    direction: 1,
  },
  {
    src: "./images/slide-04.jpg",
    title: "Glas",
    direction: -1,
  },
];

const AMPLITUDE = 0.32;
const LERP = 0.09;

const track = document.getElementById("scroll-track");
const errorEl = document.getElementById("webgl-error");
const hintEl = document.getElementById("hint");
const canvasNodes = [...document.querySelectorAll("canvas[data-panel]")];

const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

function clamp(value, min, max) {
  return Math.min(max, Math.max(min, value));
}

function createShader(gl, type, source) {
  const shader = gl.createShader(type);
  gl.shaderSource(shader, source);
  gl.compileShader(shader);
  if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
    const info = gl.getShaderInfoLog(shader);
    gl.deleteShader(shader);
    throw new Error(info || "Shader compile failed");
  }
  return shader;
}

function createProgram(gl, vertSrc, fragSrc) {
  const program = gl.createProgram();
  const vert = createShader(gl, gl.VERTEX_SHADER, vertSrc);
  const frag = createShader(gl, gl.FRAGMENT_SHADER, fragSrc);
  gl.attachShader(program, vert);
  gl.attachShader(program, frag);
  gl.linkProgram(program);
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
    throw new Error(gl.getProgramInfoLog(program) || "Program link failed");
  }
  return program;
}

function loadImage(src) {
  return new Promise((resolve, reject) => {
    const image = new Image();
    image.decoding = "async";
    image.onload = () => resolve(image);
    image.onerror = () => reject(new Error(`Failed to load ${src}`));
    image.src = src;
  });
}

function createTexture(gl, image) {
  const texture = gl.createTexture();
  gl.bindTexture(gl.TEXTURE_2D, texture);
  gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
  gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, true);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
  gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image);
  return texture;
}

function getScrollProgress() {
  const viewH = window.innerHeight;
  const trackHeight = track.offsetHeight;
  const maxScroll = Math.max(trackHeight - viewH, 1);
  const scrolled = clamp(-track.getBoundingClientRect().top, 0, maxScroll);
  return scrolled / maxScroll;
}

function showImageFallback(images, message) {
  canvasNodes.forEach((canvas, index) => {
    const image = document.createElement("img");
    image.className = "fallback";
    image.src = images[index]?.src || PANELS[index].src;
    image.alt = PANELS[index].title;
    canvas.replaceWith(image);
  });
  if (message) {
    errorEl.hidden = false;
    errorEl.textContent = message;
  }
}

function createPanelRenderer(canvas, image, direction) {
  const gl = canvas.getContext("webgl2", {
    antialias: true,
    alpha: true,
    premultipliedAlpha: true,
  });
  if (!gl) return null;

  const program = createProgram(gl, vertexShader, fragmentShader);
  const texture = createTexture(gl, image);
  const buffer = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
  gl.bufferData(
    gl.ARRAY_BUFFER,
    new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]),
    gl.STATIC_DRAW
  );

  const aPosition = gl.getAttribLocation(program, "aPosition");
  const uniforms = {
    uImage: gl.getUniformLocation(program, "uImage"),
    uImageSize: gl.getUniformLocation(program, "uImageSize"),
    uPlaneSize: gl.getUniformLocation(program, "uPlaneSize"),
    uProgress: gl.getUniformLocation(program, "uProgress"),
    uAmplitude: gl.getUniformLocation(program, "uAmplitude"),
    uDirection: gl.getUniformLocation(program, "uDirection"),
    uReducedMotion: gl.getUniformLocation(program, "uReducedMotion"),
  };

  gl.useProgram(program);
  gl.enableVertexAttribArray(aPosition);
  gl.vertexAttribPointer(aPosition, 2, gl.FLOAT, false, 0, 0);
  gl.enable(gl.BLEND);
  gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
  gl.uniform1i(uniforms.uImage, 0);
  gl.uniform2f(uniforms.uImageSize, image.naturalWidth, image.naturalHeight);
  gl.uniform1f(uniforms.uAmplitude, AMPLITUDE);
  gl.uniform1f(uniforms.uDirection, direction);
  gl.uniform1f(uniforms.uReducedMotion, reducedMotion ? 1 : 0);

  gl.activeTexture(gl.TEXTURE0);
  gl.bindTexture(gl.TEXTURE_2D, texture);

  function resize() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const width = Math.max(1, Math.floor(canvas.clientWidth * dpr));
    const height = Math.max(1, Math.floor(canvas.clientHeight * dpr));
    if (canvas.width !== width || canvas.height !== height) {
      canvas.width = width;
      canvas.height = height;
    }
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.uniform2f(uniforms.uPlaneSize, canvas.width, canvas.height);
  }

  return {
    render(progress) {
      resize();
      gl.clearColor(0, 0, 0, 0);
      gl.clear(gl.COLOR_BUFFER_BIT);
      gl.uniform1f(uniforms.uProgress, progress);
      gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
    },
  };
}

async function main() {
  let images;
  try {
    images = await Promise.all(PANELS.map((panel) => loadImage(panel.src)));
  } catch (error) {
    console.error(error);
    showImageFallback([], "Die Bilder konnten nicht geladen werden.");
    return;
  }

  let renderers;
  try {
    renderers = canvasNodes.map((canvas, index) =>
      createPanelRenderer(canvas, images[index], PANELS[index].direction)
    );
  } catch (error) {
    console.error(error);
    showImageFallback(images, "Der WebGL-Shader konnte nicht kompiliert werden.");
    return;
  }

  if (renderers.some((renderer) => renderer == null)) {
    showImageFallback(
      images,
      "WebGL ist in diesem Browser nicht verfügbar. Die Bilder werden ohne Kurven-Clip gezeigt."
    );
    return;
  }

  let smoothed = 0;

  function tick() {
    const target = reducedMotion ? 0 : getScrollProgress();
    smoothed += (target - smoothed) * (reducedMotion ? 1 : LERP);
    renderers.forEach((renderer) => renderer.render(smoothed));
    requestAnimationFrame(tick);
  }

  hintEl.textContent = reducedMotion ? "Ohne Bewegung" : "Scrollen";
  requestAnimationFrame(tick);
}

main();
