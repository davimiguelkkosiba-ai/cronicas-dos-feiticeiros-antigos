"""Gera os quatro personagens provisórios (assets/modelos/personagens/).

Cada um: nó `raiz` entre os pés, filhos corpo, cabeca (com o filho rosto),
braco_e, braco_d, perna_e e perna_d, cada origem na sua articulação.
Visual original, sem chapéu pontudo, óculos, cicatriz ou uniforme de escola
de alguma obra conhecida.
"""

import math
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import comum  # noqa: E402

# Medidas de desenho (antes de ajustar à altura final).
CABECA = Vector((0, 0, 1.22))
PESCOCO = (0, 0, 0.96)
OMBRO = (0.17, 0, 0.89)
QUADRIL = (0.085, 0, 0.56)

PERSONAGENS = {
    "elara": dict(altura=1.50, roupa="7B45B5", detalhe="F2C14E", calca="4A2D73",
                  sapato="5B3A29", pele="F1C27D", cabelo="6B3F22", olhos="2B1B14"),
    "lira": dict(altura=1.45, roupa="2E9E5B", detalhe="F4E3B2", calca="1F6B41",
                 sapato="7A4A2B", pele="F7CFA8", cabelo="C4492B", olhos="24502F"),
    "kael": dict(altura=1.60, roupa="1F2F6B", detalhe="9FB4D8", calca="1A1F3D",
                 sapato="2B2B33", pele="D9A066", cabelo="17141A", olhos="1F1A24"),
    "thalion": dict(altura=1.80, roupa="2456A8", detalhe="E8B93C", calca="1B3D78",
                    sapato="4A3426", pele="C98F65", cabelo="F4F4F0", olhos="23303F"),
}


def _materiais(nome, cores):
    mats = {chave: comum.material(f"{chave}_{nome}", cor)
            for chave, cor in cores.items() if chave != "altura"}
    mats["boca"] = comum.material(f"boca_{nome}", "B5524E")
    return mats


def _corpo(m, longo):
    p = comum.Peca()
    if longo:  # túnica do mestre, até os tornozelos
        perfil = [(0.27, 0.10, m["detalhe"]), (0.262, 0.15, m["roupa"]),
                  (0.19, 0.55, m["roupa"]), (0.15, 0.66, m["detalhe"]),
                  (0.153, 0.72, m["roupa"])]
    else:  # casaco curto
        perfil = [(0.205, 0.45, m["detalhe"]), (0.198, 0.49, m["roupa"]),
                  (0.15, 0.62, m["detalhe"]), (0.152, 0.67, m["roupa"])]
    perfil += [(0.17, 0.83, m["roupa"]), (0.15, 0.93, m["detalhe"]),
               (0.075, 0.975, m["detalhe"])]
    p.torno((0, 0, 0), perfil, lados=14, escala=(1.0, 0.82))
    return p


def _braco(m, lado):
    p = comum.Peca()
    x = lado * OMBRO[0]
    # Ligeiramente aberto, para não atravessar o casaco ao balançar.
    pontos = [(0.00, 0.905, 0.035), (0.02, 0.87, 0.058), (0.07, 0.72, 0.052),
              (0.105, 0.60, 0.058)]
    aneis = []
    for desloc, z, raio in pontos:
        aneis.append([(x + lado * desloc + raio * math.cos(a), raio * math.sin(a), z)
                      for a in (2 * math.pi * j / 10 for j in range(10))])
    vertices = [v for anel in aneis for v in anel]
    faces = []
    for i in range(len(aneis) - 1):
        for j in range(10):
            k = (j + 1) % 10
            # O perfil desce, então a ordem é a inversa da do torno.
            faces.append(([(i + 1) * 10 + j, (i + 1) * 10 + k, i * 10 + k, i * 10 + j],
                          m["roupa"]))
    faces.append((list(range(10)), m["roupa"]))
    faces.append((list(range(39, 29, -1)), m["roupa"]))
    p.malha(vertices, faces)
    p.esfera((x + lado * 0.115, 0, 0.565), (0.048, 0.048, 0.055), m["pele"], 10, 6)
    return p


