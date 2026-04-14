# Lighthouse Keeper – Game Design & Technical Specification

**Version:** 1.0  
**Date:** 2025-12-09  
**Author:** N00mad
**File:** `lighthouse_keeper_design_v1.md`  


---

# CZĘŚĆ I – GAME DESIGN DOCUMENT (GDD)

## 1. Wizja Gry

### 1.1 High Concept

**Lighthouse Keeper** to pierwszoosobowy, nocny symulator pracy latarnika połączony z grą obserwacyjną “znajdź anomalię”.  
Akcja toczy się w 1994 roku, na odizolowanej latarni morskiej położonej na surowym wybrzeżu.  

Podczas każdej nocy gracz:

- obserwuje morze przez lunetę, szukając **niepokojących, surrealistycznych anomalii**,  
- zgłasza zauważone zjawiska przez **analogowe radio** używając odpowiednich kodów,  
- dba o działanie **generatora, elektryki i radia**, aby światło latarni nigdy nie zgasło.

Klimat gry to **melancholijny, mroczny spokój z narastającym niepokojem**, bez brutalnego gore i przesadnie agresywnych jumpscare’ów. Napięcie budują subtelne zjawiska, dźwięk kroków na schodach i poczucie samotności.

### 1.2 Core Fantasy

- Być **strażnikiem światła** – ostatnią linią obrony między statkami a niebezpiecznym wybrzeżem.  
- Dostrzegać **niezwykłe zakłócenia** w pozornie zwykłym pejzażu morza – fale zachowujące się nienaturalnie, sylwetki na klifach, niemożliwe odbicia.  
- Czuć, że **ktoś lub coś** stopniowo zbliża się po schodach, podczas gdy ty musisz wpatrywać się w horyzont.

### 1.3 Design Pillars

1. **Dark Cozy, nie Torture Horror**  
   - Nastrój: melancholia, tajemnica, surrealizm.  
   - Minimum krwi / brak obrzydliwego gore.  
   - Napięcie wynika z atmosfery, dźwięku i powolnego narastania zagrożenia.

2. **Observation-Sim + Light Management**  
   - Rdzeń: obserwacja i raportowanie anomalii.  
   - Warstwa zarządzania: paliwo, generator, elektryka, radio.

3. **Diegetic UI (Analogowy Interfejs)**  
   - Brak klasycznego HUD. Wszystkie informacje (paliwo, czas, Threat feedback) odczytywane są z elementów świata: zegary, wskaźniki, lampki, papierowe notatki.

4. **Opcjonalna Trudność dla Fanów Horroru**  
   - W ustawieniach dostępne profile trudności, w tym ostrzejszy profil dla osób szukających mocniejszego horrorowego doświadczenia.

### 1.4 Target Audience & Platforms

**Grupa docelowa:**

- Gracze lubiący gry z klimatem i narracją, np. *Dredge*, *Return of the Obra Dinn*, seria *Observation Duty*.  
- Osoby, które chcą **czuć niepokój i napięcie**, ale nie przepadają za ekstremalnymi jumpscare’ami.  
- Dodatkowo: fani horroru, którzy mogą wybrać wyższy poziom trudności.

**Platformy:**  
- Priorytet: PC (Steam, GOG).  
- W dalszej perspektywie: porty na konsole (Switch, PlayStation, Xbox).

---

## 2. Struktura Gry

### 2.1 Kampania – 5 Nocy

Gra składa się z **5 zaprojektowanych nocy**, z rosnącą złożonością mechanik i anomalii:

1. **Noc 1 – “Pierwsza Zmiana”**  
   - Spokojna pogoda, podstawowe anomalie na morzu.  
   - Wprowadzenie do lunety, logbooka i radia.  
   - Brak awarii generatora i elektryki.

2. **Noc 2 – “Mgła i Paliwo”**  
   - Pojawia się gęsta mgła, utrudniająca obserwację.  
   - Aktywny generator, zużycie paliwa z łagodnym tempem.  
   - Gracz uczy się dolewania paliwa.

3. **Noc 3 – “Elektryka i Cienie”**  
   - Dochodzi skrzynka bezpieczników i prosta łamigłówka z przełącznikami.  
   - Pojawiają się pierwsze wyraźniejsze sylwetki i cienie na brzegu.

4. **Noc 4 – “Sztorm”**  
   - Wiatr, ulewny deszcz, błyskawice okresowo rozświetlają horyzont.  
   - Radio częściej gubi sygnał, generator jest bardziej obciążony.  
   - Rośnie tempo anomalii i liczba zadań jednocześnie.

