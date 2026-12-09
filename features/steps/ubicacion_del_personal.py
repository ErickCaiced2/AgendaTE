import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, ejecutar


@step('consulto el mapa del personal el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    :type hora: str
    """
    ejecutar(context, context.cadena.mapa_personal, context.rol, _inicio(fecha, hora))


@step('el mapa muestra:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    assert context.resultado is not None, f"Rechazado: {context.rechazo}"
    columnas = context.table.headings
    posiciones = {(p.sede, p.especialista) if "sede" in columnas else p.especialista: p
                  for p in context.resultado}
    esperado_en_orden = []
    for fila in context.table:
        clave = (fila["sede"], fila["especialista"]) if "sede" in columnas else fila["especialista"]
        assert clave in posiciones, f"{clave} no está en el mapa: {list(posiciones)}"
        p = posiciones[clave]
        reales = {"sede": p.sede, "especialista": p.especialista, "estado": p.estado,
                  "x": str(int(p.ubicacion[0])), "y": str(int(p.ubicacion[1]))}
        for col in columnas:
            assert reales[col] == fila[col], f"{clave} {col}: {reales[col]!r} != {fila[col]!r}"
        esperado_en_orden.append(clave)
    if "sede" in columnas:
        assert [(p.sede, p.especialista) for p in context.resultado] == esperado_en_orden, \
            "El mapa no sigue el orden esperado (sede y luego especialista)"


@step('el mapa no muestra a "{especialista}"')
def step_impl(context: behave.runner.Context, especialista: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    """
    assert context.resultado is not None, f"Rechazado: {context.rechazo}"
    assert especialista not in [p.especialista for p in context.resultado]
