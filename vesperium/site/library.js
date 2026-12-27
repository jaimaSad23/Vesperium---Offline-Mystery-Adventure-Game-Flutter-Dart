'use strict';

// The moving library. Every light, glyph and visitor here repeats the
// drawing code of the game itself: scenes are 2000 by 900, and t runs from
// 0 to 1 and loops.

const WIDE = 2000;
const TALL = 900;
const LOOP = 75000;
const TURN = Math.PI * 2;
const { sin, cos, min, max, PI } = Math;

const root = document.documentElement;
const calm = matchMedia('(prefers-reduced-motion: reduce)');
let paused = calm.matches;
try { paused = paused || localStorage.getItem('still') === 'yes'; } catch { /* private window */ }

const picture = (name) => {
  const image = new Image();
  image.src = `live/${name}.webp`;
  return image;
};
const ready = (image) => image.complete && image.naturalWidth > 0;

/** Rises from 0 to 1 and back between two moments. */
const swell = (t, start, end) => (t <= start || t >= end ? 0 : sin(((t - start) / (end - start)) * PI));
const ease = (p) => (p < 0.5 ? 4 * p ** 3 : 1 - (2 - 2 * p) ** 3 / 2);

function randomFrom(seed) {
  let v = (seed * 7919) % 2147483647;
  return () => (v = (v * 16807) % 2147483647) / 2147483647;
}

// Each glow is painted once and then stamped, which is far cheaper.
const stamps = new Map();
function stamp(colour) {
  if (!stamps.has(colour)) {
    const tile = document.createElement('canvas');
    tile.width = tile.height = 128;
    const pen = tile.getContext('2d');
    const light = pen.createRadialGradient(64, 64, 0, 64, 64, 64);
    light.addColorStop(0, `rgba(${colour},1)`);
    light.addColorStop(0.42, `rgba(${colour},0.36)`);
    light.addColorStop(1, `rgba(${colour},0)`);
    pen.fillStyle = light;
    pen.fillRect(0, 0, 128, 128);
    stamps.set(colour, tile);
  }
  return stamps.get(colour);
}
function glow(pen, x, y, across, colour, strength, up = across, blend = 'lighter') {
  if (strength <= 0) return;
  pen.globalCompositeOperation = blend;
  pen.globalAlpha = min(1, strength);
  pen.drawImage(stamp(colour), x - across, y - up, across * 2, up * 2);
  pen.globalAlpha = 1;
  pen.globalCompositeOperation = 'source-over';
}

const AMBER = '255,185,94';
const CANDLE = '255,216,144';
const VIOLET = '154,108,255';
const MOON = '140,155,224';

const glyphs = Array.from({ length: 12 }, (_, i) => {
  const next = randomFrom(i * 31 + 5);
  const path = new Path2D('M0 -5V5');
  for (let n = 0; n < 3; n++) {
    const y = -4 + Math.floor(next() * 4) * 2.6;
    const side = next() < 0.5 ? 1 : -1;
    path.moveTo(0, y);
    if (next() < 0.5) path.quadraticCurveTo(side * 5, y - 1, side * 3.4, y + 3.4);
    else path.lineTo(side * 3.6, y - 2.2);
  }
  return path;
});
function glyph(pen, i, x, y, angle, size, colour, strength) {
  if (strength <= 0) return;
  pen.save();
  pen.translate(x, y);
  pen.rotate(angle);
  pen.scale(size, size);
  pen.lineCap = 'round';
  pen.strokeStyle = `rgb(${colour})`;
  pen.globalAlpha = strength * 0.34;
  pen.lineWidth = 4;
  pen.stroke(glyphs[i % 12]);
  pen.globalAlpha = strength * 0.95;
  pen.lineWidth = 1.15;
  pen.stroke(glyphs[i % 12]);
  pen.restore();
}

