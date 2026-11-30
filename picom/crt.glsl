#version 330
// CRT tube look for picom. Each window is warped by its position on the screen, not
// within itself, so the whole screen reads as one convex glass tube; on top go
// scanlines, a rolling glow band, flicker, grain and static sparks.
// On / off: crt-toggle (Alt+Ctrl+c), which also rewrites SCREEN to the current resolution.
#define SCREEN vec2(1920.0, 1200.0)

// How far the corners are pulled in, as a fraction of the screen. The pointer is not
// warped, so clicks land this far off the picture at the corners (nothing at the centre).
const float CURVE = 0.08;

in vec2 texcoord;      // pixel inside the window
uniform sampler2D tex; // window contents, premultiplied alpha
uniform float time;    // ms; using it makes picom redraw every frame
vec4 default_post_processing(vec4 c);

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Outside the window is transparent: the warp cannot pull in a neighbouring window,
// so the wallpaper shows in the seam instead.
vec4 fetch(vec2 px) {
    vec2 size = textureSize(tex, 0);
    if (px.x < 0.0 || px.y < 0.0 || px.x > size.x || px.y > size.y) return vec4(0.0);
    return texture2D(tex, px / size, 0);
}

vec4 window_shader() {
    float t = time / 1000.0;
    vec2 uv = gl_FragCoord.xy / SCREEN * 2.0 - 1.0; // -1..1 over the screen, y up
    vec2 warped = uv * (1.0 + CURVE * uv.yx * uv.yx);

    // screen-space shift, turned into window pixels (texcoord runs y down)
    vec2 p = texcoord + (warped - uv) * 0.5 * SCREEN * vec2(1.0, -1.0);
    vec2 fringe = uv * vec2(1.5, -1.5); // colour split, growing toward the edges
    vec4 c = fetch(p);
    c.r = fetch(p + fringe).r;
    c.b = fetch(p - fringe).b;

    float y = warped.y * 0.5 + 0.5;
    float scan = 0.9 + 0.1 * sin(y * SCREEN.y * 2.0944);           // one line per 3 px
    float flicker = 1.0 + 0.012 * sin(t * 110.0);
    float vignette = 1.0 - 0.3 * pow(dot(uv, uv) * 0.5, 1.5);
    float band = 0.05 * exp(-pow((fract(y + t * 0.12) - 0.5) * 14.0, 2.0)); // glow rolling down
    float grain = 0.03 * (hash(gl_FragCoord.xy + t) - 0.5);
    float spark = 0.3 * step(0.9992, hash(floor(gl_FragCoord.xy / 2.0) + floor(t * 20.0)));

    c.rgb *= scan * flicker * vignette;
    c.rgb += (band + grain + spark) * c.a;

    // past the edge of the tube: black
    float inside = smoothstep(1.0, 0.99, max(abs(warped.x), abs(warped.y)));
    return mix(vec4(0.0, 0.0, 0.0, 1.0), default_post_processing(c), inside);
}
