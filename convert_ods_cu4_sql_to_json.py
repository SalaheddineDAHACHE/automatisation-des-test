# -*- coding: utf-8 -*-
import pandas as pd
import json
import sys

def excel_to_json_sql(file_path, sheet_name="TABLE"):
    df = pd.read_excel(file_path, sheet_name=sheet_name, engine="odf")
    ###transformer_les_données_en_JSON
    data_list = []
    for _, row in df.iterrows():
        table_name = row["NOM_TABLE"]
        id_jdd = row["id_JDD_TABLE"]
        request_type = row["TYPE_REQUETE"]
        columns = []
        values = []
        for i in range(1, 6):
            #print(i)
            attr_col = f"ATTRIBUT-{i}"
            value_col = f"VALEUR_ATTRIBUT-{i}"
            if pd.notna(row[attr_col]) and pd.notna(row[value_col]):
                columns.append(row[attr_col])
                values.append(str(row[value_col]))
        if request_type == "INSERT":
            str_val = ''
            for v in values:
                if '.0' == str(v)[-2:]:
                    v = str(v)[:-2]
                str_val += "'"+str(v)+"',"
            str_val = str_val[:-1]
            sql_query = f"INSERT INTO mlrrev.{table_name} ({', '.join(columns)}) VALUES ({str_val});"
        elif request_type == "UPDATE":
            id_name = columns[0]
            id_a_verifier = values[0]
            if '.0' == str(id_a_verifier)[-2:]:
                id_a_verifier = str(id_a_verifier)[:-2]
            values.remove(values[0])
            columns.remove(id_name)
            n_values = []
            for v in values:
                nv = v
                if '.0' == str(v)[-2:]:
                    nv = str(v)[:-2]
                n_values.append(str(nv))
            set_clause = ', '.join([f"{col} = '{val}'" for col, val in zip(columns, n_values)])
            sql_query = f"UPDATE mlrrev.{table_name} SET {set_clause} WHERE {id_name} = {id_a_verifier};"
        else:
            continue
        data_list.append({"id_jdd":id_jdd,"table": table_name, "sql": sql_query})

    #json_path = file_path.replace(".ods", ".json")
    #with open(json_path, "w", encoding="utf-8") as json_file:
    #    json.dump(data_list, json_file, indent=4, ensure_ascii=False)
    #return json_path
    return data_list

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python nom_du_script.py fichier_maitre.ods")
        sys.exit(1)
    file_path = sys.argv[1]
    json_output = excel_to_json_sql(file_path)
    print(f"Fichier JSON généré : {json_output}")