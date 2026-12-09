"""Modelo de dominio del sistema de gestión de agenda de la cadena de salones.

Reglas de negocio (supuestos v0.2, por confirmar con el cliente):
  R1. Un especialista solo atiende los servicios que ofrece.
  R2. No se atiende en días festivos de la sede.
  R3. La cita debe empezar y terminar dentro de la jornada del especialista.
  R4. Un especialista no puede tener dos citas confirmadas que se traslapen
      (una cita que empieza justo cuando otra termina NO se traslapa).
  R5. Las alternativas se proponen en este orden, máximo 3:
        a) mismo horario con otro especialista que ofrezca el servicio;
        b) mismo especialista, mismo día, horarios libres más cercanos;
        c) solo si a) y b) no dieron nada: primer horario libre del mismo
           especialista en los siguientes 7 días.
  R6. Los horarios se ofrecen cada 30 minutos.
  R7. No se registran citas en el pasado (empezar exactamente "ahora" sí). Sin reloj
      (ahora=None) no se aplica.
  R8. Un cliente no puede tener dos citas confirmadas traslapadas.
  R9. Sin especialista elegido se asigna el favorito del cliente si está
      disponible; si no, el primero disponible en orden alfabético.
  R10. La cita se confirma de inmediato con un código único "R-NNNN".
  R11. Una cita equivale a un solo servicio.
  R12. Las citas de un cliente son solo las confirmadas desde "ahora", en orden.
  R13. Reprogramar, cambiar la duración y cancelar a pedido del cliente exigen
       24 horas de anticipación (exactamente 24 horas sí). Toda modificación
       indica quién la hizo.
  R14. Cancelar libera el horario; la cita queda "cancelada".
  R15. Duración de una cita: múltiplo de 30 minutos, hasta 240.
  R16. Registrar, reprogramar, cancelar, cambiar duración y reasignar
       notifican al cliente y al especialista (por correo). Un rechazo no notifica.
  R17. Recordatorio: 24 horas antes, solo al cliente, una vez por cita.
  R18. Reasignar exige que el nuevo especialista ofrezca el servicio y esté libre.
  R19. Cualquier persona del personal agrega notas (máximo 200 caracteres) y
       queda su nombre como autor; las notas no las ve el cliente.
  R20. Días laborables, ausencias y eventos recurrentes (descansos) bloquean
       horarios; no se pueden crear si hay citas confirmadas futuras en conflicto.
  R21. Un festivo no se puede declarar si hay citas confirmadas ese día.
  R22. Historial: citas realizadas (ya terminaron) y canceladas, de la más
       reciente a la más antigua.
  R23. Las operaciones de administración exigen el rol "administrador".
  R24. No se elimina un servicio, no se da de baja a un especialista ni se
       cierra una sede con citas confirmadas futuras.
  R25. Cambiar la duración de un servicio no altera las citas ya registradas.
  R26. Horas trabajadas: atendidas = citas ya terminadas; programadas = jornada
       de los días laborables sin festivos ni ausencias.
  R27. Toda cita registra el canal ("presencial" o "telefónica") y quién la
       registró; sin cualquiera de los dos no se registra.
  R28. El cliente, el servicio y el especialista son obligatorios y deben existir.
  R29. Si el salón cancela una cita (origen "salón") no rige el plazo de 24
       horas y el cliente recibe un aviso distinto. Origen: "cliente" o "salón".
  R30. Roles: administrador (todas las operaciones) y estilista (registrar y
       modificar citas, consultar agenda y disponibilidad, agregar notas).
  R31. Cada persona del personal pertenece a una sede y solo opera en ella.
  R32. Solo un administrador de la sede asigna roles; una sede no puede
       quedarse sin administrador.
  R33. Una sede cerrada no atiende: no se registran citas en ella.
  R34. Un especialista ofrece al menos un servicio; no se le quita un servicio
       con citas confirmadas futuras de ese servicio.
  R35. Registrar una preferencia indica quién la registró; el contacto del
       cliente debe ser un correo válido. La ficha muestra quién la actualizó.
  R36. El reporte de citas cuenta todas las citas del rango por canal y separa
       las canceladas según su origen (cliente o salón); por servicio y por
       especialista cuenta solo las confirmadas.
"""
import math
import re
from collections import Counter
from dataclasses import dataclass, field, replace
from datetime import date, datetime, time, timedelta
from typing import Optional

PASO = timedelta(minutes=30)
MAX_ALTERNATIVAS = 3
DIAS_BUSQUEDA = 7
PLAZO_MODIFICACION = timedelta(hours=24)
ANTICIPO_RECORDATORIO = timedelta(hours=24)
DURACION_MAXIMA_MIN = 240
ROL_ADMIN = "administrador"

ESTADO_CONFIRMADA = "confirmada"
ESTADO_CANCELADA = "cancelada"
ESTADO_REALIZADA = "realizada"
EN_TURNO = "en turno"
FUERA_DE_TURNO = "fuera de turno"

TIPOS_PREFERENCIA = frozenset({"especialista favorito", "alergias", "horario preferido", "contacto"})
HORARIOS_PREFERIDOS = frozenset({"mañana", "tarde"})

