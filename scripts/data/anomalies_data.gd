extends Resource
class_name AnomaliesData

const ANOMALIES := [
	{
		"id": "vanishing_rock",
		"display_name": "Znikająca Skała",
		"type": "passive",
		"night_min": 1,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S1",
		"threat_fail": 1.0,
		"reward": 20,
		"penalty": 8,
		"code": "A01",
		"max_duration": 25.0
	},
	{
		"id": "bent_horizon",
		"display_name": "Nienaturalny Horyzont",
		"type": "passive",
		"night_min": 1,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S2",
		"threat_fail": 1.0,
		"reward": 22,
		"penalty": 8,
		"code": "A02",
		"max_duration": 25.0
	},
	{
		"id": "reversed_waves",
		"display_name": "Odwrócone Fale",
		"type": "passive",
		"night_min": 1,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S3",
		"threat_fail": 1.0,
		"reward": 22,
		"penalty": 8,
		"code": "A03",
		"max_duration": 20.0
	},
	{
		"id": "double_lighthouse",
		"display_name": "Podwójna Latarnia",
		"type": "passive",
		"night_min": 2,
		"night_max": 5,
		"one_time": true,
		"sector_id": "S2",
		"threat_fail": 1.3,
		"reward": 28,
		"penalty": 10,
		"code": "A04",
		"max_duration": 18.0
	},
	{
		"id": "giant_moon",
		"display_name": "Powiększony Księżyc",
		"type": "passive",
		"night_min": 2,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S4",
		"threat_fail": 1.0,
		"reward": 24,
		"penalty": 8,
		"code": "A05",
		"max_duration": 20.0
	},
	{
		"id": "underwater_light",
		"display_name": "Światło Pod Wodą",
		"type": "active",
		"night_min": 2,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S1",
		"threat_fail": 1.2,
		"reward": 26,
		"penalty": 10,
		"code": "B01",
		"max_duration": 16.0
	},
	{
		"id": "cliff_silhouette",
		"display_name": "Sylwetka na Klifie",
		"type": "active",
		"night_min": 3,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S5",
		"threat_fail": 1.5,
		"reward": 30,
		"penalty": 12,
		"code": "B02",
		"max_duration": 16.0
	},
	{
		"id": "light_streak",
		"display_name": "Smuga Światła",
		"type": "active",
		"night_min": 4,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S3",
		"threat_fail": 1.5,
		"reward": 32,
		"penalty": 12,
		"code": "B03",
		"max_duration": 14.0
	},
	{
		"id": "chair_moved",
		"display_name": "Przesunięte Krzesło",
		"type": "internal",
		"night_min": 3,
		"night_max": 5,
		"one_time": false,
		"sector_id": "INT",
		"threat_fail": 1.0,
		"reward": 22,
		"penalty": 8,
		"code": "C01",
		"max_duration": 18.0
	},
	{
		"id": "portrait_eyes",
		"display_name": "Portret z innym spojrzeniem",
		"type": "internal",
		"night_min": 4,
		"night_max": 5,
		"one_time": true,
		"sector_id": "INT",
		"threat_fail": 1.2,
		"reward": 28,
		"penalty": 10,
		"code": "C02",
		"max_duration": 18.0
	},
	{
		"id": "storm_beacon",
		"display_name": "Smuga burzowa",
		"type": "active",
		"night_min": 4,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S2",
		"threat_fail": 1.4,
		"reward": 34,
		"penalty": 12,
		"code": "B04",
		"max_duration": 12.0
	},
	{
		"id": "shore_flash",
		"display_name": "Błysk na brzegu",
		"type": "active",
		"night_min": 4,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S5",
		"threat_fail": 1.4,
		"reward": 34,
		"penalty": 12,
		"code": "B05",
		"max_duration": 10.0
	},
	{
		"id": "mirror_wave",
		"display_name": "Lustrzana Fala",
		"type": "active",
		"night_min": 3,
		"night_max": 5,
		"one_time": false,
		"sector_id": "S3",
		"threat_fail": 1.3,
		"reward": 30,
		"penalty": 10,
		"code": "B06",
		"max_duration": 14.0
	},
	{
		"id": "echo_steps",
		"display_name": "Echo Kroków",
		"type": "internal",
		"night_min": 2,
		"night_max": 5,
		"one_time": false,
		"sector_id": "INT",
		"threat_fail": 1.0,
		"reward": 20,
		"penalty": 8,
		"code": "C03",
		"max_duration": 14.0
	},
	{
		"id": "cold_draft",
		"display_name": "Zimny Przeciąg",
		"type": "internal",
		"night_min": 2,
		"night_max": 5,
		"one_time": false,
		"sector_id": "INT",
		"threat_fail": 1.0,
		"reward": 20,
		"penalty": 8,
		"code": "C04",
		"max_duration": 12.0
	},
	{
		"id": "window_knock",
		"display_name": "Stukanie w okno",
		"type": "internal",
		"night_min": 3,
		"night_max": 5,
		"one_time": false,
		"sector_id": "INT",
		"threat_fail": 1.1,
		"reward": 22,
		"penalty": 10,
		"code": "C05",
		"max_duration": 14.0
	}
]

static func for_night(night: int) -> Array:
	return ANOMALIES.filter(func(a): return night >= a["night_min"] and night <= a["night_max"])

static func shuffle(list: Array) -> Array:
	var deck := list.duplicate(true)
	deck.shuffle()
	return deck

