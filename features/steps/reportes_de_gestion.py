from datetime import date

import behave.runner
from behave import *

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar


@step('consulto el reporte de citas del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type desde: str
    :type hasta: str
    """
    reporte = ejecutar(context, _sede(context).reporte_citas, context.rol,
                       date.fromisoformat(desde), date.fromisoformat(hasta))
    context.mensaje = reporte.mensaje if reporte else None


@step('el reporte indica {total:d} cita(s): {confirmadas:d} confirmada(s) y {canceladas:d} cancelada(s)')
def step_impl(context: behave.runner.Context, total: int, confirmadas: int, canceladas: int):
    """
    :type context: behave.runner.Context
    :type total: int
    :type confirmadas: int
    :type canceladas: int
    """
    reporte = context.resultado
    assert reporte is not None, f"Rechazada: {context.rechazo}"
    assert (reporte.total, reporte.confirmadas, reporte.canceladas) == (total, confirmadas, canceladas), reporte


@step('la tasa de cancelación es {tasa:g}%')
def step_impl(context: behave.runner.Context, tasa: float):
    """
    :type context: behave.runner.Context
    :type tasa: float
    """
    assert context.resultado.tasa_cancelacion == tasa, context.resultado.tasa_cancelacion


@step('el reporte por servicio es:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["servicio"]: int(f["citas"]) for f in context.table}
    assert context.resultado.por_servicio == esperado, context.resultado.por_servicio


@step('el reporte por especialista es:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = {f["especialista"]: int(f["citas"]) for f in context.table}
    assert context.resultado.por_especialista == esperado, context.resultado.por_especialista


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