MOTIVO_NO_OFRECE = "El especialista no ofrece el servicio"
MOTIVO_FESTIVO = "Día festivo"
MOTIVO_NO_LABORA = "El especialista no trabaja ese día"
MOTIVO_AUSENTE = "El especialista está ausente"
MOTIVO_FUERA_JORNADA = "Fuera del horario laboral"
MOTIVO_NO_TERMINA = "El servicio no termina dentro de la jornada"
MOTIVO_BLOQUEADO = "Horario bloqueado"
MOTIVO_OCUPADO = "Horario ocupado"
MOTIVO_PASADO = "La fecha ya pasó"
MOTIVO_CLIENTE_OCUPADO = "El cliente ya tiene una cita en ese horario"
MOTIVO_SIN_ESPECIALISTA = "No hay especialistas disponibles"
MOTIVO_YA_CANCELADA = "La cita ya está cancelada"
MOTIVO_FUERA_PLAZO = "Fuera del plazo permitido (mínimo 24 horas de anticipación)"
MOTIVO_DURACION_INVALIDA = "Duración inválida (múltiplos de 30 minutos, máximo 240)"
MOTIVO_MISMO_ESPECIALISTA = "La cita ya está asignada a ese especialista"
MOTIVO_ESPECIALISTA_INEXISTENTE = "El especialista no existe"
MOTIVO_NOTA_VACIA = "La nota no puede estar vacía"
MOTIVO_NOTA_LARGA = "La nota es demasiado larga (máximo 200 caracteres)"
MOTIVO_SIN_AUTOR = "Debe indicar quién agrega la nota"
MOTIVO_PREFERENCIA_INVALIDA = "Preferencia no válida"
MOTIVO_VALOR_VACIO = "El valor de la preferencia no puede estar vacío"
MOTIVO_HORARIO_INVALIDO = "Horario preferido no válido"
MOTIVO_CONTACTO_INVALIDO = "El contacto debe ser un correo válido"
MOTIVO_ACCESO_DENEGADO = "Acceso denegado"
MOTIVO_SERVICIO_EXISTE = "El servicio ya existe"
MOTIVO_SERVICIO_INEXISTENTE = "El servicio no existe"
MOTIVO_SERVICIO_CON_CITAS = "El servicio tiene citas futuras"
MOTIVO_ESPECIALISTA_EXISTE = "El especialista ya existe"
MOTIVO_ESPECIALISTA_CON_CITAS = "El especialista tiene citas futuras; reasígnelas antes"
MOTIVO_JORNADA_INVALIDA = "Jornada inválida"
MOTIVO_CITAS_FUERA_JORNADA = "Hay citas futuras fuera de la nueva jornada"
MOTIVO_CITAS_EN_DIAS = "Hay citas futuras en los días que se quitan"
MOTIVO_CITAS_EN_AUSENCIA = "El especialista tiene citas en esas fechas"
MOTIVO_RANGO_INVALIDO = "Rango de fechas inválido"
MOTIVO_FESTIVO_CON_CITAS = "Hay citas confirmadas ese día"
MOTIVO_YA_FESTIVO = "El día ya es festivo"
MOTIVO_NO_ES_FESTIVO = "El día no es festivo"
MOTIVO_EVENTO_EXISTE = "El evento ya existe"
MOTIVO_EVENTO_INEXISTENTE = "El evento no existe"
MOTIVO_EVENTO_INVALIDO = "Horario del evento inválido"
MOTIVO_EVENTO_CON_CITAS = "Hay citas confirmadas en el horario del evento"
MOTIVO_SEDE_EXISTE = "La sede ya existe"
MOTIVO_SEDE_INEXISTENTE = "La sede no existe"
MOTIVO_CIUDAD_OBLIGATORIA = "La ciudad es obligatoria"
MOTIVO_SEDE_CON_CITAS = "La sede tiene citas futuras"
MOTIVO_SEDE_SIN_NOMBRE = "El nombre de la sede es obligatorio"
MOTIVO_SEDE_YA_CERRADA = "La sede ya está cerrada"
MOTIVO_SEDE_CERRADA = "La sede está cerrada"
MOTIVO_SERVICIO_SIN_NOMBRE = "El nombre del servicio es obligatorio"
MOTIVO_ESPECIALISTA_SIN_NOMBRE = "El nombre del especialista es obligatorio"
MOTIVO_SIN_SERVICIOS = "Debe ofrecer al menos un servicio"
MOTIVO_SERVICIO_CON_CITAS_DEL_ESPECIALISTA = "El especialista tiene citas futuras de ese servicio"
MOTIVO_ROL_INVALIDO = "Rol no válido"
MOTIVO_SIN_ROL = "La persona no tiene rol asignado"
MOTIVO_OTRA_SEDE = "La persona no pertenece a esa sede"
MOTIVO_ULTIMO_ADMIN = "La sede no puede quedarse sin administrador"
MOTIVO_OPERACION_DESCONOCIDA = "Operación desconocida"
MOTIVO_PERSONA_SIN_NOMBRE = "El nombre de la persona es obligatorio"
MOTIVO_CANAL_INVALIDO = "Canal no válido"
MOTIVO_SIN_REGISTRADOR = "Debe indicar quién registra la cita"
MOTIVO_SIN_CLIENTE = "El nombre del cliente es obligatorio"
MOTIVO_SIN_RESPONSABLE = "Debe indicar quién realiza el cambio"
MOTIVO_ORIGEN_INVALIDO = "Origen de cancelación no válido"

CANALES = ("presencial", "telefónica")
ORIGENES_CANCELACION = ("cliente", "salón")
ROL_ESTILISTA = "estilista"
OPERACIONES = ("registrar cita", "modificar cita", "consultar agenda", "consultar disponibilidad",
               "agregar nota", "administrar calendario", "administrar servicios",
               "administrar personal", "administrar sedes", "ver reportes")
PERMISOS = {
    ROL_ADMIN: frozenset(OPERACIONES),
    ROL_ESTILISTA: frozenset({"registrar cita", "modificar cita", "consultar agenda",
                              "consultar disponibilidad", "agregar nota"}),
}
MAX_NOTA = 200

MENSAJE_SIN_DISPONIBILIDAD = "Sin disponibilidad en los próximos 7 días"
MENSAJE_SIN_CITAS = "No tiene citas programadas"
MENSAJE_CODIGO_INEXISTENTE = "Código de reserva no encontrado"
MENSAJE_AGENDA_VACIA = "No tiene citas para esa fecha"
MENSAJE_SIN_HISTORIAL = "Sin historial de citas"
MENSAJE_SIN_PREFERENCIAS = "Sin preferencias registradas"
MENSAJE_SIN_SERVICIOS = "No se encontraron servicios"
MENSAJE_SIN_SEDES_EN_CIUDAD = "No hay sedes en esa ciudad"
MENSAJE_SIN_SEDES_CERCA = "No hay sedes en ese radio"
MENSAJE_SIN_CITAS_PERIODO = "No hay citas en el periodo"


class OperacionRechazada(Exception):
    def __init__(self, motivo: str):
        super().__init__(motivo)
        self.motivo = motivo


class AccesoDenegado(OperacionRechazada):
    def __init__(self):
        super().__init__(MOTIVO_ACCESO_DENEGADO)


class ReservaNoEncontrada(OperacionRechazada):
    def __init__(self):
        super().__init__(MENSAJE_CODIGO_INEXISTENTE)


