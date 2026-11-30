"""Lädt NHANES 1999–2018 direkt von der CDC, schneidet nach spaltenmapping.json zu
und schreibt pro Tabelle (demographics, questionnaire, ...) eine CSV über alle Zyklen.

Ablauf:
1. Aus der offiziellen CDC-Variablenliste wird ermittelt, in welcher Datei jede Spalte je Zyklus steckt.
2. Nur diese XPT-Dateien werden direkt in den Speicher gelesen (keine Rohdateien auf der Platte).
3. Je Zyklus werden die Dateien über SEQN verbunden, dann alle Zyklen untereinander gehängt.
4. Dictionaries: Variablenbeschreibungen (CDC-Variablenliste), Werte-Kodierungen
   (CDC-Codebooks je Datei) und Arzneimittelkatalog (RXQ_DRUG).

Aufruf: python cdc_download.py [ausgabe_ordner]     (Standard: ./daten_cdc)
"""
import json
import re
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from functools import reduce
from pathlib import Path

import pandas as pd

BASIS = Path(__file__).resolve().parent
ZIEL = Path(sys.argv[1]) if len(sys.argv) > 1 else BASIS.parent / "data" / "cdc_reduced"
LISTE = "https://wwwn.cdc.gov/nchs/nhanes/search/variablelist.aspx?Component={}"
XPT = "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{jahr}/DataFiles/{datei}.xpt"
DOC = "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/{jahr}/DataFiles/{datei}.htm"
DRUG = "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1988/DataFiles/RXQ_DRUG.xpt"
JAHRE = [str(j) for j in range(1999, 2018, 2)]          # 1999-2000 ... 2017-2018
ZYKLUS = {j: i + 1 for i, j in enumerate(JAHRE)}        # wie SDDSRVYR: 1 ... 10
SCHLUESSEL = {"SEQN", "SEQN_new", "SDDSRVYR"}           # werden selbst erzeugt

mapping = {t: c for t, c in json.loads((BASIS / "spaltenmapping.json").read_text(encoding="utf-8")).items()
           if not t.startswith("dictionary")}


def variablenliste():
    """CDC-Variablenliste: Variable, Datei, Startjahr (nur öffentliche Dateien 1999–2018)."""
    zeilen = []
    for comp in ["Demographics", "Examination", "Laboratory", "Questionnaire"]:
        print(f"Variablenliste {comp} …", flush=True)
        html = urllib.request.urlopen(LISTE.format(comp)).read().decode("utf-8", "replace")
        for tr in re.findall(r"<tr>(.*?)</tr>", html, re.S):
            td = [t.strip() for t in re.findall(r"<td>(.*?)</td>", tr, re.S)]
            if len(td) == 8 and td[7] == "None" and td[4] in ZYKLUS and not td[2].startswith("P_"):
                zeilen.append((td[0], td[2], td[4], td[1], td[3]))
    return pd.DataFrame(zeilen, columns=["var", "datei", "jahr", "beschreibung", "dateibeschreibung"]
                        ).drop_duplicates(["var", "datei", "jahr"])


def text(s):
    return " ".join(re.sub(r"<[^>]+>", " ", s).split())


def codebook(jahr, datei, spalten):
    """Werte-Kodierungen (Code -> Bedeutung) aus der CDC-Dokumentationsseite einer Datei."""
    try:
        html = urllib.request.urlopen(DOC.format(jahr=jahr, datei=datei)).read().decode("utf-8", "replace")
    except Exception:
        return []
    zeilen = []
    for block in re.split(r'<h3 class="vartitle" id="', html)[1:]:
        var = block.split('"', 1)[0]
        if var not in spalten:
            continue
        for tr in re.findall(r"<tr>(.*?)</tr>", block, re.S):
            td = [text(t) for t in re.findall(r"<td[^>]*>(.*?)</td>", tr, re.S)]
            if len(td) >= 2:
                zeilen.append((var, ZYKLUS[jahr], datei, td[0], td[1]))
    return zeilen


def plan(vl):
    """Je Tabelle und Jahr: {datei: [spalten]}. Steckt eine Spalte in mehreren Dateien,
    gewinnt die Datei, die die meisten gesuchten Spalten enthält (z. B. DEMO statt Spezialdatei)."""
    ergebnis = {}
    for tabelle, spalten in mapping.items():
        gesucht = [c for c in spalten if c not in SCHLUESSEL]
        treffer = vl[vl["var"].isin(gesucht)]
        for jahr, g in treffer.groupby("jahr"):
            dateien = g.groupby("datei")["var"].apply(set).sort_values(key=lambda s: -s.str.len())
            vergeben = set()
            for datei, vars_ in dateien.items():
                neu = sorted(vars_ - vergeben)
                if neu:
                    ergebnis.setdefault(tabelle, {}).setdefault(jahr, {})[datei] = neu
                    vergeben |= vars_
    return ergebnis


