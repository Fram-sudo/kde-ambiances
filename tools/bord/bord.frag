#version 440
// Bord d'un bouton (module/shell/components/Bord.qml) : l'arête du verre, un trait fin ou une lueur, selon le style.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float marge;      // place autour du bouton pour l'ombre
    float rayon;
    float epais;      // épaisseur du trait
    float plein;      // 1 = le trait fait tout le tour, 0 = arêtes du haut à gauche et du bas à droite
    float ombreY;
    float ombreF;
    vec2 taille;      // bouton + marges
    vec2 souris;      // dans le bouton, depuis le centre
    vec4 haut;        // couleurs non prémultipliées
    vec4 bas;
    vec4 teinte;      // couleur qui remonte du bas
    vec4 voile;       // lumière qui descend du haut
    vec4 trait;       // fin contour dehors
    vec4 ombre;
    vec4 lueur;       // sous la souris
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
    float d = boite(p, b, rayon), in0 = dedans(d, px);
    vec4 c = vec4(0.0);
    poser(c, ombre.rgb, ombre.a * flou(boite(p - vec2(0.0, ombreY), b - 1.0, rayon), ombreF) * (1.0 - in0));
    poser(c, trait.rgb, trait.a * dedans(d - 0.7, px) * (1.0 - in0));
    float h = min(7.0, b.y * 0.4);
    poser(c, voile.rgb, voile.a * (1.0 - flou(boite(p - vec2(0.0, h), b + h, rayon + h), h * 0.8)) * in0);
    poser(c, teinte.rgb, teinte.a * (1.0 - flou(boite(p + vec2(0.0, h), b + h, rayon + h), h * 0.8)) * in0);
    poser(c, lueur.rgb, lueur.a * pow(max(0.0, 1.0 - length(p - souris) / 62.0), 1.4) * in0);
    float tour = in0 * (1.0 - dedans(d + epais, px));
    poser(c, bas.rgb, bas.a * in0 * (1.0 - dedans(boite(p + vec2(0.6, 0.7) * epais, b, rayon), px)) * (1.0 - plein));
    poser(c, haut.rgb, haut.a * mix(in0 * (1.0 - dedans(boite(p - vec2(0.8, 1.0) * epais, b, rayon), px)), tour, plein));
    fragColor = c * qt_Opacity;
}
