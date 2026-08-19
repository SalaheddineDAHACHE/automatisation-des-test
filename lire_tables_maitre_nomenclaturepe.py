from ODSReader import ODSReader

def get_dict_from_ods(doc,sheet_name,numid):
    table = doc.getSheet(sheet_name)
    big_length = 0
    for t in table:
        if len(t)>=big_length:
            big_length = len(t)
    new_ods_list = [] 
    for t in table:
        new_t = t
        if len(t) <= big_length:
            i = 0 
            while i<=(big_length-len(t)):
                new_t.append(None)
                i+=1
        new_ods_list.append(new_t)

    list_dict_items = []
    for item in new_ods_list[1:]:
        j=0
        dict_items = {}
        for subitem in item:
            dict_items[new_ods_list[0][j]] = subitem
            j+=1
        if numid == dict_items['num-id']:
            list_dict_items.append(dict_items)
    return list_dict_items

        
def read_all(name_datasheet, numid):

    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    table = doc.getSheet('taric')
    big_length = 0
    for t in table:
        if len(t)>=big_length:
            big_length = len(t)
    new_ods_list = [] 
    for t in table:
        new_t = t
        if len(t) <= big_length:
            i = 0 
            while i<=(big_length-len(t)):
                new_t.append(None)
                i+=1
        new_ods_list.append(new_t)

    list_dict_items = [] 
    list_numid= []
    for item in new_ods_list[1:]:
        j=0
        dict_items = {}
        for subitem in item:
            dict_items[new_ods_list[0][j]] = subitem
            j+=1
        if dict_items['num-id'] not in list_numid and dict_items.get('num-id') is not None:
            list_numid.append(str(dict_items['num-id']))
    print(f"list_numid  : {list_numid}")
    list_rt = []
    for item in list_numid:
        list_rt.append({"num_id":item,"data":read_ods_nomenclature(name_datasheet,item)})
    return list_rt

def read_ods_nomenclature(name_datasheet,numid):
    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    list_data_sheet = [u'taric',u'cana',u'groupe_produit',u'taric_cana',u'taxe',u'taric_cana_taxe_tarif',u'n_region',u'tarif_regionalise',u'formulaire',u'acces_formulaire']
    sql_final = ""
    #numid = numid
    list_tables_treated = []
    for sheet_name in list_data_sheet:
        #sheet_name = u'taric'
        try:
            list_dict_items = get_dict_from_ods(doc,sheet_name,numid)
            insertion = True
            num_id_present = False
            #list_tables_treated.append(str(sheet_name))
        except:
            print(sheet_name,' pas présent!')
            num_id_present = False
            insertion = False
        if  insertion:
            items_null = True
            for item in list_dict_items:
                keys = '('
                vals = 'VALUES ('
                for k,v in item.items():
                    if k != 'num-id' and k != None:
                        keys += str(k)+','
                        #vals += "'"+str(v)+"',"
                        if v != None:
                            v = v.replace("'","`")
                            vals += "'"+str(v)+"',"
                            items_null = False
                        else:
                            vals += 'null,'


                keys = keys[:-1]+')'
                vals = vals[:-1]+')'
                if not items_null:
                    sql_cmd = 'INSERT INTO mlrnom.'+str(sheet_name)+' '+keys+' '+vals + ";"
                    sql_final += sql_cmd + "\n"
                    print(sql_cmd)
                num_id_present = True
            if num_id_present:
                list_tables_treated.append(str(sheet_name))
            
    truncate_init = """
    CREATE OR REPLACE FUNCTION mlrnom.truncate_tables(
    )
    RETURNS void 
    LANGUAGE 'sql' 
    COST 100 
    VOLATILE PARALLEL UNSAFE 
    AS $BODY$ 
    DO $$ DECLARE 
    table_name text; 
    BEGIN 
    FOR table_name IN (SELECT tablename FROM pg_tables WHERE schemaname='mlrnom' and tablename in {tables_list}) LOOP 
    EXECUTE 'TRUNCATE TABLE mlrnom.\"' || table_name || '\" CASCADE;'; 
    END LOOP; 
    END $$; 
    $BODY$; 
    ALTER FUNCTION mlrnom.truncate_tables() OWNER TO mlr; 
    select mlrnom.truncate_tables();
    CREATE OR REPLACE FUNCTION get_id_identity(table_ TEXT, schema_ TEXT) RETURNS name 
    LANGUAGE plpgsql 
    AS $$ 
    BEGIN 
    RETURN ( 
    select t.attname 
    from pg_attribute t
    where t.attnum > 0
    and t.attrelid in (select oid from pg_class where relname = table_ and relnamespace in (select oid from pg_namespace where nspname = schema_)) and attidentity != ''); 
    END; 
    $$; 
    CREATE OR REPLACE PROCEDURE alter_identity(table_ TEXT, schema_ TEXT) 
    LANGUAGE plpgsql 
    AS $$ 
    DECLARE 
    id_identity varchar; 
    table_name varchar; 
    schema_name varchar; 
    BEGIN 
    table_name = table_; 
    schema_name = schema_; 
    id_identity = get_id_identity(table_, schema_); 
    IF id_identity::varchar(255) != 'NULL'THEN 
    EXECUTE format('ALTER TABLE %I.%I ALTER COLUMN %I DROP IDENTITY IF EXISTS ;',schema_,table_,id_identity); 
    END IF; 
    END; $$; 
    DO $$ 
    DECLARE row_results record; 
    DECLARE table_schema_curr varchar; 
    BEGIN
    table_schema_curr = 'mlrnom'; 
    FOR row_results IN 
    SELECT table_name FROM information_schema.tables WHERE table_schema=table_schema_curr 
    LOOP 
    call alter_identity(row_results.table_name, table_schema_curr); 
    END LOOP; 
    END$$; 
    """
    tables_list = str(list_tables_treated).replace('[','(').replace(']',')')
    truncate_tables = truncate_init.format(tables_list=tables_list)
    if sql_final.strip():
        data = truncate_tables +'\n'+sql_final
    else:
        data = ''
    return data


if __name__ == '__main__':
    ODS_NAME = u'Matrice_API_02_ex.ods'
    read_all(ODS_NAME)
    numid = '1-1'
    data = read_ods_nomenclature(ODS_NAME,numid)
    if data:
        with open("insert.sql", 'w', encoding='utf-8') as f:
            f.write(data)
    else:
        print("no data")