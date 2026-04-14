extends Resource
class_name NightProfiles

const PROFILES := {
	1: {
		"duration": 360.0,
		"weather": "Spokojna noc, dobra widoczność",
		"briefing": "Pierwsza zmiana. Naucz się obsługi. Brak awarii.",
		"fog_density": 0.0,
		"ambient_energy": 1.0,
		"anomaly_mult": 1.1,
		"fuel_mult": 1.0,
		"radio_detune_interval": 999.0,
		"fuse_event_min": 999.0,
		"fuse_event_max": 999.0,
		"lightning_min": 999.0,
		"lightning_max": 999.0
	},
	2: {
		"duration": 380.0,
		"weather": "Mgła, paliwo do pilnowania",
		"briefing": "Mgła ogranicza widoczność. Pilnuj paliwa i lunety.",
		"fog_density": 0.45,
		"ambient_energy": 0.9,
		"anomaly_mult": 1.0,
		"fuel_mult": 1.05,
		"radio_detune_interval": 60.0,
		"fuse_event_min": 999.0,
		"fuse_event_max": 999.0,
		"lightning_min": 999.0,
		"lightning_max": 999.0
	},
	3: {
		"duration": 400.0,
		"weather": "Pojawiają się cienie, skrzynka bezpieczników aktywna",
		"briefing": "Pierwsze awarie skrzynki. Spodziewaj się cieni na brzegu.",
		"fog_density": 0.25,
		"ambient_energy": 0.85,
		"anomaly_mult": 0.95,
		"fuel_mult": 1.0,
		"radio_detune_interval": 55.0,
		"fuse_event_min": 70.0,
		"fuse_event_max": 95.0,
		"lightning_min": 999.0,
		"lightning_max": 999.0
	},
	4: {
		"duration": 420.0,
		"weather": "Sztorm, błyskawice, awarie częstsze",
		"briefing": "Sztorm. Błyskawice czasem rozświetlą sektor. Awarii będzie więcej.",
		"fog_density": 0.35,
		"ambient_energy": 0.75,
		"anomaly_mult": 0.85,
		"fuel_mult": 1.15,
		"radio_detune_interval": 40.0,
		"fuse_event_min": 55.0,
		"fuse_event_max": 80.0,
		"lightning_min": 18.0,
		"lightning_max": 30.0
	},
	5: {
		"duration": 450.0,
		"weather": "Cisza po burzy, wszystko naraz",
		"briefing": "Finał. Wszystkie systemy pod obciążeniem.",
		"fog_density": 0.2,
		"ambient_energy": 0.8,
		"anomaly_mult": 0.9,
		"fuel_mult": 1.2,
		"radio_detune_interval": 35.0,
		"fuse_event_min": 50.0,
		"fuse_event_max": 70.0,
		"lightning_min": 15.0,
		"lightning_max": 26.0
	}
}

static func get_profile(night: int) -> Dictionary:
	return PROFILES.get(night, PROFILES[1]).duplicate(true)