const coat = new Path2D('M-64 0Q-62 -144 -36 -158L-25 -170L-18 -176Q-23 -187 -21 -198Q-36 -199 -45 -206Q-34 -208 -21 -213Q-20 -238 0 -236Q20 -238 21 -213Q34 -208 45 -206Q36 -199 21 -198Q23 -187 18 -176L25 -170L36 -158Q62 -144 64 0Z');
function visitor(pen, x, base, size, strength) {
  if (strength <= 0) return;
  pen.save();
  pen.translate(x, base);
  pen.scale(size, size);
  pen.fillStyle = `rgba(5,7,15,${strength})`;
  pen.fill(coat);
  pen.strokeStyle = `rgba(185,196,255,${strength * 0.4})`;
  pen.lineWidth = 1.5;
  pen.stroke(coat);
  pen.restore();
}

const grains = (() => {
  const next = randomFrom(17);
  return Array.from({ length: 54 }, () => [next() * TALL, next() * WIDE, next(), 0.9 + next() * 1.8]);
})();
function dust(pen, t, rise) {
  pen.fillStyle = 'rgb(255,233,188)';
  for (const [from, across, phase, size] of grains) {
    const y = (from - t * TALL * rise + TALL * 8) % TALL;
    const shimmer = 0.5 + 0.5 * sin((t * 9 + phase) * TURN);
    pen.globalAlpha = (0.12 + 0.5 * shimmer) * sin((y / TALL) * PI);
    pen.beginPath();
    pen.arc(across + sin((t * 4 + phase) * TURN) * 30, y, size, 0, TURN);
    pen.fill();
  }
  pen.globalAlpha = 1;
}
function mist(pen, t, colour) {
  for (let i = 0; i < 6; i++) {
    const sway = sin((t * (1 + (i % 2)) + i * 0.17) * TURN) * 110;
    glow(pen, 120 + i * 352 + sway, 884, 360, colour, 0.2, 68, 'source-over');
  }
}

/** The arched door of light that opens every room in the game. */
function doorway(wide, tall, progress) {
  const open = ease(progress);
  const widest = wide * 0.62;
  const half = wide * 0.012 + (widest - wide * 0.012) * open;
  const height = tall * 0.5 + (tall * 1.06 + widest - tall * 0.5) * open;
  const shoulder = tall - height + half;
  const path = new Path2D();
  path.moveTo(wide / 2 - half, tall);
  path.lineTo(wide / 2 - half, shoulder);
  path.arc(wide / 2, shoulder, half, PI, TURN);
  path.lineTo(wide / 2 + half, tall);
  path.closePath();
  return path;
}
function doorLight(pen, path, light) {
  for (const [colour, width, strength] of [['180,140,255', 26, 0.22], ['242,217,160', 10, 0.4], ['255,243,208', 2.5, 1]]) {
    pen.strokeStyle = `rgba(${colour},${strength * light})`;
    pen.lineWidth = width;
    pen.stroke(path);
  }
}

/** A canvas showing part of a scene. It rests while nobody can see it. */
class Stage {
  constructor(canvas, focus) {
    this.canvas = canvas;
    this.pen = canvas.getContext('2d');
    this.focus = focus; // the part of the scene to keep in view: 0 left, 1 right
    this.seen = false;
    this.look = { x: 0, y: 0 };
    this.aim = { x: 0, y: 0 };
    this.bursts = [];
    new ResizeObserver(() => { this.fit(); this.frame(performance.now()); }).observe(canvas);
    new IntersectionObserver(([it]) => { this.seen = it.isIntersecting; wake(); }).observe(canvas);
    canvas.addEventListener('pointerdown', (event) => {
      if (paused) return;
      const at = this.place(event);
      this.bursts.push({ ...at, began: performance.now() });
      if (this.bursts.length > 6) this.bursts.shift();
    });
  }

  fit() {
    const box = this.canvas.getBoundingClientRect();
    const dots = min(devicePixelRatio || 1, 1.5, 2400 / max(1, box.width));
    this.canvas.width = max(1, Math.round(box.width * dots));
    this.canvas.height = max(1, Math.round(box.height * dots));
    // Slightly larger than needed, so the view can lean without an edge.
    this.scale = max(this.canvas.width / WIDE, this.canvas.height / TALL) * 1.025;
  }