def lade(jahr, datei, spalten):
    try:
        df = pd.read_sas(XPT.format(jahr=jahr, datei=datei), format="xport")
    except Exception as e:
        print(f"  ! {datei}: {e}")
        return None
    df = df[["SEQN"] + [c for c in spalten if c in df.columns]].copy()
    for c in df.columns:
        if df[c].dtype == object:                       # Text kommt als bytes
            df[c] = df[c].str.decode("latin-1")
        else:                                           # SAS: 0 = 5.4e-79; ganze Zahlen als Int64
            df[c] = df[c].mask(df[c].abs() < 1e-10, 0)
            if (df[c].dropna() % 1 == 0).all():
                df[c] = df[c].astype("Int64")
    return df


vl = variablenliste()
p = plan(vl)

# Jede benötigte Datei genau einmal laden (parallel)
auftraege = {}
for jahre in p.values():
    for jahr, dateien in jahre.items():
        for datei, spalten in dateien.items():
            auftraege.setdefault((jahr, datei), set()).update(spalten)
print(f"Lade {len(auftraege)} XPT-Dateien …", flush=True)
with ThreadPoolExecutor(max_workers=8) as pool:
    jobs = {k: pool.submit(lade, *k, v) for k, v in auftraege.items()}
    doc_jobs = [pool.submit(codebook, *k, v) for k, v in auftraege.items()]
    drug_job = pool.submit(pd.read_sas, DRUG, format="xport", encoding="latin-1")
geladen = {k: j.result() for k, j in jobs.items()}

ZIEL.mkdir(parents=True, exist_ok=True)
for tabelle, jahre in p.items():
    teile = []
    for jahr, dateien in sorted(jahre.items()):
        dfs = [g[["SEQN"] + [c for c in s if c in g.columns]]
               for d, s in dateien.items() if (g := geladen[(jahr, d)]) is not None]
        if not dfs:
            continue
        df = reduce(lambda a, b: a.merge(b, on="SEQN", how="outer"), dfs)
        df.insert(0, "SDDSRVYR", ZYKLUS[jahr])
        df.insert(1, "SEQN_new", "C-" + df["SEQN"].astype(int).astype(str))
        teile.append(df)
    df = pd.concat(teile, ignore_index=True)
    reihenfolge = [c for c in mapping[tabelle] if c in df.columns]
    df = df[reihenfolge].rename(columns=mapping[tabelle])
    name = tabelle.replace("_clean", "")
    df.to_csv(ZIEL / name, index=False)
    fehlt = [c for c in mapping[tabelle] if c not in reihenfolge]
    print(f"✓ {name}: {len(df)} Zeilen, {df.shape[1]} Spalten"
          + (f" | bei CDC nicht gefunden: {', '.join(fehlt)}" if fehlt else ""))

# ---------- Dictionaries ----------
neu = {alt: n for spalten in mapping.values() for alt, n in spalten.items()}
genutzt = {(j, d, v) for (j, d), vs in auftraege.items() for v in vs}

vars_ = vl[[(j, d, v) in genutzt for j, d, v in zip(vl.jahr, vl.datei, vl["var"])]].copy()
vars_.insert(0, "spalte_neu", vars_["var"].map(neu))
vars_["erhebungszyklus"] = vars_.pop("jahr").map(ZYKLUS)
vars_ = vars_.rename(columns={"var": "variable"}).sort_values(["spalte_neu", "erhebungszyklus"])
vars_[["spalte_neu", "variable", "erhebungszyklus", "datei", "dateibeschreibung", "beschreibung"]].to_csv(
    ZIEL / "dictionary_variablen.csv", index=False)

codes = pd.DataFrame([z for j in doc_jobs for z in j.result()],
                     columns=["variable", "erhebungszyklus", "datei", "code", "bedeutung"])
codes.insert(0, "spalte_neu", codes["variable"].map(neu))
codes.sort_values(["spalte_neu", "erhebungszyklus"], kind="stable").to_csv(ZIEL / "dictionary_kategorien.csv", index=False)

drug = drug_job.result()
for c in drug.select_dtypes("number"):
    drug[c] = drug[c].mask(drug[c].abs() < 1e-10, 0)
    if (drug[c].dropna() % 1 == 0).all():
        drug[c] = drug[c].astype("Int64")
drug.rename(columns=neu).to_csv(ZIEL / "dictionary_drug_codes.csv", index=False)
print(f"✓ Dictionaries: {len(vars_)} Variablen-Einträge, {len(codes)} Kodierungen, {len(drug)} Arzneimittel")
