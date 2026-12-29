#version 440
// Relief « doux » d'un bouton (module/shell/components/Relief.qml) : un voile de lumière en haut, une arête
// éclairée et une petite ombre dehors ; enfoncé ou creusé (appui = 1), l'ombre passe à l'intérieur.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float marge;      // place autour du bouton pour l'ombre
    float rayon;
    float appui;      // 0 = ressort, 1 = enfoncé
    float levre;      // reflet sur le bord du bas d'une rainure
    vec2 taille;      // bouton + marges
    vec4 lumiere;     // couleurs non prémultipliées
    vec4 voile;
    vec4 ombre;
};

float boite(vec2 p, vec2 b, float r) {
    r = min(r, min(b.x, b.y));
    vec2 q = abs(p) - b + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}
float dedans(float d, float px) { return clamp(0.5 - d / px, 0.0, 1.0); }
float flou(float d, float f) { return 1.0 - smoothstep(-f, f, d); }
void poser(inout vec4 c, vec3 rgb, float a) { c = vec4(rgb * a, a) + c * (1.0 - a); }

void main() {
    vec2 b = taille * 0.5 - marge, p = (qt_TexCoord0 - 0.5) * taille;
    float px = max(length(vec2(dFdx(p.x), dFdy(p.y))) * 0.7071, 0.0001);
    float d = boite(p, b, rayon), in0 = dedans(d, px), haut = 1.0 - appui;
    vec4 c = vec4(0.0);
    // dehors : une ombre serrée et une plus douce
    float o1 = flou(boite(p - vec2(0.0, 1.0), b, rayon), 2.0), o2 = flou(boite(p - vec2(0.0, 4.0), b - 2.0, rayon), 9.0);
    poser(c, ombre.rgb, (1.0 - (1.0 - o1 * ombre.a * 0.8) * (1.0 - o2 * ombre.a)) * (1.0 - in0) * haut);
    // dedans, en relief : le voile, un liseré, l'arête du haut
    float y = (p.y + b.y) / min(1.24 * b.y, 48.0);
    poser(c, voile.rgb, voile.a * clamp(1.0 - y, 0.0, 1.0) * in0 * haut);
    poser(c, lumiere.rgb, lumiere.a * 0.12 * in0 * (1.0 - dedans(d + 1.0, px)) * haut);
    poser(c, lumiere.rgb, lumiere.a * in0 * (1.0 - dedans(boite(p - vec2(0.0, 1.0), b, rayon), px)) * haut);
    // dedans, en creux : l'ombre du bord du haut, un reflet en bas
    poser(c, ombre.rgb, ombre.a * (1.0 - flou(boite(p - vec2(0.0, 1.5), b, rayon), 3.5)) * in0 * appui);
    poser(c, lumiere.rgb, lumiere.a * levre * in0 * (1.0 - dedans(boite(p + vec2(0.0, 1.0), b, rayon), px)) * appui);
    fragColor = c * qt_Opacity;
}
