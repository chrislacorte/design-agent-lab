import { vertexShader, fragmentShader } from "./shaders.js";

const SLIDES = [
  {
    src: "./images/slide-01.jpg",
    title: "Residenz",
    body: "Ruhender Zustand: die Fassade bleibt ein volles Rechteck.",
  },
  {
    src: "./images/slide-02.jpg",
    title: "Balkone",
    body: "Beim Scrollen nach unten frisst eine C-Kurve die Kante von links.",
  },
  {
    src: "./images/slide-03.jpg",
    title: "Turm",
    body: "In der Mitte des Übergangs ist die Amplitude am stärksten.",
  },
  {
    src: "./images/slide-04.jpg",
    title: "Glas",
    body: "Zurückscrollen spiegelt den Clip — die Kurve kommt von rechts.",
  },
];

const AMPLITUDE = 0.28;
const LERP = 0.085;

const canvas = document.getElementById("gl-canvas");
const track = document.getElementById("scroll-track");
const fallback = document.getElementById("fallback");
const errorEl = document.getElementById("webgl-error");
const counterEl = document.getElementById("counter");
const titleEl = document.getElementById("caption-title");
const bodyEl = document.getElementById("caption-body");
const hintEl = document.getElementById("hint");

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
    const info = gl.getProgramInfoLog(program);
    throw new Error(info || "Program link failed");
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
  return (scrolled / maxScroll) * (SLIDES.length - 1);
}

function pad(index) {
  return String(index + 1).padStart(2, "0");
}

function updateCaption(progress) {
  const index = clamp(Math.round(progress), 0, SLIDES.length - 1);
  const slide = SLIDES[index];
  counterEl.textContent = `${pad(index)} / ${String(SLIDES.length).padStart(2, "0")}`;
  titleEl.textContent = slide.title;
  bodyEl.textContent = slide.body;
}

function showFallback(images, message) {
  fallback.hidden = false;
  fallback.src = images[0]?.src || SLIDES[0].src;
  fallback.alt = SLIDES[0].title;
  if (message) {
    errorEl.hidden = false;
    errorEl.textContent = message;
  }
  hintEl.textContent = reducedMotion ? "Bilder per Scroll" : "Scrollen";
}

async function main() {
  track.style.setProperty("--slide-count", String(SLIDES.length));

  let images;
  try {
    images = await Promise.all(SLIDES.map((slide) => loadImage(slide.src)));
  } catch (error) {
    console.error(error);
    showFallback([], "Die Bilder konnten nicht geladen werden.");
    return;
  }

  const gl = canvas.getContext("webgl2", {
    antialias: false,
    alpha: false,
    premultipliedAlpha: false,
  });

  if (!gl) {
    showFallback(images, "WebGL ist in diesem Browser nicht verfügbar. Die Slides werden ohne Kurven-Clip gezeigt.");
    bindFallbackScroll(images);
    return;
  }

  let program;
  try {
    program = createProgram(gl, vertexShader, fragmentShader);
  } catch (error) {
    console.error(error);
    showFallback(images, "Der WebGL-Shader konnte nicht kompiliert werden.");
    bindFallbackScroll(images);
    return;
  }

  const textures = images.map((image) => createTexture(gl, image));

  const buffer = gl.createBuffer();
  gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
  gl.bufferData(
    gl.ARRAY_BUFFER,
    new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]),
    gl.STATIC_DRAW
  );

  const aPosition = gl.getAttribLocation(program, "aPosition");
  const uniforms = {
    uCurrent: gl.getUniformLocation(program, "uCurrent"),
    uNext: gl.getUniformLocation(program, "uNext"),
    uCurrentSize: gl.getUniformLocation(program, "uCurrentSize"),
    uNextSize: gl.getUniformLocation(program, "uNextSize"),
    uPlaneSize: gl.getUniformLocation(program, "uPlaneSize"),
    uProgress: gl.getUniformLocation(program, "uProgress"),
    uAmplitude: gl.getUniformLocation(program, "uAmplitude"),
    uDirection: gl.getUniformLocation(program, "uDirection"),
    uReducedMotion: gl.getUniformLocation(program, "uReducedMotion"),
  };

  gl.useProgram(program);
  gl.enableVertexAttribArray(aPosition);
  gl.vertexAttribPointer(aPosition, 2, gl.FLOAT, false, 0, 0);
  gl.uniform1i(uniforms.uCurrent, 0);
  gl.uniform1i(uniforms.uNext, 1);
  gl.uniform1f(uniforms.uAmplitude, AMPLITUDE);
  gl.uniform1f(uniforms.uReducedMotion, reducedMotion ? 1 : 0);

  let smoothed = 0;
  let direction = 1;
  let lastTarget = 0;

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

  function slidePair(progress) {
    const maxIndex = SLIDES.length - 1;
    const clamped = clamp(progress, 0, maxIndex);

    if (direction >= 0) {
      const from = Math.min(Math.floor(clamped), maxIndex);
      const to = Math.min(from + 1, maxIndex);
      const t = from === to ? 0 : clamped - from;
      return { from, to, t };
    }

    const from = Math.min(Math.ceil(clamped), maxIndex);
    const to = Math.max(from - 1, 0);
    const t = from === to ? 0 : from - clamped;
    return { from, to, t };
  }

  function render() {
    resize();
    const target = getScrollProgress();
    if (target > lastTarget + 0.0005) direction = 1;
    else if (target < lastTarget - 0.0005) direction = -1;
    lastTarget = target;

    smoothed += (target - smoothed) * (reducedMotion ? 1 : LERP);

    const { from, to, t } = slidePair(smoothed);
    const currentImage = images[from];
    const nextImage = images[to];

    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, textures[from]);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, textures[to]);

    gl.uniform2f(uniforms.uCurrentSize, currentImage.naturalWidth, currentImage.naturalHeight);
    gl.uniform2f(uniforms.uNextSize, nextImage.naturalWidth, nextImage.naturalHeight);
    gl.uniform1f(uniforms.uProgress, t);
    gl.uniform1f(uniforms.uDirection, direction);

    gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
    updateCaption(smoothed);
    requestAnimationFrame(render);
  }

  window.addEventListener("resize", resize);
  resize();
  hintEl.textContent = reducedMotion ? "Scrollen (ohne Kurve)" : "Scrollen";
  requestAnimationFrame(render);
}

function bindFallbackScroll(images) {
  const onScroll = () => {
    const progress = getScrollProgress();
    const index = clamp(Math.round(progress), 0, SLIDES.length - 1);
    fallback.src = images[index].src;
    fallback.alt = SLIDES[index].title;
    updateCaption(progress);
  };
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();
}

main();