def _perna(m, lado):
    p = comum.Peca()
    x = lado * QUADRIL[0]
    p.torno((x, 0, 0), [(0.058, 0.07, m["calca"]), (0.07, 0.40, m["calca"]),
                        (0.075, 0.57, m["calca"])], lados=10)
    # Sapato: meia esfera achatada, avançada para a frente (-Y), com sola plana.
    p.torno((x, -0.03, 0), [(0.075, 0.0, m["sapato"]), (0.08, 0.035, m["sapato"]),
                            (0.062, 0.08, m["sapato"]), (0.0, 0.10, m["sapato"])],
            lados=12, escala=(1.0, 1.45))
    return p


def _casca_de_cabelo(p, mat, franja, nuca):
    """Calota que cobre o alto e a parte de trás, deixando o rosto livre."""
    def manter(c):
        dz = c.z - CABECA.z
        if c.y < -0.09:  # frente: só acima da franja
            return dz > franja
        if c.y < 0.04:  # laterais
            return dz > -0.04
        return dz > nuca

    p.esfera(CABECA, (0.244, 0.236, 0.242), mat, 20, 14, manter)


def _cabeca(nome, m):
    p = comum.Peca()
    p.torno((0, 0, 0), [(0.058, 0.95, m["pele"]), (0.058, 1.04, m["pele"])], lados=10)
    p.esfera(CABECA, (0.23, 0.22, 0.23), m["pele"], 18, 12)
    for lado in (-1, 1):
        p.esfera((lado * 0.228, 0, 1.19), (0.03, 0.035, 0.05), m["pele"], 8, 6)
    p.esfera((0, -0.218, 1.175), (0.026, 0.026, 0.024), m["pele"], 8, 6)
    cabelo = m["cabelo"]
    if nome == "elara":
        _casca_de_cabelo(p, cabelo, 0.11, -0.19)
        # Cabelo comprido pelas costas, atrás do casaco.
        p.torno((0, 0.17, 0), [(0.0, 0.66, cabelo), (0.12, 0.72, cabelo),
                               (0.19, 0.95, cabelo), (0.205, 1.15, cabelo),
                               (0.16, 1.30, cabelo), (0.0, 1.38, cabelo)],
                lados=14, escala=(1.0, 0.45))
    elif nome == "lira":
        _casca_de_cabelo(p, cabelo, 0.12, -0.17)
        for lado in (-1, 1):
            p.esfera((lado * 0.19, 0.03, 1.43), (0.105, 0.105, 0.105), cabelo, 12, 8)
    elif nome == "kael":
        _casca_de_cabelo(p, cabelo, 0.11, -0.10)
        # Topete curto e espetado.
        for x, y, z in ((-0.10, -0.08, 1.41), (0.0, -0.09, 1.43), (0.10, -0.08, 1.41),
                        (-0.05, 0.03, 1.44), (0.06, 0.03, 1.44)):
            p.torno((x, y, z), [(0.065, 0.0, cabelo), (0.045, 0.04, cabelo),
                                (0.0, 0.085, cabelo)], lados=8)
    else:
        _casca_de_cabelo(p, cabelo, 0.13, -0.20)
        # Barba curta e arredondada, sobrancelhas e coque baixo.
        p.torno((0, -0.145, 0), [(0.0, 0.83, cabelo), (0.07, 0.88, cabelo),
                                 (0.125, 0.97, cabelo), (0.14, 1.04, cabelo),
                                 (0.11, 1.085, cabelo), (0.0, 1.10, cabelo)],
                lados=14, escala=(1.0, 0.65))
        for lado in (-1, 1):
            p.esfera((lado * 0.045, -0.228, 1.135), (0.06, 0.025, 0.022), cabelo, 10, 6)
            p.esfera((lado * 0.085, -0.205, 1.285), (0.05, 0.02, 0.016), cabelo, 8, 6)
        p.esfera((0, 0.245, 1.16), (0.09, 0.075, 0.085), cabelo, 10, 8)
    return p


