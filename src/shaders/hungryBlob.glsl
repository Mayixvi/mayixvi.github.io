// HUNGRY BLOB - a jelly creature that eats floating snacks
//
// There is no 3D model here. Each pixel sends out a ray, and map() says how
// far the nearest surface is, so the ray can step forward until it touches
// something. This is called "ray marching".
//
// Useful pieces to take into a game: the jelly look inside shadeBlob()
// (rim light, glow from inside, shiny spots) and the wobble in blob().

precision highp float;

uniform vec2 uResolution;  // picture size in pixels
uniform float uTime;       // seconds since the start
uniform vec2 uPointer;     // mouse position, -1 to 1
uniform vec3 uColor;       // the blob's colour

const float BITE = 3.2;    // seconds between bites
const vec3 MOUTH = vec3(0.0, -0.10, 0.93);

// ---------- Small helpers ----------

float hash(float n) {
  return fract(sin(n * 127.1) * 43758.5453);
}

// Joins two shapes smoothly, like two drops of water touching.
float smin(float a, float b, float k) {
  float h = max(k - abs(a - b), 0.0) / k;
  return min(a, b) - h * h * k * 0.25;
}

float smax(float a, float b, float k) {
  return -smin(-a, -b, k);
}

mat2 turn(float a) {
  float c = cos(a);
  float s = sin(a);
  return mat2(c, -s, s, c);
}

// ---------- Timing ----------

// 0 to 1 through the current bite. The snack arrives at 0.72.
float bite() {
  return fract(uTime / BITE);
}

float mouthOpen() {
  float t = bite();
  float open = smoothstep(0.18, 0.55, t) * (1.0 - smoothstep(0.72, 0.80, t));
  float chew = smoothstep(0.80, 0.84, t) * (1.0 - smoothstep(0.94, 1.0, t));
  return 0.16 + 0.84 * open + chew * 0.16 * (0.5 + 0.5 * sin(uTime * 22.0));
}

// The gulp: a quick squash just after the snack goes in.
float gulp() {
  float t = max(bite() - 0.76, 0.0) * BITE;
  return step(0.001, t) * exp(-t * 5.0) * sin(t * 20.0);
}

// ---------- Shapes ----------

float blob(vec3 p) {
  float g = gulp();
  float breathe = 0.02 * sin(uTime * 2.0);
  vec3 q = p / vec3(1.0 + g * 0.09 - breathe, 1.0 - g * 0.11 + breathe, 1.0 + g * 0.09 - breathe);

  float d = length(q * vec3(0.95, 1.06, 1.0)) - 1.0;
  // Wide, melted bottom
  d = smin(d, length((q - vec3(0.0, -0.78, 0.0)) * vec3(0.78, 2.3, 0.82)) - 0.92, 0.55);
  // Little drops that rise from its head and fall back in
  for (int i = 0; i < 3; i++) {
    float n = float(i);
    float s = sin(uTime * (0.8 + n * 0.23) + n * 2.1);
    vec3 c = vec3(0.42 * sin(n * 2.4 + 0.6), 0.98 + 0.30 * s, 0.28 * cos(n * 2.4));
    d = smin(d, length(q - c) - (0.15 - 0.03 * n), 0.32);
  }
  // Stubby arms
  vec3 a = vec3(abs(q.x), q.yz);
  d = smin(d, length(a - vec3(1.02, -0.28 + 0.06 * sin(uTime * 2.6 + sign(q.x)), 0.30)) - 0.17, 0.30);
  // Surface wobble
  d += 0.016 * sin(q.x * 5.0 + uTime * 2.1) * sin(q.y * 6.0 - uTime * 1.7) * sin(q.z * 5.0 + uTime);
  return d * 0.86;
}

float mouthCut(vec3 p) {
  float o = mouthOpen();
  // A smile: the corners curve upwards
  vec3 q = p - MOUTH;
  q.y -= q.x * q.x * 0.55 * (1.0 - 0.6 * o);
  vec3 r = vec3(0.40 - 0.05 * o, 0.035 + 0.27 * o, 0.50);
  float k = length(q / r);
  return (k - 1.0) * min(r.x, min(r.y, r.z)) * 0.8;
}