@dataclass(frozen=True)
class Servicio:
    nombre: str
    duracion_min: int
    tipo: str = ""


@dataclass(frozen=True)
class Bloqueo:
    nombre: str
    desde: time
    hasta: time
    dias: Optional[frozenset] = None


@dataclass
class Especialista:
    nombre: str
    servicios: frozenset
    entrada: time
    salida: time
    dias: Optional[frozenset] = None
    ausencias: list = field(default_factory=list)
    bloqueos: list = field(default_factory=list)


@dataclass
class Cita:
    cliente: str
    especialista: str
    servicio: str
    inicio: datetime
    fin: datetime
    codigo: str = ""
    estado: str = ESTADO_CONFIRMADA
    notas: list = field(default_factory=list)
    canal: str = "presencial"
    registrado_por: str = ""
    modificado_por: str = ""
    origen_cancelacion: str = ""

    @property
    def minutos(self) -> int:
        return int((self.fin - self.inicio).total_seconds() // 60)


@dataclass(frozen=True)
class Notificacion:
    destinatario: str
    tipo: str
    codigo: str
    mensaje: str
    canal: str = "correo"


@dataclass(frozen=True)
class Alternativa:
    especialista: str
    inicio: datetime


@dataclass
class Consulta:
    disponible: bool
    motivo: Optional[str] = None
    alternativas: list = field(default_factory=list)
    mensaje: Optional[str] = None


@dataclass
class MisCitas:
    citas: list = field(default_factory=list)
    mensaje: Optional[str] = None


@dataclass
class Agenda:
    citas: list = field(default_factory=list)
    mensaje: Optional[str] = None


@dataclass(frozen=True)
class Registro:
    servicio: str
    especialista: str
    fecha: str
    hora: str
    estado: str
    notas: tuple = ()
    canal: str = ""


@dataclass
class Ficha:
    cliente: str
    preferencias: dict = field(default_factory=dict)
    actualizada_por: str = ""
    mensaje: Optional[str] = None


@dataclass
class Historial:
    registros: list = field(default_factory=list)
    mensaje: Optional[str] = None


@dataclass
class Resultados:
    items: list = field(default_factory=list)
    mensaje: Optional[str] = None


@dataclass(frozen=True)
class HorasTrabajadas:
    citas: int
    atendidas: float
    programadas: float
    ocupacion: float


@dataclass
class Reporte:
    total: int = 0
    confirmadas: int = 0
    canceladas: int = 0
    por_servicio: dict = field(default_factory=dict)
    por_especialista: dict = field(default_factory=dict)
    por_canal: dict = field(default_factory=dict)
    canceladas_por_origen: dict = field(default_factory=dict)
    tasa_cancelacion: float = 0.0
    mensaje: Optional[str] = None


@dataclass(frozen=True)
class Posicion:
    especialista: str
    sede: str
    ubicacion: tuple
    estado: str


def _exigir_admin(rol: Optional[str]) -> None:
    if rol != ROL_ADMIN:
        raise AccesoDenegado()


class Sede:
    def __init__(self, nombre: str, ahora: Optional[datetime] = None,
                 ciudad: str = "", ubicacion: tuple = (0.0, 0.0)):
        self.nombre = nombre
        self.ahora = ahora
        self.ciudad = ciudad
        self.ubicacion = ubicacion
        self.activa = True
        self.servicios: dict = {}
        self.especialistas: dict = {}
        self.festivos: set = set()
        self.citas: list = []
        self.notificaciones: list = []
        self.fichas: dict = {}
        self.fichas_actualizadas_por: dict = {}
        self._contador = 0
        self._recordadas: set = set()

    def agregar_servicio(self, servicio: Servicio) -> None:
        self.servicios[servicio.nombre] = servicio

    def agregar_especialista(self, especialista: Especialista) -> None:
        self.especialistas[especialista.nombre] = especialista

    def agregar_festivo(self, dia: date) -> None:
        self.festivos.add(dia)

    def evaluar(self, especialista: str, servicio: str, inicio: datetime,
                minutos: Optional[int] = None, ignorar: Optional[Cita] = None) -> Optional[str]:
        """Devuelve el motivo por el que NO se puede, o None si está libre."""
        esp = self.especialistas[especialista]
        serv = self.servicios[servicio]
        if not self.activa:
            return MOTIVO_SEDE_CERRADA
        if self.ahora is not None and inicio < self.ahora:
            return MOTIVO_PASADO
        if servicio not in esp.servicios:
            return MOTIVO_NO_OFRECE
        if inicio.date() in self.festivos:
            return MOTIVO_FESTIVO
        if esp.dias is not None and inicio.weekday() not in esp.dias:
            return MOTIVO_NO_LABORA
        if any(desde <= inicio.date() <= hasta for desde, hasta in esp.ausencias):
            return MOTIVO_AUSENTE
        if not (esp.entrada <= inicio.time() < esp.salida):
            return MOTIVO_FUERA_JORNADA
        fin = inicio + timedelta(minutes=minutos or serv.duracion_min)
        if fin > datetime.combine(inicio.date(), esp.salida):
            return MOTIVO_NO_TERMINA
        if self._bloqueado(esp, inicio, fin):
            return MOTIVO_BLOQUEADO
        if self._hay_cruce(especialista, inicio, fin, ignorar):
            return MOTIVO_OCUPADO
        return None

    def consultar(self, especialista: str, servicio: str, inicio: datetime) -> Consulta:
        self._validar_nombres(especialista, servicio)
        motivo = self.evaluar(especialista, servicio, inicio)
        if motivo is None:
            return Consulta(disponible=True)
        alternativas = self._alternativas(especialista, servicio, inicio)
        mensaje = None if alternativas else MENSAJE_SIN_DISPONIBILIDAD
        return Consulta(False, motivo, alternativas, mensaje)

    def reservar(self, cliente: str, especialista: Optional[str], servicio: str,
                 inicio: datetime, canal: str = "presencial",
                 registrado_por: str = "personal") -> Cita:
        """especialista=None: se asigna el favorito o el primero disponible (R9)."""
        if not cliente.strip():
            raise OperacionRechazada(MOTIVO_SIN_CLIENTE)
        if not registrado_por.strip():
            raise OperacionRechazada(MOTIVO_SIN_REGISTRADOR)
        if canal not in CANALES:
            raise OperacionRechazada(MOTIVO_CANAL_INVALIDO)
        self._validar_nombres(especialista, servicio)
        if especialista is None:
            disponibles = [n for n in sorted(self.especialistas)
                           if self.evaluar(n, servicio, inicio) is None]
            if not disponibles:
                raise OperacionRechazada(MOTIVO_SIN_ESPECIALISTA)
            favorito = self.fichas.get(cliente, {}).get("especialista favorito")
            especialista = favorito if favorito in disponibles else disponibles[0]
        motivo = self.evaluar(especialista, servicio, inicio)
        if motivo is not None:
            raise OperacionRechazada(motivo)
        fin = inicio + timedelta(minutes=self.servicios[servicio].duracion_min)
        if self._cliente_ocupado(cliente, inicio, fin):
            raise OperacionRechazada(MOTIVO_CLIENTE_OCUPADO)
        self._contador += 1
        cita = Cita(cliente, especialista, servicio, inicio, fin,
                    codigo=f"R-{self._contador:04d}", canal=canal,
                    registrado_por=registrado_por.strip())
        self.citas.append(cita)
        self._notificar("confirmación", cita)
        return cita

    def mis_citas(self, cliente: str) -> MisCitas:
        if not cliente.strip():
            raise OperacionRechazada(MOTIVO_SIN_CLIENTE)
        propias = sorted((c for c in self.citas
                          if c.cliente == cliente and c.estado == ESTADO_CONFIRMADA
                          and (self.ahora is None or c.inicio >= self.ahora)),
                         key=lambda c: c.inicio)
        return MisCitas(propias, None if propias else MENSAJE_SIN_CITAS)

    def buscar_por_codigo(self, codigo: str) -> Cita:
        for c in self.citas:
            if c.codigo == codigo:
                return c
        raise ReservaNoEncontrada()

    def comprobante(self, cita: Cita) -> dict:
        return {
            "código": cita.codigo,
            "sede": self.nombre,
            "servicio": cita.servicio,
            "especialista": cita.especialista,
            "fecha": cita.inicio.date().isoformat(),
            "inicio": cita.inicio.strftime("%H:%M"),
            "fin": cita.fin.strftime("%H:%M"),
            "estado": cita.estado,
            "canal": cita.canal,
            "registrado por": cita.registrado_por,
            "modificado por": cita.modificado_por,
        }

    @staticmethod
    def codigo_valido(codigo: str) -> bool:
        return re.fullmatch(r"R-\d{4}", codigo) is not None

    def citas_de(self, especialista: str, dia: date) -> list:
        return sorted((c for c in self.citas
                       if c.especialista == especialista and c.inicio.date() == dia
                       and c.estado == ESTADO_CONFIRMADA),
                      key=lambda c: c.inicio)

    def reprogramar(self, codigo: str, nuevo_inicio: datetime, personal: str) -> Cita:
        cita = self._cita_modificable(codigo, personal)
        self._exigir_plazo(cita)
        motivo = self.evaluar(cita.especialista, cita.servicio, nuevo_inicio,
                              minutos=cita.minutos, ignorar=cita)
        if motivo is not None:
            raise OperacionRechazada(motivo)
        nuevo_fin = nuevo_inicio + timedelta(minutes=cita.minutos)
        if self._cliente_ocupado(cita.cliente, nuevo_inicio, nuevo_fin, ignorar=cita):
            raise OperacionRechazada(MOTIVO_CLIENTE_OCUPADO)
        cita.inicio, cita.fin = nuevo_inicio, nuevo_fin
        cita.modificado_por = personal.strip()
        self._notificar("reprogramación", cita)
        return cita

    def cancelar(self, codigo: str, personal: str, origen: str = "cliente") -> Cita:
        cita = self._cita_modificable(codigo, personal)
        if origen not in ORIGENES_CANCELACION:
            raise OperacionRechazada(MOTIVO_ORIGEN_INVALIDO)
        if origen == "cliente":
            self._exigir_plazo(cita)
        cita.estado = ESTADO_CANCELADA
        cita.origen_cancelacion = origen
        cita.modificado_por = personal.strip()
        self._notificar("cancelación", cita, origen)
        return cita

    def cambiar_duracion(self, codigo: str, minutos: int, personal: str) -> Cita:
        cita = self._cita_modificable(codigo, personal)
        self._validar_duracion(minutos)
        self._exigir_plazo(cita)
        motivo = self.evaluar(cita.especialista, cita.servicio, cita.inicio,
                              minutos=minutos, ignorar=cita)
        if motivo is not None:
            raise OperacionRechazada(motivo)
        nuevo_fin = cita.inicio + timedelta(minutes=minutos)
        if self._cliente_ocupado(cita.cliente, cita.inicio, nuevo_fin, ignorar=cita):
            raise OperacionRechazada(MOTIVO_CLIENTE_OCUPADO)
        cita.fin = nuevo_fin
        cita.modificado_por = personal.strip()
        self._notificar("modificación", cita)
        return cita

    def enviar_recordatorios(self) -> int:
        enviados = 0
        for c in self.citas:
            if (c.estado == ESTADO_CONFIRMADA and c.codigo not in self._recordadas
                    and self.ahora is not None
                    and timedelta(0) < c.inicio - self.ahora <= ANTICIPO_RECORDATORIO):
                f, h = c.inicio.date().isoformat(), c.inicio.strftime("%H:%M")
                self.notificaciones.append(Notificacion(
                    c.cliente, "recordatorio", c.codigo,
                    f"Recordatorio: tiene una cita de {c.servicio} con {c.especialista} "
                    f"el {f} a las {h} ({c.codigo})"))
                self._recordadas.add(c.codigo)
                enviados += 1
        return enviados

    def notificaciones_de(self, destinatario: str) -> list:
        return [n for n in self.notificaciones if n.destinatario == destinatario]

    def agenda(self, especialista: str, dia: date) -> Agenda:
        if especialista not in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_INEXISTENTE)
        citas = self.citas_de(especialista, dia)
        return Agenda(citas, None if citas else MENSAJE_AGENDA_VACIA)

    def reasignar(self, codigo: str, nuevo: str, personal: str) -> Cita:
        cita = self._cita_modificable(codigo, personal)
        if nuevo not in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_INEXISTENTE)
        if nuevo == cita.especialista:
            raise OperacionRechazada(MOTIVO_MISMO_ESPECIALISTA)
        motivo = self.evaluar(nuevo, cita.servicio, cita.inicio,
                              minutos=cita.minutos, ignorar=cita)
        if motivo is not None:
            raise OperacionRechazada(motivo)
        anterior = cita.especialista
        cita.especialista = nuevo
        cita.modificado_por = personal.strip()
        f, h = cita.inicio.date().isoformat(), cita.inicio.strftime("%H:%M")
        c = cita
        self._enviar(c.cliente, "reasignación", c,
                     f"Su cita de {c.servicio} del {f} a las {h} ahora será atendida por {nuevo} ({c.codigo})")
        self._enviar(nuevo, "reasignación", c,
                     f"Se le asignó la cita de {c.cliente} ({c.servicio}) el {f} a las {h} ({c.codigo})")
        self._enviar(anterior, "reasignación", c,
                     f"Se retiró de su agenda la cita de {c.cliente} ({c.servicio}) del {f} a las {h} ({c.codigo})")
        return cita

    def agregar_nota(self, autor: str, codigo: str, texto: str) -> Cita:
        cita = self.buscar_por_codigo(codigo)
        if not autor.strip():
            raise OperacionRechazada(MOTIVO_SIN_AUTOR)
        if not texto.strip():
            raise OperacionRechazada(MOTIVO_NOTA_VACIA)
        if len(texto.strip()) > MAX_NOTA:
            raise OperacionRechazada(MOTIVO_NOTA_LARGA)
        cita.notas.append((autor.strip(), texto.strip()))
        return cita

    def registrar_preferencia(self, cliente: str, tipo: str, valor: str, personal: str) -> None:
        if not personal.strip():
            raise OperacionRechazada(MOTIVO_SIN_RESPONSABLE)
        if not cliente.strip():
            raise OperacionRechazada(MOTIVO_SIN_CLIENTE)
        if tipo not in TIPOS_PREFERENCIA:
            raise OperacionRechazada(MOTIVO_PREFERENCIA_INVALIDA)
        if not valor.strip():
            raise OperacionRechazada(MOTIVO_VALOR_VACIO)
        if tipo == "especialista favorito" and valor not in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_INEXISTENTE)
        if tipo == "horario preferido" and valor not in HORARIOS_PREFERIDOS:
            raise OperacionRechazada(MOTIVO_HORARIO_INVALIDO)
        if tipo == "contacto" and re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", valor.strip()) is None:
            raise OperacionRechazada(MOTIVO_CONTACTO_INVALIDO)
        self.fichas.setdefault(cliente, {})[tipo] = valor.strip()
        self.fichas_actualizadas_por[cliente] = personal.strip()

    def ficha(self, cliente: str) -> dict:
        return dict(self.fichas.get(cliente, {}))

    def consultar_ficha(self, cliente: str) -> Ficha:
        if not cliente.strip():
            raise OperacionRechazada(MOTIVO_SIN_CLIENTE)
        preferencias = self.ficha(cliente)
        return Ficha(cliente, preferencias, self.fichas_actualizadas_por.get(cliente, ""),
                     None if preferencias else MENSAJE_SIN_PREFERENCIAS)

    def historial(self, cliente: str) -> Historial:
        if not cliente.strip():
            raise OperacionRechazada(MOTIVO_SIN_CLIENTE)
        registros = []
        for c in sorted(self.citas, key=lambda c: c.inicio, reverse=True):
            estado = self._estado_visible(c)
            if c.cliente != cliente or estado == ESTADO_CONFIRMADA:
                continue
            registros.append(Registro(
                c.servicio, c.especialista, c.inicio.date().isoformat(),
                c.inicio.strftime("%H:%M"), estado,
                tuple(texto for _, texto in c.notas), c.canal))
        return Historial(registros, None if registros else MENSAJE_SIN_HISTORIAL)

    def especialistas_para(self, servicio: str) -> list:
        return sorted(n for n, e in self.especialistas.items() if servicio in e.servicios)

    def horarios_libres(self, especialistas: list, servicio: str, dia: date) -> dict:
        for nombre in especialistas:
            self._validar_nombres(nombre, servicio)
        return {nombre: [h.strftime("%H:%M") for h in self._horarios(dia, nombre)
                         if self.evaluar(nombre, servicio, h) is None]
                for nombre in especialistas}

    def crear_servicio(self, rol: str, nombre: str, duracion_min: int, tipo: str = "") -> Servicio:
        _exigir_admin(rol)
        if not nombre.strip():
            raise OperacionRechazada(MOTIVO_SERVICIO_SIN_NOMBRE)
        if nombre in self.servicios:
            raise OperacionRechazada(MOTIVO_SERVICIO_EXISTE)
        self._validar_duracion(duracion_min)
        self.servicios[nombre] = Servicio(nombre, duracion_min, tipo)
        return self.servicios[nombre]

    def modificar_duracion_servicio(self, rol: str, nombre: str, duracion_min: int) -> Servicio:
        _exigir_admin(rol)
        if nombre not in self.servicios:
            raise OperacionRechazada(MOTIVO_SERVICIO_INEXISTENTE)
        self._validar_duracion(duracion_min)
        self.servicios[nombre] = replace(self.servicios[nombre], duracion_min=duracion_min)
        return self.servicios[nombre]

    def eliminar_servicio(self, rol: str, nombre: str) -> None:
        _exigir_admin(rol)
        if nombre not in self.servicios:
            raise OperacionRechazada(MOTIVO_SERVICIO_INEXISTENTE)
        if self._futuras(lambda c: c.servicio == nombre):
            raise OperacionRechazada(MOTIVO_SERVICIO_CON_CITAS)
        del self.servicios[nombre]
        for esp in self.especialistas.values():
            esp.servicios = esp.servicios - {nombre}

    def alta_especialista(self, rol: str, nombre: str, servicios: frozenset,
                          entrada: time, salida: time) -> Especialista:
        _exigir_admin(rol)
        if not nombre.strip():
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_SIN_NOMBRE)
        if nombre in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_EXISTE)
        if not servicios:
            raise OperacionRechazada(MOTIVO_SIN_SERVICIOS)
        desconocidos = servicios - set(self.servicios)
        if desconocidos:
            raise OperacionRechazada(f"Servicio no definido en la sede: {sorted(desconocidos)[0]}")
        if entrada >= salida:
            raise OperacionRechazada(MOTIVO_JORNADA_INVALIDA)
        self.especialistas[nombre] = Especialista(nombre, servicios, entrada, salida)
        return self.especialistas[nombre]

    def asignar_servicios(self, rol: str, nombre: str, servicios: frozenset) -> Especialista:
        _exigir_admin(rol)
        esp = self._especialista(nombre)
        if not servicios:
            raise OperacionRechazada(MOTIVO_SIN_SERVICIOS)
        desconocidos = servicios - set(self.servicios)
        if desconocidos:
            raise OperacionRechazada(f"Servicio no definido en la sede: {sorted(desconocidos)[0]}")
        quitados = esp.servicios - servicios
        if self._futuras(lambda c: c.especialista == nombre and c.servicio in quitados):
            raise OperacionRechazada(MOTIVO_SERVICIO_CON_CITAS_DEL_ESPECIALISTA)
        esp.servicios = frozenset(servicios)
        return esp

    def modificar_jornada(self, rol: str, nombre: str, entrada: time, salida: time) -> Especialista:
        _exigir_admin(rol)
        esp = self._especialista(nombre)
        if entrada >= salida:
            raise OperacionRechazada(MOTIVO_JORNADA_INVALIDA)
        if self._futuras(lambda c: c.especialista == nombre and (
                c.inicio.time() < entrada or c.fin > datetime.combine(c.inicio.date(), salida))):
            raise OperacionRechazada(MOTIVO_CITAS_FUERA_JORNADA)
        esp.entrada, esp.salida = entrada, salida
        return esp

    def baja_especialista(self, rol: str, nombre: str) -> None:
        _exigir_admin(rol)
        self._especialista(nombre)
        if self._futuras(lambda c: c.especialista == nombre):
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_CON_CITAS)
        del self.especialistas[nombre]

    def programar_dias(self, rol: str, nombre: str, dias: frozenset) -> Especialista:
        _exigir_admin(rol)
        esp = self._especialista(nombre)
        if self._futuras(lambda c: c.especialista == nombre and c.inicio.weekday() not in dias):
            raise OperacionRechazada(MOTIVO_CITAS_EN_DIAS)
        esp.dias = frozenset(dias)
        return esp

    def registrar_ausencia(self, rol: str, nombre: str, desde: date, hasta: date) -> None:
        _exigir_admin(rol)
        esp = self._especialista(nombre)
        if desde > hasta:
            raise OperacionRechazada(MOTIVO_RANGO_INVALIDO)
        if self._futuras(lambda c: c.especialista == nombre and desde <= c.inicio.date() <= hasta):
            raise OperacionRechazada(MOTIVO_CITAS_EN_AUSENCIA)
        esp.ausencias.append((desde, hasta))

    def declarar_festivo(self, rol: str, dia: date) -> None:
        _exigir_admin(rol)
        if dia in self.festivos:
            raise OperacionRechazada(MOTIVO_YA_FESTIVO)
        if self._futuras(lambda c: c.inicio.date() == dia):
            raise OperacionRechazada(MOTIVO_FESTIVO_CON_CITAS)
        self.festivos.add(dia)

    def quitar_festivo(self, rol: str, dia: date) -> None:
        _exigir_admin(rol)
        if dia not in self.festivos:
            raise OperacionRechazada(MOTIVO_NO_ES_FESTIVO)
        self.festivos.discard(dia)

    def crear_evento_recurrente(self, rol: str, nombre_esp: str, nombre: str, desde: time,
                                hasta: time, dias: Optional[frozenset] = None) -> Bloqueo:
        _exigir_admin(rol)
        esp = self._especialista(nombre_esp)
        if any(b.nombre == nombre for b in esp.bloqueos):
            raise OperacionRechazada(MOTIVO_EVENTO_EXISTE)
        if desde >= hasta:
            raise OperacionRechazada(MOTIVO_EVENTO_INVALIDO)
        bloqueo = Bloqueo(nombre, desde, hasta, dias)
        if self._futuras(lambda c: c.especialista == nombre_esp
                         and self._choca([bloqueo], c.inicio, c.fin)):
            raise OperacionRechazada(MOTIVO_EVENTO_CON_CITAS)
        esp.bloqueos.append(bloqueo)
        return bloqueo

    def eliminar_evento_recurrente(self, rol: str, nombre_esp: str, nombre: str) -> None:
        _exigir_admin(rol)
        esp = self._especialista(nombre_esp)
        restantes = [b for b in esp.bloqueos if b.nombre != nombre]
        if len(restantes) == len(esp.bloqueos):
            raise OperacionRechazada(MOTIVO_EVENTO_INEXISTENTE)
        esp.bloqueos = restantes

    def horas_trabajadas(self, rol: str, nombre: str, desde: date, hasta: date) -> HorasTrabajadas:
        _exigir_admin(rol)
        esp = self._especialista(nombre)
        if desde > hasta:
            raise OperacionRechazada(MOTIVO_RANGO_INVALIDO)
        programadas, dia = 0.0, desde
        while dia <= hasta:
            if self._labora(esp, dia):
                programadas += (datetime.combine(dia, esp.salida)
                                - datetime.combine(dia, esp.entrada)).total_seconds() / 3600
            dia += timedelta(days=1)
        realizadas = [c for c in self.citas
                      if c.especialista == nombre and c.estado == ESTADO_CONFIRMADA
                      and self.ahora is not None and c.fin <= self.ahora
                      and desde <= c.inicio.date() <= hasta]
        atendidas = sum(c.minutos for c in realizadas) / 60
        ocupacion = round(atendidas / programadas * 100, 1) if programadas else 0.0
        return HorasTrabajadas(len(realizadas), atendidas, programadas, ocupacion)

    def reporte_citas(self, rol: str, desde: date, hasta: date) -> Reporte:
        _exigir_admin(rol)
        if desde > hasta:
            raise OperacionRechazada(MOTIVO_RANGO_INVALIDO)
        en_rango = [c for c in self.citas if desde <= c.inicio.date() <= hasta]
        if not en_rango:
            return Reporte(mensaje=MENSAJE_SIN_CITAS_PERIODO)
        confirmadas = [c for c in en_rango if c.estado == ESTADO_CONFIRMADA]
        canceladas = [c for c in en_rango if c.estado == ESTADO_CANCELADA]
        return Reporte(
            total=len(en_rango), confirmadas=len(confirmadas), canceladas=len(canceladas),
            por_servicio=dict(sorted(Counter(c.servicio for c in confirmadas).items())),
            por_especialista=dict(sorted(Counter(c.especialista for c in confirmadas).items())),
            por_canal=dict(sorted(Counter(c.canal for c in en_rango).items())),
            canceladas_por_origen=dict(sorted(Counter(c.origen_cancelacion for c in canceladas).items())),
            tasa_cancelacion=round(len(canceladas) / len(en_rango) * 100, 1))

    def posiciones(self, momento: datetime) -> list:
        return [Posicion(n, self.nombre, self.ubicacion,
                         EN_TURNO if self._en_turno(e, momento) else FUERA_DE_TURNO)
                for n, e in sorted(self.especialistas.items())]

    def _especialista(self, nombre: str) -> Especialista:
        if nombre not in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_INEXISTENTE)
        return self.especialistas[nombre]

    def _validar_nombres(self, especialista: Optional[str], servicio: str) -> None:
        if servicio not in self.servicios:
            raise OperacionRechazada(MOTIVO_SERVICIO_INEXISTENTE)
        if especialista is not None and especialista not in self.especialistas:
            raise OperacionRechazada(MOTIVO_ESPECIALISTA_INEXISTENTE)

    def _validar_duracion(self, minutos: int) -> None:
        if minutos <= 0 or minutos % 30 != 0 or minutos > DURACION_MAXIMA_MIN:
            raise OperacionRechazada(MOTIVO_DURACION_INVALIDA)

    def _futuras(self, predicado) -> list:
        return [c for c in self.citas
                if c.estado == ESTADO_CONFIRMADA
                and (self.ahora is None or c.inicio >= self.ahora) and predicado(c)]

    def _labora(self, esp: Especialista, dia: date) -> bool:
        return (dia not in self.festivos
                and (esp.dias is None or dia.weekday() in esp.dias)
                and not any(d <= dia <= h for d, h in esp.ausencias))

    def _en_turno(self, esp: Especialista, momento: datetime) -> bool:
        return self._labora(esp, momento.date()) and esp.entrada <= momento.time() < esp.salida

    def _bloqueado(self, esp: Especialista, inicio: datetime, fin: datetime) -> bool:
        return self._choca(esp.bloqueos, inicio, fin)

    @staticmethod
    def _choca(bloqueos: list, inicio: datetime, fin: datetime) -> bool:
        for b in bloqueos:
            if b.dias is None or inicio.weekday() in b.dias:
                if inicio < datetime.combine(inicio.date(), b.hasta) \
                        and datetime.combine(inicio.date(), b.desde) < fin:
                    return True
        return False

    def _hay_cruce(self, especialista: str, inicio: datetime, fin: datetime,
                   ignorar: Optional[Cita] = None) -> bool:
        return any(c.estado == ESTADO_CONFIRMADA and c is not ignorar
                   and c.especialista == especialista and inicio < c.fin and c.inicio < fin
                   for c in self.citas)

    def _cliente_ocupado(self, cliente: str, inicio: datetime, fin: datetime,
                         ignorar: Optional[Cita] = None) -> bool:
        return any(c.estado == ESTADO_CONFIRMADA and c is not ignorar
                   and c.cliente == cliente and inicio < c.fin and c.inicio < fin
                   for c in self.citas)

    def _cita_modificable(self, codigo: str, personal: str) -> Cita:
        if not personal.strip():
            raise OperacionRechazada(MOTIVO_SIN_RESPONSABLE)
        cita = self.buscar_por_codigo(codigo)
        if cita.estado == ESTADO_CANCELADA:
            raise OperacionRechazada(MOTIVO_YA_CANCELADA)
        return cita

    def _exigir_plazo(self, cita: Cita) -> None:
        if self.ahora is not None and cita.inicio - self.ahora < PLAZO_MODIFICACION:
            raise OperacionRechazada(MOTIVO_FUERA_PLAZO)

    def _estado_visible(self, cita: Cita) -> str:
        if cita.estado == ESTADO_CANCELADA:
            return ESTADO_CANCELADA
        if self.ahora is not None and cita.fin <= self.ahora:
            return ESTADO_REALIZADA
        return ESTADO_CONFIRMADA

    def _enviar(self, destinatario: str, tipo: str, cita: Cita, mensaje: str) -> None:
        self.notificaciones.append(Notificacion(destinatario, tipo, cita.codigo, mensaje))

    def _notificar(self, tipo: str, c: Cita, origen: str = "cliente") -> None:
        f, h = c.inicio.date().isoformat(), c.inicio.strftime("%H:%M")
        plantillas = {
            "confirmación": (
                f"Su cita de {c.servicio} con {c.especialista} el {f} a las {h} fue confirmada ({c.codigo})",
                f"Nueva cita de {c.servicio} con {c.cliente} el {f} a las {h} ({c.codigo})"),
            "reprogramación": (
                f"Su cita de {c.servicio} con {c.especialista} fue reprogramada para el {f} a las {h} ({c.codigo})",
                f"La cita de {c.cliente} ({c.servicio}) fue reprogramada para el {f} a las {h} ({c.codigo})"),
            "cancelación": (
                f"Su cita de {c.servicio} con {c.especialista} del {f} a las {h} fue cancelada ({c.codigo})",
                f"La cita de {c.cliente} ({c.servicio}) del {f} a las {h} fue cancelada ({c.codigo})"),
            "modificación": (
                f"La duración de su cita de {c.servicio} del {f} fue cambiada a {c.minutos} minutos ({c.codigo})",
                f"La duración de la cita de {c.cliente} ({c.servicio}) del {f} fue cambiada a {c.minutos} minutos ({c.codigo})"),
        }
        para_cliente, para_especialista = plantillas[tipo]
        if tipo == "cancelación" and origen == "salón":
            para_cliente = f"El salón canceló su cita de {c.servicio} con {c.especialista} del {f} a las {h} ({c.codigo})"
        self._enviar(c.cliente, tipo, c, para_cliente)
        self._enviar(c.especialista, tipo, c, para_especialista)

    def _horarios(self, dia: date, especialista: str):
        esp = self.especialistas[especialista]
        actual = datetime.combine(dia, esp.entrada)
        limite = datetime.combine(dia, esp.salida)
        while actual < limite:
            yield actual
            actual += PASO

    def _alternativas(self, especialista: str, servicio: str, inicio: datetime) -> list:
        resultado = []
        for otro in sorted(self.especialistas):                           # R5.a
            if otro != especialista and self.evaluar(otro, servicio, inicio) is None:
                resultado.append(Alternativa(otro, inicio))
        libres = [h for h in self._horarios(inicio.date(), especialista)  # R5.b
                  if self.evaluar(especialista, servicio, h) is None]
        libres.sort(key=lambda h: (abs(h - inicio), h))
        resultado += [Alternativa(especialista, h) for h in libres]
        if not resultado:                                                 # R5.c
            for d in range(1, DIAS_BUSQUEDA + 1):
                dia = inicio.date() + timedelta(days=d)
                for h in self._horarios(dia, especialista):
                    if self.evaluar(especialista, servicio, h) is None:
                        return [Alternativa(especialista, h)]
        return resultado[:MAX_ALTERNATIVAS]


