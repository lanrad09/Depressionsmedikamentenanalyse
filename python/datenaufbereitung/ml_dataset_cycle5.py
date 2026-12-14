from pathlib import Path

import numpy as np
import pandas as pd


RAW_DIR = Path("data/raw")
OUT_DIR = Path("data/processed")
OUT_DIR.mkdir(parents=True, exist_ok=True)

MIN_CYCLE = 5
MERGE_KEYS = ["personen_id_harmonisiert", "erhebungszyklus"]

demo = pd.read_csv(RAW_DIR / "demographics.csv", low_memory=False)
quest = pd.read_csv(RAW_DIR / "questionnaire.csv", low_memory=False)
resp = pd.read_csv(RAW_DIR / "response.csv", low_memory=False)
occ = pd.read_csv(RAW_DIR / "occupation.csv", low_memory=False)

# 1. Filter to erhebungszyklus >= 5 and validate all 9 PHQ-9 items (0..3; 7/9/other -> NaN)

phq_cols = [
    "phq_interessenverlust",
    "phq_niedergeschlagenheit",
    "phq_schlafprobleme",
    "phq_muedigkeit",
    "phq_appetit",
    "phq_negative_selbstwahrnehmung",
    "phq_konzentration",
    "phq_psychomotorik",
    "phq_suizidgedanken",
]

q = quest[pd.to_numeric(quest["erhebungszyklus"], errors="coerce") >= MIN_CYCLE].copy()

for col in phq_cols:
    s = pd.to_numeric(q[col], errors="coerce")
    q[col] = s.where(s.isin([0, 1, 2, 3]), np.nan)

q["phq9_score"] = q[phq_cols].sum(axis=1, min_count=9)
q = q.dropna(subset=["phq9_score"]).copy()

# ML targets (no medication or individual PHQ-9 items in features X)

q["depression_binary"] = (q["phq9_score"] >= 10).astype(int)

q["phq9_kategorie_5"] = pd.cut(
    q["phq9_score"],
    bins=[-1, 4, 9, 14, 19, 27],
    labels=[0, 1, 2, 3, 4],
).astype(int)

# 2. Clean sleep duration, exercise/activity flags, and sitting time

s_work = pd.to_numeric(q.get("schlafdauer_arbeitstage"), errors="coerce").where(
    lambda s: (s > 0) & (s <= 24)
)
s_free = pd.to_numeric(q.get("schlafdauer_freie_tage"), errors="coerce").where(
    lambda s: (s > 0) & (s <= 24)
)
s_alt = pd.to_numeric(q.get("schlafdauer_alt"), errors="coerce").where(
    lambda s: (s > 0) & (s <= 24)
)

q["schlafdauer_stunden"] = np.where(
    s_work.notna() & s_free.notna(),
    (5.0 * s_work + 2.0 * s_free) / 7.0,
    np.where(s_work.notna(), s_work, np.where(s_free.notna(), s_free, s_alt)),
)

activity_cols = [
    "arbeit_intensiv",
    "arbeit_moderat",
    "aktive_fortbewegung",
    "freizeit_intensiv",
    "freizeit_moderat",
]

activity_detail_cols = [
    "arbeit_intensiv_tage",
    "arbeit_intensiv_dauer",
    "arbeit_moderat_tage",
    "arbeit_moderat_dauer",
    "aktive_fortbewegung_tage",
    "aktive_fortbewegung_dauer",
    "freizeit_intensiv_tage",
    "freizeit_intensiv_dauer",
    "freizeit_moderat_tage",
    "freizeit_moderat_dauer",
]

for col in activity_cols:
    if col in q.columns:
        s = pd.to_numeric(q[col], errors="coerce")
        q[col] = s.where(s.isin([1, 2]), np.nan)

sit = pd.to_numeric(q.get("sitzen_minuten_pro_tag"), errors="coerce")
q["sitzen_minuten_pro_tag"] = sit.where((sit >= 0) & (sit <= 1440), np.nan)

# 3. Merge selected ML tables (1 row per person, cycles >= 5)

keep_q_cols = [
    "personen_id_harmonisiert",
    "erhebungszyklus",
    "phq9_score",
    "depression_binary",
    "phq9_kategorie_5",
    "schlafdauer_stunden",
    "sitzen_minuten_pro_tag",
    "krankenversicherung",
    "gesundheitszustand_subjektiv",
    "mind_100_zigaretten",
    "raucherstatus_aktuell",
    "diabetes",
    "bluthochdruck",
    "asthma",
    "krebserkrankung",
] + activity_cols + activity_detail_cols

ml_df = (
    q[keep_q_cols]
    .merge(
        demo[[
            "personen_id_harmonisiert",
            "erhebungszyklus",
            "geschlecht",
            "alter_jahre",
            "bildung_erwachsene",
            "ethnische_gruppe",
            "familienstand",
            "einkommen_armutsgrenze_ratio",
            "anzahl_familienmitglieder",
        ]].drop_duplicates(MERGE_KEYS),
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )
    .merge(
        resp[[
            "personen_id_harmonisiert",
            "erhebungszyklus",
            "gewicht_kg",
            "bmi",
            "blutdruck_sys_1",
            "blutdruck_sys_2",
            "blutdruck_sys_3",
            "blutdruck_sys_4",
            "blutdruck_dia_1",
            "blutdruck_dia_2",
            "blutdruck_dia_3",
            "blutdruck_dia_4",
            "puls",
            "leukozyten",
            "haemoglobin",
            "thrombozyten",
            "eisen_serum",
            "albumin",
            "alt_gpt",
            "ast_got",
            "gamma_gt",
            "kreatinin",
            "harnsaeure",
            "kalzium",
            "natrium",
            "kalium",
        ]].drop_duplicates(MERGE_KEYS),
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )
    .merge(
        occ[[
            "personen_id_harmonisiert",
            "erhebungszyklus",
            "beschaeftigungsstatus",
            "branche_aktuell",
            "arbeitsstunden_woche",
        ]].drop_duplicates(MERGE_KEYS),
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )
)

# 4. Apply realistic value bounds for numeric ML features

bounds = {
    "alter_jahre": (0, 120),
    "einkommen_armutsgrenze_ratio": (0, 10),
    "gewicht_kg": (20, 350),
    "bmi": (10, 100),
    "blutdruck_sys_1": (60, 260),
    "blutdruck_dia_1": (30, 160),
    "arbeitsstunden_woche": (0, 120),
}

for col, (lo, hi) in bounds.items():
    if col in ml_df.columns:
        s = pd.to_numeric(ml_df[col], errors="coerce")
        ml_df[col] = s.where((s >= lo) & (s <= hi), np.nan)

out_file = OUT_DIR / "ml_dataset_cycle5.csv"
ml_df.to_csv(out_file, index=False)

print(
    f"Saved Cycle 5+ ML dataset: {out_file} | "
    f"rows={len(ml_df)}, cols={len(ml_df.columns)}"
)
 