vec3 snackPos(float slot) {
  // slot 0 is the one being eaten now, the others wait in the queue.
  float t = bite();
  float id = floor(uTime / BITE) + slot;
  float side = mod(id, 2.0) * 2.0 - 1.0;
  float go = slot < 0.5 ? smoothstep(0.30, 0.74, t) : 0.0;
  float along = slot - 1.0 + smoothstep(0.78, 1.0, t) * -1.0;
  vec3 wait = vec3(side * (1.55 + 0.10 * hash(id)), 0.62 + 0.35 * hash(id + 4.0), 0.95);
  wait.y += 0.07 * sin(uTime * 1.7 + id * 2.0);
  // New snacks grow in from off screen
  wait.x += side * max(along, 0.0) * 1.5;
  vec3 end = MOUTH - vec3(0.0, 0.0, 0.35);
  vec3 pos = mix(wait, end, go);
  pos.y += sin(go * 3.14159) * 0.35;
  pos.z += sin(go * 3.14159) * 0.55;
  return pos;
}

float snackSize(float slot) {
  return slot < 0.5 ? 1.0 - smoothstep(0.73, 0.77, bite()) : 1.0;
}

// Three snack shapes: a doughnut, a berry and a sugar cube.
float snack(vec3 p, float slot) {
  float size = snackSize(slot);
  if (size < 0.02) return 1e3;
  float id = floor(uTime / BITE) + slot;
  vec3 q = (p - snackPos(slot)) / size;
  q.xz *= turn(uTime * 0.9 + id);
  q.xy *= turn(0.6 + 0.3 * sin(uTime + id));
  float kind = mod(id, 3.0);
  float d;
  if (kind < 0.5) d = length(vec2(length(q.xy) - 0.135, q.z)) - 0.075;
  else if (kind < 1.5) d = length(q) - 0.17 + 0.012 * sin(q.x * 45.0) * sin(q.y * 45.0) * sin(q.z * 45.0);
  else d = length(max(abs(q) - 0.105, 0.0)) - 0.035;
  return d * size * 0.9;
}

float eyes(vec3 p) {
  vec3 q = vec3(abs(p.x) - 0.33, p.y - 0.42, p.z - 0.80);
  return length(q) - 0.20;
}

// Returns the distance and what was hit:
// 1 blob, 2 inside of the mouth, 3 eye, 4 to 6 snacks, 7 floor
vec2 map(vec3 p) {
  float body = blob(p);
  float cut = mouthCut(p);
  vec2 res = vec2(smax(body, -cut, 0.07), 1.0);
  if (-cut > body - 0.03) res.y = 2.0;

  float e = eyes(p);
  if (e < res.x) res = vec2(e, 3.0);

  for (int i = 0; i < 3; i++) {
    float s = snack(p, float(i));
    if (s < res.x) res = vec2(s, 4.0 + float(i));
  }

  float ground = p.y + 1.12;
  if (ground < res.x) res = vec2(ground, 7.0);
  return res;
}

vec3 normalAt(vec3 p) {
  vec2 e = vec2(0.002, -0.002);
  return normalize(
    e.xyy * map(p + e.xyy).x + e.yyx * map(p + e.yyx).x +
    e.yxy * map(p + e.yxy).x + e.xxx * map(p + e.xxx).x
  );
}

// ---------- Light ----------

const vec3 SUN = vec3(-0.45, 0.72, 0.53);

float softShadow(vec3 p, vec3 dir) {
  float light = 1.0;
  float t = 0.06;
  for (int i = 0; i < 22; i++) {
    float d = map(p + dir * t).x;
    light = min(light, 9.0 * d / t);
    t += clamp(d, 0.05, 0.3);
    if (light < 0.01 || t > 4.0) break;
  }
  return clamp(light, 0.0, 1.0);
}

// A made-up studio: dark room, one big soft light, one coloured strip.
vec3 studio(vec3 d) {
  vec3 col = mix(vec3(0.10, 0.045, 0.13), vec3(0.34, 0.14, 0.30), smoothstep(-0.5, 0.9, d.y));
  col += vec3(1.0, 0.93, 0.85) * 1.5 * smoothstep(0.80, 0.95, dot(d, normalize(SUN)));
  col += vec3(1.0, 0.45, 0.35) * 0.9 * smoothstep(0.16, 0.0, abs(d.x - 0.72)) * smoothstep(-0.3, 0.5, d.y);
  return col;
}

vec3 snackColor(float slot) {
  float kind = mod(floor(uTime / BITE) + slot, 3.0);
  if (kind < 0.5) return vec3(1.0, 0.42, 0.50);
  if (kind < 1.5) return vec3(0.95, 0.16, 0.24);
  return vec3(1.0, 0.76, 0.28);
}