  get offset() {
    const spareX = this.canvas.width - WIDE * this.scale;
    const spareY = this.canvas.height - TALL * this.scale;
    const lean = this.scale * 22;
    return {
      x: min(0, max(spareX, spareX * this.focus - this.look.x * lean)),
      y: min(0, max(spareY, spareY / 2 - this.look.y * lean * 0.5)),
    };
  }

  place(event) {
    const box = this.canvas.getBoundingClientRect();
    const dots = this.canvas.width / box.width;
    const { x, y } = this.offset;
    return {
      x: ((event.clientX - box.left) * dots - x) / this.scale,
      y: ((event.clientY - box.top) * dots - y) / this.scale,
    };
  }

  /** Points the pen at the scene, so that it draws in scene units. */
  enter() {
    const { x, y } = this.offset;
    this.pen.setTransform(this.scale, 0, 0, this.scale, x, y);
  }
  leave() { this.pen.setTransform(1, 0, 0, 1, 0, 0); }

  settle() {
    this.look.x += (this.aim.x - this.look.x) * 0.06;
    this.look.y += (this.aim.y - this.look.y) * 0.06;
  }

  /** Letters thrown up where the visitor touched. */
  sparks(now) {
    const pen = this.pen;
    this.bursts = this.bursts.filter((it) => now - it.began < 1500);
    for (const { x, y, began } of this.bursts) {
      const p = (now - began) / 1500;
      const fade = 1 - p;
      glow(pen, x, y, 90, '255,226,163', fade * fade * 0.8);
      pen.strokeStyle = `rgba(242,217,160,${fade * 0.8})`;
      pen.lineWidth = 1.6;
      pen.beginPath();
      pen.arc(x, y, 10 + sin((p * PI) / 2) * 60, 0, TURN);
      pen.stroke();
      for (let i = 0; i < 12; i++) {
        const angle = (i * PI) / 6 + 0.3;
        const reach = 14 + (70 + (i % 3) * 30) * sin((p * PI) / 2);
        glyph(pen, i, x + cos(angle) * reach, y + sin(angle) * reach - p * 50, angle + p * 2, 1.6, i % 2 ? '180,140,255' : '255,226,163', fade);
      }
    }
  }
}

// ---------------------------------------------------------------- the library

class Library extends Stage {
  constructor(canvas) {
    super(canvas, 0);
    this.view = picture('window');
    this.room = picture('library');
    this.lit = picture('library_lit');
    this.lantern = { x: 1330, y: 420 };
    this.led = 0; // when the visitor last moved the lantern
    this.pool = document.createElement('canvas');
    this.pool.width = this.pool.height = 460;
    this.beam = document.createElement('canvas');
    this.beam.width = this.beam.height = 460;
    const pen = this.beam.getContext('2d');
    const light = pen.createRadialGradient(230, 230, 0, 230, 230, 230);
    light.addColorStop(0, '#FFFF');
    light.addColorStop(0.45, '#FFFE');
    light.addColorStop(1, '#FFF0');
    pen.fillStyle = light;
    pen.fillRect(0, 0, 460, 460);
    const hero = canvas.closest('.hero');
    hero.addEventListener('pointermove', (event) => {
      const box = canvas.getBoundingClientRect();
      this.aim = { x: ((event.clientX - box.left) / box.width) * 2 - 1, y: ((event.clientY - box.top) / box.height) * 2 - 1 };
      this.wish = this.place(event);
      this.led = performance.now();
    });
    hero.addEventListener('pointerleave', () => { this.aim = { x: 0, y: 0 }; });
    for (const image of [this.view, this.room, this.lit]) image.addEventListener('load', () => this.frame(performance.now()));
    this.room.addEventListener('error', () => root.classList.remove('alive'));
  }

  fit() {
    super.fit();
    // On a phone the desk, the window and the door matter most.
    const shown = this.canvas.width / (WIDE * this.scale);
    this.focus = shown < 0.6 ? min(1, max(0, (0.31 - shown / 2) / (1 - shown))) : 0;
  }

