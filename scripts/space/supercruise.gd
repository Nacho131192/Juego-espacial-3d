class_name Supercruise
extends RefCounted
## Reglas del supercrucero dentro de un sistema (lógica pura, sin escena).

const MAX_SPEED := 2000.0
## Segundos para llegar a la velocidad máxima desde parado.
const RAMP := 4.0
## La sobrecarga multiplica la velocidad máxima.
const OVERCHARGE := 2.0
## Se corta a esta distancia del destino o de cualquier otro destino.
const DROP_DISTANCE := 1000.0
## No se activa si el destino está más cerca que esto.
const MIN_ENGAGE := 2000.0
## Tras una sobrecarga, la nave queda sobrecalentada (sin turbo ni disparo).
const OVERHEAT_SECONDS := 10.0


static func speed_after(current: float, delta: float, overcharge: bool) -> float:
	var top := MAX_SPEED * (OVERCHARGE if overcharge else 1.0)
	var accel := top / RAMP
	if current > top:
		return top
	return minf(current + accel * delta, top)


static func can_engage(ship: Vector3, target: Vector3) -> bool:
	return ship.distance_to(target) >= MIN_ENGAGE


static func should_drop(ship: Vector3, target: Vector3, others: Array) -> bool:
	if ship.distance_to(target) <= DROP_DISTANCE:
		return true
	for o: Vector3 in others:
		if ship.distance_to(o) <= DROP_DISTANCE:
			return true
	return false


static func eta(ship: Vector3, target: Vector3, speed: float) -> float:
	if speed <= 0.0:
		return INF
	return ship.distance_to(target) / speed