vec3 shadeBlob(vec3 p, vec3 n, vec3 ray) {
  vec3 light = normalize(SUN);
  float facing = max(dot(n, -ray), 0.0);
  float rim = pow(1.0 - facing, 3.0);

  // Jelly: walk a little way in and see how thick it is there.
  // Thin parts let more light through, so they glow.
  float thick = 0.0;
  for (int i = 1; i <= 4; i++) {
    float s = float(i) * 0.16;
    thick += clamp(-blob(p + ray * s + light * s * 0.6) / s, 0.0, 1.0);
  }
  thick *= 0.25;

  // The deeper light travels, the more colour the jelly soaks up.
  vec3 soak = exp(-(1.05 - uColor) * (0.5 + 2.9 * thick * (0.35 + 0.65 * facing)));
  float diffuse = 0.5 + 0.5 * dot(n, light);
  // Light enters on the lit side and gathers on the far side.
  float gather = pow(clamp(0.5 - 0.5 * dot(n, light), 0.0, 1.0), 2.0) * smoothstep(-1.15, -0.3, -abs(p.y + 0.55));
  vec3 col = uColor * soak * (0.20 + 1.15 * diffuse * diffuse);
  col += uColor * soak * vec3(1.3, 1.15, 0.6) * gather * 0.85;

  // Look inside, bending the ray like water does
  vec3 bent = refract(ray, n, 0.78);

  // The last snack, slowly dissolving in its belly
  float eaten = bite() < 0.76 ? 1.0 : 0.0;
  float since = eaten > 0.5 ? bite() + 0.24 : bite() - 0.76;
  vec3 belly = vec3(0.10 * sin(uTime * 1.3), mix(-0.25, -0.66, smoothstep(0.0, 0.45, since)), 0.42);
  vec3 toBelly = belly - p;
  float miss = length(toBelly - bent * dot(toBelly, bent));
  float melt = 1.0 - smoothstep(0.35, 0.98, since);
  vec3 food = snackColor(-eaten);
  float lump = smoothstep(0.24, 0.10, miss) * melt;
  col = mix(col, food * (0.35 + 0.65 * uColor), lump * 0.70);
  col += food * exp(-miss * miss * 9.0) * melt * 0.10;

  // Bubbles rising at two depths
  for (int i = 0; i < 2; i++) {
    vec3 inside = p + bent * (0.18 + 0.30 * float(i));
    inside.y -= uTime * (0.10 + 0.05 * float(i));
    vec3 grid = inside * (4.6 - float(i));
    vec3 cell = floor(grid);
    float r = hash(dot(cell, vec3(1.0, 57.0, 113.0)) * 0.013);
    float size = 0.07 + 0.17 * r;
    vec3 f = fract(grid) - 0.5 - (r - 0.5) * 0.4;
    float ball = length(f) / size;
    float shine = smoothstep(0.55, 0.0, length(f / size - vec3(-0.35, 0.4, 0.3)));
    float mask = smoothstep(1.0, 0.8, ball) * step(0.45, r) * facing;
    col += (uColor * (0.10 + 0.30 * ball * ball) + shine * 0.45) * mask;
  }

  // Shiny skin
  vec3 mirror = reflect(ray, n);
  col += studio(mirror) * (0.05 + 0.60 * rim);
  col += vec3(1.0) * pow(max(dot(mirror, light), 0.0), 90.0) * 1.2;
  col += mix(uColor, vec3(1.0), 0.35) * rim * 0.30;
  return col;
}

vec3 shadeEye(vec3 p, vec3 n, vec3 ray) {
  // Eyes follow the snack, or the mouse when there is nothing to eat.
  float side = sign(p.x);
  vec3 centre = vec3(side * 0.33, 0.42, 0.80);
  vec3 target = mix(vec3(uPointer * vec2(2.2, 1.6), 3.2), snackPos(0.0), snackSize(0.0) * 0.85);
  vec3 look = normalize(target - centre);
  look = normalize(look + vec3(0.0, 0.0, 0.75));
  float a = dot(normalize(p - centre), look);
  vec3 col = vec3(0.96, 0.94, 0.90) * (0.62 + 0.38 * dot(n, normalize(SUN)));
  col = mix(col, vec3(0.05, 0.03, 0.07), smoothstep(0.80, 0.825, a));
  float glint = dot(normalize(p - centre), normalize(look + vec3(-0.34, 0.36, 0.1)));
  col = mix(col, vec3(1.0), smoothstep(0.978, 0.985, glint));
  // Happy blink after each bite
  float t = bite();
  float blink = smoothstep(0.80, 0.83, t) * (1.0 - smoothstep(0.93, 0.97, t));
  // The lid slides down to a curved line, like a happy closed eye
  vec3 q = p - centre;
  float edge = mix(0.24, -0.06 - q.x * q.x * 3.0 + 0.05, blink);
  vec3 lid = uColor * mix(vec3(0.30, 0.45, 0.45), vec3(0.95), 0.5 + 0.5 * dot(n, normalize(SUN)));
  lid = mix(lid, vec3(0.04, 0.07, 0.06), smoothstep(0.016, 0.008, abs(q.y - edge)));
  float covered = max(step(edge - 0.012, q.y), smoothstep(0.9, 1.0, blink));
  if (blink > 0.01) col = mix(col, lid, covered);
  return col + pow(max(dot(reflect(ray, n), normalize(SUN)), 0.0), 60.0) * 0.6;
}

