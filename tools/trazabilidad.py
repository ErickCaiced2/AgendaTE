"""Genera docs/Trazabilidad.md cruzando docs/Proyecto.md con las etiquetas de los .feature.

Uso (desde la raíz del proyecto):
    python tools/trazabilidad.py            # genera la matriz
    python tools/trazabilidad.py --check    # además falla (código 1) si hay huecos
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PROYECTO = RAIZ / "docs" / "Proyecto.md"
SALIDA = RAIZ / "docs" / "Trazabilidad.md"
FEATURES = RAIZ / "features"


def leer_proyecto():
    objetivos, capacidades, caracteristicas, reglas = {}, {}, {}, {}
    seccion = None
    for linea in PROYECTO.read_text(encoding="utf-8").splitlines():
        if linea.startswith("## "):
            seccion = linea[3:].strip()
            continue
        texto = linea.rstrip("\\").strip()
        if seccion and seccion.startswith("Objetivos") and (m := re.match(r"^(\d+)\.\s+(.*)", texto)):
            objetivos[m.group(1)] = m.group(2)
        elif seccion == "Capacidades" and (m := re.match(r"^(\d+\.\d+)\.\s+(.*)", texto)):
            capacidades[m.group(1)] = m.group(2)
        elif seccion == "Características" and (m := re.match(r"^(\d+\.\d+\.\d+)\.\s+(.*)", texto)):
            caracteristicas[m.group(1)] = re.sub(r"\s*\[[^\]]*\]$", "", m.group(2))
        elif seccion == "Características" and (m := re.match(r"^- \*\*(RN-\d+)\.\*\*\s+(.*)", texto)):
            reglas[m.group(1)] = m.group(2)
    return objetivos, capacidades, caracteristicas, reglas


def leer_features():
    """Devuelve [(archivo, objetivo, capacidad, {caracteristica: casos}, [escenarios sin etiqueta])]."""
    resultado = []
    for archivo in sorted(FEATURES.glob("*.feature")):
        etiquetas, objetivo, capacidad = [], None, None
        casos = defaultdict(int)
        sin_etiqueta, actual, en_ejemplos, filas = [], None, False, 0

        def cerrar_ejemplos():
            nonlocal filas
            if actual and filas > 1:
                for c in actual:
                    casos[c] += filas - 1
            filas = 0

        for linea in archivo.read_text(encoding="utf-8").splitlines():
            t = linea.strip()
            if t.startswith("@"):
                etiquetas = t.split()
            elif t.startswith("Característica:"):
                objetivo = next((e[len("@objetivo-"):] for e in etiquetas if e.startswith("@objetivo-")), None)
                capacidad = next((e[len("@capacidad-"):] for e in etiquetas if e.startswith("@capacidad-")), None)
                etiquetas = []
            elif t.startswith(("Escenario:", "Esquema del escenario:")):
                if en_ejemplos:
                    cerrar_ejemplos()
                en_ejemplos = False
                actual = [e[1:] for e in etiquetas if re.fullmatch(r"@(\d+\.\d+\.\d+|RN-\d+)", e)]
                if not actual:
                    sin_etiqueta.append(t)
                if t.startswith("Escenario:"):
                    for c in actual:
                        casos[c] += 1
                etiquetas = []
            elif t.startswith("Ejemplos:"):
                if en_ejemplos:
                    cerrar_ejemplos()
                en_ejemplos = True
            elif en_ejemplos and t.startswith("|"):
                filas += 1
        if en_ejemplos:
            cerrar_ejemplos()
        resultado.append((archivo.name, objetivo, capacidad, dict(casos), sin_etiqueta))
    return resultado


def main():
    objetivos, capacidades, caracteristicas, reglas = leer_proyecto()
    features = leer_features()
    casos_por_caracteristica = defaultdict(int)
    archivo_por_capacidad = {}
    problemas = []

    for archivo, objetivo, capacidad, casos, sin_etiqueta in features:
        archivo_por_capacidad[capacidad] = archivo
        if objetivo not in objetivos:
            problemas.append(f"{archivo}: objetivo {objetivo!r} no existe en Proyecto.md")
        if capacidad not in capacidades:
            problemas.append(f"{archivo}: capacidad {capacidad!r} no existe en Proyecto.md")
        elif objetivo and not capacidad.startswith(objetivo + "."):
            problemas.append(f"{archivo}: la capacidad {capacidad} no pertenece al objetivo {objetivo}")
        for car, n in casos.items():
            if car.startswith("RN-"):
                if car not in reglas:
                    problemas.append(f"{archivo}: regla {car} no existe en Proyecto.md")
                casos_por_caracteristica[car] += n
                continue
            if car not in caracteristicas:
                problemas.append(f"{archivo}: característica {car} no existe en Proyecto.md")
            elif not car.startswith(capacidad + "."):
                problemas.append(f"{archivo}: la característica {car} no pertenece a la capacidad {capacidad}")
            casos_por_caracteristica[car] += n
        for titulo in sin_etiqueta:
            problemas.append(f"{archivo}: escenario sin etiqueta de característica: {titulo}")

    for car in caracteristicas:
        if casos_por_caracteristica[car] == 0:
            problemas.append(f"Característica {car} ({caracteristicas[car]}) sin escenarios")
    for rn in reglas:
        if casos_por_caracteristica[rn] == 0:
            problemas.append(f"Regla {rn} ({reglas[rn]}) sin escenarios")
    for cap in capacidades:
        if cap not in archivo_por_capacidad:
            problemas.append(f"Capacidad {cap} ({capacidades[cap]}) sin archivo .feature")

    total = sum(casos_por_caracteristica.values())
    lineas = [
        "# Matriz de trazabilidad",
        "",
        "> Generada por `tools/trazabilidad.py` a partir de `docs/Proyecto.md` y las etiquetas de `features/`. No editar a mano.",
        "",
        f"**{len(objetivos)} objetivos · {len(capacidades)} capacidades · {len(caracteristicas)} características · {total} casos de prueba**",
        "",
        "| Objetivo | Capacidad | Característica | Casos | Feature |",
        "|---|---|---|---:|---|",
    ]
    for car, nombre in caracteristicas.items():
        cap = car.rsplit(".", 1)[0]
        obj = cap.split(".")[0]
        lineas.append(
            f"| {obj} | {cap} {capacidades.get(cap, '?')} | {car} {nombre} | "
            f"{casos_por_caracteristica[car]} | {archivo_por_capacidad.get(cap, '—')} |")
    if reglas:
        lineas += ["", "## Reglas de negocio transversales", "", "| Regla | Casos |", "|---|---:|"]
        lineas += [f"| {rn} {nombre} | {casos_por_caracteristica[rn]} |" for rn, nombre in reglas.items()]
    lineas += ["", "## Verificación", ""]
    lineas += [f"- {p}" for p in problemas] if problemas else ["Sin huecos: toda característica tiene escenarios y todas las etiquetas son coherentes."]
    SALIDA.write_text("\n".join(lineas) + "\n", encoding="utf-8")
    print(f"{SALIDA.relative_to(RAIZ)}: {total} casos, {len(problemas)} problema(s)")
    for p in problemas:
        print(" -", p)
    if "--check" in sys.argv and problemas:
        sys.exit(1)


if __name__ == "__main__":
    main()
