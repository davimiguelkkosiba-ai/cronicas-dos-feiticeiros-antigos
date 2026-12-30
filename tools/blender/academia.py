"""Gera o salão da Academia (assets/modelos/cenarios/f01_academia.glb).

No jogo, x = X e z = -Y do Blender. Salão de x -8 a 8 e z -12 a 12, sem teto e
sem parede em z = 12 (Y = -12). Sai uma malha por material.
"""

import math
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import comum  # noqa: E402

CORES = {
    "piso_claro": "EADFC8", "piso_creme": "D8C6A2", "pedra": "B9AFC9",
    "madeira": "8A5A36", "roxo": "6E3FA3", "ouro": "E6B84A", "azul": "3F7FD0",
    "verde": "3FA873", "rosa": "D9678F", "amarelo": "FFE08A",
}
COLUNAS_Z = (8, 3, -2, -7)  # z do jogo


class Salao:
    def __init__(self):
        self.pecas = {nome: comum.Peca() for nome in CORES}
        self.mats = {nome: comum.material(nome, cor) for nome, cor in CORES.items()}

    def caixa(self, nome, x, y, z, omitir=()):
        self.pecas[nome].caixa(x, y, z, self.mats[nome], omitir)

    def face(self, nome, pontos):
        self.pecas[nome].face(pontos, self.mats[nome])

    def chao(self, nome, x0, x1, y0, y1, z=0.0):
        self.face(nome, [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)])

    def placa(self, nome, pontos, y):
        """Polígono vertical voltado para -Y; `pontos` em (x, z), anti-horário."""
        self.face(nome, [(x, y, z) for x, z in pontos])


def piso_e_tapete(s):
    for i in range(8):
        for j in range(12):
            nome = "piso_claro" if (i + j) % 2 == 0 else "piso_creme"
            s.chao(nome, -8 + 2 * i, -6 + 2 * i, -12 + 2 * j, -10 + 2 * j)
    # Tapete 2 cm acima do piso: faixas encostadas, sem sobreposição.
    s.chao("roxo", -1.32, 1.32, -11.5, 10.6, 0.02)
    s.chao("ouro", -1.5, -1.32, -11.5, 10.6, 0.02)
    s.chao("ouro", 1.32, 1.5, -11.5, 10.6, 0.02)
    for k in range(7):  # losangos no meio do tapete, 1 cm acima dele
        y = -9.5 + 3 * k
        s.face("ouro", [(0, y - 0.45, 0.03), (0.3, y, 0.03),
                        (0, y + 0.45, 0.03), (-0.3, y, 0.03)])


def paredes(s):
    s.caixa("pedra", (-8.3, 8.3), (12, 12.3), (0, 4.85), omitir=("-z", "+z"))
    s.caixa("ouro", (-8.3, 8.3), (12, 12.3), (4.85, 5.0), omitir=("-z",))
    for x in ((-8.3, -8.0), (8.0, 8.3)):
        s.caixa("pedra", x, (-12, 12), (0, 4.85), omitir=("-z", "+z", "+y"))
        s.caixa("ouro", x, (-12, 12), (4.85, 5.0), omitir=("-z", "+y"))


def colunas(s):
    perfil = [(0.50, 0.0), (0.50, 0.22), (0.38, 0.34), (0.33, 4.45),
              (0.48, 4.68), (0.48, 5.0)]
    materiais = ["ouro", "piso_creme", "piso_creme", "piso_creme", "ouro", "ouro"]
    for x in (-6, 6):
        for z in COLUNAS_Z:
            # Um perfil por material: o torno fica sem faces internas.
            for inicio, fim in ((0, 1), (1, 4), (4, 5)):
                nome = materiais[inicio]
                trecho = [(r, h, s.mats[nome]) for r, h in perfil[inicio:fim + 1]]
                _casca(s.pecas[nome], (x, -z, 0), trecho, tampa=fim == 5)


def _casca(peca, centro, perfil, tampa, lados=14):
    """Trecho de torno sem as tampas das emendas (só a de cima, se pedida)."""
    altura_topo = centro[2] + perfil[-1][1]

    def manter(c):
        plana_embaixo = abs(c.z - (centro[2] + perfil[0][1])) < 1e-6
        plana_em_cima = abs(c.z - altura_topo) < 1e-6
        return not plana_embaixo and (tampa or not plana_em_cima)

    peca.torno(centro, perfil, lados, manter=manter)


