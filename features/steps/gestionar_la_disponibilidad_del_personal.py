import behave.runner
from behave import *

from datetime import time, date

from features.utilidades import sede as _sede, ejecutar, servicios as _servicios, inicio as _inicio, dias
from src.entidades import Cadena, Sede, Servicio, ROL_ADMIN, PERMISOS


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


@step('creo el servicio "{nombre}" de {minutos:d} minutos del tipo "{tipo}"')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int, tipo: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    :type tipo: str
    """
    ejecutar(context, _sede(context).crear_servicio, context.rol, nombre, minutos, tipo)


@step('cambio la duración del servicio "{nombre}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    """
    ejecutar(context, _sede(context).modificar_duracion_servicio, context.rol, nombre, minutos)


@step('que se cambió la duración del servicio "{nombre}" a {minutos:d} minutos')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    """
    _sede(context).modificar_duracion_servicio(ROL_ADMIN, nombre, minutos)
    assert _sede(context).servicios[nombre].duracion_min == minutos


@step('elimino el servicio "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).eliminar_servicio, context.rol, nombre)


@step('el servicio "{nombre}" dura {minutos:d} minutos en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, minutos: int, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type minutos: int
    :type sede: str
    """
    servicios = _sede(context, sede).servicios
    assert nombre in servicios, f"El servicio {nombre!r} no existe"
    assert servicios[nombre].duracion_min == minutos, f"Dura {servicios[nombre].duracion_min}"


@step('el servicio "{nombre}" es del tipo "{tipo}" en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, tipo: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type tipo: str
    :type sede: str
    """
    assert _sede(context, sede).servicios[nombre].tipo == tipo


@step('el servicio "{nombre}" no existe en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type sede: str
    """
    assert nombre not in _sede(context, sede).servicios


@step('"{especialista}" ya no ofrece "{servicio}"')
def step_impl(context: behave.runner.Context, especialista: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type especialista: str
    :type servicio: str
    """
    assert servicio not in _sede(context).especialistas[especialista].servicios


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


@step('el sistema muestra los servicios en este orden:')
def step_impl(context: behave.runner.Context):
    """
    :type context: behave.runner.Context
    """
    esperado = [(f["sede"], f["servicio"], int(f["duracion_min"])) for f in context.table]
    assert context.resultados.items == esperado, f"{context.resultados.items} != {esperado}"


@step('el sistema encuentra {cantidad:d} servicio(s)')
def step_impl(context: behave.runner.Context, cantidad: int):
    """
    :type context: behave.runner.Context
    :type cantidad: int
    """
    assert len(context.resultados.items) == cantidad, context.resultados.items


@step('doy de alta a "{nombre}" con los servicios "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).alta_especialista, context.rol, nombre, _servicios(servicios),
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('que se dio de alta a "{nombre}" con los servicios "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    _sede(context).alta_especialista(ROL_ADMIN, nombre, _servicios(servicios),
                                     time.fromisoformat(entrada), time.fromisoformat(salida))
    assert nombre in _sede(context).especialistas


@step('doy de baja a "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).baja_especialista, context.rol, nombre)


@step('asigno a "{nombre}" los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    ejecutar(context, _sede(context).asignar_servicios, context.rol, nombre, _servicios(servicios))


@step('"{nombre}" ofrece "{servicios}" de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    :type entrada: str
    :type salida: str
    """
    esp = _sede(context).especialistas[nombre]
    assert esp.servicios == _servicios(servicios), esp.servicios
    assert (esp.entrada, esp.salida) == (time.fromisoformat(entrada), time.fromisoformat(salida))


@step('"{nombre}" ofrece los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    esp = _sede(context).especialistas[nombre]
    assert esp.servicios == _servicios(servicios), esp.servicios


@step('"{nombre}" forma parte del personal')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert nombre in _sede(context).especialistas


@step('"{nombre}" no forma parte del personal')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert nombre not in _sede(context).especialistas


@step('el sistema lista a los especialistas "{nombres}" para "{servicio}"')
def step_impl(context: behave.runner.Context, nombres: str, servicio: str):
    """
    :type context: behave.runner.Context
    :type nombres: str
    :type servicio: str
    """
    assert ", ".join(_sede(context).especialistas_para(servicio)) == nombres, \
        _sede(context).especialistas_para(servicio)


@step('el sistema no lista especialistas para "{servicio}"')
def step_impl(context: behave.runner.Context, servicio: str):
    """
    :type context: behave.runner.Context
    :type servicio: str
    """
    assert _sede(context).especialistas_para(servicio) == []


@step('que se dio de baja a "{nombre}"')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    _sede(context).baja_especialista(ROL_ADMIN, nombre)
    assert nombre not in _sede(context).especialistas


@step('que se asignó a "{nombre}" los servicios "{servicios}"')
def step_impl(context: behave.runner.Context, nombre: str, servicios: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type servicios: str
    """
    _sede(context).asignar_servicios(ROL_ADMIN, nombre, _servicios(servicios))
    assert _sede(context).especialistas[nombre].servicios == _servicios(servicios)


@step('doy de alta a "{nombre}" sin servicios de "{entrada}" a "{salida}"')
def step_impl(context: behave.runner.Context, nombre: str, entrada: str, salida: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type entrada: str
    :type salida: str
    """
    ejecutar(context, _sede(context).alta_especialista, context.rol, nombre, frozenset(),
             time.fromisoformat(entrada), time.fromisoformat(salida))


@step('dejo a "{nombre}" sin servicios')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    ejecutar(context, _sede(context).asignar_servicios, context.rol, nombre, frozenset())


@step('que "{nombre}" es {rol} de la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    context.cadena.agregar_personal(nombre, rol, sede)
    assert (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre)) == (rol, sede)


@step('"{actor}" asigna a "{nombre}" el rol {rol} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, actor: str, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type actor: str
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    ejecutar(context, context.cadena.asignar_rol, actor, nombre, rol, sede)


@step('"{nombre}" tiene el rol {rol} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, rol: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type rol: str
    :type sede: str
    """
    assert (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre)) == (rol, sede), \
        (context.cadena.rol_de(nombre), context.cadena.sede_de(nombre))


@step('"{nombre}" no tiene rol asignado')
def step_impl(context: behave.runner.Context, nombre: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    """
    assert context.cadena.rol_de(nombre) is None


@step('"{nombre}" intenta {operacion} en la sede "{sede}"')
def step_impl(context: behave.runner.Context, nombre: str, operacion: str, sede: str):
    """
    :type context: behave.runner.Context
    :type nombre: str
    :type operacion: str
    :type sede: str
    """
    ejecutar(context, context.cadena.autorizar, nombre, operacion, sede)


@step('el sistema permite {operacion} a "{nombre}" en la sede "{sede}"')
def step_impl(context: behave.runner.Context, operacion: str, nombre: str, sede: str):
    """
    :type context: behave.runner.Context
    :type operacion: str
    :type nombre: str
    :type sede: str
    """
    ejecutar(context, context.cadena.autorizar, nombre, operacion, sede)
    assert context.rechazo is None, f"Rechazada: {context.rechazo}"


@step('el rol {rol} tiene {cantidad:d} operacion(es) permitida(s)')
def step_impl(context: behave.runner.Context, rol: str, cantidad: int):
    """
    :type context: behave.runner.Context
    :type rol: str
    :type cantidad: int
    """
    assert len(PERMISOS[rol]) == cantidad, sorted(PERMISOS[rol])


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
