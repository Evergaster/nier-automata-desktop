// Apertura/cierre de ventana con la transición del menú de NieR:Automata.
// Malla de rombos (cuadrícula girada 45°) partida por su diagonal horizontal en
// triángulos rectángulos isósceles (base 220 px y alto 110 a 1080p): primero se
// dibuja la retícula de líneas blancas, luego cada triángulo se enciende con la
// ventana en orden aleatorio y la retícula se apaga.
//
// Tramos de p (0..1 = progreso de la transición, invertido al cerrar):
//   0.00-0.23  la retícula de diagonales recorre la pantalla desde arriba-izq.
//   0.30-0.50  aparecen las horizontales que parten cada rombo en dos triángulos
//   0.50-0.97  los triángulos se encienden de golpe en orden aleatorio (casi
//              todos antes de 0.90; el `pow(seed, 2.2)` sesga hacia el inicio)
//   0.74-0.90  las líneas se desvanecen (cuando ya casi está todo lleno)

const float DIAMOND_FRAC = 0.2037;  // diagonal del rombo / alto de la ventana
const float LINE_WIDTH   = 1.6;     // grosor de línea (px lógicos)
const float LINE_ALPHA   = 0.60;    // opacidad de la retícula
const float FILL_START   = 0.50;    // p del primer triángulo
const float FILL_END     = 0.97;    // p del último triángulo

float ts_hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec4 animation(vec2 uv) {
    float p = umbriel_direction > 0.0 ? umbriel_clamped_progress : 1.0 - umbriel_clamped_progress;
    vec4 win = umbriel_sample(uv);
    if (p <= 0.0) return vec4(0.0);
    if (p >= 1.0) return win;

    vec2 size = max(umbriel_size, vec2(1.0));
    vec2 P = uv * size;
    float D = size.y * DIAMOND_FRAC;

    // Coordenadas giradas 45°: cada celda es un rombo (cuadrado girado).
    // q.x crece en x+y, q.y en x-y; la diagonal horizontal del rombo es
    // q.x-q.y = entero (y = k*D/2), que parte la celda en dos triángulos.
    vec2 q = vec2(P.x + P.y, P.x - P.y) / D;
    vec2 cell = floor(q);
    vec2 f = fract(q);
    float lower = step(f.x, f.y);           // 1 = triángulo de abajo
    float seed = ts_hash(cell + vec2(37.0, 11.0) * lower + 0.5);
    float start = mix(FILL_START, FILL_END, pow(seed, 2.2));
    float cover = smoothstep(start, start + 0.02, p);

    // Al encenderse, el triángulo entra con una aberración cromática breve que
    // se asienta en ~0.12 de p (firma del glitch del juego).
    float age = p - start;
    float glitch = clamp(1.0 - age / 0.12, 0.0, 1.0) * cover;
    float ca = (1.0 + D * 0.03) * glitch * glitch;
    vec2 duv = vec2(1.0 / size.x, 0.0);
    vec4 cr = umbriel_sample(clamp(uv + duv * ca, vec2(0.0), vec2(1.0)));
    vec4 cg = umbriel_sample(uv);
    vec4 cb = umbriel_sample(clamp(uv - duv * ca, vec2(0.0), vec2(1.0)));
    vec3 rgb = vec3(
        cr.r / max(cr.a, 0.0001),
        cg.g / max(cg.a, 0.0001),
        cb.b / max(cb.a, 0.0001)
    );
    vec4 shard = vec4(rgb * cg.a, cg.a);

    // Retícula: distancia (px lógicos) a las tres familias de líneas.
    float diag = D * 0.70710678;
    float d1 = min(f.x, 1.0 - f.x) * diag;          // x+y = k*D
    float d2 = min(f.y, 1.0 - f.y) * diag;          // x-y = k*D
    float fh = fract(2.0 * P.y / D);
    float dh = min(fh, 1.0 - fh) * D * 0.5;         // y = k*D/2 (horizontales)
    float dist = min(min(d1, d2), dh);

    float aa = 0.8;
    float halfW = LINE_WIDTH * 0.5;
    float line = 1.0 - smoothstep(halfW - aa, halfW + aa, dist);

    float appear = smoothstep(0.0, 0.05, p * 1.30 - 0.30 * (0.62 * uv.x + 0.38 * uv.y));
    float hLevel = smoothstep(0.30, 0.50, p);       // las horizontales llegan con el llenado
    float isH = step(dh, min(d1, d2));              // ¿la línea más cercana es horizontal?
    float families = mix(1.0, hLevel, isH);
    float fade = 1.0 - smoothstep(0.74, 0.90, p);
    float lineA = line * families * fade * appear * LINE_ALPHA;

    vec4 outCol = shard * cover;
    // Línea blanca encima (RGBA premultiplicado, source-over).
    outCol = vec4(vec3(lineA), lineA) + outCol * (1.0 - lineA);
    return outCol;
}
