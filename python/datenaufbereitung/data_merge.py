from pathlib import Path

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[2]
RAW_DIR = PROJECT_ROOT / "data" / "raw"
OUTPUT_FILE = PROJECT_ROOT / "data" / "processed" / "phq9_ml_merged.csv"

MIN_CYCLE = 5
MERGE_KEYS = ["personen_id_harmonisiert", "erhebungszyklus"]

DEMOGRAPHICS_COLUMNS = MERGE_KEYS + [
    "alter_jahre",
    "geschlecht",
    "ethnische_gruppe",
    "familienstand",
    "einkommen_armutsgrenze_ratio",
    "anzahl_familienmitglieder",
]

OCCUPATION_COLUMNS = MERGE_KEYS + [
    "beschaeftigungsstatus",
]

PHQ_COLUMNS = [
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

ACTIVITY_COLUMNS = [
    "arbeit_intensiv",
    "arbeit_intensiv_tage",
    "arbeit_intensiv_dauer",
    "arbeit_moderat",
    "arbeit_moderat_tage",
    "arbeit_moderat_dauer",
    "aktive_fortbewegung",
    "aktive_fortbewegung_tage",
    "aktive_fortbewegung_dauer",
    "freizeit_intensiv",
    "freizeit_intensiv_tage",
    "freizeit_intensiv_dauer",
    "freizeit_moderat",
    "freizeit_moderat_tage",
    "freizeit_moderat_dauer",
    "sitzen_minuten_pro_tag",
]

QUESTIONNAIRE_COLUMNS = (
    MERGE_KEYS
    + PHQ_COLUMNS
    + [
        "krankenversicherung",
        "gesundheitszustand_subjektiv",
        "mind_100_zigaretten",
        "raucherstatus_aktuell",
        "diabetes",
        "bluthochdruck",
        "asthma",
        "krebserkrankung",
    ]
    + ACTIVITY_COLUMNS
)

RESPONSE_COLUMNS = MERGE_KEYS + [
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
]


def load_selected_table(filename: str, columns: list[str]) -> pd.DataFrame:
    file_path = RAW_DIR / filename
    available_columns = pd.read_csv(file_path, nrows=0).columns
    missing_columns = [column for column in columns if column not in available_columns]

    if missing_columns:
        raise ValueError(f"Fehlende Spalten in {filename}: {missing_columns}")

    table = pd.read_csv(file_path, usecols=columns, low_memory=False)
    table["erhebungszyklus"] = pd.to_numeric(
        table["erhebungszyklus"], errors="coerce"
    )
    table = table.loc[table["erhebungszyklus"] >= MIN_CYCLE].copy()

    duplicate_keys = table.duplicated(MERGE_KEYS, keep=False)
    if duplicate_keys.any():
        duplicate_count = int(duplicate_keys.sum())
        raise ValueError(
            f"{filename} enthält {duplicate_count} Zeilen mit doppelten Merge-Schlüsseln."
        )

    return table


def build_dataset() -> pd.DataFrame:
    questionnaire = load_selected_table(
        "questionnaire.csv", QUESTIONNAIRE_COLUMNS
    )
    demographics = load_selected_table(
        "demographics.csv", DEMOGRAPHICS_COLUMNS
    )
    occupation = load_selected_table("occupation.csv", OCCUPATION_COLUMNS)
    response = load_selected_table("response.csv", RESPONSE_COLUMNS)

    merged = questionnaire.merge(
        demographics,
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )
    merged = merged.merge(
        occupation,
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )
    merged = merged.merge(
        response,
        on=MERGE_KEYS,
        how="left",
        validate="one_to_one",
    )

    return merged.sort_values(MERGE_KEYS).reset_index(drop=True)


def main() -> None:
    merged = build_dataset()
    OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    merged.to_csv(OUTPUT_FILE, index=False)

    print(f"Datei gespeichert: {OUTPUT_FILE}")
    print(f"Zeilen: {len(merged):,}")
    print(f"Spalten: {len(merged.columns)}")


if __name__ == "__main__":
    main()