vec3 shade(vec3 p, vec3 ray, float id) {
  vec3 light = normalize(SUN);
  vec3 n = normalAt(p);

  if (id < 1.5) return shadeBlob(p, n, ray);

  if (id < 2.5) {
    // Mouth: darker the deeper it goes, with a tongue at the bottom
    float depth = smoothstep(0.98, 0.45, p.z);
    vec3 col = mix(vec3(0.50, 0.07, 0.16), vec3(0.07, 0.01, 0.05), depth);
    float tongue = length((p - MOUTH - vec3(0.0, -0.27, -0.25)) * vec3(1.0, 1.5, 0.8)) - 0.25;
    col = mix(col, vec3(0.95, 0.34, 0.40) * (0.5 + 0.5 * n.y), smoothstep(0.03, -0.03, tongue));
    return col + 0.25 * pow(max(dot(reflect(ray, n), light), 0.0), 30.0);
  }

  if (id < 3.5) return shadeEye(p, n, ray);

  if (id < 6.5) {
    vec3 base = snackColor(id - 4.0);
    float rim = pow(1.0 - max(dot(n, -ray), 0.0), 3.0);
    vec3 col = base * (0.30 + 0.75 * max(dot(n, light), 0.0)) + base * rim * 0.6;
    return col + pow(max(dot(reflect(ray, n), light), 0.0), 50.0) * 0.8;
  }

  // Floor: soft shadow, coloured light leaking through the jelly, reflection
  float shadow = softShadow(p, light);
  float spot = exp(-dot(p.xz, p.xz) * 0.10);
  vec3 col = vec3(0.30, 0.13, 0.25) * (0.22 + 0.78 * shadow) * spot;
  vec2 leak = p.xz - vec2(0.62, -0.75);
  col += uColor * 0.42 * exp(-dot(leak, leak) * 1.1) * (1.0 - shadow);
  col += uColor * 0.10 * exp(-max(blob(p), 0.0) * 5.0);
  float near = blob(reflect(ray, vec3(0.0, 1.0, 0.0)) * 0.55 + p);
  col += uColor * 0.16 * smoothstep(0.35, -0.2, near);
  return col;
}

void main() {
  vec2 uv = (gl_FragCoord.xy - 0.5 * uResolution) / uResolution.y;
  uv *= max(1.0, 1.35 * uResolution.y / uResolution.x);

  // Camera, nudged by the mouse
  vec3 eye = vec3(0.0, 0.42, 5.6);
  eye.xz *= turn(uPointer.x * 0.28);
  eye.y += uPointer.y * 0.35;
  vec3 forward = normalize(vec3(0.0, 0.08, 0.0) - eye);
  vec3 right = normalize(cross(forward, vec3(0.0, 1.0, 0.0)));
  vec3 up = cross(right, forward);
  vec3 ray = normalize(forward * 1.75 + right * uv.x + up * uv.y);

  // Backdrop
  vec3 back = mix(vec3(0.30, 0.13, 0.25), vec3(0.075, 0.03, 0.10), smoothstep(0.0, 0.85, length(uv - vec2(0.0, 0.08))));
  back += uColor * 0.10 * exp(-dot(uv, uv) * 5.0);
  vec3 col = back;

  float t = 2.5;
  float hit = 0.0;
  for (int i = 0; i < 90; i++) {
    vec2 h = map(eye + ray * t);
    if (h.x < 0.0012 * t) {
      hit = h.y;
      break;
    }
    t += h.x * 0.9;
    if (t > 14.0) break;
  }

  if (hit > 0.5) {
    col = shade(eye + ray * t, ray, hit);
    // The floor fades into the backdrop
    if (hit > 6.5) col = mix(col, back, smoothstep(5.0, 9.5, t));
  }

  col = col / (1.0 + max(col - 0.7, 0.0) * 0.7);
  col = pow(max(col, 0.0), vec3(0.88));
  vec2 v = gl_FragCoord.xy / uResolution - 0.5;
  col *= 1.0 - dot(v, v) * 0.7;
  col += (hash(fract(dot(gl_FragCoord.xy, vec2(0.7548, 0.5698)))) - 0.5) * 0.012;

  gl_FragColor = vec4(col, 1.0);
}