5. **Noc 5 – “Cisza po Burzy” (Finał)**  
   - Wszystkie systemy funkcjonują równocześnie pod presją.  
   - Rozwiązania fabularne (kilka wariantów zakończenia).

Między nocami gracz przechodzi do **ekranu sklepu** (meta-progresja).

### 2.2 Tryby Trudności

Gra posiada **profile trudności**, wybierane w ustawieniach:

- **Standard** – domyślny profil dark cozy:
  - łagodniejsze przyrosty zagrożenia,
  - większe okno na reakcję,
  - rzadsza “śmierć” i mniejsza liczba agresywnych momentów.

- **Intensywny** – profil dla fanów mocniejszego horroru:
  - szybsze tempo przyrostu Threat,
  - mniejsze marginesy błędu,
  - częstsze sytuacje kryzysowe i potencjalnie silniejsze efekty audiowizualne.

Profil trudności nie zmienia fabuły ani struktury nocy, a jedynie parametry systemów (opisane w TDD).

---

## 3. Gameplay Loop

### 3.1 Micro Loop (sekunda po sekundzie)

1. **Obserwacja** – gracz patrzy przez lunetę, przeszukuje sektory horyzontu.  
2. **Rozpoznanie** – coś wydaje się nie na miejscu: kształt, światło, sylwetka.  
3. **Sprawdzenie** – gracz wraca wzrokiem do papierowego logbooka i notatek z przykładami anomalii i ich kodami.  
4. **Raport** – podejść do radia, ustawić kod i sektor, wysłać zgłoszenie.  
   - Sukces: anomalia uznana, znika / kończy sekwencję, gracz dostaje wynagrodzenie.  
   - Pomyłka: niewłaściwy kod lub brak anomalii w tym sektorze – kara finansowa, przyrost zagrożenia.  
5. **Konserwacja** – awarie i zużycie sprzętu zmuszają do odrywania się od lunety:
   - generator traci paliwo,  
   - bezpieczniki wyskakują,  
   - radio traci sygnał.

### 3.2 Macro Loop (noc, sklep, kolejna noc)

1. Start nocy – krótkie wprowadzenie (faks z instrukcjami, opis pogody).  
2. Rozgrywka – pełna noc (ok. 6–8 minut), z anomaliami i konserwacją.  
3. Podsumowanie nocy – ekran wyników (przychody, koszty, ilość błędów, czas bez światła).  
4. Sklep – gracz wydaje zarobioną walutę na ulepszenia.  
5. Przejście do kolejnej nocy.

---

## 4. Systemy Gry

### 4.1 System Zagrożenia (Threat)

Zamiast klasycznego paska HP gra wykorzystuje **Poziom Zagrożenia (Threat Level)** w skali 0–10.  
Przy najwyższym poziomie dochodzi do załamania sytuacji (np. bohater traci przytomność, latarnia gaśnie, noc uznana za przegraną).

#### 4.1.1 Skala Threat

- **0–3:** ledwo słyszalne odgłosy – skrzypienie drewna, delikatne kroki w oddali.  
- **4–7:** wyraźniejsze kroki na schodach, sporadyczne mocne uderzenia, lekkie migotanie światła.  
- **8–9:** odgłosy tuż przy drzwiach, ciężki oddech, wyraźniejsze zakłócenia w otoczeniu.  
- **10:** kulminacja – przegrana nocy, krótkie zdarzenie audiowizualne (bez drastycznego gore).

#### 4.1.2 Zmiana Threat

Przykładowe modyfikatory (dla profilu Standard):

- Poprawny raport anomalii: **Threat –1** (min. 0).  
- Błędny raport: **Threat +1**.  
- Brak zasilania (latarnia bez światła): **Threat +1** co kilka sekund.  
- Długie, nieuzasadnione odchodzenie od lunety: okresowe **+0.5**.

Parametry te są różne dla profili trudności i mogą być per-noc lekko modyfikowane.

---

### 4.2 System Anomalii

Anomalie to **surrealistyczne zjawiska wizualne** na morzu lub we wnętrzu latarni. Każda anomalia:

- ma przypisany **sektor** widoczności,  
- posiada **opis** i przykładową ilustrację w logbooku,  
- generuje określoną nagrodę i potencjalną karę za błąd.

Typy anomalii:

1. **Pasywne (Raport-only)** – gracz tylko obserwuje i zgłasza.  
2. **Aktywne (Reakcja)** – czasem wymagają np. oświetlenia reflektorem lub obserwacji w danym momencie (błyskawica).  
3. **Wewnętrzne (Internal)** – subtelne zmiany w pokoju (położenie krzesła, wygląd portretu).

