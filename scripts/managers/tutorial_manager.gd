extends Node
class_name TutorialManager

signal step_changed(text: String)
signal tutorial_completed

var active: bool = false
var steps: Array = []
var current_index: int = 0
var completed: bool = false

func start(enabled: bool) -> void:
	active = enabled
	completed = false
	current_index = 0
	if not active:
		return
	steps = [
		{"id": "move", "text": "Porusz się po pomieszczeniu (WASD). Obracaj myszą.", "done": false},
		{"id": "scope", "text": "Stań przy lunecie i włącz ją (E). PPM — wyjście z lunety.", "done": false},
		{"id": "report", "text": "Oznacz/Zgłoś anomalię patrząc na nią przez lunetę i klikając LPM (lub naciskając R).", "done": false},
		{"id": "logbook", "text": "Sprawdź logbook (przycisk w HUD), zapamiętaj kody/anomalie.", "done": false},
		{"id": "refuel", "text": "Podejdź do generatora (paliwo) i użyj F, aby dolać paliwa.", "done": false},
		{"id": "radio", "text": "Zestroj radio: użyj panelu radia i pokrętła, aż lampka przestanie pulsować.", "done": false},
		{"id": "fuses", "text": "Przywróć bezpieczniki: użyj panelu skrzynki i ustaw przełączniki zgodnie ze schematem (dowolna kombinacja aby zgasło pulsowanie).", "done": false}
	]
	_emit_current()

func _emit_current() -> void:
	if not active or completed:
		return
	if current_index >= steps.size():
		completed = true
		tutorial_completed.emit()
		return
	step_changed.emit(steps[current_index]["text"])

func _advance_if(id: String) -> void:
	if not active or completed:
		return
	if current_index >= steps.size():
		return
	if steps[current_index]["id"] != id:
		return
	steps[current_index]["done"] = true
	current_index += 1
	_emit_current()

func notify_move() -> void:
	_advance_if("move")

func notify_scope() -> void:
	_advance_if("scope")

func notify_report(success: bool) -> void:
	if success:
		_advance_if("report")

func notify_logbook() -> void:
	_advance_if("logbook")

func notify_refuel() -> void:
	_advance_if("refuel")

func notify_radio_tuned() -> void:
	_advance_if("radio")

func notify_fuses_reset() -> void:
	_advance_if("fuses")