  frame(now) {
    if (!this.scale || !ready(this.room) || !ready(this.view)) return;
    const pen = this.pen;
    const { width, height } = this.canvas;
    this.opened ??= now;
    const opening = paused ? 1 : min(1, (now - this.opened) / 2000);
    const t = paused ? 0.2 : (0.18 + now / LOOP) % 1;
    this.settle();
    this.leave();
    pen.fillStyle = '#060914';
    pen.fillRect(0, 0, width, height);
    pen.save();
    const door = opening < 1 && doorway(width, height, opening);
    if (door) pen.clip(door);
    this.enter();
    this.outside(pen, t);
    pen.drawImage(this.room, 0, 0, WIDE, TALL);
    if (!paused) this.carry(pen, now);
    this.inside(pen, t);
    this.sparks(now);
    pen.restore();
    this.leave();
    if (door) doorLight(pen, door, sin(opening * PI));
  }

  outside(pen, t) {
    // The view is further away than the room, so it leans less.
    pen.save();
    pen.beginPath();
    pen.rect(300, 60, 520, 660);
    pen.clip();
    pen.translate(this.look.x * 14, this.look.y * 6);
    pen.drawImage(this.view, 280, 40, 560, 700);

    const x = 330 + t * 460;
    const y = 584 + sin(t * TURN * 9) * 1.2;
    const shown = min(1, sin(t * PI) * 4);
    pen.globalAlpha = shown;
    pen.fillStyle = '#070A18';
    pen.fill(new Path2D(`M${x - 26} ${y}H${x + 26}L${x + 20} ${y + 8}H${x - 21}ZM${x - 14} ${y - 8}H${x + 10}V${y}H${x - 14}Z`));
    pen.globalAlpha = 1;
    for (let i = 0; i < 3; i++) {
      glow(pen, x - 9 + i * 8, y - 4, 14, '255,200,112', 0.5 * shown);
      glow(pen, x - 9 + i * 8, y - 4, 3, '255,240,204', shown);
    }
    for (const start of [0.25, 0.47, 0.83]) {
      const fall = swell(t, start, start + 0.02);
      if (!fall) continue;
      const along = (t - start) / 0.02;
      pen.strokeStyle = `rgba(255,255,255,${fall * 0.8})`;
      pen.lineWidth = 1.6;
      pen.beginPath();
      pen.moveTo(400 + along * 170, 130 + along * 70);
      pen.lineTo(340 + along * 170, 105 + along * 70);
      pen.stroke();
    }
    // For a few seconds in each loop, someone is standing outside.
    visitor(pen, 482, 700, 1, swell(t, 0.52, 0.72) * 0.9);
    pen.restore();
  }

  /** The visitor's lantern shows the shelves as they are in the light. */
  carry(pen, now) {
    if (!ready(this.lit)) return;
    if (now - this.led > 5000 || !this.wish) {
      this.wish = { x: 1420 + sin(now / 5200) * 330, y: 430 + sin(now / 3700) * 190 };
    }
    this.lantern.x += (this.wish.x - this.lantern.x) * 0.07;
    this.lantern.y += (this.wish.y - this.lantern.y) * 0.07;
    const { x, y } = this.lantern;
    const reach = 230;
    const pool = this.pool.getContext('2d');
    pool.globalCompositeOperation = 'copy';
    pool.drawImage(this.lit, reach - x, reach - y);
    pool.globalCompositeOperation = 'destination-in';
    pool.drawImage(this.beam, 0, 0, reach * 2, reach * 2);
    // The window is clear in this picture, so the view still shows through.
    pen.drawImage(this.pool, x - reach, y - reach);
    glow(pen, x, y, reach * 1.2, AMBER, 0.3 + 0.02 * sin(now / 90) + 0.02 * sin(now / 37));
  }

