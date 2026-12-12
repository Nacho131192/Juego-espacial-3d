class_name GameClock
extends RefCounted
## Reloj del día: de 06:00 a 02:00 (1200 minutos de juego) en 15 minutos reales.

const DAY_START := 360
const DAY_LENGTH := 1200
const REAL_SECONDS_PER_DAY := 900.0

var day := 1
var minute_of_day := float(DAY_START)


## Avanza el reloj; devuelve los minutos de juego transcurridos.
func tick(real_seconds: float) -> float:
	var end := float(DAY_START + DAY_LENGTH)
	var before := minute_of_day
	minute_of_day = minf(minute_of_day + real_seconds * DAY_LENGTH / REAL_SECONDS_PER_DAY, end)
	return minute_of_day - before


func is_over() -> bool:
	return minute_of_day >= DAY_START + DAY_LENGTH


## Minutos que faltan hasta las 06:00 del día siguiente.
func minutes_until_morning() -> float:
	return 1440.0 + DAY_START - minute_of_day


func start_next_day() -> void:
	day += 1
	minute_of_day = DAY_START


func time_string() -> String:
	var m := int(minute_of_day)
	return "%02d:%02d" % [(m / 60) % 24, m % 60]


## 0 = noche, 1 = mediodía. Hay luz de 06:00 a 20:00.
func daylight() -> float:
	return clampf(sin(PI * (minute_of_day - DAY_START) / 840.0), 0.0, 1.0)


func to_dict() -> Dictionary:
	return {"day": day, "minute": minute_of_day}


func load_dict(d: Dictionary) -> void:
	day = int(d.get("day", 1))
	minute_of_day = float(d.get("minute", DAY_START))
