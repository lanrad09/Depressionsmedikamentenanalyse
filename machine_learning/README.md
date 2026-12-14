# Machine Learning

## Ziel

Erstellung einer gemeinsamen Datengrundlage für Regressions- und Klassifikationsmodelle zur Untersuchung des PHQ-9-Scores.

## Verwendete Tabellen

- questionnaire.csv
- demographics.csv
- occupation.csv
- response.csv

## Auswahl der Erhebungszyklen

- Verwendet: Zyklen 5–10
- Begründung: Bewegungs- und Aktivitätsangaben stehen ab Zyklus 5 ausreichend harmonisiert zur Verfügung

## Zielvariablen

- Regression: phq9_score
- Binäre Klassifikation: depression_binary
- Mehrklassen-Klassifikation: phq9_kategorie_5

PHQ-Einzelfragen dürfen nicht als Trainingsmerkmale verwendet werden.

## Vorhersage des PHQ-9-Scores - Lineare Regression

### Fragestellung

Wie gut lässt sich der PHQ-9-Score anhand persönlicher, körperlicher und beruflicher Merkmale vorhersagen?

### Datengrundlage

Das Notebook verwendet data/processed/phq9_ml_merged.csv mit Daten aus den NHANES-Erhebungszyklen 5–10. Es berechnet den Zielwert phq9_score aus den neun PHQ-Antworten. Die Antworten selbst bleiben aus den Eingabedaten ausgeschlossen, da sie den Zielwert direkt bestimmen. Das Modell verwendet 13 numerische und 9 kategoriale Merkmale.

### Vorgehen

Die Daten werden mit festem Zufallsstartwert (random_state=42) in 80 % Trainings- und 20 % Testdaten aufgeteilt. Die Modellpipeline füllt fehlende Werte auf, standardisiert die numerischen Merkmale und kodiert die Kategorien. Die Mittelwert-Baseline und die lineare Regression werden auf den Trainingsdaten mit fünffacher Cross-Validation verglichen. Weitere Versuche mit logarithmiertem Zielwert, Ridge und Polynomtermen werden auf dem Testsatz untersucht.

### Ergebnis

In der Cross-Validation liegt die lineare Regression im Schnitt 2,79 PHQ-9-Punkte daneben (MAE), die Baseline 3,16 Punkte. Im direkten Testvergleich senkt die Logarithmierung den MAE leicht, während der RMSE steigt. Ridge und Polynomterme ändern die Ergebnisse kaum. Als Modell für diese Untersuchung bleibt die gewöhnliche lineare Regression. Der Residuenplot zeigt, dass sie manche hohen Scores deutlich unterschätzt. Die Testvergleiche dienten der Erkundung, da derselbe Testsatz für mehrere Varianten ausgewertet wurde.

### Ausführung

Installiere die Abhängigkeiten aus requirements.txt und öffne machine_learning/regression.ipynb. Führe die Zellen von oben nach unten mit machine_learning als Arbeitsordner aus. Das Notebook verwendet zusätzlich data/raw/dictionary_kategorien.csv, um Kategoriecodes zu beschriften. Die Diagrammzellen speichern ihre PNG-Dateien unter machine_learning/grafiken/. Dort liegen auch die exportierten Grafiken.