  inside(pen, t) {
    pen.globalCompositeOperation = 'lighter';
    for (let i = 0; i < 4; i++) {
      const x = 392 + i * 88;
      const strength = 0.055 + 0.03 * sin((t * (2 + i) + i * 0.23) * TURN);
      const beam = pen.createLinearGradient(0, 300, 0, 900);
      beam.addColorStop(0, 'rgba(185,196,255,0)');
      beam.addColorStop(0.3, `rgba(185,196,255,${strength})`);
      beam.addColorStop(1, 'rgba(185,196,255,0)');
      pen.fillStyle = beam;
      pen.beginPath();
      pen.moveTo(x, 320);
      pen.lineTo(x + 56, 320);
      pen.lineTo(x - 90, 900);
      pen.lineTo(x - 230, 900);
      pen.fill();
    }
    pen.globalCompositeOperation = 'source-over';

    glow(pen, 792, 560, 210, AMBER, 0.34 + 0.05 * sin(t * TURN * 47) + 0.035 * sin(t * TURN * 113 + 1));
    glow(pen, 580, 664, 170, CANDLE, 0.2 + 0.08 * sin(t * TURN * 6));
    glow(pen, 920, 580, 126, VIOLET, 0.38 + 0.24 * sin(t * TURN * 9), 300);
    for (let i = 0; i < 6; i++) {
      const sway = sin((t * (1 + (i % 2)) + i * 0.17) * TURN) * 90;
      glow(pen, 120 + i * 190 + sway, 872, 270, i % 2 ? '142,107,208' : MOON, 0.17, 54, 'source-over');
    }

    // Writing that leaves the open book and drifts away.
    for (let i = 0; i < 34; i++) {
      const life = (t * 5 + i / 34) % 1;
      const spin = (life * 1.3 + i * 0.37) * TURN;
      const x = 580 + sin(spin) * (16 + life * 112) + life * life * 130;
      const tint = [255 - 75 * life, 226 - 86 * life, 163 + 92 * life].map(Math.round).join();
      glyph(pen, i, x, 644 - life * 440, sin(spin) * 0.6, 1.1 + life * 1.1, tint, min(1, life * 7) * (1 - life * life));
    }
    dust(pen, t, 2);
  }
}

// ------------------------------------------------------------------ the rooms

