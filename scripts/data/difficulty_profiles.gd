extends Resource
class_name DifficultyProfiles

const PROFILES := {
	"standard": {
		"id": "standard",
		"display_name": "Standard",
		"threat_gain_per_error": 1.0,
		"threat_gain_no_power_per_second": 1.0,
		"threat_decay_on_success": 1.0,
		"look_away_grace": 8.0,
		"look_away_threat_tick": 0.4,
		"min_anomaly_interval": 18.0,
		"max_anomaly_interval": 32.0,
		"fuel_drain_multiplier": 1.0
	},
	"intense": {
		"id": "intense",
		"display_name": "Intensywny",
		"threat_gain_per_error": 1.5,
		"threat_gain_no_power_per_second": 1.3,
		"threat_decay_on_success": 0.8,
		"look_away_grace": 4.5,
		"look_away_threat_tick": 0.7,
		"min_anomaly_interval": 12.0,
		"max_anomaly_interval": 22.0,
		"fuel_drain_multiplier": 1.2
	}
}

static func get_profile(id: String = "standard") -> Dictionary:
	var profile: Dictionary = PROFILES.get(id, PROFILES["standard"])
	return profile.duplicate(true)

