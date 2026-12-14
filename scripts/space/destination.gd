extends Node3D
## Destino marcado en pantalla (planeta, cinturón…) al que se puede ir en supercrucero.

@export var label := ""
## Radio del cuerpo (0 si no es un cuerpo sólido): el supercrucero se corta antes.
@export var radius := 0.0