System talii (Deck) dba o to, by anomalie nie powtarzały się zbyt często i by pacing był kontrolowany.

---

### 4.3 System Konserwacji (Maintenance)

#### 4.3.1 Generator i Paliwo

- Generator zasila latarnię, radio, lunetę (oświetlenie i mechanizm).  
- Paliwo powoli się zużywa – prędkość zależy od nocy i ulepszeń.  
- Gracz musi dolewać paliwa z kanistrów: przytrzymanie przycisku interakcji przy wlewie.

Skutki wyczerpania paliwa:
- brak światła latarni, brak działania części urządzeń,  
- szybki przyrost Threat, utrudniona obserwacja anomalii (ciemność).

#### 4.3.2 Bezpieczniki

- Skrzynka bezpieczników odpowiada za podział zasilania.  
- Przy przeciążeniach (np. sztorm, awaria) niektóre przełączniki “wyskakują”.  
- Aby przywrócić prąd, gracz musi ustawić przełączniki zgodnie ze schematem (podpowiedź na karteczce, logbooku lub na panelu).

#### 4.3.3 Radio

- Radio służy do zgłaszania anomalii.  
- Czasem gubi sygnał – pojawia się szum.  
- Gracz kręci gałką do strojenia częstotliwości, aż dioda sygnału i dźwięk wskażą poprawny punkt.

---

### 4.4 System Ekonomii & Sklep

Za każdą **poprawnie zgłoszoną anomalię** gracz otrzymuje wynagrodzenie.  
Za każdą pomyłkę / zaniedbanie (np. długie przerwy w działaniu światła) naliczane są kary.

Przykładowe ulepszenia w sklepie:

- **Większy bak paliwa** – wolniejsze wyczerpywanie paliwa.  
- **Szybsze radio** – krótszy czas jednego zgłoszenia.  
- **Lepsza optyka** – lekkie zwiększenie czytelności anomalii (kontrast, jasność).  
- **Zapasy bezpieczników** – jednorazowy automatyczny “reset” skrzynki w danej nocy.  
- **Elementy komfortu** – np. termofor, wygodniejsze krzesło, ciepła lampa; wpływają na minimalne złagodzenie kar za stres (wolniejszy przyrost Threat w niektórych sytuacjach).

Ulepszenia są trwałe pomiędzy nocami i wpływają na sposób gry.

---

### 4.5 Narracja

Narracja jest minimalistyczna, ale obecna:

- faksy z centrali (zadania, raporty pogodowe, uwagi przełożonych),  
- dziennik poprzedniego latarnika (coraz bardziej niespójne notatki),  
- notatki i karteczki w pokoju (schematy, ostrzeżenia),  
- okazjonalne komentarze bohatera (krótkie, nieprzegadane).

Zakończenie oferuje kilka wariantów, zależnych od:
- skuteczności w pracy (procent poprawnych raportów),  
- stopnia zaniedbań (ile nocy zakończono blisko maksymalnego Threat),  
- ewentualnych fabularnych wyborów w finale.

---

## 5. Sterowanie

Platforma: PC (mysz + klawiatura).

| Akcja                 | Mapa klawiszy          | Kontekst                           |
|-----------------------|------------------------|------------------------------------|
| Rozglądanie się       | Ruch myszy             | Zawsze                             |
| Ruch postaci (opcjonalny, drobny) | WASD / Strzałki | Przemieszczanie w pokoju           |
| Wejście w lunetę      | E (przykład)           | Podejście do lunety                |
| Wyjście z lunety      | PPM lub E              | Wyjście z trybu podglądu           |
| Zoom                  | Scroll myszy           | Tylko w trybie lunety              |
| Interakcja            | LPM (klik)             | Przycisk, przełącznik, radio       |
| Akcja ciągła          | LPM (przytrzymanie)    | Dolewanie paliwa, strojenie radia  |
| Pauza                 | ESC                    | Menu pauzy                         |

W opcjach: możliwość remapowania klawiszy (przynajmniej dla najważniejszych akcji).

---

## 6. Accessibility & Komfort

- Regulacja:
  - jasności, kontrastu, intensywności vignette,  
  - siły drżenia kamery (możliwość wyłączenia),  
  - głośności Threat Audio niezależnie od reszty dźwięków.  
- Tryb “Spokojniejsze Dźwięki” – ogranicza nagłe głośne stingi, zachowując ogólny klimat.  
- Prosty tryb kolorów o wysokim kontraście dla tekstu w menu.

---

# CZĘŚĆ II – TECHNICAL DESIGN DOCUMENT (TDD)

## 7. Architektura Wysokiego Poziomu

