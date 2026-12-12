extends RefCounted
## Base de los tests: aserciones mínimas que acumulan fallos.

var failures: Array[String] = []


func assert_eq(a, b, msg := "") -> void:
	if typeof(a) != typeof(b) and not (_is_num(a) and _is_num(b)):
		failures.append("esperado %s, obtenido %s %s" % [var_to_str(b), var_to_str(a), msg])
	elif a != b:
		failures.append("esperado %s, obtenido %s %s" % [var_to_str(b), var_to_str(a), msg])


func assert_true(c, msg := "") -> void:
	if not c:
		failures.append("se esperaba verdadero %s" % msg)


func assert_false(c, msg := "") -> void:
	if c:
		failures.append("se esperaba falso %s" % msg)


func _is_num(v) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT
