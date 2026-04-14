extends Control
class_name Shop

signal shop_finished(data: Dictionary)
signal back_to_menu

var money: int = 0
var upgrades: Dictionary = {}

const ITEMS := [
	{"id": "fuelTankLevel", "label": "Większy bak paliwa", "cost": 80, "desc": "Więcej paliwa, wolniej się kończy."},
	{"id": "radioSpeedLevel", "label": "Szybsze radio", "cost": 70, "desc": "Łatwiejsze strojenie (szersza tolerancja)."},
	{"id": "comfortLevel", "label": "Komfort cieplny", "cost": 60, "desc": "Dłuższa łaska przy odejściu od lunety, mniejszy Threat tick."},
	{"id": "backupFuses", "label": "Zapas bezpieczników", "cost": 50, "desc": "Automatyczny reset wybitych bezpieczników (1x na poziom)."}
]

@onready var money_label: Label = %MoneyLabel
@onready var items_container: VBoxContainer = %ItemsContainer
@onready var finish_button: Button = %FinishButton
@onready var menu_button: Button = %MenuButton

func setup(data: Dictionary) -> void:
	money = data.get("money", 0)
	upgrades = data.get("purchasedUpgrades", {}).duplicate(true)

func _ready() -> void:
	_refresh_ui()
	finish_button.pressed.connect(_on_finish)
	menu_button.pressed.connect(func(): back_to_menu.emit())

func _refresh_ui() -> void:
	money_label.text = "Budżet: %d" % money
	for child in items_container.get_children():
		child.queue_free()
	for item in ITEMS:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = "%s (pos: %d) — %d$" % [
			item["label"],
			upgrades.get(item["id"], 0),
			item["cost"]
		]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		row.add_child(label)
		var desc := Label.new()
		desc.text = item.get("desc", "")
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		row.add_child(desc)
		var btn := Button.new()
		btn.text = "Kup"
		btn.disabled = money < int(item["cost"])
		btn.pressed.connect(func(it = item):
			_buy(it["id"], int(it["cost"]))
		)
		row.add_child(btn)
		items_container.add_child(row)

func _buy(id: String, cost: int) -> void:
	if money < cost:
		return
	money -= cost
	upgrades[id] = upgrades.get(id, 0) + 1
	_refresh_ui()

func _on_finish() -> void:
	shop_finished.emit({
		"money": money,
		"purchasedUpgrades": upgrades
	})

