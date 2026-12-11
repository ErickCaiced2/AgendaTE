import behave.runner
from behave import *

from datetime import time, date

from features.utilidades import inicio as _inicio, sede as _sede, ejecutar, dias
from src.entidades import ROL_ADMIN


@step('que soy un administrador')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    context.rol = ROL_ADMIN
    assert context.rol == ROL_ADMIN


@step('que no soy un administrador')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    context.rol = "estilista"
    assert context.rol != ROL_ADMIN


@step('defino la jornada de "{especialista}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).modificar_jornada, context.rol, especialista,
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('que "{especialista}" tiene la jornada de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).modificar_jornada(ROL_ADMIN, especialista,
                                           time.fromisoformat(entrada), time.fromisoformat(salida))
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida))


@step('la jornada de "{especialista}" es de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, especialista: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).especialistas[especialista]
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida)), \
        f"Jornada {esp.entrada}-{esp.salida}"


@step('programo los días laborables de "{especialista}" como "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type texto: str
    """
    ejecutar(context, _sede(context).programar_dias, context.rol, especialista, dias(texto))


@step('que "{especialista}" trabaja los días "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type texto: str
    """
    _sede(context).programar_dias(ROL_ADMIN, especialista, dias(texto))
    assert _sede(context).especialistas[especialista].dias == dias(texto)


@step('"{especialista}" no está disponible para "{servicio}" el "{fecha}" a las "{hora}" por "{motivo}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str, motivo: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    :type motivo: str
    """
    real = _sede(context).evaluar(especialista, servicio, _inicio(fecha, hora))
    assert real == motivo, f"Motivo {real!r} != {motivo!r}"


@step('"{especialista}" está disponible para "{servicio}" el "{fecha}" a las "{hora}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, fecha: str, hora: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type fecha: str
    :type hora: str
    """
    real = _sede(context).evaluar(especialista, servicio, _inicio(fecha, hora))
    assert real is None, f"No disponible: {real}"


@step('declaro festivo el "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).declarar_festivo, context.rol, date.fromisoformat(fecha))


@step('quito el festivo del "{fecha}"')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    ejecutar(context, _sede(context).quitar_festivo, context.rol, date.fromisoformat(fecha))


@step('registro la ausencia de "{especialista}" del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    ejecutar(context, _sede(context).registrar_ausencia, context.rol, especialista,
             date.fromisoformat(desde), date.fromisoformat(hasta))


@step('que "{especialista}" tiene una ausencia del "{desde}" al "{hasta}"')
def step_impl(context: behave.runner.Context, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    _sede(context).registrar_ausencia(ROL_ADMIN, especialista,
                                      date.fromisoformat(desde), date.fromisoformat(hasta))
    assert (date.fromisoformat(desde), date.fromisoformat(hasta)) in \
        _sede(context).especialistas[especialista].ausencias


@step('el "{fecha}" figura como festivo')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    assert date.fromisoformat(fecha) in _sede(context).festivos


@step('el "{fecha}" no figura como festivo')
def step_impl(context: behave.runner.Context, fecha: str):
    """
    :type context: behave.runner.Context
    :type fecha: str
    """
    assert date.fromisoformat(fecha) not in _sede(context).festivos


@step('"{especialista}" tiene {cantidad:d} ausencia(s) registrada(s)')
def step_impl(context: behave.runner.Context, especialista: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type cantidad: int
    """
    real = len(_sede(context).especialistas[especialista].ausencias)
    assert real == cantidad, f"Ausencias: {real}, esperadas: {cantidad}"


@step('creo el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" todos los días')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    :type desde: str
    :type hasta: str
    """
    ejecutar(context, _sede(context).crear_evento_recurrente, context.rol, especialista, nombre,
             time.fromisoformat(desde), time.fromisoformat(hasta), None)


@step('creo el evento recurrente "{nombre}" de "{especialista}" de "{desde}" a "{hasta}" los días "{texto}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str, desde: str, hasta: str, texto: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    :type desde: str
    :type hasta: str
    :type texto: str
    """
    ejecutar(context, _sede(context).crear_evento_recurrente, context.rol, especialista, nombre,
             time.fromisoformat(desde), time.fromisoformat(hasta), dias(texto))


@step('que "{especialista}" tiene el evento recurrente "{nombre}" de "{desde}" a "{hasta}" todos los días')
def step_impl(context: behave.runner.Context, especialista: str, nombre: str, desde: str, hasta: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type nombre: str
    :type desde: str
    :type hasta: str
    """
    _sede(context).crear_evento_recurrente(ROL_ADMIN, especialista, nombre,
                                           time.fromisoformat(desde), time.fromisoformat(hasta), None)
    assert nombre in [b.nombre for b in _sede(context).especialistas[especialista].bloqueos]


@step('que "{especialista}" tiene el evento recurrente "{nombre}" de "{desde}" a "{hasta}" los días "{texto}"')
def step_impl(context: behave.runner.Context, especialista: str, nombre: str, desde: str, hasta: str, texto: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type nombre: str
    :type desde: str
    :type hasta: str
    :type texto: str
    """
    _sede(context).crear_evento_recurrente(ROL_ADMIN, especialista, nombre,
                                           time.fromisoformat(desde), time.fromisoformat(hasta), dias(texto))
    bloqueos = {b.nombre: b for b in _sede(context).especialistas[especialista].bloqueos}
    assert bloqueos[nombre].dias == dias(texto)


@step('elimino el evento recurrente "{nombre}" de "{especialista}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    """
    ejecutar(context, _sede(context).eliminar_evento_recurrente, context.rol, especialista, nombre)


@step('"{especialista}" tiene {cantidad:d} evento(s) recurrente(s)')
def step_impl(context: behave.runner.Context, especialista: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type cantidad: int
    """
    real = len(_sede(context).especialistas[especialista].bloqueos)
    assert real == cantidad, f"Eventos: {real}, esperados: {cantidad}"


@step('que se eliminó el evento recurrente "{nombre}" de "{especialista}"')
def step_impl(context: behave.runner.Context, nombre: str, especialista: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type especialista: str
    """
    _sede(context).eliminar_evento_recurrente(ROL_ADMIN, especialista, nombre)
    assert nombre not in [b.nombre for b in _sede(context).especialistas[especialista].bloqueos]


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
