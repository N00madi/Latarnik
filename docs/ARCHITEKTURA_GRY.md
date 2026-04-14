# Lighthouse Keeper — dokumentacja architektury (stan kodu)

Projekt: **Godot 4.6**, główna scena: `res://scenes/main.tscn` → węzeł z `GameManager`. Język: **GDScript** z globalnymi klasami (`class_name`).

### Spis diagramów (szybka nawigacja)

| ID | Typ | Sekcja | Temat |
|----|-----|--------|--------|
| A | `stateDiagram-v2` | §1 | Automat stanów gry |
| B | `flowchart TB` | §1b | Dzieci `GameManager` i `current_scene` |
| C | `flowchart LR` | §2a | `GameState` enum → pliki `.tscn` |
| D | `flowchart TB` | §3.1 | Drzewo `NightScene` + `AnomalySpawns` |
| E | `flowchart TB` | §3.2 | Menedżery ↔ HUD (przegląd) |
| E2 | `flowchart LR` | §3.2 | Przyciski HUD → handlery `NightManager` |
| F | `stateDiagram-v2` | §4a | Cykl życia anomalii |
| G | `flowchart TB` | §4b | Źródła wzrostu *threat* |
| H | `sequenceDiagram` | §4c | Raport: HUD / R → `AnomalyManager` |
| I | `flowchart LR` | §5a | `RayCast3D` → `use(player)` |
| K | `stateDiagram-v2` | §5b | Kroki `TutorialManager` (noc 1) |
| L | `flowchart TB` | §7a | Slot zapisu + `user://` JSON |
| M | `flowchart LR` | §6a | `NightProfiles` + `DifficultyProfiles` → noc |