@dataclass
class Miembro:
    nombre: str
    rol: str
    sede: str


class Cadena:
    def __init__(self):
        self.sedes: dict = {}
        self.personal: dict = {}

    def agregar_personal(self, nombre: str, rol: str, sede: str) -> None:
        self.personal[nombre] = Miembro(nombre, rol, sede)

    def rol_de(self, nombre: str) -> Optional[str]:
        return self.personal[nombre].rol if nombre in self.personal else None

    def sede_de(self, nombre: str) -> Optional[str]:
        return self.personal[nombre].sede if nombre in self.personal else None

    def autorizar(self, usuario: str, operacion: str, sede: str) -> None:
        if usuario not in self.personal:
            raise OperacionRechazada(MOTIVO_SIN_ROL)
        if operacion not in OPERACIONES:
            raise OperacionRechazada(MOTIVO_OPERACION_DESCONOCIDA)
        if sede not in self.sedes:
            raise OperacionRechazada(MOTIVO_SEDE_INEXISTENTE)
        miembro = self.personal[usuario]
        if miembro.sede != sede:
            raise OperacionRechazada(MOTIVO_OTRA_SEDE)
        if operacion not in PERMISOS[miembro.rol]:
            raise AccesoDenegado()

    def asignar_rol(self, actor: str, nombre: str, rol: str, sede: str) -> Miembro:
        self.autorizar(actor, "administrar personal", sede)
        if not nombre.strip():
            raise OperacionRechazada(MOTIVO_PERSONA_SIN_NOMBRE)
        if rol not in PERMISOS:
            raise OperacionRechazada(MOTIVO_ROL_INVALIDO)
        actual = self.personal.get(nombre)
        if actual is not None and actual.rol == ROL_ADMIN and (rol != ROL_ADMIN or actual.sede != sede):
            otros = [m for m in self.personal.values()
                     if m.sede == actual.sede and m.rol == ROL_ADMIN and m.nombre != nombre]
            if not otros:
                raise OperacionRechazada(MOTIVO_ULTIMO_ADMIN)
        self.personal[nombre] = Miembro(nombre, rol, sede)
        return self.personal[nombre]

    def agregar_sede(self, sede: Sede) -> None:
        self.sedes[sede.nombre] = sede

    def crear_sede(self, rol: str, nombre: str, ciudad: str, ubicacion: tuple = (0.0, 0.0)) -> Sede:
        _exigir_admin(rol)
        if not nombre.strip():
            raise OperacionRechazada(MOTIVO_SEDE_SIN_NOMBRE)
        if nombre in self.sedes:
            raise OperacionRechazada(MOTIVO_SEDE_EXISTE)
        if not ciudad.strip():
            raise OperacionRechazada(MOTIVO_CIUDAD_OBLIGATORIA)
        self.sedes[nombre] = Sede(nombre, ciudad=ciudad.strip(), ubicacion=ubicacion)
        return self.sedes[nombre]

    def cerrar_sede(self, rol: str, nombre: str) -> None:
        _exigir_admin(rol)
        if nombre not in self.sedes:
            raise OperacionRechazada(MOTIVO_SEDE_INEXISTENTE)
        if not self.sedes[nombre].activa:
            raise OperacionRechazada(MOTIVO_SEDE_YA_CERRADA)
        if self.sedes[nombre]._futuras(lambda c: True):
            raise OperacionRechazada(MOTIVO_SEDE_CON_CITAS)
        self.sedes[nombre].activa = False

    def _activas(self, ciudad: Optional[str] = None) -> list:
        return sorted((s for s in self.sedes.values() if s.activa
                       and (ciudad is None or s.ciudad.lower() == ciudad.lower())),
                      key=lambda s: s.nombre)

    def buscar_servicios(self, tipo: str, ciudad: Optional[str] = None) -> Resultados:
        items = [(s.nombre, v.nombre, v.duracion_min)
                 for s in self._activas(ciudad) for v in s.servicios.values()
                 if v.tipo.lower() == tipo.strip().lower()]
        items.sort()
        return Resultados(items, None if items else MENSAJE_SIN_SERVICIOS)

    def sedes_en(self, ciudad: str) -> Resultados:
        items = [s.nombre for s in self._activas(ciudad)]
        return Resultados(items, None if items else MENSAJE_SIN_SEDES_EN_CIUDAD)

    def sedes_cercanas(self, punto: tuple, maximo_km: Optional[float] = None) -> Resultados:
        distancias = [(s.nombre, round(math.dist(punto, s.ubicacion), 1)) for s in self._activas()]
        items = sorted(((nombre, km) for nombre, km in distancias
                        if maximo_km is None or km <= maximo_km),
                       key=lambda par: (par[1], par[0]))
        return Resultados(items, None if items else MENSAJE_SIN_SEDES_CERCA)

    def mapa_personal(self, rol: str, momento: datetime) -> list:
        _exigir_admin(rol)
        return [p for s in self._activas() for p in s.posiciones(momento)]
