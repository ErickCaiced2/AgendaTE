import behave.runner
from behave import *

from features.utilidades import sede as _sede, ejecutar
from src.entidades import Cadena, Sede, Servicio, ROL_ADMIN


@step('la cadena de salones con las sedes:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    cadena = Cadena()
    for fila in context.table:
        sede = Sede(fila["nombre"], ciudad=fila["ciudad"],
                    ubicacion=(float(fila["x"]), float(fila["y"])))
        cadena.agregar_sede(sede)
        context.sedes[sede.nombre] = sede
    context.cadena = cadena
    assert set(cadena.sedes) == {f["nombre"] for f in context.table}
    for fila in context.table:
        creada = cadena.sedes[fila["nombre"]]
        assert creada.ciudad == fila["ciudad"]
        assert creada.ubicacion == (float(fila["x"]), float(fila["y"]))


@step('la sede "{nombre}" ofrece los servicios:')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = _sede(context, nombre)
    for fila in context.table:
        sede.agregar_servicio(Servicio(fila["servicio"], int(fila["duracion_min"]), fila["tipo"]))
    for fila in context.table:
        creado = sede.servicios[fila["servicio"]]
        assert (creado.duracion_min, creado.tipo) == (int(fila["duracion_min"]), fila["tipo"])


@step('que la sede "{nombre}" está cerrada')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    context.cadena.cerrar_sede(ROL_ADMIN, nombre)
    assert not context.cadena.sedes[nombre].activa


@step('creo la sede "{nombre}" en la ciudad "{ciudad}" en el punto ({x:g}, {y:g})')
def step_impl(context: behave.runner.Context, nombre: str, ciudad: str, x: float, y: float):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type ciudad: str
    :type x: float
    :type y: float
    """
    sede = ejecutar(context, context.cadena.crear_sede, context.rol, nombre, ciudad, (x, y))
    if sede is not None:
        context.sedes[nombre] = sede


@step('creo la sede "{nombre}" sin ciudad')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, context.cadena.crear_sede, context.rol, nombre, "  ")


@step('cierro la sede "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, context.cadena.cerrar_sede, context.rol, nombre)


@step('la cadena tiene {cantidad:d} sede(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.cadena.sedes) == cantidad, list(context.cadena.sedes)


@step('la sede "{nombre}" figura en "{ciudad}" en el punto ({x:g}, {y:g})')
def step_impl(context: behave.runner.Context, nombre: str, ciudad: str, x: float, y: float):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type ciudad: str
    :type x: float
    :type y: float
    """
    sede = context.cadena.sedes[nombre]
    assert (sede.ciudad, sede.ubicacion) == (ciudad, (x, y)), (sede.ciudad, sede.ubicacion)


@step('la sede "{nombre}" no tiene servicios ni especialistas')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    sede = context.cadena.sedes[nombre]
    assert not sede.servicios and not sede.especialistas


@step('la sede "{nombre}" está cerrada')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert not context.cadena.sedes[nombre].activa


@step('la sede "{nombre}" sigue abierta')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert context.cadena.sedes[nombre].activa


@step('busco las sedes de la ciudad "{ciudad}"')
def step_impl(context: behave.runner.Context, ciudad: str):
    """
    :type context: behave.runner.Context
    :type ciudad: str
    """
    context.resultados = context.cadena.sedes_en(ciudad)
    context.mensaje = context.resultados.mensaje


@step('busco las sedes cercanas al punto ({x:g}, {y:g})')
def step_impl(context: behave.runner.Context, x: float, y: float):
    """
    :type context: behave.runner.Context
    :type x: float
    :type y: float
    """
    context.resultados = context.cadena.sedes_cercanas((x, y))
    context.mensaje = context.resultados.mensaje


@step('busco las sedes a menos de {radio:g} km del punto ({x:g}, {y:g})')
def step_impl(context: behave.runner.Context, radio: float, x: float, y: float):
    """
    :type context: behave.runner.Context
    :type radio: float
    :type x: float
    :type y: float
    """
    context.resultados = context.cadena.sedes_cercanas((x, y), radio)
    context.mensaje = context.resultados.mensaje


@step('el sistema muestra las sedes en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    if "distancia_km" in context.table.headings:
        esperado = [(f["sede"], float(f["distancia_km"])) for f in context.table]
    else:
        esperado = [f["sede"] for f in context.table]
    assert context.resultados.items == esperado, f"{context.resultados.items} != {esperado}"


@step('el sistema encuentra {cantidad:d} sede(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.resultados.items) == cantidad, context.resultados.items
