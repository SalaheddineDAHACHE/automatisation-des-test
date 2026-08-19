#!/bin/bash

### === PRÉREQUIS À INSTALLER ===
# sudo apt update
# sudo apt install python3-pip postgresql libreoffice
# pip3 install odfpy pandas
#utilisation 
#./scripte_chargement_nomenclature\ _rev.sh  -f ReversementNomenclatures_v2.3\ avec\ clés.ods -h localhost -p 5545

### === CONFIGURATION DE LA BDD ===

helpFunction()
{
   echo ""
   echo "Usage: $0 -a fichier_ods -b dbhost -c dbport"
   echo -e "\t-f le fichier ods utilisé pour la convertission"
   echo -e "\t-h le DB host utilisé"
   echo -e "\t-p le DB port utilisé"
   exit 1 # Exit script after printing help
}

while getopts "f:h:p:" opt
do
   case "$opt" in
      f ) fichier_ods="$OPTARG" ;;
      h ) db_host="$OPTARG" ;;
      p ) db_port="$OPTARG" ;;
      ? ) helpFunction ;; # Print helpFunction in case parameter is non-existent
   esac
done

DB_NAME="mlrreversement"
DB_USER="admmlr"
DB_PASSWORD="admmlr_lic"
DB_HOST="${db_host}"
DB_PORT="${db_port}"
DB_SCHEMA="mlrrev"
### === FICHIERS ===

ODS_FILE="${fichier_ods}"
PY_SCRIPT="extract_all_sheets.py"
CSV_OUTPUT_DIR="ods_csv_export"



### === ÉTAPE 1: EXTRACTION DES FEUILLES ODS EN CSV ===
echo "Extraction de chaque feuille en CSV avec Python..."
mkdir -p "$CSV_OUTPUT_DIR"


cat <<EOF > $PY_SCRIPT

from odf.opendocument import load
from odf.table import Table, TableRow, TableCell
from odf.text import P
import csv, os
from datetime import datetime
ods_path = "$ODS_FILE"
output_dir = "$CSV_OUTPUT_DIR"
os.makedirs(output_dir, exist_ok=True)
doc = load(ods_path)
for table in doc.spreadsheet.getElementsByType(Table):
    name = table.getAttribute("name")
    rows = []
    for row in table.getElementsByType(TableRow):
        row_data = []
        for cell in row.getElementsByType(TableCell):
            repeat = int(cell.getAttribute("numbercolumnsrepeated") or 1)
            text_parts = []
            for p in cell.getElementsByType(P):
                # CORRECTION ICI
                if p.firstChild and hasattr(p.firstChild, 'data'):
                    text_parts.append(str(p.firstChild.data))
                else:
                    text_parts.append("")
            text = "".join(text_parts).strip()
            # Ajout 00:00:00 si format AAAA-MM-JJ
            try:
                if len(text) == 10 and datetime.strptime(text, "%Y-%m-%d"):
                    text += " 00:00:00"
            except:
                pass
            row_data.extend([text] * repeat)
        # Nettoyage des colonnes vides à la fin
        while row_data and row_data[-1] == "":
            row_data.pop()
        rows.append(row_data)
    safe_name = name.replace(" ", "_").replace("/", "_").lower()
    with open(os.path.join(output_dir, f"{safe_name}.csv"), "w", newline='', encoding="utf-8") as f:
        writer = csv.writer(f)
        rows = [row for row in rows if any(cell.strip() for cell in row)]		
        max_columns = max(len(row) for row in rows)
        for row in rows:
            row += [""] * (max_columns - len(row))
        writer.writerows(rows)

EOF



python3 $PY_SCRIPT
echo "CSV créés dans : $CSV_OUTPUT_DIR"
### === ÉTAPE 2: IMPORT DES CSV DANS POSTGRESQL ===
export PGPASSWORD="$DB_PASSWORD"
echo "Chargement des CSV dans PostgreSQL..."
cd "$CSV_OUTPUT_DIR"
ORDERED_TABLES=(

  "n_departement.csv"
  "n_region.csv"
  "n_autre.csv"
  "n_affectataire.csv"
  "n_taric.csv"
  "n_cana.csv"
  "n_produit_energetique.csv"
  "a_taric_cana_pe.csv"
  "n_element_fiscal_utile.csv"
  "n_formulaire_pe.csv"
  "n_fraction.csv"
  "a_fraction_formulaire_pe.csv"
  "a_element_fiscal_formulaire_pe.csv"
  "a_fraction_affectataire.csv"
  "a_fraction_produit_energetique.csv"
  "n_taux.csv"
  "n_repartition.csv"

)
for csv in "${ORDERED_TABLES[@]}"; do
    table=$(basename "$csv" .csv)
    echo "→ Import de $csv dans la table $table"
    awk  -F',' '' "$csv" > "$csv.cleaned"
    psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" <<EOF

        \copy $DB_SCHEMA.$table FROM '$PWD/$csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8', DELIMITER ',',QUOTE '"',NULL '')
EOF
done
rm -f *.cleaned
unset PGPASSWORD
echo "Tous les fichiers ont été importés avec succès dans PostgreSQL."

cd ..
rm -rf "$CSV_OUTPUT_DIR"

rm -rf "$PY_SCRIPT"
#export PGPASSWORD="123"
#psql -h localhost -U postgres -d postgres \
#-c "\copy test.n_region FROM '/home/dsghiouar-consulta01/Documents/Projet CU4/New/BDD/chargement_donnees/ods_csv_export/n_region.csv' WITH (FORMAT csv, HEADER, ENCODING 'UTF8', DELIMITER ',',QUOTE '\"')"
#unset PGPASSWORD