from datetime import date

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


@step('busco servicios de tipo "{tipo}"')
def step_impl(context: behave.runner.Context, tipo: str):
    """
    :type context: behave.runner.Context
    :type tipo: str
    """
    context.resultados = context.cadena.buscar_servicios(tipo)
    context.mensaje = context.resultados.mensaje


@step('busco en la ciudad "{ciudad}" los servicios de tipo "{tipo}"')
def step_impl(context: behave.runner.Context, ciudad: str, tipo: str):
    """
    :type context: behave.runner.Context
    :type ciudad: str
    :type tipo: str
    """
    context.resultados = context.cadena.buscar_servicios(tipo, ciudad)
    context.mensaje = context.resultados.mensaje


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


@step('el sistema muestra los servicios en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = [(f["sede"], f["servicio"], int(f["duracion_min"])) for f in context.table]
    assert context.resultados.items == esperado, f"{context.resultados.items} != {esperado}"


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


@step('el sistema encuentra {cantidad:d} servicio(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.resultados.items) == cantidad, context.resultados.items


@step('el sistema encuentra {cantidad:d} sede(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.resultados.items) == cantidad, context.resultados.items


@step('consulto los especialistas de "{sede}" que ofrecen "{servicio}"')
def step_impl(context: behave.runner.Context, sede: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type sede: str
    :type servicio: str
    """
    context.lista = _sede(context, sede).especialistas_para(servicio)


@step('el sistema lista a los especialistas "{nombres}"')
def step_impl(context: behave.runner.Context, nombres: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    """
    assert ", ".join(context.lista) == nombres, context.lista


@step('elijo a "{especialista}" para el servicio "{servicio}" en "{sede}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str, sede: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    :type sede: str
    """
    ejecutar(context, _sede(context, sede).elegir_especialista, servicio, especialista)


@step('consulto los horarios libres de "{nombres}" para "{servicio}" el "{fecha}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str, fecha: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    :type fecha: str
    """
    lista = [n.strip() for n in nombres.split(",")]
    context.horarios = _sede(context).horarios_libres(lista, servicio, date.fromisoformat(fecha))
    assert list(context.horarios) == lista


@step('los horarios libres de "{especialista}" incluyen "{incluido}" y no incluyen "{excluido}"')
def step_impl(context: behave.runner.Context, especialista: str, incluido: str, excluido: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type incluido: str
    :type excluido: str
    """
    libres = context.horarios[especialista]
    assert incluido in libres, f"{incluido} no está en {libres}"
    assert excluido not in libres, f"{excluido} está en {libres}"


@step('los horarios libres de "{especialista}" terminan en "{ultimo}"')
def step_impl(context: behave.runner.Context, especialista: str, ultimo: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type ultimo: str
    """
    assert context.horarios[especialista][-1] == ultimo, context.horarios[especialista]
