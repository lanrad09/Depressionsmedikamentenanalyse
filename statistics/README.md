# Depressive Symptomatik in den USA: Gruppenunterschiede bezüglich PHQ-9-Score (NHANES 2005–2018)


Dieses Teilprojekt untersucht mit statistischen Hypothesentests, ob sich die depressive Symptomatik zwischen Bevölkerungsgruppen in den USA unterscheidet. Grundlage ist der **National Health and Nutrition Examination Survey (NHANES)**, eine repräsentative Gesundheitsstudie der US-Gesundheitsstatistikbehörde NCHS.

**Schwerpunkte:**
- **Hypothesentests auf Gruppenunterschiede:** Vergleiche von zwei und mehreren Gruppen sowie Tests für kategoriale Daten
- **Survey-Design:** Gewichte machen die Ergebnisse auf die US-Bevölkerung übertragbar (nicht nur auf die Stichprobe), Strata und PSUs sorgen für korrekte Standardfehler und p-Werte

---

## Fragestellung

Unterscheidet sich die Schwere depressiver Symptome (PHQ-9-Score) zwischen Gruppen nach Geschlecht, Gesundheitszustand, Lebensstil und sozialer Lage?

### Zielvariable: PHQ-9

Der **Patient Health Questionnaire (PHQ-9)** ist ein etablierter Screening-Fragebogen für Depression. Neun Fragen erfassen, wie oft in den letzten zwei Wochen typische Symptome aufgetreten sind (0 = überhaupt nicht bis 3 = beinahe jeden Tag).

- **Score** (0–27): Hauptvariable für alle Hypothesen
- **Depression ja/nein** (Score ≥ 10): etablierter Grenzwert für eine mindestens mittelgradige Symptomatik

---

## Vorab festgelegte Hypothesen

Alle Hypothesen wurden vor der Analyse festgelegt. Die Erwartung dient nur der Einordnung.

| # | Gruppierung | Kategorien | Testtyp | Erwartung                                                |
|---|---|---|---|----------------------------------------------------------|
| H1 | Geschlecht | männlich / weiblich | 2 Gruppen | Frauen höher                                             |
| H2 | Bluthochdruck | ja / nein | 2 Gruppen | leicht höher                                             |
| H3 | Adipositas | BMI ≥ 30 / < 30 | 2 Gruppen | leicht höher                                             |
| H4 | Raucherstatus | nie / ehemalig / aktuell | mehrere Gruppen | aktuell Rauchende am höchsten                            |
| H5 | Einkommen | < 1 / 1–2 / 2–4 / ≥ 4 (Vielfaches der Armutsgrenze) | mehrere Gruppen | unterhalb der Armutsgrenze am höchsten, sinkt mit steigendem Einkommen |
| H6 | Alter | 18–39 / 40–59 / 60+ | mehrere Gruppen | nichtlinear                                              |
| H7 | Beschäftigung | erwerbstätig / arbeitssuchend / nicht erwerbstätig | mehrere Gruppen | arbeitssuchend höher                                     |
| H8 | Depression (PHQ ≥ 10) × Beschäftigung | Prävalenzen | kategorial | arbeitssuchend höher                                                   |

H7 und H8 testen bewusst dieselbe Gruppierung, einmal über den Score und einmal über den klinischen Grenzwert. So wird sichtbar, ob sich die Aussage je nach Operationalisierung ändert.


### Entscheidungsregeln

- **Population:** Erwachsene ab 18 Jahren, Erhebungszyklen 2005–2006 bis 2017–2018 (nur in diesen Zyklen wurde der PHQ-9 erhoben)
- **Fehlende Werte:** Die Antworten „verweigert“ und „weiß nicht“ gelten als fehlend. Der PHQ-Score wird nur gebildet, wenn alle neun Fragen beantwortet sind. Fehlende Werte in einer Gruppierungsvariable schließen eine Person nur aus dem jeweiligen Test aus.
- **Signifikanzniveau:** α = 0,05
- **Testverfahren:** Welch-Test und Games-Howell statt klassischem t-Test und Tukey, weil die Gruppen sehr unterschiedlich groß sind (siehe EDA)

---

## Daten

**Quelle:** [NHANES](https://www.cdc.gov/nchs/nhanes/), National Center for Health Statistics (CDC). Verwendet wird eine reduzierte, zyklusübergreifend zusammengeführte Fassung der öffentlichen NHANES-Dateien mit deutschen Spaltennamen.

---

## Projektstruktur

```
Depressionsmedikamentenanalyse/
├── data/raw/                           # gemeinsame Rohdaten aller Teilprojekte
└── statistics/
    ├── README.md
    ├── requirements.txt
    ├── data/processed/                 # wird von Notebook 01 erzeugt (nicht im Git Repo)
    ├── notebooks/
    │   ├── 01_datenaufbereitung.ipynb
    │   └── 02_eda.ipynb
    └── figures/                        # Grafiken der Notebooks
```

| Notebook             | Inhalt                                                                 |
|----------------------|------------------------------------------------------------------------|
| 01_datenaufbereitung | Zusammenführen, Bereinigen, PHQ-Score, Gruppierungsvariablen, Gewichte |
| 02_eda               | Datenqualität, Gruppengrößen, Verteilung des PHQ-Scores, Stichprobe vs. Bevölkerung |
| ...                  | ...                                                                    |

---

## Befunde der explorativen Analyse

Die EDA prüft, ob die vorab festgelegten Tests wie geplant durchführbar sind.

**Der PHQ-9-Score ist stark rechtsschief.** Ein Drittel der Befragten hat den Score 0, der Median liegt bei 2. Deshalb werden parametrische und nichtparametrische Tests nebeneinander gerechnet.

![Verteilung des PHQ-9-Scores](figures/02_phq9_verteilung.png)

**Die Gewichtung verändert das Bild deutlich.** In der Stichprobe liegen 22 % unter der Armutsgrenze, in der US-Bevölkerung 14 %. Ältere und Nicht-Erwerbstätige sind ebenfalls überrepräsentiert. Ungewichtet würde man den Anteil mit Depression überschätzen: 8,7 % statt 7,7 %.

![Anteile in Stichprobe und US-Bevölkerung](figures/02_gewichtung_anteile.png)

**Weitere Prüfpunkte:**
- Alle Gruppen sind groß genug. Die kleinste Gruppe (arbeitssuchend) umfasst 1.339 Personen. Die Gruppen sind aber sehr ungleich groß.
- Fehlende Werte sind gering, außer beim Einkommen (8,5 %).

---

## Ergebnisse


---

## Limitationen

- **Einkommen:** Bei 8,5 % der Befragten fehlt die Angabe. Wer sein Einkommen nicht angibt, unterscheidet sich möglicherweise von den übrigen Befragten.

---
