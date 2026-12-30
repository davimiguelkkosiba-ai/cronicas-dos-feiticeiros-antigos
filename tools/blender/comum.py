"""Funções comuns aos geradores de modelos (rodam dentro do Blender).

Convenções do Blender: Z para cima, frente dos modelos em -Y, 1 unidade = 1 m.
Nada aqui usa sorteio: duas execuções geram arquivos idênticos.
"""

import math
import os
import sys

import bpy
from mathutils import Vector

RAIZ_PROJETO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def pasta_de_previas():
    """Pasta passada depois de `--`; None quando não se quer prévia."""
    if "--" not in sys.argv:
        return None
    extras = sys.argv[sys.argv.index("--") + 1:]
    return extras[0] if extras else None


def _linear(canal):
    c = canal / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def material(nome, cor, aspereza=0.85):
    """Material liso (só Principled BSDF), com backface culling ligado."""
    existente = bpy.data.materials.get(nome)
    if existente:
        return existente
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    mat.use_backface_culling = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    rgb = [_linear(int(cor[i:i + 2], 16)) for i in (0, 2, 4)]
    bsdf.inputs["Base Color"].default_value = (*rgb, 1.0)
    bsdf.inputs["Roughness"].default_value = aspereza
    bsdf.inputs["Metallic"].default_value = 0.0
    mat.diffuse_color = (*rgb, 1.0)
    return mat


class Peca:
    """Acumula vértices e faces, em coordenadas do mundo, de um futuro objeto."""

    def __init__(self):
        self.vertices = []
        self.faces = []
        self.materiais = []

    def face(self, pontos, mat):
        inicio = len(self.vertices)
        self.vertices.extend(Vector(p) for p in pontos)
        self.faces.append(list(range(inicio, len(self.vertices))))
        self.materiais.append(mat)

    def malha(self, vertices, faces):
        """Junta vértices compartilhados. `faces`: lista de (índices, material)."""
        inicio = len(self.vertices)
        self.vertices.extend(Vector(p) for p in vertices)
        for indices, mat in faces:
            self.faces.append([inicio + i for i in indices])
            self.materiais.append(mat)

    def caixa(self, x, y, z, mat, omitir=()):
        """Caixa pelos intervalos (min, max). `omitir`: faces escondidas, como '-z'."""
        (x0, x1), (y0, y1), (z0, z1) = x, y, z
        lados = {
            "-z": [(x0, y0, z0), (x0, y1, z0), (x1, y1, z0), (x1, y0, z0)],
            "+z": [(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)],
            "-y": [(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)],
            "+y": [(x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1)],
            "-x": [(x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1)],
            "+x": [(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)],
        }
        for nome, pontos in lados.items():
            if nome not in omitir:
                self.face(pontos, mat)

    def torno(self, centro, perfil, lados=12, escala=(1.0, 1.0), manter=None):
        """Sólido de revolução em torno de Z.

        `perfil`: lista de (raio, z, material) de baixo para cima; o material vale
        para o trecho que começa naquele ponto. Raio 0 fecha em ponta; senão a
        extremidade ganha tampa. `manter(centro_da_face)` permite recortar.
        """
        cx, cy, cz = centro
        vertices, aneis = [], []
        for raio, z, _ in perfil:
            if raio == 0:
                aneis.append([len(vertices)] * lados)
                vertices.append((cx, cy, cz + z))
                continue
            aneis.append(list(range(len(vertices), len(vertices) + lados)))
            for j in range(lados):
                a = 2 * math.pi * j / lados
                vertices.append((cx + raio * escala[0] * math.cos(a),
                                 cy + raio * escala[1] * math.sin(a), cz + z))
        faces = []
        for i in range(len(perfil) - 1):
            baixo, cima = aneis[i], aneis[i + 1]
            for j in range(lados):
                k = (j + 1) % lados
                indices = list(dict.fromkeys([baixo[j], baixo[k], cima[k], cima[j]]))
                if len(indices) > 2:
                    faces.append((indices, perfil[i][2]))
        if perfil[0][0] > 0:
            faces.append((list(reversed(aneis[0])), perfil[0][2]))
        if perfil[-1][0] > 0:
            faces.append((aneis[-1], perfil[-2][2]))
        if manter:
            faces = [f for f in faces
                     if manter(sum((Vector(vertices[i]) for i in f[0]), Vector()) / len(f[0]))]
        usados = sorted({i for indices, _ in faces for i in indices})
        novo = {antigo: n for n, antigo in enumerate(usados)}
        self.malha([vertices[i] for i in usados],
                   [([novo[i] for i in indices], mat) for indices, mat in faces])

    def esfera(self, centro, raios, mat, lados=12, aneis=8, manter=None):
        rx, ry, rz = raios
        perfil = [(0 if i in (0, aneis) else math.sin(math.pi * i / aneis),
                   -rz * math.cos(math.pi * i / aneis), mat) for i in range(aneis + 1)]
        self.torno(centro, perfil, lados, (rx, ry), manter)


