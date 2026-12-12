extends SceneTree
## Ejecutor de tests mínimo.
## Uso: godot --headless --path . -s res://tests/test_runner.gd

const UNIT_DIR := "res://tests/unit/"

var _started := false
var _catcher := ErrorCatcher.new()


## Captura los errores del motor y de los scripts durante cada test:
## un test que provoca un error cuenta como fallido.
class ErrorCatcher extends Logger:
	var errors: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors.append("%s (%s:%d)" % [rationale if rationale != "" else code, file, line])


func _process(_delta: float) -> bool:
	# Se ejecuta en el primer frame para que los autoloads ya existan.
	if not _started:
		_started = true
		_run_all()
	return false


func _run_all() -> void:
	OS.add_logger(_catcher)
	var failed := 0
	var passed := 0
	var files := Array(ResourceLoader.list_directory(UNIT_DIR))
	files.sort()
	for file: String in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var script: GDScript = load(UNIT_DIR + file)
		if script == null or not script.can_instantiate():
			print("FAIL %s (no se pudo cargar)" % file)
			failed += 1
			continue
		for m in script.get_script_method_list():
			var method: String = m["name"]
			if not method.begins_with("test_"):
				continue
			var test = script.new()
			_catcher.errors.clear()
			await test.call(method)
			for e in _catcher.errors:
				test.failures.append("ERROR: " + e)
			if test.failures.is_empty():
				passed += 1
				print("PASS %s::%s" % [file, method])
			else:
				failed += 1
				print("FAIL %s::%s" % [file, method])
				for f in test.failures:
					print("    - " + f)
	print("%d pasados, %d fallidos" % [passed, failed])
	if failed == 0:
		print("ALL PASSED")
		quit(0)
	else:
		print("%d FAILED" % failed)
		quit(1)