*(Wykresy używają [Mermaid](https://mermaid.js.org/); w podglądzie Markdown w Cursor/VS Code włącz podgląd z obsługą Mermaid, jeśli diagramy się nie renderują.)*

---

## 1. Przepływ gry (wysoki poziom)

`GameManager` jest centralnym automatem stanów. Ładuje zapis, tworzy menedżery trwałe (`SaveManager`, `SettingsManager`, `EconomyManager`) i przełącza **osobne sceny UI/stanów** (`PackedScene.instantiate()`), przekazując im dane przez `setup(data)`.

```mermaid
stateDiagram-v2
  [*] --> BOOT
  BOOT --> MAIN_MENU: _ready
  MAIN_MENU --> NIGHT_INTRO: start / continue
  NIGHT_INTRO --> NIGHT_PLAY: begin_night
  NIGHT_PLAY --> NIGHT_END: sukces nocy (czas)
  NIGHT_PLAY --> GAME_OVER: threat max / porażka
  NIGHT_END --> SHOP: continue_to_shop
  SHOP --> NIGHT_INTRO: shop_finished
  MAIN_MENU --> SETTINGS: open_settings
  NIGHT_INTRO --> SETTINGS: open_settings
  SETTINGS --> MAIN_MENU: back / apply
  NIGHT_END --> MAIN_MENU: back_to_menu
  SHOP --> MAIN_MENU: back_to_menu
  MAIN_MENU --> [*]: quit
```

**Sygnały wiązane dynamicznie** (po `instantiate`) w `GameManager._wire_scene()`: m.in. `start_new_game`, `continue_game`, `begin_night`, `night_finished`, `continue_to_shop`, `shop_finished`, `back_to_menu`, `quit_game`, `open_settings`, `apply_settings`, `back`.

### 1b. `GameManager` — węzły stałe i scena bieżąca

```mermaid
flowchart TB
  GM["GameManager\n(scenes/main.tscn)"]
  SM["SaveManager"]
  SET["SettingsManager"]
  ECO["EconomyManager\n(meta-postęp)"]
  CUR["current_scene\n(PackedScene → instantiate)"]
  GM --> SM
  GM --> SET
  GM --> ECO
  GM --> CUR
  CUR -.->|np.| MENU["MainMenu / NightIntro /\nNightManager / Shop / …"]
```

---

## 2. Sceny stanów (menu → rozgrywka)

| Stan `GameManager.GameState` | Plik sceny | Skrypt (class_name) |
|------------------------------|------------|---------------------|
| MAIN_MENU | `scenes/states/main_menu.tscn` | `MainMenu` |
| NIGHT_INTRO | `scenes/states/night_intro.tscn` | `NightIntro` |
| NIGHT_PLAY | `scenes/states/night_scene.tscn` | `NightManager` (root Node3D) |
| NIGHT_END | `scenes/states/night_end.tscn` | `NightEnd` |
| SHOP | `scenes/states/shop.tscn` | `Shop` |
| GAME_OVER | `scenes/states/game_over.tscn` | `GameOver` |
| SETTINGS | `scenes/states/settings_menu.tscn` | `SettingsMenu` |

**Uwaga:** `EconomyManager` występuje w dwóch kontekstach: jako dziecko `GameManager` (meta-postęp) oraz jako osobna instancja pod `NightScene` / `NightManager` na czas jednej nocy (serializacja wyniku wraca do `GameManager` przez `night_finished`).

### 2a. Stany `GameState` → pliki scen

```mermaid
flowchart LR
  subgraph states [Enum GameState]
    M[MAIN_MENU]
    NI[NIGHT_INTRO]
    NP[NIGHT_PLAY]
    NE[NIGHT_END]
    SH[SHOP]
    GO[GAME_OVER]
    ST[SETTINGS]
  end
  M --> m["main_menu.tscn"]
  NI --> i["night_intro.tscn"]
  NP --> n["night_scene.tscn"]
  NE --> e["night_end.tscn"]
  SH --> s["shop.tscn"]
  GO --> g["game_over.tscn"]
  ST --> set["settings_menu.tscn"]
```

---

## 3. Rdzeń nocy: `NightManager`

**Plik:** `scripts/managers/night_manager.gd`  
**Scena:** root `NightScene` w `night_scene.tscn`.

### 3.1. Hierarchia węzłów (z `night_scene.tscn`)

- `World` — instancja `lighthouse.tscn`
- `WindowViewport` / `WindowCamera` — widok „okna” na morze (tekstura do HUD)
- `ScopeViewport` / `ScopeCamera` — widok lunety (osobna kamera, limity obrotu)
- `Player` — `PlayerController`
- `ThreatManager`, `AnomalyManager`, `MaintenanceManager`, `EconomyManager`, `AudioManager`, `TutorialManager`
- `Env` — `WorldEnvironment`
- `UIRoot/HUD`, `UIRoot/TutorialPanel`, `UIRoot/Overlay` (briefing, logbook, minigi)

#### Wykres: uproszczone drzewo `NightScene`

```mermaid
flowchart TB
  ROOT["NightScene\n(NightManager)"]
  ROOT --> W["World\n(lighthouse.tscn)"]
  ROOT --> WP["WindowViewport\n+ WindowCamera"]
  ROOT --> SP["ScopeViewport\n+ ScopeCamera"]
  ROOT --> PL["Player\n(PlayerController)"]
  ROOT --> MG["ThreatManager\nAnomalyManager\nMaintenanceManager\nEconomyManager\nAudioManager\nTutorialManager"]
  ROOT --> ENV["Env\n(WorldEnvironment)"]
  ROOT --> UI["UIRoot"]
  UI --> HUD["HUD"]
  UI --> TP["TutorialPanel"]
  UI --> OV["Overlay\n(Briefing / Logbook / Minigi)"]
  W --> AS["AnomalySpawns\n(kotwice S1…INT)"]
```

### 3.2. Kluczowe powiązania (wywołania i sygnały)

```mermaid
flowchart TB
  NM[NightManager]
  AM[AnomalyManager]
  TM[ThreatManager]
  MM[MaintenanceManager]
  EM[EconomyManager night]
  HUD[HUD]
  PC[PlayerController]
  TUT[TutorialManager]
  NM --> AM
  NM --> TM
  NM --> MM
  NM --> EM
  NM --> HUD
  NM --> PC
  NM --> TUT
  TM -->|threat_changed| HUD
  TM -->|threat_maxed| NM
  AM -->|anomaly_spawned| HUD
  AM -->|anomaly_resolved| NM
  MM -->|fuel_changed / power / radio / fuse| HUD
```

#### Wykres: sygnały HUD ↔ `NightManager` (przyciski i stany)

```mermaid
flowchart LR
  subgraph HUD["HUD (sygnały)"]
    R[report_pressed]
    RF[refuel_pressed]
    FU[reset_fuses_pressed]
    TU[tune_radio_pressed]
    PA[pause_pressed]
    LB[logbook_pressed]
    SC[scope_pressed]
  end
  subgraph NM["NightManager"]
    A[_on_report_pressed]
    B[_on_refuel_pressed]
    C[_on_reset_fuses]
    D[_on_tune_radio_pressed]
    E[_on_pause_pressed]
    F[_on_logbook_pressed]
    G[_on_scope_button_pressed]
  end
  R --> A
  RF --> B
  FU --> C
  TU --> D
  PA --> E
  LB --> F
  SC --> G
```

- **`setup(data)`** — inicjuje noc: profil nocy (`NightProfiles`), trudność (`DifficultyProfiles`), ekonomię, `MaintenanceManager.setup`, `AnomalyManager.connect_systems` + `setup` z parentem **`World/AnomalySpawns`** (z `lighthouse.tscn`), reset `ThreatManager`, briefing, tutorial pierwszej nocy.
- **`_process`** — timer nocy, `maintenance_manager.process_tick(delta, threat_manager)`, `anomaly_manager.update_tick`, kara za odwrócenie wzroku od aktywnej anomalii, zdarzenia radia/bezpieczników, błyskawice, HUD.
- **`night_finished(result)`** — emitowany z `Dictionary` (`success`, `next_night`, `economy_state`, `threat`, itd.); odbiera `GameManager`.

---

## 4. Systemy rozgrywki

### 4.1. `ThreatManager`

- Pola: `max_threat` (10), `current`.
- `add` / `reduce` — clamp + `threat_changed`; przy max → `threat_maxed`.
- Źródła wzrostu: błędne zgłoszenie (`AnomalyManager`), brak zasilania (`MaintenanceManager`), timeout anomalii, kara „look away” w `NightManager`.

### 4.2. `AnomalyManager`

- **Dane:** `AnomaliesData` — statyczne listy/definicje; `for_night` + `shuffle` jako „talia”.
- **Spawn:** kotwice w `World/AnomalySpawns` (`S1`…`S5`, `INT`, `anomalyspawn*`); generuje wizualizację (sfera, światło, cząsteczki).
- **`report_active(transform, fov, scope_mode, at_scope_station)`** — wymaga widoku w trybie lunety (`is_visible_from`); sukces redukuje threat i daje nagrodę przez `EconomyManager`.

### 4.3. `MaintenanceManager`

- Paliwo, zasilanie, radio (częstotliwość docelowa vs aktualna), stan bezpieczników (`fuse_state` vs `fuse_target`).
- `process_tick(delta, threat_manager)` — drenaż paliwa, utrata mocy → threat.
- Upgrade’y z ekonomii: `fuelTankLevel`, `backupFuses`, mnożniki z profilu nocy/trudności.

### 4.4. `EconomyManager`

- `money`, `purchasedUpgrades`: `fuelTankLevel`, `radioSpeedLevel`, `comfortLevel`, `backupFuses`.
- `serialize()` / `apply_from_save()` — używane przez zapis gry i wynik nocy.

### 4.5. `TutorialManager` + `TutorialPanel`

- Aktywne tylko przy **nocy 1**; kroki: ruch → luneta → raport → logbook → tankowanie → radio → bezpieczniki.
- Postęp przez `notify_*` wywoływane z `NightManager` / HUD / interakcji.

### 4.6. `AudioManager`

- Ambient (spokój/sztorm), SFX zagrożenia i urządzeń; `notify_threat` reaguje na poziom threat.

### 4a. Cykl życia anomalii (logika `AnomalyManager`)

```mermaid
stateDiagram-v2
  direction LR
  [*] --> Oczekiwanie : timer kolejki
  Oczekiwanie --> Aktywna : spawn z talii
  Aktywna --> Sukces : raport OK w lunecie
  Aktywna --> Porażka : błędny raport
  Aktywna --> Timeout : max_duration
  Sukces --> Oczekiwanie : następna w kolejce
  Porażka --> Oczekiwanie : następna w kolejce
  Timeout --> Oczekiwanie : następna w kolejce
```

### 4b. Skąd rośnie *threat* (uproszczenie)

```mermaid
flowchart TB
  TM((ThreatManager))
  E1["AnomalyManager:\nbłędny raport / brak celu /\ntimeout anomalii"]
  E2["MaintenanceManager:\nbrak zasilania\n(process_tick)"]
  E3["NightManager:\nlook away przy\naktywnej anomalii"]
  E1 --> TM
  E2 --> TM
  E3 --> TM
  TM --> MAX{current >= max?}
  MAX -->|tak| GO[Koniec nocy\nprzez threat_maxed]
```

### 4c. Sekwencja: raport z HUD / klawisza R

```mermaid
sequenceDiagram
  actor Gracz
  participant HUD as HUD
  participant NM as NightManager
  participant AM as AnomalyManager
  participant TM as ThreatManager
  participant EC as EconomyManager noc
  Gracz->>HUD: Report / R
  HUD->>NM: report_pressed
  NM->>NM: _camera_state luneta / okno
  NM->>AM: report_active(transform, fov, scope…)
  alt sukces
    AM->>TM: reduce(...)
    AM->>EC: add_money reward
  else porażka
    AM->>TM: add(...)
  end
  AM-->>NM: anomaly_resolved
  NM->>HUD: clear_anomaly / notify_report_result
```

---

## 5. Gracz i świat

### 5.1. `PlayerController` (`CharacterBody3D`)

- Ruch WASD, skok, obrót kamery; **luneta** (`scope_mode`) i **`enter_scope_station`** przy stacji (`ScopeStation`).
- `RayCast3D` z kamery → **`use(player)`** na colliderze (konwencja interakcji).
- Sygnały: `interact_prompt`, `interaction_cleared`, `scope_changed` → `NightManager` aktualizuje HUD i tryb lunety UI (`scope_ui_active`).

### 5.2. `Interactable` i pochodne

| Klasa | Rola |
|--------|------|
| `Interactable` | `Area3D`, `use()` → `interacted`, `get_prompt()` |
| `ScopeStation` | `enter_scope_station` na graczu |
| `FuseBox` | `night_manager.open_fuse_minigame()` (ścieżka `night_manager_path` w scenie) |

**Skrypty bez `class_name` (świat):**

- `generator_interactable.gd` — `interact` → `MaintenanceManager.refuel` (wymaga `set_maintenance_manager`).
- `radio_interactable.gd` — `interact` wywołuje na graczu `start_radio_tuning(self)` **jeśli istnieje**; `adjust` → `maintenance_manager.radio_adjust`.

### 5.3. `HUD`

- Sygnały przycisków: `report_pressed`, `refuel_pressed`, `reset_fuses_pressed`, `tune_radio_pressed`, `pause_pressed`, `logbook_pressed`, `scope_pressed`.
- Tekstury: `set_window_texture`, `set_scope_texture`, overlay lunety.
- `NightManager` łączy te sygnały z logiką nocy i `MaintenanceManager`.

### 5.4. Minigi / overlay

Instancjonowane w `NightManager`: `RadioMinigame`, `FuseMinigame`, `Logbook`, `Briefing` — jako dzieci `Overlay`; blokada inputu gracza przez `set_input_enabled`.

### 5a. Interakcja: promień z kamery → świat

```mermaid
flowchart LR
  IN[Wejście WASD / mysz]
  PC[PlayerController]
  RC[RayCast3D z kamery]
  OBJ{Collider ma use(player)?}
  IN --> PC
  PC --> RC
  RC --> OBJ
  OBJ -->|tak| U[use np. Interactable\nScopeStation FuseBox]
  OBJ -->|nie| NOP[brak akcji]
```

### 5b. Tutorial nocy 1 — kolejność kroków

```mermaid
stateDiagram-v2
  direction TB
  [*] --> move: start
  move --> scope: notify_move
  scope --> report: notify_scope
  report --> logbook: notify_report OK
  logbook --> refuel: notify_logbook
  refuel --> radio: notify_refuel
  radio --> fuses: notify_radio_tuned
  fuses --> [*]: notify_fuses_reset\n tutorial_completed
```

---

## 6. Dane statyczne (zasoby / klasy pomocnicze)

| Klasa | Plik | Zawartość |
|--------|------|-----------|
| `NightProfiles` | `scripts/data/night_profiles.gd` | Czas nocy, pogoda, briefing, mgła, mnożniki, interwały radia/bezpieczników, błyskawice |
| `DifficultyProfiles` | `scripts/data/difficulty_profiles.gd` | `standard` / `intense` — threat, interwały anomalii, drenaż paliwa, look-away |
| `AnomaliesData` | `scripts/data/anomalies_data.gd` | Katalog anomalii (sektor, nagrody, kary, noce) |

### 6a. Jak dane trafiają do nocy (`NightManager.setup`)

```mermaid
flowchart LR
  NP["NightProfiles.get_profile(noc)"]
  DP["DifficultyProfiles.get_profile(id)"]
  AD["AnomaliesData\n(for_night + shuffle)"]
  NP --> NM["NightManager\nsetup + środowisko"]
  DP --> NM
  AD --> AM["AnomalyManager.setup"]
  NM --> AM
  NP -.->|mnożniki m.in. anomaly_mult| DP
```

*Profil nocy jest scalany z profilem trudności w `_apply_night_profile_to_difficulty()` zanim trafi do `AnomalyManager` i zdarzeń losowych.*

---

## 7. Meta: zapis i ustawienia

| Klasa | Odpowiedzialność |
|--------|------------------|
| `SaveManager` | `user://save_game_slot_{1..3}.json`, `default_save`, merge przy `load_save` |
| `SettingsManager` | Profil trudności, slot, ustawienia (głośność, mysz, język) |
| `GameManager._persist_state` | Zapisuje `currentNight`, profil, pieniądze, upgrade’y, `settings` |

### 7a. Przepływ zapisu (slot + JSON)

```mermaid
flowchart TB
  subgraph boot [Start gry]
    GM[GameManager._ready]
    GM --> LS[_load_save]
    LS --> SM[SaveManager.load_save]
    SM --> FILE["user://save_game_slot_N.json"]
  end
  subgraph play [Po nocy / sklepie / ustawieniach]
    PE[_persist_state / apply]
    PE --> SV[SaveManager.save dict]
    SV --> FILE
  end
  subgraph dict [Kluczowe pola w zapisie]
    D1[currentNight]
    D2[difficultyProfile]
    D3[money + purchasedUpgrades]
    D4[settings]
  end
  SV -.-> dict
```

---

## 8. Mapa plików skryptów (`scripts/`)

```
managers/     game_manager, night_manager, anomaly_manager, threat_manager,
              maintenance_manager, economy_manager, save_manager, settings_manager, tutorial_manager
player/       player_controller
world/        interactable, scope_station, fuse_box, generator, radio, radio_console,
              fuse_panel, radio_panel, device_light, fuse_toggle, sea,
              generator_interactable, radio_interactable
ui/           hud, main_menu, night_intro, night_end, shop, settings_menu, game_over,
              briefing, logbook, fuse_minigame, radio_minigame, tutorial_panel
data/         night_profiles, difficulty_profiles, anomalies_data
audio/        audio_manager
camera/       window_camera, scope_camera
```

---

## 9. Wejście (akcje)

`GameManager._ensure_input_actions()` rejestruje m.in.: `move_*`, `jump`, `scope` (klawisz + PPM), `interact` (F/E), `report` (R), `pause`, `tune_plus` / `tune_minus` (X/Z).

---

## 10. Krótka lista globalnych `class_name`

`GameManager`, `SaveManager`, `SettingsManager`, `EconomyManager`, `NightManager`, `ThreatManager`, `AnomalyManager`, `MaintenanceManager`, `TutorialManager`, `AudioManager`, `PlayerController`, `HUD`, `TutorialPanel`, `MainMenu`, `NightIntro`, `NightEnd`, `Shop`, `SettingsMenu`, `GameOver`, `Briefing`, `Logbook`, `FuseMinigame`, `RadioMinigame`, `Interactable`, `ScopeStation`, `FuseBox`, `Generator`, `Radio`, `RadioConsole`, `RadioPanel`, `FusePanel`, `DeviceLight`, `NightProfiles`, `DifficultyProfiles`, `AnomaliesData`.

---

*Dokument odzwierciedla strukturę repozytorium w momencie jego utworzenia; przy refaktorach warto zaktualizować sekcje 2–3 i diagramy.*
