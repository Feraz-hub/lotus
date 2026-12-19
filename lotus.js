"use strict";

const find = selector => document.querySelector(selector);
const canvas = find("#flower");
const film = find("#film");
const music = find("#score");
const pause = find("#pause");
const replay = find("#replay");
const sound = find("#sound");
const notice = find("#notice");
const reduce = matchMedia("(prefers-reduced-motion: reduce)");
const message = [find(".line"), find(".name"), find(".ornament")];
const entry = [6.97, 7.9, 8.68];
const still = find(".still");

function drawSky() {
  const sky = find("#sky");
  const ratio = Math.min(2, devicePixelRatio);
  const width = sky.width = Math.floor(innerWidth * ratio);
  const height = sky.height = Math.floor(innerHeight * ratio);
  const ctx = sky.getContext("2d");
  let seed = 445;
  function random() {
    seed = Math.imul(48271, seed) >>> 0;
    return seed / 4294967296;
  }
  for (let i = 0; i < Math.min(900, innerWidth * innerHeight / 1750); i++) {
    const x = random() * width;
    const y = random() * height;
    const r = (.24 + .88 * random() ** 4) * ratio;
    ctx.fillStyle = i % 2 ? "#ffbc76" : "#ffa8bb";
    ctx.globalAlpha = .08 + .48 * random() ** 3;
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();
  }
}

async function createFlower() {
  const gl = canvas.getContext("webgl2", {
    alpha: false, depth: false, stencil: false, antialias: false, powerPreference: "low-power"
  });
  if (!gl) throw Error("WebGL 2 is unavailable");
  const loadImage = async url => {
    const image = new Image();
    image.src = url;
    await image.decode();
    return image;
  };
  const [source, words, wing] = await Promise.all([
    fetch("lotus.glsl").then(r => {
      if (!r.ok) throw Error("Missing shaders");
      return r.text();
    }), loadImage("assets/words.png"), loadImage("assets/wing.png")
  ]);
  const sections = Object.fromEntries(source.split("// :: ").slice(1).map(part => {
    const divider = part.indexOf("\n");
    return [part.slice(0, divider).trim(), part.slice(divider + 1)];
  }));
  function program(label) {
    const result = gl.createProgram();
    for (const kind of ["Vertex","Fragment"]) {
      const shader = gl.createShader(kind === "Vertex" ? gl.VERTEX_SHADER : gl.FRAGMENT_SHADER);
      const header = "#version 300 es\nprecision highp float;\nprecision highp int;\n";
      gl.shaderSource(shader, header + sections.shared + sections[label + kind]);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(shader));
      gl.attachShader(result, shader);
      gl.deleteShader(shader);
    }
    gl.linkProgram(result);
    if (!gl.getProgramParameter(result, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(result));
    gl.useProgram(result);
    const uniform = name => gl.getUniformLocation(result, name);
    const time = uniform("playhead");
    const size = uniform("resolution");
    return {
      use(t) {
        gl.useProgram(result);
        gl.uniform1f(time, t);
        gl.uniform2f(size, canvas.width, canvas.height);
      },
      uniform
    };
  }

  function grid(columns) {
    const indices = [];
    for (let y = 0; y < columns - 1; y++) {
      for (let x = 0; x < columns - 1; x++) {
        const i = x + y * columns;
        indices.push(i, i + 1, i + columns, i + columns, i + 1, i + columns + 1);
      }
    }
    const buffer = gl.createBuffer();
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, buffer);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, new Uint16Array(indices), gl.STATIC_DRAW);
    return { buffer, columns, length: indices.length };
  }
  const petals = grid(37);
  const stamens = grid(11);
  const flower = program("flower");
  const part = flower.uniform("part");
  const columns = flower.uniform("columns");
  const dust = program("dust");
  const screen = program("screen");
  const layers = [10, 9, 8, 7, 164, 1];
  function texture(name, unit, image) {
    const map = gl.createTexture();
    gl.uniform1i(screen.uniform(name), unit);
    gl.activeTexture(gl.TEXTURE0 + unit);
    gl.bindTexture(gl.TEXTURE_2D, map);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR_MIPMAP_LINEAR);
    if (image) {
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image);
      gl.generateMipmap(gl.TEXTURE_2D);
    }
    return map;
  }
  texture("words", 1, words);
  texture("wing", 2, wing);
  const scene = texture("scene", 0);
  const frame = gl.createFramebuffer();
  const depth = gl.createRenderbuffer();
  gl.bindFramebuffer(gl.FRAMEBUFFER, frame);
  gl.bindRenderbuffer(gl.RENDERBUFFER, depth);
  gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, scene, 0);
  gl.framebufferRenderbuffer(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.RENDERBUFFER, depth);
  function size() {
    const pixels = Math.max(860, Math.min(1600, canvas.clientWidth * Math.max(1.55, devicePixelRatio)));
    canvas.width = Math.round(pixels / 5) * 5;
    canvas.height = canvas.width / 5 * 4;
    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, canvas.width, canvas.height, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
    gl.renderbufferStorage(gl.RENDERBUFFER, gl.DEPTH_COMPONENT24, canvas.width, canvas.height);
  }
  canvas.hidden = false;
  size();
  if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) throw Error("Framebuffer unavailable");
  gl.blendFunc(gl.SRC_ALPHA, gl.ONE);
  function draw(t) {
    gl.bindFramebuffer(gl.FRAMEBUFFER, frame);
    gl.disable(gl.BLEND);
    gl.enable(gl.DEPTH_TEST);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    flower.use(t);
    for (const [index, instances] of layers.entries()) {
      const mesh = index === 4 ? stamens : petals;
      gl.uniform1i(part, index);
      gl.uniform1i(columns, mesh.columns);
      gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, mesh.buffer);
      gl.drawElementsInstanced(gl.TRIANGLES, mesh.length, gl.UNSIGNED_SHORT, 0, instances);
    }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    gl.disable(gl.DEPTH_TEST);
    gl.generateMipmap(gl.TEXTURE_2D);
    screen.use(t);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    gl.enable(gl.BLEND);
    dust.use(t);
    gl.drawArrays(gl.POINTS, 0, t < 5.1 ? 15200 : 2600);
  }
  return { draw, size };
}

