#version 440
// Remplissage en dégradé, halo et trait de crête de chaque vague, bords lissés.
layout(location = 0) in vec2 pos;
layout(location = 1) in vec3 crest;
layout(location = 2) in vec3 slope;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float mid; float t; float yy; float amp; float k; float power; float px;
    vec4 size;
    vec4 ca; vec4 cb;
    mat4 s0; mat4 s1; mat4 s2;
};
void sur(inout vec4 o, vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c * a, a) + o * (1.0 - a); }
float trait(float d, float w) { float l = min(1.0, w / px); w = max(w, px); return l * clamp((w * 0.5 - d) / px + 0.5, 0.0, 1.0); }
void vague(inout vec4 o, float h, float s, float am, vec3 haut, float w, float force, float halo) {
    float y = yy - pos.y;                                  // hauteur au-dessus de la ligne de base
    float g = 1.0 / sqrt(1.0 + s * s), dd = ((mid > 0.5 ? abs(y) : y) - h) * g;
    // dégradé : crête, milieu, bas (posé sur l'amplitude maximale, comme un fond fixe)
    float total = mid > 0.5 ? 2.0 * am : am + size.w - yy, p = clamp((am - y) / total, 0.0, 1.0), m = mid > 0.5 ? 0.5 : 0.55, z = mid > 0.5 ? 0.5 : 0.05;
    float q = clamp(p / m, 0.0, 1.0), r = clamp((p - m) / (1.0 - m), 0.0, 1.0);
    vec4 c0 = vec4(haut, 0.62), c1 = vec4(ca.rgb, 0.3), c2 = vec4(ca.rgb, z);
    vec4 c = p < m ? mix(c0, c1, q) : mix(c1, c2, r);
    sur(o, c.rgb, c.a * power * clamp(0.5 - dd / px, 0.0, 1.0));
    float d = abs(y - h) * g;                              // le trait suit seulement la crête du haut
    if (halo > 0.0) sur(o, ca.rgb, 0.2 * power * trait(d, 9.0 * k));
    sur(o, cb.rgb, force * (0.25 + 0.75 * power) * trait(d, w * k));
}
void main() {
    vec4 o = vec4(0.0);
    if (pos.x >= size.x && pos.x <= size.x + size.y) {
        vague(o, crest.z, slope.z, amp * 0.58, ca.rgb, 1.2, 0.3, 0.0);
        vague(o, crest.y, slope.y, amp * 0.8, ca.rgb, 1.6, 0.5, 0.0);
        vague(o, crest.x, slope.x, amp, cb.rgb, 2.4, 0.95, 1.0);
    }
    fragColor = o * qt_Opacity;
}
