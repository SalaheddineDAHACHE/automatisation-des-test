from ODSReader import ODSReader

def get_dict_from_ods(doc,sheet_name):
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
            if subitem == None:
                subitem = 'Null'
            #print(subitem)
            dict_items[new_ods_list[0][j]] = subitem
            j+=1
        list_dict_items.append(dict_items)
    return list_dict_items

def read_ods_preremplissage(name_datasheet,id_test=''):
    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    list_data_sheet = [u'identification',u'formulaire',u'element_fiscal']
    sql_final = ""
    #numid = numid
    list_dict_items = get_dict_from_ods(doc,u'identification')
    #print(list_dict_items)
    all_sql = []
    i=1
    k=1
    j=1
    for ident in list_dict_items:
            #print(ident)
            if id_test == ident['identification'] or id_test == '':
                identification = i#ident['identification']
                list_formulaires = ident['listeFormulaires'].split('|')
                keys1 = '(id_identification,siren,id_ocfi,date_debut_periode,date_fin_periode,groupe_formulaires,date_creation_source)'
                vals1 = "('%s','%s','%s','%s','%s','%s','%s')"%(identification,ident['siren'],ident['id_ocfi'],ident['date_debut_periode'],ident['date_fin_periode'],ident['groupe_formulaires'],ident['date_creation_source'])
                sql_cmd = 'INSERT INTO mlrpreremp.identification '+keys1+' VALUES'+vals1 + ";\n"
                all_sql.append(sql_cmd)
                list_dict_items = get_dict_from_ods(doc,u'formulaire')
                
                for item in list_dict_items:
                    if item['listeFormulaires'] in list_formulaires:
                        keys2 = '(id_formulaire,num_formulaire,id_identification)'
                        vals2 = "('%s','%s','%s')"%(j,item['num_formulaire'],identification)
                        sql_cmd = 'INSERT INTO mlrpreremp.formulaire '+keys2+' VALUES'+vals2 + ";\n"
                        all_sql.append(sql_cmd)
                        #print(list_dict_items['listeElementsFiscaux'])
                        liste_elements_fiscaux = item['listeElementsFiscaux'].split('|')
                        list_dict_items = get_dict_from_ods(doc,u'element_fiscal')
                        
                        for ef in list_dict_items:
                            if ef['listeElementsFiscaux'] in liste_elements_fiscaux:
                                keys3 = '(id_element_fiscal,cd_efisc,vl_efisc,irep_efisc,id_formulaire)'
                                vals3 = "('%s','%s','%s','%s','%s')"%(k,ef['cd_efisc'],ef['vl_efisc'],ef['irep_efisc'],j)
                                sql_cmd = 'INSERT INTO mlrpreremp.element_fiscal '+keys3+' VALUES'+vals3 + ";\n"
                                all_sql.append(sql_cmd)
                                k+=1
                        j+=1
                i+=1
    sql_final= ""
    for item in all_sql:
        #print(item.replace("'Null'",'null'))
        sql_final+=item.replace("'Null'",'null')

    #print(sql_cmd)
    truncate_init = """
    CREATE OR REPLACE FUNCTION mlrpreremp.truncate_tables() RETURNS void AS $$
	DECLARE
    statements CURSOR FOR
        SELECT tablename FROM pg_tables
        WHERE  schemaname = 'mlrpreremp' AND tablename in ('identification', 'formulaire', 'element_fiscal');
	BEGIN
    FOR stmt IN statements LOOP
        EXECUTE 'TRUNCATE TABLE mlrpreremp.' || quote_ident(stmt.tablename) || ' CASCADE;';
    END LOOP;
	END $$ LANGUAGE plpgsql;

    ALTER FUNCTION mlrpreremp.truncate_tables() OWNER TO admmlr;
    select mlrpreremp.truncate_tables();

    CREATE OR REPLACE FUNCTION get_id_identity(table_ TEXT, schema_ TEXT) RETURNS name 
    LANGUAGE plpgsql 
    AS $$ 
    BEGIN 
    RETURN ( 
    select t.attname 
    from pg_attribute t
    where t.attnum > 0
    and t.attrelid in (select oid from pg_class where relname = table_ and relnamespace in (select oid from pg_namespace where nspname = schema_)) and attidentity != ''); END $$;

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
    table_schema_curr = 'mlrpreremp'; 
    FOR row_results IN 
    SELECT table_name FROM information_schema.tables WHERE table_schema=table_schema_curr 
    LOOP 
    call alter_identity(row_results.table_name, table_schema_curr); 
    END LOOP; 
    END$$;

    """
    list_tables_treated = ['identification','formulaire','element_fiscal']
    tables_list = str(list_tables_treated).replace('[','(').replace(']',')')
    truncate_tables = truncate_init.format(tables_list=tables_list)
    if sql_final.strip():
        data = truncate_tables +'\n'+sql_final
    else:
        data = ''

    return data

if __name__ == '__main__':
    ODS_NAME = u'fichierMaitreAPI01_PR.ods'
    #data = read_ods_preremplissage(ODS_NAME,'24bis')
    data = read_ods_preremplissage(ODS_NAME)
    f = open("insert_preremplissage.sql", 'w')
    f.write(data)
    f.close()