// Lights are x, y, radius, colour, strength and beats in one loop.
const ROOMS = {
  vestibule: {
    lights: [[1000, 122, 190, AMBER, 0.34, 41], [1520, 480, 150, '142,99,232', 0.2, 6]],
    mist: MOON,
    life(pen, t) {
      pen.save();
      pen.beginPath();
      pen.arc(1000, 354, 134, PI, TURN);
      pen.clip();
      const shown = swell(t, 0.3, 0.44);
      visitor(pen, 850 + ((t - 0.3) / 0.14) * 300, 424, 0.78, min(1, shown * 2) * 0.8);
      const next = randomFrom(23);
      pen.strokeStyle = 'rgba(230,236,255,0.6)';
      pen.lineWidth = 1.6;
      pen.beginPath();
      for (let i = 0; i < 34; i++) {
        const x = 866 + next() * 268;
        const speed = 40 + Math.floor(next() * 12);
        const y = 214 + ((next() + t * speed) % 1) * 146;
        pen.moveTo(x, y);
        pen.lineTo(x - 2, y + 13);
      }
      pen.stroke();
      pen.restore();
      glow(pen, 754, 283, 60, '255,226,163', swell(t, 0.62, 0.72) * 0.8);
    },
  },
  reading: {
    lights: [[1565, 500, 170, VIOLET, 0.32, 7], [485, 566, 130, CANDLE, 0.26, 5]],
    mist: MOON,
    life(pen, t) {
      visitor(pen, 250 + ((t - 0.2) / 0.36) * 520, 316, 0.5, min(1, swell(t, 0.2, 0.56) * 3) * 0.78);
      const lamp = swell(t, 0.66, 0.82);
      glow(pen, 1011, 676, 120, '143,240,200', lamp * 0.7);
      glow(pen, 1011, 664, 34, '255,255,255', lamp * 0.7);
    },
  },
  catalogue: {
    lights: [[760, 122, 170, AMBER, 0.26, 37], [1220, 122, 170, AMBER, 0.26, 43]],
    mist: '111,168,152',
    life(pen, t) {
      const open = min(1, swell(t, 0.24, 0.62) * 1.8);
      if (open <= 0) return;
      const top = 270 + open * 15;
      pen.fillStyle = '#05070F';
      pen.fillRect(1129, 270, 62, 35);
      glow(pen, 1160, 268, 120, '180,140,255', open * 0.8);
      pen.save();
      pen.translate(1160, 279 - open * 24);
      pen.rotate(sin(t * TURN * 6) * 0.05);
      pen.fillStyle = '#F1E7CF';
      pen.fillRect(-18, -17, 36, 34);
      pen.fillStyle = '#9A8B70';
      pen.fillRect(-12, -7, 24, 2);
      pen.fillRect(-12, 1, 24, 2);
      pen.restore();
      pen.fillStyle = '#7A4D37';
      pen.fillRect(1129, top, 62, 35);
      pen.fillStyle = '#E6D7B2';
      pen.fillRect(1145, top + 8, 30, 11);
      pen.fillStyle = '#E6C079';
      pen.beginPath();
      pen.arc(1160, top + 27, 3, 0, TURN);
      pen.fill();
    },
  },
  bindery: {
    lights: [[1662, 580, 260, '255,122,44', 0.42, 59], [1120, 552, 190, AMBER, 0.26, 31]],
    mist: '184,120,80',
    life(pen, t) {
      visitor(pen, 1430, 702, 1.62 * (1 + 0.02 * sin(t * TURN * 53)), swell(t, 0.24, 0.46) * 0.42);
      const cups = swell(t, 0.54, 0.76);
      for (const x of [1374, 1479]) {
        glow(pen, x, 284, 44, '122,168,232', cups * 0.5);
        pen.strokeStyle = `rgba(169,200,255,${cups * 0.6})`;
        pen.lineWidth = 2;
        pen.strokeRect(x - 14, 268, 28, 34);
      }
      // Sparks from the stove.
      for (let i = 0; i < 9; i++) {
        const life = (t * 22 + i / 9) % 1;
        glow(pen, 1662 + sin(i * 9 + life * 5) * 60, 640 - life * 210, 5, '255,190,110', sin(life * PI) * 0.9);
      }
    },
  },
  study: {
    lights: [[1130, 508, 210, AMBER, 0.28, 39], [1718, 500, 210, VIOLET, 0.34, 7]],
    mist: '142,107,208',
    life(pen, t) {
      pen.lineWidth = 3;
      pen.lineCap = 'round';
      for (let i = 0; i < 3; i++) {
        const life = (t * 14 + i / 3) % 1;
        const x = 668 + sin((life + i * 0.3) * TURN) * 7;
        const y = 598 - life * 60;
        pen.strokeStyle = `rgba(230,236,255,${0.3 * sin(life * PI)})`;
        pen.stroke(new Path2D(`M${x} ${y}Q${x + 9} ${y - 14} ${x} ${y - 28}Q${x - 9} ${y - 42} ${x} ${y - 56}`));
      }
      const lights = swell(t, 0.28, 0.62);
      for (let i = 0; i < 7; i++) {
        const lost = i === 4;
        glow(pen, 1324 + i * 26, 532, lost ? 60 : 20, lost ? '180,140,255' : '255,200,112', lights * (lost ? 0.9 : 0.6));
      }
    },
  },
};

class Rooms extends Stage {
  constructor(canvas) {
    super(canvas, 0.5);
    this.at = 'vestibule';
    this.images = {};
    this.load(this.at);
    canvas.addEventListener('pointermove', (event) => {
      const box = canvas.getBoundingClientRect();
      const across = ((event.clientX - box.left) / box.width) * 2 - 1;
      this.aim = { x: across, y: ((event.clientY - box.top) / box.height) * 2 - 1 };
      this.led = performance.now();
    });
  }

  load(id) {
    if (!this.images[id]) {
      this.images[id] = picture(`room_${id}`);
      this.images[id].addEventListener('load', () => this.frame(performance.now()));
    }
    return this.images[id];
  }

  /** Opens the door to another room, or only a crack if there is no way in. */
  async go(id) {
    if (id === this.at && !this.next) return;
    if (this.next) this.at = this.next.id ?? this.at;
    this.next = null;
    if (id) {
      try { await this.load(id).decode(); } catch { /* shown when it arrives */ }
    }
    if (paused) {
      this.at = id ?? this.at;
      return this.frame(performance.now());
    }
    this.next = { id, began: performance.now() };
    wake();
  }

