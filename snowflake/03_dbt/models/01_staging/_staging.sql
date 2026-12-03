models:

  # Erhebungsdaten ------------------------------------------------------------

  - name: stg_demographics
    columns:
      - name: personen_id
        data_tests:
          - unique
          - not_null
      - name: alter_jahre
        description: Alter in Jahren, 80 = 80 und älter (in allen Zyklen einheitlich)

  - name: stg_medications
    columns:
      - name: personen_id
        data_tests:
          - not_null

  - name: stg_occupation
    columns:
      - name: personen_id
        data_tests:
          - unique
          - not_null

  - name: stg_questionnaire
    columns:
      - name: personen_id
        data_tests:
          - unique
          - not_null

  - name: stg_response
    columns:
      - name: personen_id
        data_tests:
          - unique
          - not_null

  - name: stg_weights
    columns:
      - name: personen_id
        data_tests:
          - unique
          - not_null

  # Nachschlagetabellen ------------------------------------------------------------

  - name: stg_dictionary_categories
    columns:
      - name: spalte
        data_tests:
          - not_null
      - name: code
        data_tests:
          - not_null

  - name: stg_dictionary_drug_codes
    columns:
      - name: arzneimittel_id
        data_tests:
          - unique
          - not_null

  - name: stg_dictionary_variables
    columns:
      - name: variable_zyklus_id
        data_tests:
          - unique
          - not_null