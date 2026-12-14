# NHANES Depressionsanalyse & Einflussfaktoren (2005–2018)

## 1. Projektziel
In diesem Projekt untersuchen wir die Daten der **NHANES-Studie** aus sieben Erhebungszyklen (**2005–2006 bis 2017–2018**). Ziel ist ein übersichtliches Power-BI-Dashboard, das folgende Fragen beantwortet:
* Wie hoch ist die **Depressionsprävalenz** (PHQ-9-Score >= 10) in der Bevölkerung?
* Wie hängen **Alter, Geschlecht und Schlafprobleme** mit depressiven Symptomen zusammen?
* Wie entwickeln sich Depressionen und die **Einnahme von Antidepressiva** über die Jahre?
* Welche Medikamente werden am häufigsten eingesetzt und wie groß ist die **Versorgungslücke**?

**Wichtige Projektregel:** Alle Auswertungen, Kategorien und Kennzahlen basieren **ausschließlich auf den vorhandenen Datentabellen**.

---

## 2. Datenaufbereitung & Sternschema (Star Schema)

### Prüfung von Fehlwerten und Zahlenformaten
* **Deutsches Zahlenformat:** Dezimalzahlen mit Komma (z. B. `GEWICHT_ANALYSE`) wurden beim Import mit deutschem Gebietsschema (`de-DE`) korrekt als Dezimalzahlen geladen.
* **Strukturelle Fehlwerte:** Fehlende Werte entstehen in NHANES durch feste Studienregeln (z. B. PHQ-9-Befragung erst ab **18 Jahren**, Bildung/Erwerbsstatus ab **16 bzw. 20 Jahren**).
* **Zyklen-Unterschiede:** Der Einnahmegrund für Antidepressiva (`GRUND_DEPRESSION`) wurde erst ab **Zyklus 8 (2013–2018)** erhoben. In den **Zyklen 4–7 (2005–2012)** ist dieses Feld leer (`2.743` Einträge).

### Aufbau des Sternschemas (6 Tabellen)
Um doppelte `1:1`-Beziehungen und Redundanzen zu vermeiden, wurden die Tabellen zu einem klaren Sternschema zusammengeführt:

1. **Dimensionstabellen (`1`-Seite):**
   * `DIM_PERSON` (`70.190` Personen): Zusammengeführt aus `DIM_PERSON`, `DIM_HEALTH_PROFILE` und `DIM_SOCIAL_STATUS`. Doppelte Spalten (`DEPRESSIVE_SYMPTOME`, `WHO_EMPFEHLUNG_ERFUELLT`) sowie nicht benötigte Begleiterkrankungen wurden entfernt.
   * `DIM_CYCLE` (`7` Zyklen): Zeitraum von `2005-2006` bis `2017-2018` inklusive Sortierspalte (`ERHEBUNGSZYKLUS`).
   * `DIM_DRUG`: Wirkstoffliste (`ARZNEIMITTEL_ID`, `ARZNEIMITTEL_NAME`).

2. **Faktentabellen (`*`-Seite):**
   * `FCT_MEASUREMENTS` (`70.190` Zeilen): Basisdaten aller Studienteilnehmer.
   * `FCT_DEPRESSION_SCREENING` (`36.459` Zeilen, davon `36.259` mit gültigem PHQ-9-Score): Ergebnisse des PHQ-9-Fragebogens.
   * `FCT_ANTIDEPRESSANT_USE` (`5.184` Zeilen): Dokumentierte Antidepressiva-Einnahmen.

---

## 3. Wichtige Berechnungen & DAX-Measures

### Warum gewichtete Kennzahlen?
In NHANES werden bestimmte Bevölkerungsgruppen überproportional befragt. Damit die Ergebnisse repräsentativ für die Gesamtbevölkerung sind, nutzen wir die Stichprobengewichte (`DIM_PERSON[GEWICHT_ANALYSE]`).

### Verwendete DAX-Formeln

* **Anzahl der gültigen PHQ-9-Befragten:**
  ```dax
  PHQ9 Befragte (n) =
  CALCULATE (
      DISTINCTCOUNT ( FCT_DEPRESSION_SCREENING[PERSONEN_ID] ),
      NOT ISBLANK ( FCT_DEPRESSION_SCREENING[PHQ_SCORE] )
  )

  Gewichtete Basisbevölkerung (PHQ-9):
    Bevölkerung_PHQ-9-Score =
    SUMX (
        FILTER (
            FCT_DEPRESSION_SCREENING,
            NOT ISBLANK ( FCT_DEPRESSION_SCREENING[PHQ_SCORE] )
        ),
        RELATED ( DIM_PERSON[GEWICHT_ANALYSE] )
    )

Gewichteter durchschnittlicher PHQ-9-Score:
AVG_PHQ-9-Score =
VAR GewichteteSumme =
    SUMX (
        FILTER (
            FCT_DEPRESSION_SCREENING,
            NOT ISBLANK ( FCT_DEPRESSION_SCREENING[PHQ_SCORE] )
        ),
        FCT_DEPRESSION_SCREENING[PHQ_SCORE] * RELATED ( DIM_PERSON[GEWICHT_ANALYSE] )
    )
RETURN
    DIVIDE ( GewichteteSumme, [Bevölkerung_PHQ-9-Score] )

Gewichtete Depressionsprävalenz (PHQ-9 => 10):
Depressionsprävalenz % (Gewichtet) =
VAR GewichteteDepressive =
    SUMX (
        FILTER (
            FCT_DEPRESSION_SCREENING,
            FCT_DEPRESSION_SCREENING[DEPRESSIVE_SYMPTOME] = TRUE ()
        ),
        RELATED ( DIM_PERSON[GEWICHT_ANALYSE] )
    )
RETURN
    DIVIDE ( GewichteteDepressive, [Bevölkerung_PHQ-9-Score], 0 )

Gewichtete Antidepressiva-Einnahme (Gesamtbevölkerung):
Antidepressiva Einnahme % (Gesamtbevölkerung) =
VAR GesamtGewicht =
    SUMX ( FCT_MEASUREMENTS, RELATED ( DIM_PERSON[GEWICHT_ANALYSE] ) )
VAR GewichtMitMed =
    SUMX (
        FILTER (
            FCT_MEASUREMENTS,
            RELATED ( DIM_PERSON[NIMMT_ANTIDEPRESSIVUM] ) = TRUE ()
        ),
        RELATED ( DIM_PERSON[GEWICHT_ANALYSE] )
    )
RETURN
    DIVIDE ( GewichtMitMed, GesamtGewicht, 0 )


