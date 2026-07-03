class_name MejoraData
extends Resource

enum TipoMejora { NUEVA_ARMA, SUBIR_NIVEL_ARMA, PASIVA }

@export var nombre: String
@export var icono: Texture2D
@export var tipo: TipoMejora
@export var referencia_arma: ArmaData
@export var referencia_pasiva: PasivaData
@export var chances_aparicion: float
