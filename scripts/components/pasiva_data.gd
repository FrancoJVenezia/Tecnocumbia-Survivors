class_name PasivaData
extends Resource

enum StatAfectado { DAÑO, VELOCIDAD, VIDA, COOLDOWN, AREA }

@export var nombre: String
@export var icono: Texture2D
@export var stats_afectados: Array[StatAfectado]
@export var valor_por_nivel: float
@export var nivel_max: int