let renderer;
let clock = reduce.matches ? 21 : 0;
let stopped = reduce.matches;
let atEnd = reduce.matches;
let lastFrame = 0;
let animation = 0;
let usingVideo = false;
let musicOn = false;
let ready = false;

function setLabel(button, text) {
  button.title = text;
  button.setAttribute("aria-label", text);
}
function updateButtons() {
  pause.classList.toggle("paused", stopped);
  setLabel(pause, stopped ? (atEnd ? "Play bloom" : "Resume bloom") : "Pause bloom");
  sound.setAttribute("aria-pressed", String(musicOn));
  setLabel(sound, musicOn ? "Mute music" : "Play music");
}
function reveal(t) {
  for (let i = 0; i < message.length; i++) {
    const x = Math.max(0, Math.min(1, (t-entry[i]) / 1.23));
    const amount = x*x*(3-2*x);
    message[i].style.opacity = amount;
    message[i].style.transform = "translateY(" + (1 - amount)*.42 + "em)";
  }
}
function requestFrame() {
  cancelAnimationFrame(animation);
  if (!document.hidden && !stopped) animation = requestAnimationFrame(tick);
}
function tick(now) {
  const delta = lastFrame ? (now-lastFrame)/1000 : 0;
  if (!usingVideo && lastFrame && delta < (clock > 21 ? .039 : .015)) {
    requestFrame();
    return;
  }
  lastFrame = now;
  const previous = clock;
  clock = usingVideo ? film.currentTime : clock + Math.min(.15, delta);
  if (!usingVideo) renderer.draw(clock);
  if (previous <= 9.98) reveal(clock);
  requestFrame();
}
async function playFilm() {
  try {
    film.muted = true;
    await film.play();
    film.hidden = false;
    still.hidden = true;
    requestFrame();
  } catch {
    stopped = atEnd = true;
    clock = 21;
    film.hidden = true;
    still.hidden = false;
    reveal(21);
    updateButtons();
  }
}
function videoFallback() {
  usingVideo = true;
  canvas.hidden = true;
  still.hidden = false;
  film.src = "assets/Minaye.mp4";
  if (clock > 0 && clock < 21) film.currentTime = clock;
  if (!stopped) playFilm();
  else reveal(21);
}
film.addEventListener("ended", () => {
  stopped = atEnd = true;
  clock = 21;
  reveal(21);
  updateButtons();
});
function restart() {
  stopped = atEnd = false;
  clock = 0;
  lastFrame = 0;
  reveal(0);
  updateButtons();
  if (musicOn) music.currentTime = 0;
  if (usingVideo) {
    film.currentTime = 0;
    playFilm();
  } else requestFrame();
}
sound.addEventListener("click", async () => {
  notice.textContent = "";
  if (musicOn) {
    music.pause();
    musicOn = false;
  } else {
    try {
      music.volume = .64;
      await music.play();
      musicOn = true;
    } catch {
      notice.textContent = "Music couldn’t start. Tap the speaker to try again.";
    }
  }
  updateButtons();
});
replay.addEventListener("click", restart);
pause.addEventListener("click", () => {
  if (stopped && atEnd) return restart();
  stopped = !stopped;
  lastFrame = 0;
  if (stopped) {
    film.pause();
    cancelAnimationFrame(animation);
  } else if (usingVideo) playFilm();
  else requestFrame();
  updateButtons();
});
document.addEventListener("visibilitychange", () => {
  if (!ready) return;
  lastFrame = 0;
  if (document.hidden) {
    cancelAnimationFrame(animation);
    if (usingVideo) film.pause();
    if (musicOn) music.pause();
    return;
  }
  if (!stopped && usingVideo) playFilm();
  else requestFrame();
  if (musicOn) music.play().catch(() => { musicOn = false; updateButtons(); });
});
window.addEventListener("resize", () => {
  drawSky();
  if (renderer && !usingVideo) {
    renderer.size();
    renderer.draw(clock);
  }
});
canvas.addEventListener("webglcontextlost", () => {
  if (!usingVideo) videoFallback();
});
async function start() {
  drawSky();
  try {
    renderer = await createFlower();
    renderer.draw(clock);
    still.hidden = true;
    reveal(clock);
    requestFrame();
  } catch (err) {
    console.info("Using the rendered film.", err.message);
    videoFallback();
  }
  ready = true;
  document.documentElement.classList.remove("preparing");
  updateButtons();
  find(".controls").hidden = false;
}
start();