Gra opiera się na **maszynie stanów** zarządzanej przez `GameManager` oraz na **systemie danych** opisującym anomalie, profile trudności i postęp gracza.

### 7.1 Stany Gry

- `Boot` – uruchomienie, ładowanie ustawień, przejście do głównego menu.  
- `MainMenu` – menu główne (start, kontynuacja, ustawienia, wyjście).  
- `NightIntro` – wprowadzenie do bieżącej nocy (opis warunków, faks).  
- `NightPlay` – główna pętla rozgrywki.  
- `NightEnd` – ekran podsumowania.  
- `Shop` – zakupy między nocami.  
- `GameOver` – koniec gry po przegranej (lub zakończeniu kampanii).

### 7.2 Kluczowe Systemy Kodowe

- `GameManager` – zarządzanie stanami gry, przejścia między scenami.  
- `NightManager` – logika pojedynczej nocy (czas trwania, trigger anomalii, parametry).  
- `AnomalyManager` – zarządzanie talią anomalii, instancjami anomalii w świecie.  
- `ThreatManager` – przechowywanie i modyfikacja Threat, powiązanie z warstwami audio i efektami.  
- `MaintenanceManager` – logika generatora, paliwa, bezpieczników i radia.  
- `EconomyManager` – naliczanie przychodów i kar, integracja ze sklepem.  
- `SaveManager` – zapis/odczyt stanu gry (JSON).  
- `SettingsManager` – ustawienia audio, grafiki, sterowania i profili trudności.

---

## 8. Profile Trudności

Przykładowa struktura:

```csharp
[Serializable]
public class DifficultyProfile {
    public string id; // "standard", "intense"

    public float threatGainPerError;
    public float threatGainNoPowerPerSecond;
    public float threatDecayOnSuccess;

    public float lookAwayGraceSeconds;
    public float lookAwayThreatTick; // Threat na jednostkę czasu po gracel

    public float minAnomalyInterval;
    public float maxAnomalyInterval;

    public float fuelDrainMultiplier;
}
```

**Standard (domyślny):**  
- bardziej wybaczający parametry, dłuższe interwały między anomaliami.

**Intense:**  
- szybszy przyrost Threat, częstsze anomalie, krótsze czasy na reakcję.

---

## 9. Struktura Danych – Anomalie

```csharp
public enum AnomalyType {
    Passive,
    Active,
    Internal
}

[Serializable]
public class AnomalyData {
    public string id;
    public string displayName;
    public AnomalyType type;

    public int nightMin;   // od której nocy dostępna
    public int nightMax;   // do której nocy dostępna

    public bool oneTimePerNight;

    public string sectorId; // np. "S1", "S2"
    public float baseThreatChangeOnFail;
    public float maxVisibleDuration;

    public string logbookLocalizationKey; // klucz tekstowy
}
```

### 9.1 System Talii (AnomalyDeck)

Mechanizm:

1. Przy starcie nocy `NightManager` pobiera listę anomalii:
   - `nightMin <= currentNight <= nightMax`.  
2. Lista jest tasowana (np. Fisher-Yates).  
3. `AnomalyManager` odpala anomalię po upływie losowego czasu z przedziału `[minAnomalyInterval, maxAnomalyInterval]`.  
4. Po użyciu anomalii:
   - jeśli `oneTimePerNight == true` → nie wraca do talii,  
   - jeśli `false` → może trafić do puli, kiedy talia się wyczerpie.  
5. Gdy talia jest pusta, a noc trwa dalej – tworzona jest nowa talia z zużytych anomalii z zachowaniem zasad `oneTimePerNight`.

---

## 10. System Threat – Technicznie

Przykładowa klasa:

```csharp
public class ThreatManager : MonoBehaviour {
    public float CurrentThreat { get; private set; }
    public float MaxThreat = 10f;

    public event Action<float> OnThreatChanged;
    public event Action OnThreatMaxed;

    public void AddThreat(float amount) {
        CurrentThreat = Mathf.Clamp(CurrentThreat + amount, 0f, MaxThreat);
        OnThreatChanged?.Invoke(CurrentThreat);
        if (CurrentThreat >= MaxThreat) {
            OnThreatMaxed?.Invoke();
        }
    }

    public void ReduceThreat(float amount) {
        CurrentThreat = Mathf.Clamp(CurrentThreat - amount, 0f, MaxThreat);
        OnThreatChanged?.Invoke(CurrentThreat);
    }
}
```

- `NightManager` wywołuje `AddThreat` przy błędach raportu, braku zasilania itp.  
- `AnomalyManager` może wywołać `ReduceThreat` po poprawnych raportach, jeśli taka nagroda jest przewidziana.  
- Subskrybenci (np. `AudioThreatLayer`) reagują na `OnThreatChanged` i zmieniają warstwę audio.