def estante(s, lado, centro_y):
    """Estante encostada na parede; `lado` -1 esquerda, 1 direita."""
    def x(a, b):  # a e b são distâncias ao centro do salão
        return (a, b) if lado > 0 else (-b, -a)

    fundo = "+x" if lado > 0 else "-x"  # face encostada na parede
    y0, y1 = centro_y - 1.2, centro_y + 1.2
    s.caixa("madeira", x(7.88, 7.99), (y0 + 0.1, y1 - 0.1), (0, 3.0),
            omitir=("-z", fundo, "-y", "+y"))
    for a, b in ((y0, y0 + 0.1), (y1 - 0.1, y1)):
        s.caixa("madeira", x(7.45, 7.99), (a, b), (0, 3.0), omitir=("-z", fundo))
    livros = ("roxo", "azul", "verde", "rosa", "amarelo", "azul", "roxo", "verde")
    for n, z in enumerate((0.05, 0.75, 1.45, 2.15, 2.88)):
        s.caixa("madeira", x(7.45, 7.88), (y0 + 0.1, y1 - 0.1), (z, z + 0.1),
                omitir=(fundo, "-y", "+y"))
        if n == 4:
            break
        y = y0 + 0.16
        for i in range(9):
            largura = 0.14 + 0.04 * ((i * 3 + n) % 4)
            altura = 0.40 + 0.05 * ((i * 5 + n * 2) % 4)
            if y + largura > y1 - 0.14:
                break
            if (i + n * 3) % 7 != 6:  # alguns vãos
                s.caixa(livros[(i + n * 2) % len(livros)], x(7.52, 7.86),
                        (y, y + largura), (z + 0.1, z + 0.1 + altura),
                        omitir=("-z", fundo))
            y += largura + 0.015


def vitral(s, cx, largura, cores):
    """Janela em arco: fundo dourado e vidros 2 cm à frente dele."""
    meia, base, ombro = largura / 2, 1.5, 3.4

    def arco(raio, a0, a1, passos=4):
        return [(cx + raio * math.cos(a0 + (a1 - a0) * i / passos),
                 ombro + raio * math.sin(a0 + (a1 - a0) * i / passos))
                for i in range(passos + 1)]

    moldura = [(cx - meia, base), (cx + meia, base)] + arco(meia, 0, math.pi, 16)
    s.placa("ouro", moldura, 11.98)
    borda, vao = 0.1, 0.06
    interno = meia - borda
    coluna = (2 * interno - vao) / 2
    linhas = 3
    linha = (ombro - base - borda - linhas * vao) / linhas
    for i in range(2):
        for j in range(linhas):
            x0 = cx - interno + i * (coluna + vao)
            z0 = base + borda + j * (linha + vao)
            s.placa(cores[(i + j) % len(cores)],
                    [(x0, z0), (x0 + coluna, z0), (x0 + coluna, z0 + linha), (x0, z0 + linha)],
                    11.96)
    for k in range(3):  # gomos do arco
        a0, a1 = k * math.pi / 3 + 0.03, (k + 1) * math.pi / 3 - 0.03
        s.placa(cores[(k + 1) % len(cores)], [(cx, ombro + 0.03)] + arco(interno, a0, a1), 11.96)


def estandarte(s, cx):
    s.caixa("ouro", (cx - 0.55, cx + 0.55), (11.86, 11.94), (4.15, 4.23))
    s.placa("roxo", [(cx - 0.42, 2.0), (cx, 1.6), (cx + 0.42, 2.0),
                     (cx + 0.42, 4.15), (cx - 0.42, 4.15)], 11.9)
    estrela = []
    for i in range(12):  # estrela de seis pontas
        a = math.pi / 2 + i * math.pi / 6
        r = 0.3 if i % 2 == 0 else 0.13
        estrela.append((cx + r * math.cos(a), 3.1 + r * math.sin(a)))
    s.placa("ouro", estrela, 11.88)


def main():
    comum.cena_vazia()
    s = Salao()
    piso_e_tapete(s)
    paredes(s)
    colunas(s)
    for lado in (-1, 1):
        for centro_y in (-5.5, -0.5, 4.5, 9.5):
            estante(s, lado, centro_y)
    vitral(s, 0, 2.6, ("azul", "amarelo", "rosa"))
    for lado in (-1, 1):
        vitral(s, lado * 4.6, 1.8, ("verde", "azul", "amarelo"))
        estandarte(s, lado * 2.45)
        estandarte(s, lado * 6.6)
    for nome, peca in s.pecas.items():
        comum.objeto(nome, peca)
    comum.exportar("assets/modelos/cenarios/f01_academia.glb")

    pasta = comum.pasta_de_previas()
    if pasta:
        # Câmera do jogo no início (jogador em z = 9) e visão do alto.
        comum.fotografar(os.path.join(pasta, "academia_jogo.png"),
                         (0, -15.5, 4.5), (0, -8, 1.2), 1280, 720, lente=26)
        comum.fotografar(os.path.join(pasta, "academia_alto.png"),
                         (0, -24, 17), (0, 1, 0), 1280, 900, lente=38)
        comum.fotografar(os.path.join(pasta, "academia_fundo.png"),
                         (-2, -0.5, 3), (1.5, 12, 2.2), 1280, 720, lente=24)


main()
