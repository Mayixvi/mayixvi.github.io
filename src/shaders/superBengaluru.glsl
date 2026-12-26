// SUPER BENGALURU - a monsoon evening
//
// This runs once for every pixel, many times a second, and answers one
// question: "what colour is this pixel?"
//
// p.x goes left to right, p.y goes bottom to top, and (0, 0) is the middle
// of the picture. The road starts at HORIZON.
//
// Useful pieces to take into a game: ripples() and the "Wet road" part of
// main() for puddles, and rain() for a rain overlay.

precision highp float;

uniform vec2 uResolution;  // picture size in pixels
uniform float uTime;       // seconds since the start
uniform vec2 uPointer;     // mouse position, -1 to 1
uniform float uRain;       // 0 = dry, 1 = heavy rain

const float HORIZON = -0.16;

// ---------- Small helpers ----------

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(hash(i), hash(i + vec2(1, 0)), f.x),
    mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x),
    f.y
  );
}

float fbm(vec2 p) {
  float sum = 0.0;
  float size = 0.5;
  for (int i = 0; i < 5; i++) {
    sum += size * noise(p);
    p = p * 2.03 + 17.1;
    size *= 0.5;
  }
  return sum;
}

// Shapes return a distance: negative inside, positive outside.
float box(vec2 p, vec2 halfSize) {
  vec2 d = abs(p) - halfSize;
  return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float roundBox(vec2 p, vec2 halfSize, float r) {
  return box(p, halfSize - r) - r;
}

// Turns a distance into a soft-edged mask: 1 inside, 0 outside.
float fill(float d) {
  float edge = 1.2 / uResolution.y;
  return smoothstep(edge, -edge, d);
}

// ---------- Sky ----------

vec3 sky(vec2 p) {
  float h = clamp((p.y - HORIZON) / 0.7, 0.0, 1.0);
  vec3 col = mix(vec3(1.0, 0.50, 0.24), vec3(0.72, 0.20, 0.36), smoothstep(0.0, 0.32, h));
  col = mix(col, vec3(0.16, 0.10, 0.32), smoothstep(0.22, 0.68, h));
  col = mix(col, vec3(0.04, 0.05, 0.15), smoothstep(0.6, 1.0, h));

  vec2 q = vec2(p.x * 1.4 - uTime * 0.012, p.y * 3.6);
  float cloud = fbm(q * 1.6 + fbm(q * 2.0));
  float lit = fbm(q * 1.6 + vec2(0.0, 0.35));
  vec3 cloudCol = mix(vec3(0.10, 0.07, 0.20), vec3(0.98, 0.42, 0.34), smoothstep(0.65, 0.3, lit) * (1.0 - h));
  return mix(col, cloudCol, smoothstep(0.42, 0.78, cloud) * 0.8);
}

// ---------- City ----------

// One row of tower blocks with lit windows.
void towers(inout vec3 col, vec2 p, float scale, float height, vec3 wall, float seed) {
  float x = p.x * scale + seed;
  float id = floor(x);
  float r = hash(vec2(id, seed));
  float top = HORIZON + height * (0.45 + 0.75 * r);
  float gap = 0.03 + 0.09 * hash(vec2(id, seed + 3.0));
  vec2 b = vec2((fract(x) - 0.5) / scale, p.y - (HORIZON + top) * 0.5);
  float d = box(b, vec2((0.5 - gap) / scale, (top - HORIZON) * 0.5));
  // A water tank on some roofs
  if (r > 0.45) d = min(d, box(vec2(b.x + 0.012, p.y - top - 0.008), vec2(0.010, 0.010)));
  float mask = fill(d);

  vec2 grid = vec2(p.x * 85.0, p.y * 62.0);
  vec2 cell = floor(grid);
  vec2 f = fract(grid);
  float pane = step(0.25, f.x) * step(f.x, 0.75) * step(0.3, f.y) * step(f.y, 0.78);
  float on = step(0.62, hash(cell + seed)) * step(d, -0.006);
  vec3 lamp = mix(vec3(1.0, 0.70, 0.32), vec3(0.62, 0.85, 1.0), step(0.8, hash(cell + seed + 9.0)));

  float haze = smoothstep(0.22, 0.0, p.y - HORIZON);
  vec3 body = mix(wall, vec3(0.85, 0.36, 0.32), haze * 0.35);
  col = mix(col, body + lamp * pane * on * 0.75, mask);
}

// A domed stone building inspired by the Vidhana Soudha.
float dome(vec2 p, float r) {
  float d = max(length(p * vec2(1.0, 0.92)) - r, -p.y);
  d = min(d, box(p + vec2(0.0, r * 0.18), vec2(r * 1.12, r * 0.2)));
  d = min(d, box(p - vec2(0.0, r * 1.35), vec2(r * 0.05, r * 0.42)));
  return min(d, length(p - vec2(0.0, r * 1.2)) - r * 0.13);
}

void soudha(inout vec3 col, vec2 p) {
  vec2 q = vec2(abs(p.x), p.y - HORIZON);
  float body = box(q - vec2(0.0, 0.065), vec2(0.40, 0.065));
  body = min(body, box(q - vec2(0.0, 0.095), vec2(0.135, 0.095)));
  body = min(body, box(q - vec2(0.36, 0.08), vec2(0.055, 0.08)));
  float roofs = dome(q - vec2(0.0, 0.225), 0.066);
  roofs = min(roofs, box(q - vec2(0.0, 0.20), vec2(0.085, 0.014)));
  roofs = min(roofs, dome(q - vec2(0.36, 0.178), 0.032));
  roofs = min(roofs, dome(q - vec2(0.115, 0.203), 0.018));
  float d = min(body, roofs);

  // Flood lights shine up from the ground.
  float glow = exp(-q.y * 5.0);
  vec3 stone = mix(vec3(0.42, 0.24, 0.26), vec3(1.0, 0.72, 0.40), glow);
  stone *= 0.75 + 0.25 * smoothstep(0.0, 0.05, abs(d));

  // Tall columns in the middle, arched windows on the wings.
  float inCentre = step(q.x, 0.128);
  float columns = smoothstep(0.30, 0.42, abs(fract(q.x * 39.0) - 0.5));
  float porch = inCentre * step(0.03, q.y) * step(q.y, 0.155);
  stone = mix(stone, stone * mix(0.22, 1.15, columns), porch);

  vec2 w = vec2(fract(q.x * 38.0) - 0.5, fract(q.y * 23.0) - 0.42);
  float arch = min(box(w + vec2(0.0, 0.14), vec2(0.20, 0.20)), length(w - vec2(0.0, 0.06)) - 0.20);
  float wing = (1.0 - inCentre) * step(q.y, 0.125) * step(0.006, q.y);
  stone = mix(stone, vec3(1.0, 0.80, 0.42) * 1.05, smoothstep(0.04, -0.04, arch) * wing * 0.8);

  // Floor lines
  stone *= 1.0 - 0.35 * step(abs(q.y - 0.128), 0.0022) - 0.3 * step(abs(q.y - 0.165), 0.002) * inCentre;

  col += vec3(1.0, 0.55, 0.25) * exp(-max(d, 0.0) * 16.0) * 0.22;
  col = mix(col, stone, fill(d));
}

// Elevated metro line with a passing train.
void metro(inout vec3 col, vec2 p) {
  float y = p.y - (HORIZON + 0.088);
  float px = mod(p.x + 0.18, 0.44) - 0.22;
  float pillar = box(vec2(px, p.y - HORIZON - 0.036), vec2(0.012, 0.04));
  pillar = min(pillar, box(vec2(px, y + 0.018), vec2(0.036 + y * 0.4, 0.008)));
  vec3 concrete = mix(vec3(0.20, 0.15, 0.24), vec3(0.46, 0.28, 0.32), smoothstep(-0.02, 0.012, y));
  col = mix(col, concrete * 0.8, fill(pillar));

  // Train: 6 coaches that cross and come back round
  float x = mod(p.x - uTime * 0.22 + 1.6, 4.2) - 1.6;
  float coach = mod(x, 0.19) - 0.095;
  float train = roundBox(vec2(x - 0.57, y - 0.036), vec2(0.57, 0.024), 0.010);
  vec3 tcol = mix(vec3(0.70, 0.70, 0.78), vec3(0.42, 0.16, 0.62), step(abs(y - 0.021), 0.006));
  float window = roundBox(vec2(mod(coach, 0.038) - 0.019, y - 0.042), vec2(0.014, 0.009), 0.003);
  tcol = mix(tcol, vec3(1.0, 0.92, 0.70) * 1.15, fill(window));
  tcol *= smoothstep(0.093, 0.090, abs(coach));
  col = mix(col, tcol, fill(train));

  float deck = box(vec2(0.0, y), vec2(9.0, 0.013));
  col = mix(col, concrete, fill(deck));
  col = mix(col, vec3(0.80, 0.45, 0.38), fill(box(vec2(0.0, y - 0.013), vec2(9.0, 0.0012))));
}

// A pink trumpet tree, the kind that colours the city's streets.
void tree(inout vec3 col, vec2 p, float size, float seed) {
  float sway = sin(uTime * 0.7 + seed) * 0.006 * smoothstep(0.0, 0.3, p.y);
  p.x += sway;
  p /= size;
  float bend = 0.02 * sin(p.y * 9.0 + seed);
  float trunk = max(abs(p.x + bend) - mix(0.020, 0.008, clamp(p.y / 0.35, 0.0, 1.0)), abs(p.y - 0.17) - 0.17);
  trunk = min(trunk, max(abs(abs(p.x) - (p.y - 0.17) * 0.55) - 0.007, abs(p.y - 0.25) - 0.08));
  col = mix(col, vec3(0.10, 0.06, 0.10), fill(trunk * size));

  float lumps = fbm(p * 13.0 + seed) * 0.13 + noise(p * 46.0 + seed) * 0.035;
  float crown = length((p - vec2(0.0, 0.40)) * vec2(0.82, 1.15)) - 0.13 - lumps;
  float light = fbm(p * 20.0 + seed + vec2(0.0, 0.5)) + (p.y - 0.38) * 1.1;
  light += (noise(p * 95.0 + seed) - 0.5) * 0.38;  // small flower clusters
  vec3 petals = mix(vec3(0.34, 0.07, 0.26), vec3(0.93, 0.32, 0.56), smoothstep(0.2, 0.62, light));
  petals = mix(petals, vec3(1.0, 0.72, 0.80), smoothstep(0.6, 0.85, light));
  col = mix(col, petals, smoothstep(0.012, -0.012, crown));
}

// Street lamp with a warm halo.
void lamp(inout vec3 col, vec2 p) {
  float pole = box(p - vec2(0.0, 0.14), vec2(0.0028, 0.14));
  pole = min(pole, box(p - vec2(0.022, 0.28), vec2(0.024, 0.0026)));
  col = mix(col, vec3(0.06, 0.05, 0.09), fill(pole));
  float d = length((p - vec2(0.044, 0.274)) * vec2(0.6, 1.0));
  col += vec3(1.0, 0.68, 0.32) * (0.0016 / (d * d + 0.0009)) * 0.55;
}

// ---------- Auto rickshaw ----------
// It drives to the right, so its nose is at +x.

void autoRickshaw(inout vec3 col, vec2 p) {
  p.y -= 0.0025 * abs(sin(uTime * 9.0));

  // Lower body (green) and canopy (yellow)
  float lower = roundBox(p - vec2(-0.012, 0.052), vec2(0.108, 0.030), 0.014);
  float nose = roundBox(p - vec2(0.098 - (p.y - 0.05) * 0.50, 0.064), vec2(0.018, 0.040), 0.014);
  lower = min(lower, nose);
  vec2 c = p - vec2(-0.018, 0.128);
  float slant = c.x + (c.y + 0.05) * 0.50 * smoothstep(-0.02, 0.05, c.x);
  float canopy = roundBox(vec2(slant, c.y), vec2(0.094, 0.052), 0.026);

  float shell = min(lower, canopy);
  vec3 green = mix(vec3(0.02, 0.22, 0.13), vec3(0.07, 0.52, 0.28), smoothstep(0.02, 0.09, p.y));
  vec3 yellow = mix(vec3(0.86, 0.50, 0.04), vec3(1.0, 0.84, 0.20), smoothstep(0.10, 0.175, p.y));
  vec3 paint = mix(green, yellow, step(0.084, p.y));
  paint = mix(paint, vec3(1.0, 0.86, 0.35), step(abs(p.y - 0.083), 0.0022));
  paint += vec3(1.0, 0.7, 0.6) * 0.35 * smoothstep(0.012, 0.0, abs(shell + 0.007)) * smoothstep(0.13, 0.18, p.y);

  // Open door and windscreen, with the driver inside
  float door = roundBox(p - vec2(0.016, 0.106), vec2(0.028, 0.040), 0.010);
  float rear = roundBox(p - vec2(-0.054, 0.120), vec2(0.028, 0.026), 0.010);
  float opening = min(door, rear);
  vec3 cabin = mix(vec3(0.20, 0.10, 0.12), vec3(0.62, 0.30, 0.18), smoothstep(0.07, 0.15, p.y));
  float driver = min(length(p - vec2(0.020, 0.122)) - 0.0125, roundBox(p - vec2(0.014, 0.088), vec2(0.016, 0.022), 0.010));
  cabin = mix(cabin, vec3(0.08, 0.05, 0.08), fill(driver));
  paint = mix(paint, cabin, fill(opening));

  float glass = roundBox(vec2(p.x + (p.y - 0.12) * 0.42 - 0.066, p.y - 0.118), vec2(0.013, 0.027), 0.005);
  paint = mix(paint, vec3(0.50, 0.66, 0.82) + 0.3 * step(0.4, fract((p.x + p.y) * 26.0)), fill(glass) * 0.85);
  col = mix(col, paint, fill(shell));

  // Wheels
  for (int i = 0; i < 2; i++) {
    vec2 w = p - vec2(i == 0 ? -0.070 : 0.088, 0.022);
    float r = length(w);
    float a = atan(w.y, w.x) + uTime * 9.0;
    vec3 tyre = mix(vec3(0.03), vec3(0.55, 0.55, 0.60) * (0.6 + 0.4 * step(0.0, sin(a * 5.0))), step(r, 0.010));
    col = mix(col, tyre, fill(r - 0.024));
  }

  // Head lamp, its beam and the tail lamp
  vec2 h = p - vec2(0.112, 0.064);
  col += vec3(1.0, 0.86, 0.55) * 0.00030 / (dot(h, h) + 0.00012);
  float beam = smoothstep(0.0, 0.05, h.x) * exp(-h.x * 5.0);
  beam *= smoothstep(0.03 + h.x * 0.34, 0.0, abs(h.y + h.x * 0.10));
  col += vec3(1.0, 0.78, 0.42) * beam * 0.45;
  vec2 t = p - vec2(-0.121, 0.056);
  col += vec3(1.0, 0.10, 0.06) * 0.00012 / (dot(t, t) + 0.00010);
}

// Everything above the road, back to front.
vec3 city(vec2 p) {
  vec2 look = uPointer * 0.02;
  vec3 col = sky(p + look * 0.2);
  towers(col, p + vec2(look.x * 0.4, 0.0), 7.0, 0.30, vec3(0.30, 0.15, 0.32), 11.0);
  towers(col, p + vec2(look.x * 0.7, 0.0), 5.0, 0.20, vec3(0.17, 0.09, 0.23), 4.0);
  soudha(col, p + vec2(look.x, 0.0));
  metro(col, p + vec2(look.x * 1.4, 0.0));

  vec2 near = p + vec2(look.x * 2.0, -HORIZON);
  tree(col, near - vec2(-0.74, 0.0), 1.05, 2.0);
  tree(col, near - vec2(0.79, 0.0), 1.15, 7.0);
  lamp(col, near - vec2(-0.49, 0.0));
  lamp(col, near * vec2(-1.0, 1.0) - vec2(-0.53, 0.0));
  return col;
}

float autoX() {
  return mod(uTime * 0.16 + 1.12, 2.6) - 1.3;
}

// ---------- Rain ----------

// Rings spreading out from drops. Returns how far to bend the reflection.
vec2 ripples(vec2 uv) {
  vec2 bend = vec2(0.0);
  for (int layer = 0; layer < 3; layer++) {
    vec2 q = uv * (1.0 + float(layer) * 0.45) + float(layer) * 7.3;
    vec2 id = floor(q);
    float offset = hash(id);
    float age = fract(uTime * 0.85 + offset);
    float drop = floor(uTime * 0.85 + offset);
    vec2 centre = vec2(hash(id + drop), hash(id + drop + 5.0)) * 0.4 + 0.3;
    vec2 d = fract(q) - centre;
    float r = length(d);
    float ring = sin((r - age * 0.32) * 75.0) * smoothstep(0.055, 0.0, abs(r - age * 0.32));
    bend += normalize(d + 1e-4) * ring * (1.0 - age);
  }
  return bend;
}

float rain(vec2 p) {
  float sum = 0.0;
  for (int i = 0; i < 4; i++) {
    float depth = float(i);
    vec2 q = p * (1.0 + depth * 0.55);
    q.x += q.y * 0.14 + depth * 3.7;
    q *= vec2(42.0, 2.6);
    float column = floor(q.x);
    q.y += uTime * (6.5 + 2.0 * hash(vec2(column, depth))) + hash(vec2(column, depth + 8.0)) * 20.0;
    float on = step(0.72, hash(vec2(column, floor(q.y))));
    float streak = smoothstep(0.5, 0.0, abs(fract(q.x) - 0.5) * 3.2) * smoothstep(0.0, 0.5, fract(q.y)) * smoothstep(0.62, 0.5, fract(q.y));
    sum += on * streak * (0.55 - depth * 0.10);
  }
  return sum;
}

// ---------- Put it all together ----------

void main() {
  vec2 p = (gl_FragCoord.xy - 0.5 * uResolution) / uResolution.y;
  // Keep the whole street in view on tall, narrow screens.
  p *= max(1.0, 1.45 * uResolution.y / uResolution.x);

  vec3 col;
  vec2 cab = vec2(autoX(), HORIZON - 0.125);
  float size = 1.35;

  if (p.y > HORIZON) {
    col = city(p);
  } else {
    // Wet road: draw the city upside down, bent by ripples.
    float depth = HORIZON - p.y;
    float persp = 0.16 / (depth + 0.03);
    vec2 road = vec2(p.x * persp, persp) * 9.0;

    float puddle = smoothstep(0.36, 0.60, fbm(road * vec2(0.42, 0.75)));
    vec2 bend = ripples(road * 1.3) * 0.010 * uRain;
    bend.x += (noise(vec2(p.x * 30.0, p.y * 160.0 + uTime * 1.5)) - 0.5) * 0.022 * (1.0 - puddle * 0.7);
    bend.y += (noise(road * 6.0) - 0.5) * 0.05 * (1.0 - puddle);

    vec2 m = vec2(p.x + bend.x, 2.0 * HORIZON - p.y + abs(bend.y) + depth * 0.25);
    vec3 mirror = city(m);

    vec3 tar = vec3(0.035, 0.032, 0.060) + 0.035 * noise(road * 14.0);
    // Dashed centre line
    float dash = step(0.45, fract(p.x * 2.4)) * smoothstep(0.004, 0.002, abs(depth - 0.075));
    tar += vec3(0.40, 0.34, 0.26) * dash;
    col = tar + mirror * mix(0.34, 0.80, puddle);

    // Kerb
    col = mix(col, vec3(0.30, 0.18, 0.22), smoothstep(0.009, 0.007, depth));

    // The rickshaw's own reflection
    if (p.y < cab.y + 0.02) {
      vec2 a = vec2(p.x + bend.x * 1.4 - cab.x, cab.y - p.y + bend.y * 0.5) / size;
      vec3 withCab = col;
      autoRickshaw(withCab, a);
      col = mix(col, withCab, mix(0.35, 0.65, puddle));
    }
  }

  autoRickshaw(col, (p - cab) / size);

  col += vec3(0.70, 0.76, 0.95) * rain(p) * 0.34 * uRain;

  // Finish: gentle glow, soft dark corners, a little film grain
  col = mix(col, vec3(0.80, 0.36, 0.38), 0.07 * uRain * smoothstep(0.30, 0.0, abs(p.y - HORIZON)));
  col = col / (1.0 + max(col - 0.75, 0.0) * 0.75);
  col = pow(max(col, 0.0), vec3(0.88));
  vec2 v = gl_FragCoord.xy / uResolution - 0.5;
  col *= 1.0 - dot(v, v) * 0.85;
  col += (hash(gl_FragCoord.xy + fract(uTime)) - 0.5) * 0.018;

  gl_FragColor = vec4(col, 1.0);
}
