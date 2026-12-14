  

1. Ziel  
Erstellung einer gemeinsamen Datengrundlage für Regressions- und Klassifikationsmodelle zur Untersuchung des PHQ-9-Scores.

  
2. Verwendete Tabellen

     questionnaire.csv

     demographics.csv  
     occupation.csv  
     response.csv  
  

3. Auswahl der Erhebungszyklen  
verwendet: Zyklen 5–10  
Begründung: Bewegungs- und Aktivitätsangaben stehen ab Zyklus 5 ausreichend harmonisiert zur Verfügung  

  

4. Zielvariablen  
Regression: phq9_score  
binäre Klassifikation: depression_binary  
Mehrklassen-Klassifikation: phq9_kategorie_5  
PHQ-Einzelfragen dürfen nicht als Trainingsmerkmale verwendet werden

4.1 Prozessablauf fuer binäre Klassifikation & Mehrklassen-Klassifikation
Datensatz: n = 31.460 Personen, 37 Eingabemerkmale, 3 Zielgrößen
	Kernfrage: Wie gut erkennen Alltags-, Gesundheits- und Laborwerte ein erhöhtes Depressionsrisiko – ohne die PHQ-9-Fragen selbst zu nutzen?
	
    Datenbasis & Zielvariablen
	Ausgangsdaten: 59.842 Zeilen, 65 Spalten (Erhebungszyklen 5 bis 10)
	Bereinigung PHQ-9: Nur gültige Antworten (0–3), Codes 7 und 9 entfernt → 31.460 vollständige Fälle
	3 Zielvariablen:
	depression_binary: PHQ-9 >= 10 (9,13 % / 2.871 Personen)
	phq9_kategorie_5: 5 Schweregrade (0 bis 4)
	phq9_score: Kontinuierlicher Score (0 bis 27, Mittelwert 3,27)
	Kein Target Leakage: Die 9 Einzel-PHQ-Spalten wurden nach der Berechnung gelöscht.

    Gezielte Datenbereinigung & Feature Engineering
	Prinzip: Zuerst Daten prüfen, dann nur echte Fehler bereinigen
	Bereinigte Fehler:
	Aktivitätsfragen (acts_col): nur 1 und 2 behalten, Code 9 → NaN
	Umfrage-Sondercodes (7, 9, 77, 98, 99) → NaN
	Sitzzeit außerhalb 0–1.440 Minuten (z. B. 9999) → NaN
	Diastolischer Blutdruck == 0 → NaN
	Feature Engineering: Mittelwerte blutdruck_sys_mean und blutdruck_dia_mean aus Messung 1–3

    Explorative Datenanalyse (EDA) vor dem Training
	(3er-Grafik):
	1. Verteilung: Stark rechtsschief (32,7 % haben 0 Punkte, nur 9,13 % haben >= 10)
	2. Subjektive Gesundheit (1 bis 5): Anteil PHQ-9 >= 10 steigt von 2,5 % (Stufe 1) auf 37,5 % (Stufe 5)
	3. Moderate Freizeitbewegung: 11,4 % ohne Bewegung vs. 5,8 % mit Bewegung

    Finaler Datensatz & Lecksichere ML-Pipeline
	Finaler Datensatz (ml_df): 31.460 Zeilen × 40 Spalten (21 numerisch, 16 kategorial, 3 Ziele)
	Split: 80 % Training (25.168) / 20 % Test (6.292), stratifiziert, 5-Fold StratifiedKFold
	Lecksichere Pipeline (ColumnTransformer):
	Numerisch: SimpleImputer(median) + StandardScaler
	Kategorial: SimpleImputer(most_frequent) + OneHotEncoder(handle_unknown="ignore")
	
    Modellergebnisse, Baseline-Vergleich & Fazit
	Binäre Klassifikation (LogisticRegression):
	Baseline (Dummy): Accuracy 90,9 %, F1 0,00, ROC-AUC 0,50
	Unser Modell: ROC-AUC 0,7793, Recall 67,4 % (387 / 574 erkannt), F1 0,3145
	5-Klassen-Klassifikation (HistGradientBoosting):
	Accuracy 74,65 %, Macro-F1 0,2007 (vs. Baseline 0,1713) – Klasse 0 dominiert

	Fazit: Alltags- und Gesundheitsdaten trennen Risikogruppen gut (ROC-AUC ~ 0,78), ersetzen aber keine ärztliche Diagnose.