def vazio(nome):
    obj = bpy.data.objects.new(nome, None)
    bpy.context.scene.collection.objects.link(obj)
    return obj


def objeto(nome, peca, pai=None, origem=(0, 0, 0), origem_do_pai=(0, 0, 0)):
    """Cria o objeto com a origem em `origem`, sem rotação nem escala."""
    origem = Vector(origem)
    malha = bpy.data.meshes.new(nome)
    malha.from_pydata([v - origem for v in peca.vertices], [], peca.faces)
    nomes = list(dict.fromkeys(m.name for m in peca.materiais))
    for n in nomes:
        malha.materials.append(bpy.data.materials[n])
    for poligono, mat in zip(malha.polygons, peca.materiais):
        poligono.material_index = nomes.index(mat.name)
        poligono.use_smooth = True
    malha.set_sharp_from_angle(angle=math.radians(40))
    obj = bpy.data.objects.new(nome, malha)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = pai
    obj.location = origem - Vector(origem_do_pai)
    return obj


def cena_vazia():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def exportar(caminho_relativo):
    destino = os.path.join(RAIZ_PROJETO, *caminho_relativo.split("/"))
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=destino,
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_texcoords=False,
        export_normals=True,
        export_materials="EXPORT",
        export_animations=False,
        export_cameras=False,
        export_lights=False,
        export_extras=False,
    )
    print(f"gerado {caminho_relativo}: {os.path.getsize(destino)} bytes")


def fotografar(destino, olho, alvo, largura=960, altura=600, lente=None, ortografica=None):
    """Prévia com Cycles em CPU. Chamar só depois de exportar: cria câmera e luz."""
    cena = bpy.context.scene
    camera = bpy.data.cameras.new("previa")
    if ortografica:
        camera.type = "ORTHO"
        camera.ortho_scale = ortografica
    elif lente:
        camera.lens = lente
    obj = bpy.data.objects.new("previa", camera)
    cena.collection.objects.link(obj)
    obj.location = olho
    obj.rotation_euler = (Vector(alvo) - Vector(olho)).to_track_quat("-Z", "Y").to_euler()
    cena.camera = obj
    sol = bpy.data.lights.new("sol", "SUN")
    sol.energy = 2.5
    sol.use_shadow = False
    luz = bpy.data.objects.new("sol", sol)
    cena.collection.objects.link(luz)
    luz.rotation_euler = (math.radians(45), 0, math.radians(-25))
    mundo = cena.world or bpy.data.worlds.new("mundo")
    cena.world = mundo
    mundo.use_nodes = True
    fundo = next(n for n in mundo.node_tree.nodes if n.type == "BACKGROUND")
    fundo.inputs["Color"].default_value = (0.55, 0.62, 0.72, 1)
    fundo.inputs["Strength"].default_value = 0.8
    cena.view_settings.view_transform = "Standard"
    cena.render.engine = "CYCLES"
    cena.cycles.samples = 24
    cena.render.resolution_x = largura
    cena.render.resolution_y = altura
    cena.render.filepath = destino
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(obj)
    bpy.data.objects.remove(luz)
    print(f"previa {destino}")
