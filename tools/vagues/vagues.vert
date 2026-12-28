#version 440
// Les trois vagues de l'effet sonore : la hauteur de chaque crête est calculée ici, par colonne.
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 pos;
layout(location = 1) out vec3 crest;
layout(location = 2) out vec3 slope;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float mid; float t; float yy; float amp; float k; float power; float px;
    vec4 size;                 // x : début du dessin, y : largeur du dessin, zw : taille de la zone
    vec4 ca; vec4 cb;
    mat4 s0; mat4 s1; mat4 s2; // les 48 niveaux du son, lissés
};
float niv(float x) {
    int i = int(clamp(x, 0.0, 47.0)), q = i / 16, r = i - q * 16;
    mat4 m = q == 0 ? s0 : q == 1 ? s1 : s2;
    return m[r / 4][r - (r / 4) * 4];
}
float son(float u) {
    u = clamp(u, 0.0, 1.0) * 47.0;
    float i = min(46.0, floor(u)), f = u - i, a = niv(i - 1.0), b = niv(i), c = niv(i + 1.0), d = niv(i + 2.0);
    return b + 0.5 * f * (c - a + f * (2.0 * a - 5.0 * b + 4.0 * c - d + f * (3.0 * (b - c) + d - a)));
}
vec3 haut(float u) {           // hauteur des trois crêtes au-dessus de la ligne de base
    float c = abs(u - 0.5), m, f;
    if (mid > 0.5) { m = c * 2.0; f = sqrt(m * m + 0.012) - 0.1; }
    else { m = sqrt(c * c * 4.0 + 0.006); f = (sqrt((m - 0.56) * (m - 0.56) + 0.004) - 0.06) * 1.8; }
    float e = pow(max(0.0, sin(3.14159265 * clamp(u, 0.0, 1.0))), 0.55), v = son(f) * 1.5;
    vec3 n = vec3(0.0, 1.0, 2.0), sp = vec3(0.23, -0.17, 0.31);
    return e * amp * vec3(1.0, 0.8, 0.58) * (v * (0.75 + 0.5 * sin(u * 9.0 + t * sp * 6.0 + n * 2.0)) + 0.07 * (1.0 + sin(u * 7.0 - t * sp * 9.0 + n * 1.7)));
}
void main() {
    pos = qt_MultiTexCoord0 * size.zw;
    float u = (pos.x - size.x) / size.y, d = 1.0 / 512.0;
    crest = haut(u);
    slope = (haut(min(1.0, u + d)) - haut(max(0.0, u - d))) / ((min(1.0, u + d) - max(0.0, u - d)) * size.y);
    gl_Position = qt_Matrix * qt_Vertex;
}