def _rosto(nome, m):
    p = comum.Peca()
    for lado in (-1, 1):
        p.esfera((lado * 0.085, -0.208, 1.22), (0.028, 0.016, 0.038), m["olhos"], 10, 6)
    if nome != "thalion":  # a barba cobre a boca do mestre
        # Sorriso: faixa curva colada na frente da cabeça.
        pontos = []
        for i in range(7):
            t = i / 3 - 1
            x, z = 0.062 * t, 1.118 + 0.024 * t * t
            y = -0.22 * math.sqrt(1 - (x / 0.23) ** 2 - ((z - CABECA.z) / 0.23) ** 2) - 0.007
            pontos.append((x, y, z, 0.014 - 0.008 * t * t))
        for (x0, y0, z0, h0), (x1, y1, z1, h1) in zip(pontos, pontos[1:]):
            p.face([(x0, y0, z0 - h0), (x1, y1, z1 - h1), (x1, y1, z1), (x0, y0, z0)],
                   m["boca"])
    return p


def montar(nome):
    cores = PERSONAGENS[nome]
    m = _materiais(nome, cores)
    esq = (OMBRO[0], 0, OMBRO[2])
    partes = [
        ("corpo", _corpo(m, nome == "thalion"), (0, 0, QUADRIL[2])),
        ("cabeca", _cabeca(nome, m), PESCOCO),
        ("braco_e", _braco(m, 1), esq),
        ("braco_d", _braco(m, -1), (-esq[0], 0, esq[2])),
        ("perna_e", _perna(m, 1), QUADRIL),
        ("perna_d", _perna(m, -1), (-QUADRIL[0], 0, QUADRIL[2])),
    ]
    rosto = _rosto(nome, m)
    # Ajusta à altura do contrato mexendo nos vértices (escala fica 1,1,1).
    fator = cores["altura"] / max(v.z for _, peca, _ in partes for v in peca.vertices)
    for peca in [peca for _, peca, _ in partes] + [rosto]:
        peca.vertices = [v * fator for v in peca.vertices]

    raiz = comum.vazio("raiz")
    objetos = {}
    for parte, peca, pivo in partes:
        objetos[parte] = comum.objeto(parte, peca, raiz, Vector(pivo) * fator)
    pivo = Vector(PESCOCO) * fator
    comum.objeto("rosto", rosto, objetos["cabeca"], pivo, origem_do_pai=pivo)
    return raiz


def _previa(nome, pasta):
    """Frente, três quartos e costas lado a lado."""
    altura = PERSONAGENS[nome]["altura"]
    originais = list(bpy.context.scene.collection.objects)
    for x, giro in ((-1.1, 0), (0.0, -40), (1.1, 180)):
        copias = {o: o.copy() for o in originais}
        for original, copia in copias.items():
            bpy.context.scene.collection.objects.link(copia)
            if original.parent:
                copia.parent = copias[original.parent]
            else:
                copia.location = (x, 0, 0)
                copia.rotation_euler = (0, 0, math.radians(giro))
    for original in originais:
        bpy.data.objects.remove(original)
    comum.fotografar(os.path.join(pasta, f"{nome}.png"), (0, -8, altura / 2 + 1.0),
                     (0, 0, altura / 2), 1100, 700, ortografica=3.3)


def main():
    pasta = comum.pasta_de_previas()
    for nome in PERSONAGENS:
        comum.cena_vazia()
        montar(nome)
        comum.exportar(f"assets/modelos/personagens/{nome}.glb")
        if pasta:
            _previa(nome, pasta)


main()