  draw(id, t) {
    const image = this.load(id);
    if (!ready(image)) return;
    const pen = this.pen;
    const room = ROOMS[id];
    this.enter();
    pen.drawImage(image, 0, 0, WIDE, TALL);
    room.life(pen, t);
    for (const [x, y, radius, colour, strength, beats] of room.lights) {
      glow(pen, x, y, radius, colour, strength * (0.75 + 0.25 * sin(t * TURN * beats + x)));
    }
    dust(pen, t, -1);
    mist(pen, t, room.mist);
    this.leave();
  }

  frame(now) {
    if (!this.scale) return;
    const pen = this.pen;
    const { width, height } = this.canvas;
    const t = paused ? 0 : (0.2 + now / 60000) % 1;
    if (!paused && now - (this.led ?? -9999) > 5000) this.aim = { x: sin(now / 7000), y: 0 };
    // Where only part of a room fits, looking sideways turns towards the rest.
    const shown = width / (WIDE * this.scale);
    this.settle();
    this.focus = shown < 0.9 ? 0.5 + this.look.x * 0.5 : 0.5;
    this.leave();
    pen.fillStyle = '#0A0F1E';
    pen.fillRect(0, 0, width, height);
    this.draw(this.at, t);
    if (this.next) {
      const { id, began } = this.next;
      const p = min(1, (now - began) / 1500);
      pen.fillStyle = `rgba(6,9,20,${id ? min(1, p * 2.5) * 0.94 : sin(p * PI) * 0.7})`;
      pen.fillRect(0, 0, width, height);
      const door = doorway(width, height, id ? p : 0.24 * sin(p * PI));
      if (id) {
        pen.save();
        pen.clip(door);
        this.draw(id, t);
        pen.restore();
      } else {
        pen.fillStyle = `rgba(154,108,255,${0.55 * sin(p * PI)})`;
        pen.fill(door);
      }
      doorLight(pen, door, sin(p * PI));
      if (p === 1) {
        this.at = id ?? this.at;
        this.next = null;
      }
    }
    this.enter();
    this.sparks(now);
    this.leave();
  }
}

// ------------------------------------------------------------------- the page

const library = new Library(document.getElementById('library'));
const rooms = new Rooms(document.getElementById('rooms'));
const stages = [library, rooms];

let asked = 0;
let last = 0;
function tick(now) {
  asked = 0;
  if (paused || document.hidden || !stages.some((it) => it.seen)) return;
  // About forty pictures a second is smooth, and kind to a phone's battery.
  if (now - last > 22) {
    last = now;
    for (const it of stages) if (it.seen) it.frame(now);
  }
  asked = requestAnimationFrame(tick);
}
function wake() {
  if (!asked && !paused) asked = requestAnimationFrame(tick);
}
document.addEventListener('visibilitychange', wake);

const caption = document.getElementById('caption');
const doors = [...document.querySelectorAll('[data-room]')];
for (const door of doors) {
  door.addEventListener('click', () => {
    const id = door.dataset.room;
    caption.textContent = door.dataset.says;
    if (id) for (const it of doors) it.setAttribute('aria-pressed', String(it === door));
    rooms.go(id || null);
  });
  if (door.dataset.room) door.addEventListener('pointerenter', () => rooms.load(door.dataset.room));
}

const pause = document.getElementById('pause');
function setPaused(value) {
  paused = value;
  root.classList.toggle('still', paused);
  pause.textContent = paused ? 'Let it move' : 'Hold it still';
  if (paused) for (const it of stages) it.frame(performance.now());
  wake();
}
pause.hidden = false;
pause.addEventListener('click', () => {
  setPaused(!paused);
  try { localStorage.setItem('still', paused ? 'yes' : 'no'); } catch { /* private window */ }
});
setPaused(paused);

// Lamps light one after another as the page reaches them.
const lamps = new IntersectionObserver((seen) => {
  for (const it of seen) {
    if (!it.isIntersecting) continue;
    it.target.classList.add('lit');
    lamps.unobserve(it.target);
  }
}, { rootMargin: '0px 0px -22% 0px' });
document.querySelectorAll('.facts dl > div').forEach((it) => lamps.observe(it));
