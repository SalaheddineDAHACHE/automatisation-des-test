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

def read_ods_preremplissage(name_datasheet,id_test='',outfiledir=''):
    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    list_data_sheet = [u'TEST',u'identification',u'formulaire',u'element_fiscal']
    sql_final = ""
    #numid = numid
    list_test_cas = get_dict_from_ods(doc,u'TEST')
    list_treated_id = []
    for testcas in list_test_cas:
        id_cas = testcas['id_cas']
        identification_cas = testcas['identification'] 
        identification_cas_list = identification_cas.split('|')

        list_dict_items = get_dict_from_ods(doc,u'identification')
        #print(list_dict_items)
        all_sql = []
        i=1
        k=1
        j=1
        for ident in list_dict_items:
                #print(ident)
                if (ident['identification'] in identification_cas_list):
                    identification = i#ident['identification']
                    list_formulaires = ident['formulaire'].split('|')
                    keys1 = '(siren,id_ocfi,date_debut_periode,date_fin_periode,groupe_formulaires,date_creation_source,date_maj)'
                    vals1 = "('%s','%s','%s','%s','%s','%s','%s')"%(ident['siren'],ident['id_ocfi'],ident['date_debut_periode'],ident['date_fin_periode'],ident['groupe_formulaires'],ident['date_creation_source'],ident['date_maj'])
                    sql_cmd = 'INSERT INTO mlrpreremp.identification '+keys1+' VALUES'+vals1 + ";\n"
                    all_sql.append(sql_cmd)
                    list_dict_items = get_dict_from_ods(doc,u'formulaire')
                    
                    for item in list_dict_items:
                        if item['formulaire'] in list_formulaires:
                            keys2 = '(num_formulaire,id_identification)'
                            vals2 = "('%s',(SELECT last_value from mlrpreremp.identification_id_identification_seq))"%(item['num_formulaire'])
                            sql_cmd = 'INSERT INTO mlrpreremp.formulaire '+keys2+' VALUES'+vals2 + ";\n"
                            all_sql.append(sql_cmd)
                            #print(list_dict_items['listeElementsFiscaux'])
                            liste_elements_fiscaux = item['element_fiscal'].split('|')
                            list_dict_items = get_dict_from_ods(doc,u'element_fiscal')
                            
                            for ef in list_dict_items:
                                if ef['element_fiscal'] in liste_elements_fiscaux:
                                    keys3 = '(cd_efisc,vl_efisc,irep_efisc,id_formulaire)'
                                    vals3 = "('%s','%s','%s',(SELECT last_value from mlrpreremp.formulaire_id_formulaire_seq))"%(ef['cd_efisc'],ef['vl_efisc'],ef['irep_efisc'])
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

        """
        list_tables_treated = ['identification','formulaire','element_fiscal']
        tables_list = str(list_tables_treated).replace('[','(').replace(']',')')
        truncate_tables = truncate_init.format(tables_list=tables_list)
        if sql_final.strip():
            data = truncate_tables +'\n'+sql_final
        else:
            data = ''
        #id_cas
        #list_treated_id.append(id_cas)
        #TEST.id_cas + ".sql"
        f = open(outfiledir+str(id_cas)+".sql", 'w')
        f.write(data)
        f.close()    

    return list_treated_id
    
if __name__ == '__main__':
    ODS_NAME = u'fichierMaitreAPI01_PR.ods'
    #data = read_ods_preremplissage(ODS_NAME,'24bis')
    data = read_ods_preremplissage(ODS_NAME)
    #f = open("insert_preremplissage.sql", 'w')
    #f.write(data)
    #f.close()