---

## 11. System Zapisu (Save System)

Format JSON (przykład):

```json
{
  "saveSlot": 1,
  "currentNight": 3,
  "money": 190,
  "difficultyProfile": "standard",
  "purchasedUpgrades": {
    "fuelTankLevel": 1,
    "radioSpeedLevel": 2,
    "backupFuses": 1,
    "comfortLevel": 1
  },
  "settings": {
    "volumeMaster": 0.8,
    "volumeThreat": 0.7,
    "mouseSensitivity": 1.1,
    "language": "PL"
  }
}
```

Zapis następuje po zakończeniu nocy i sklepu, nigdy w trakcie nocy (by zachować napięcie).


---

## 12. Content Bible – Przykładowe Anomalie (Dark Cozy)

### 12.1 Anomalie Pasywne

1. **Znikająca Skała** – duży głaz w jednym sektorze znika lub pojawia się w nowym miejscu.  
2. **Nienaturalny Horyzont** – linia horyzontu jest nienaturalnie załamana.  
3. **Odwrócone Fale** – fale poruszają się w przeciwnym kierunku do reszty.  
4. **Podwójna Latarnia** – na morzu pojawia się druga latarnia z podobnym światłem.  
5. **Powiększony Księżyc** – księżyc wygląda nienaturalnie duży, jest zbyt nisko.  
6. **Odbicie bez Źródła** – w wodzie widać odbicie obiektu niewidocznego nad powierzchnią.  
7. **Cichy Statek** – nieruchomy, ciemny statek w miejscu, gdzie nie powinno być głębokiej wody.

### 12.2 Anomalie Aktywne

8. **Światło Pod Wodą** – pojawia się pulsująca poświata pod powierzchnią.  
9. **Sylwetka na Klifie** – postać w oddali, czasami “przeskakująca” bliżej.  
10. **Fala, która się cofa** – pojedyncza fala cofa się w stronę morza.  
11. **Smuga Światła** – świetlista smuga wznosi się pionowo w górę w jednym sektorze.

### 12.3 Anomalie Wewnętrzne

12. **Przesunięte Krzesło** – krzesło zmienia położenie w pokoju.  
13. **Portret z innym spojrzeniem** – oczy na obrazie patrzą w inną stronę lub wyglądają na bardziej zmęczone.  
14. **Para na Szybie** – na zaparowanej szybie pojawia się kształt przypominający oko.  
15. **Szkło Lunety** – chwilowe pęknięcie / zniekształcenie obrazu (overlay).

---

## 13. Assety & Audio

### 13.1 Modele 3D

- Wnętrze latarni (pokój, schody, drzwi, okno).  
- Luneta, radio, generator, skrzynka bezpieczników, biurko, krzesło, lampy, drobne rekwizyty.  
- Otoczenie zewnętrzne: skały, morze, klify, księżyc, chmury.

### 13.2 Audio

- Ambience:  
  - morze, wiatr, deszcz, burza, odgłosy drewna i metalu.  
- Threat layer:  
  - kroki na schodach (różna głośność / dystans), westchnienia, stłumione dźwięki za drzwiami.  
- Interakcje:  
  - kliki przełączników, szum radia, dźwięki generatora.  
- Muzyka:  
  - krótkie, ambientowe loopy (opcjonalne, z możliwością wyłączenia).

---

## 14. Harmonogram (High-Level Roadmap)

1. **Faza 1 – Prototyp (2–3 tygodnie)**  
   - Greybox lokacji, podstawowa kamera i luneta.  
   - Prosty `NightManager`, kilka anomalii pasywnych.  
   - Podstawowa obsługa Threat.

2. **Faza 2 – Core Systems (3–4 tygodnie)**  
   - Implementacja generatora, paliwa, bezpieczników, radia.  
   - Profil Standard i Intense (podstawowe parametry).  
   - Menu, pauza, prosta scena sklepu.

3. **Faza 3 – Content & Polish (4–6 tygodni)**  
   - Komplet anomalii MVP, dźwięki, modele finalne.  
   - Balans 5 nocy.  
   - Implementacja narracji (faksy, dziennik).

4. **Faza 4 – QA, UX & Launch Prep (4 tygodnie)**  
   - Testy stabilności, performance.  
   - Testy komfortu i dostępności.  
   - Przygotowanie buildów demo / materiałów marketingowych.

---

**KONIEC DOKUMENTACJI – LIGHTHOUSE KEEPER (v1.0)**
