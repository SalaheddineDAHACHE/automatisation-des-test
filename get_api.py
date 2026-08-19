# -*- coding: utf-8 -*-
import requests
import urllib3
import tarfile
urllib3.disable_warnings(category=urllib3.exceptions.InsecureRequestWarning)
import os
from os import listdir
from os.path import isfile, join
import json
import xml.etree.ElementTree as ET
from datetime import datetime
import re
from os import rename, listdir
#from pypdf import PdfReader
import hashlib
import base64
from email.header import Header, decode_header, make_header
import psycopg2
import pandas as pd
import os
import re
import shutil


headers_dev = {"Authorization": "Bearer eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiI2MDEiLCJ1dWlkIjoiOWViYWI3OTAtOGU3MS00MjczLTg5YTUtZGFlMjg4ODUwN2I1IiwicGVybWlzc2lvbnMiOiJSRUFEX1dSSVRFIiwiaWF0IjoxNzU3MzQ0MDg3LCJleHAiOjE3ODg4MjU2MDB9.bL0N5pbtZmeMNOcpofQY6dr1bdS0gpq-D1A033fmEM83W8vIhDzHb7zgnujK0uZ3haiD5avGLZxZilcTkzvuOw"}

headers = {"Accept":"application/json","Content-Type":"application/json","Authorization": "Bearer eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiI2MDEiLCJ1dWlkIjoiYjc4NDlmNzEtMGQ5My00ODZlLTkyOTQtMDVjMjJhYjU3MzBkIiwicGVybWlzc2lvbnMiOiJSRUFEX1dSSVRFIiwiaWF0IjoxNzY1NTI5NjAwLCJleHAiOjE3OTcwMzM2MDB9.KzOAXyvxA6hULFtIUZy1I-ZjeIRsDNqPK20nn72YYzuuV3NliGaoeYmdZh7wa5tcZcHTbzGdlWKsZO2ka10KkA"}




def iteration_json_sql_v2(conn, json_object, json_object_name,
                       json_object_parent=None, json_object_parent_name=None,
                       column_cache=None):

    # [FIX] Initialisation du cache colonnes une seule fois au premier appel
    # Evite de requêter INFORMATION_SCHEMA à chaque nœud du template
    if column_cache is None:
        column_cache = {}

    is_est_a_supprimer = "estASupprimer" in json_object

    print("JSON:", json_object)
    print("PARENT:", json_object_parent)

    table_name = json_object["table"]

    with conn.cursor() as cursor:

        # ------------------------
        # Colonnes (PostgreSQL) — avec cache
        # ------------------------
        # [FIX] On ne requête INFORMATION_SCHEMA que si la table n'est pas encore en cache
        if table_name not in column_cache:
            cursor.execute("""
                SELECT column_name
                FROM information_schema.columns
                WHERE table_name = %s
                ORDER BY ordinal_position
            """, (table_name,))
            column_cache[table_name] = [row[0] for row in cursor.fetchall()]
            print(f"[CACHE] Colonnes chargées pour '{table_name}' : {column_cache[table_name]}")
        else:
            print(f"[CACHE] Colonnes '{table_name}' récupérées depuis le cache")

        data_names = column_cache[table_name]

        # ------------------------
        # Requête principale
        # ------------------------
        query = f"SELECT * FROM {table_name}"
        params = []

        if "identifiantParent" in json_object and isinstance(json_object_parent, dict):
            id_parent_key = json_object["identifiantParent"]
            id_parent_value = json_object_parent.get(id_parent_key)

            if id_parent_value is not None:
                query += f" WHERE {id_parent_key} = %s"
                params.append(id_parent_value)

        print("SQL:", query, params)

        cursor.execute(query, params)
        rows = cursor.fetchall()

    # ------------------------
    # Transformation
    # ------------------------

    if json_object["type"] == "dic":
        new_dic = {}

        if rows:
            for name, value in zip(data_names, rows[0]):
                new_dic[name] = value

    elif json_object["type"] == "list":
        new_list = []

        for row in rows:
            new_dic = dict(zip(data_names, row))
            new_list.append(new_dic)

        # ------------------------
        # Récursivité (LIST)
        # ------------------------

        list_updated = []

        for iteration in new_list:
            for element in json_object:
                if element not in ['table', 'identifiant', 'identifiantParent', 'type', 'estASupprimer']:

                    # [FIX] Appel récursif vers _v2 (et non l'ancienne version) + propagation du cache
                    child = iteration_json_sql_v2(
                        conn,
                        json_object[element],
                        element,
                        iteration,
                        column_cache=column_cache
                    )
                    iteration[element] = child

            list_updated.append(iteration)

        return list_updated

    # ------------------------
    # Récursivité (DICT)
    # ------------------------

    else:
        for element in json_object:
            if element not in ['table', 'identifiant', 'identifiantParent', 'type', 'estASupprimer']:

                # [FIX] Appel récursif vers _v2 (et non l'ancienne version) + propagation du cache
                child = iteration_json_sql_v2(
                    conn,
                    json_object[element],
                    element,
                    new_dic,
                    column_cache=column_cache
                )
                new_dic[element] = child

        return new_dic


def organiser_les_os_preremplissage(list_des_expreg,path_os_interne,path_dest):
    for expreg in list_des_expreg:
        regexIdentification = expreg['regexIdentification']
        #print(regexIdentification)
        typeComparaison =  expreg['typeComparaison']
        regexIdentification_API = r'EPRO_OS004_([\s\S])+.txt|log_requete_apipre([\s\S])+.json|log_reponse_apipre([\s\S])+.json'
        dirout = ''
        for filename in os.listdir(path_os_interne):
            #print (path_os_interne, filename)
            print("1-",filename,regexIdentification)
            for expreg2 in list_des_expreg:
                regexIdentification2 = expreg2['regexIdentification']
                typeComparaison =  expreg2['typeComparaison']
                if re.match(regexIdentification2, filename):
                    print("2-",filename)
                    if not re.match(regexIdentification_API, filename):
                        dirout = path_dest+"/"+typeComparaison+"/log_API/"
                    else:
                        dirout = path_dest+"/"+typeComparaison+"/log_OS_interne/"
                    if not os.path.exists(dirout):
                        os.makedirs(dirout)
                    
                    print(dirout)
                    print(filename)

                    shutil.move(os.path.join(path_os_interne, filename), dirout)




def organiser_les_os_manpe(list_des_expreg,path_os_interne,path_dest):
    for expreg in list_des_expreg:
        regexIdentification = expreg['regexIdentification']
        typeComparaison =  expreg['typeComparaison']
        regexIdentification_API = r'log_entete_([\s\S])+.json|log_reponse_([\s\S])+([\s\S])+.json'
        for filename in os.listdir(path_os_interne):
            if re.match(regexIdentification, filename):
                if re.match(regexIdentification_API, filename):
                    dirout = path_dest+"/"+typeComparaison+"/log_API/"
                else:
                    dirout = path_dest+"/"+typeComparaison+"/log_OS_interne/"
                if not os.path.exists(dirout):
                    os.makedirs(dirout)
                    
                shutil.move(os.path.join(path_os_interne, filename), dirout)


def organiser_les_os_cpe(list_des_expreg,path_os_interne,path_dest):
    for expreg in list_des_expreg:
        regexIdentification = expreg['regexIdentification']
        typeComparaison =  expreg['typeComparaison']
        regexIdentification_API = r'log_entete_http([\s\S])+.json|log_reponse_([\s\S])+([\s\S])+.json|log_requete_([\s\S])+.json'
        for filename in os.listdir(path_os_interne):
            if re.match(regexIdentification, filename):
                if re.match(regexIdentification_API, filename):
                    dirout = path_dest+"/"+typeComparaison+"/log_API/"
                else:
                    dirout = path_dest+"/"+typeComparaison+"/log_OS_interne/"
                if not os.path.exists(dirout):
                    os.makedirs(dirout)
                    
                shutil.move(os.path.join(path_os_interne, filename), dirout)




def change_save_tnr_parameter(id_execution):
    endpoint = "https://squash1-cloud11.appli.dgfip/squash/api/rest/latest/executions/"+str(id_execution)
    d = requests.get(endpoint, headers=headers,verify=False).json()
    exec_name = d['name']
    test_plan_item = d['test_plan_item']['_links']['self']['href']
    d = requests.get(test_plan_item, headers=headers,verify=False).json()
    iteration = d['iteration']['_links']['self']['href']
    iteration_name = d['iteration']['name']
    iteration_id = d['iteration']['id']
    referenced_test_case = d['referenced_test_case']
    referenced_dataset = d['referenced_dataset']
    test_case_id = referenced_test_case['id']
    test_case_name = referenced_test_case['name']
    test_case_reference = referenced_test_case['reference']
    dataset_id = referenced_dataset['id']
    dataset_name = referenced_dataset['name']
    d2 = requests.get("https://squash1-cloud11.appli.dgfip/squash/api/rest/latest/datasets/"+str(dataset_id), headers=headers,verify=False).json()

    save_tnr = {}
    new_dic = {}
    for item in d2["parameter_values"]:
        if item['parameter_name'] == 'save_tnr':
            item['parameter_value']  = '0'
            save_tnr = item

    new_dic["_type"] = d2["_type"]
    new_dic["parameter_values"] = [save_tnr]
    json_data=json.dumps(new_dic)
    r = requests.patch("https://squash1-cloud11.appli.dgfip/squash/api/rest/latest/datasets/"+str(dataset_id), data=json_data ,headers=headers,verify=False).json()
    return r


def read_csv_into_sql(dbname,user,host,port,password,csv_file,table_name):
    connect_str = "dbname='%s' user='%s' host='%s' port='%s' password='%s'"%(dbname,user,host,port,password)
    conn = psycopg2.connect(connect_str)
    cursor = conn.cursor()   
    f = open(csv_file ,'r')
    data = f.read()
    f.close()
    data = data.replace('"\n','"<<:nl:>>')
    lines = data.split('<<:nl:>>')
    list_val = []
    i=0
    for item in lines:
        line = item.replace("\n",'').replace(",,",',"",').replace('",','"<;>').replace(',"','<;>"').replace("'","`")
        nl = line.split("<;>")
        new_str = ""
        for it in nl:
            if i != 0:
                new_str+=it.replace('"',"'")+','
            else:
                new_str+=it.replace('"',"")+','
        i+=1
        list_val.append(new_str[:-1])
    
    cursor.execute("DROP TABLE IF EXISTS %s;"%table_name)
    temp_table = '''CREATE TABLE %s ('''%table_name
    col = list_val[0].split(',')
    if table_name == 'nomenclature_taric':
        temp_table += col[0] + ' VARCHAR PRIMARY KEY,'
    else: 
        temp_table += col[0] + ' VARCHAR,'
    for item in col[1:-1]:
        temp_table +=item + ' VARCHAR,'
    temp_table += col[-1] + ' VARCHAR );'
    #print (temp_table)
    cursor.execute(temp_table)
    conn.commit()
    all_inserts = "DROP TABLE IF EXISTS %s;\n"%table_name
    all_inserts += temp_table +"\n"
    for item in list_val[1:]:
        if item != "":
            sql = "INSERT INTO "+table_name+" ("+list_val[0]+") values ("+item+");"
            #print(sql)
            all_inserts+="\n"+sql
            cursor.execute(sql)
    f.close()
    conn.commit()
    cursor.close()
    conn.close()
    return all_inserts

def execute_nom_sql_file(dbname,user,host,port,password,sqlfile):
    all_lines="" 
    list_check = ['nomenclature_taric.sql','nomenclature_cana.sql','nomenclature_region.sql','nomenclature_taxe.sql','nomenclature_formulaire.sql','nomenclature_groupe_produit.sql','nomenclature_tarif_regionalise.sql','nomenclature_tarif_regionalise.sql','nomenclature_perimetre_declaratif.sql','nomenclature_perimetre_declaratif_dom.sql','all']
    if sqlfile not in list_check : 
        sqlfile1 = sqlfile
        all_lines="" 
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
    if sqlfile == 'nomenclature_taric.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_taric.sql"
        all_lines = read_csv_into_sql(dbname,user,host,port,password,"nomenclature_taric.sql.csv","nomenclature_taric")
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
        #print(dbname,user,host,port,password,sqlfile1)
        #return all_lines
    if sqlfile == 'nomenclature_cana.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_cana.sql"
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
    if sqlfile == 'nomenclature_region.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_region.sql"
        all_lines = read_csv_into_sql(dbname,user,host,port,password,sqlfile1+'.csv',sqlfile1.replace('.sql',''))
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
        #return all_lines
    if sqlfile == 'nomenclature_taxe.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_taxe.sql"
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
    if sqlfile == 'nomenclature_formulaire.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_formulaire.sql"
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
    if sqlfile == 'nomenclature_groupe_produit.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_groupe_produit.sql"
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
    if sqlfile == 'nomenclature_tarif_regionalise.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_tarif_regionalise.sql"
        all_lines = read_csv_into_sql(dbname,user,host,port,password,sqlfile1+'.csv',sqlfile1.replace('.sql',''))
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
        #return all_lines
    if sqlfile == 'nomenclature_perimetre_declaratif.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_perimetre_declaratif.sql"
        all_lines = read_csv_into_sql(dbname,user,host,port,password,sqlfile1+'.csv',sqlfile1.replace('.sql',''))
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
        #return all_lines
    
    if sqlfile == 'nomenclature_perimetre_declaratif_dom.sql' or sqlfile == 'all':
        sqlfile1 = "nomenclature_perimetre_declaratif_dom.sql"
        all_lines = read_csv_into_sql(dbname,user,host,port,password,sqlfile1+'.csv',sqlfile1.replace('.sql',''))
        execute_sql_file(dbname,user,host,port,password,sqlfile1)
        #return all_lines
    f = open(sqlfile1,"r")
    sql = f.read()
    f.close()
    all_lines += "\n"+sql
    return all_lines

def execute_sql_file(dbname,user,host,port,password,sqlfile,schema=None):
    if schema:
        connect_str = "dbname='%s' user='%s' host='%s' port='%s' password='%s' client_encoding='utf8' options='-c search_path=%s'"%(dbname,user,host,port,password,schema)
    else:
        connect_str = "dbname='%s' user='%s' host='%s' port='%s' password='%s' client_encoding='utf8' "%(dbname,user,host,port,password)

    conn = psycopg2.connect(connect_str)
    cursor = conn.cursor()
    f = open(sqlfile,'rb')
    sql = f.read()
    f.close()
    print(sql)
    cursor.execute(sql.decode("utf-8"))
    conn.commit()
    cursor.close()
    conn.close()



def get_hash_pdf(file_name):
    reader = PdfReader(file_name)
    pages = reader.pages
    pages_hash = []
    lines_hash = []
    for p in pages:
        page = p.extract_text().split('\n')
        list_hash = []
        list_lines = []
        for item in page:
            list_hash.append(hashlib.md5(item.encode('utf-8')).hexdigest())
            list_lines.append({hashlib.md5(item.encode('utf-8')).hexdigest():item})
        list_hash.sort()
        new_str = ""
        for item in list_hash:
            new_str+=item
        compare_hash = hashlib.md5(new_str.encode('utf-8')).hexdigest()
        pages_hash.append(compare_hash)
        lines_hash.append(list_lines)
    str2 = ""
    for p in sorted(pages_hash):
       str2 += p
    return {"hash":str2,"pages_hash":pages_hash,"lines_hash":lines_hash}

def compare_pdf_files(file1,file2):
    h1 = get_hash_pdf(file1)
    h2 = get_hash_pdf(file2)
    number_of_lines_matched = 0
    number_of_lines_not_matched = 0
    if h1['hash'] == h2['hash']:
        print("all lines of files matched")
    else:
        print("files does not matched")
        i = 0
        for p in h1['lines_hash']:
            j=0
            for item in p:
                for k1,v1 in item.items():
                    try:
                        v2 = list(h2['lines_hash'][i][j].values())[0]
                        k2 = list(h2['lines_hash'][i][j].keys())[0]
                        if k2 != k1:
                            number_of_lines_not_matched+=1
                            print("page ",i,",ligne ",j,":",v1, "!=",v2 )
                        else:
                            number_of_lines_matched+=1
                    except:
                        print("page ",i,",ligne ",j,":",v1, "!=" )
                j+=1
            i+=1
        print("lines matched:",number_of_lines_matched,"lines not matched:",number_of_lines_not_matched)
        return {"lines_matched":number_of_lines_matched,"lines_not_matched":number_of_lines_not_matched}
        
def compare_ensudad(path,id_tnr):
    fnames = listdir(path)
    fnames2 = listdir(id_tnr)
    #print(fnames)
    #print(id_tnr)
    #print(fnames2)
    #file_c = fnames[0]
    couples = []
    for fname in fnames:
        if ".pdf" in fname:
            for fname2 in fnames2:
                if fname2[-5:] == fname[-5:]:
                    couples.append({"fname1":fname,"fname2":fname2})
                    break
    list_pdf_compare = []
    for item in couples:        
        out = compare_pdf_files(path+item['fname1'],id_tnr+item['fname2'])
        list_pdf_compare.append({'pdf_file':item['fname1'],"result":out})
    return list_pdf_compare

def exlude_date_from_files(files_dir):
    fnames = listdir(files_dir)
    if len(fnames)>0:
        for f in fnames:
            #if "." not in f:
            files = listdir(files_dir+"/"+f)
            print(files)
            #else:
            #continue

            for fname in files:
                print("fichier avant:",fname)
                list_matches =[r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}',r'\d{4}-\d{2}-\d{2}T\d{2}_\d{2}_\d{2}',r'MOLIERE_EL_\d{8}_\d{4}',r'log_([\s\S])+(_\d{14})_([\s\S])+(.json)'] 
                for m in list_matches:
                    remplacement = ""
                    if m == r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}':
                        remplacement = 'JJ-MM-YYYYThh:mm:ss'
                    if m == r'\d{4}-\d{2}-\d{2}T\d{2}_\d{2}_\d{2}':
                        remplacement = 'YYYY-MM-JJThh_mm_ss'
                    if m == r'MOLIERE_EL_\d{8}_\d{4}':
                        remplacement = 'MOLIERE_EL_YYYYMMJJ_NNNN'
                    
                    #pour le courtier-pe
                    if m == r'log_([\s\S])+(_\d{14})_([\s\S])+(.json)':
                        m = r'_\d{14}_'
                        remplacement = '_AAAAMMJJhhmmss_'
                    #fin de traitement pour le courtier-pe
                    match = re.search(m, fname)
                    try:
                        substr = match.group(0)
                    except:
                        substr = ""
                    if substr != "":
                        new_file_name = fname.replace(substr,remplacement)
                    else:
                        new_file_name = fname.replace(' ','')

                    new_file_name = re.sub(r"\d{2}_\d{2}_\d{2}.csv", "00_00_00.csv",new_file_name)
                    new_file_name = re.sub(r"id_\d+", "id_123456789",new_file_name)
                    if (substr != "") or (new_file_name != fname):
                        try:
                            rename(files_dir+"/"+f+"/"+fname, files_dir+"/"+f+"/"+new_file_name)
                        except:
                            pass
                    
                    print("fichier apres:", new_file_name)
    else:
        print(" no files in directory:",files_dir)


    

def get_smtp_content_from_log(file_name,outdir):
    cc ={}
    mail_content =[]   
    f = open(file_name,'r')
    log_content = f.readlines()
    print(file_name)
    print(log_content)
    f.close()
    j=0
    debut=0
    fin = 0
    for l in log_content:

        if ('220 relai ESMTP mail' in l) or ('220 rt-01-vm-consult-rt.dgfip.finances.gouv.fr ESMTP test' in l) or ('220 rtzn-01-vm-agents-consult-01-prd.dgfip.finances.gouv.fr ESMTP test' in l):
           debut = j
        if '221 2.0.0 Bye' in l:
           fin = j
        j+=1
    
    if debut == fin == 0:
        cc={}
        cc['delivery_message'] = "pas de contenu SMTP"
        cc['message_content']= "pas de contenu SMTP"
        return cc 
    smtp_email_content = log_content[debut:fin]
    list_keywords=['Date', 'From', 'To', 'Cc', 'Message-ID', 'Subject', 'MIME-Version', 'Content-Type', 'Content-Transfer-Encoding']
    if 'EHLO' in smtp_email_content[2] and 'DEBUG SMTP: connected' in smtp_email_content[1]:
        #print("SMTP Server Connecter avec success!" )
        for it in smtp_email_content:
           if 'MAIL FROM:' in it:
              begin = smtp_email_content.index(it)
           if 'QUIT'  in  it:
              end = smtp_email_content.index(it)
        mail_content = smtp_email_content[begin+1:end] 
        begin_ver = mail_content.index('DEBUG SMTP: Verified Addresses\n')
        end_ver = mail_content.index('DATA\n')
        list_email_verefied = [item.split(':')[1].replace(' ','').replace('\n','') for item in mail_content[begin_ver+1:end_ver]]
        b_c = mail_content.index('354 End data with <CR><LF>.<CR><LF>\n')
        e_c= mail_content.index('.\n')
        content = mail_content[b_c+1:e_c]
        prev = ''
        cc={}
        data = ''
        start_c=0
        for l in content:
           l= l[:-1]
           if 'Content-Transfer-Encoding' in l:
              start_c = 1
              i = l.find(':')
              cc['Content-Transfer-Encoding']= l[i+2:].replace('\n','')
           elif start_c == 1:
              data+=l
           else:
              i = l.find(':')
              findit = False
              for item in list_keywords:
                 #print(item,l)
                 if item+':' in l:
                    cc[item]=l[i+2:].replace('\n','')
                    prev = item
                    findit=True
                    break
              if prev != '' and findit == False:
                 cc[prev]+=l
    if mail_content:
        cc['delivery_message'] = mail_content[-1]
    else:
        cc['delivery_message'] = "mail vide"
    #return cc

    #cc['message_content']= data
    #match = re.search(r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}', data)
    #substr = match.group(0)
    
    all_matches = re.findall(r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}',data)
    for m in all_matches:
        data = data.replace(m,"JJ-MM-YYYYThh:mm:ss")
    #if True:
    try:
        str_bas64 = data
        print("1-- ",data)
        end_body = data.find("---")
        print(data[:end_body])
        content = data[:end_body].replace('\n','<;;>').replace(' ','_').replace('==','=')
        h = make_header(decode_header('=?UTF-8?Q?'+content+'?='))
        new_content = str(h).replace('=<;;>','')
        print("2-- ",new_content)
        new_content = new_content.replace('<;;>','\n')
        cc['message_content']= new_content
        #print(data)
        dd = str_bas64[str_bas64.find("attachment;"):].split('\\n\\n')[0].split('=')[1].replace(u'\\u0022',"")
        dd = dd.split('"')
        file_name = new_content[new_content.find('filename=')+len('filename='):new_content.find('.ods')+4]
        base_64 = new_content[new_content.find('.ods')+4:]

        #file_name = dd[1]
        #base_64 = dd[2]
        
        print("file_name: ",file_name)
        coded_string = base_64.replace("\n","").replace("-",'')
        f = open(outdir+"/out_"+file_name,"wb")
        f.write(base64.b64decode(coded_string + '=='))
        f.close()
        cc['attachement_base64'] = coded_string + '=='
        #match = re.search(r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}', file_name)
        #substr = match.group(0)
        cc['attachement_name'] = file_name
        #print(cc['attachement_name'])
        
    #else:
    except:
        print("Entrer dans Except:!")
        content = data.replace('\n','<;;>').replace(' ','_').replace('==','=')
        h = make_header(decode_header('=?UTF-8?Q?'+content+'?='))
        print(str(h))
        new_content = str(h).replace('<;;>','\n')
        print('new_content:',new_content )
        cc['message_content']= new_content
        cc['attachement_base64'] = ""
        cc['attachement_name'] = ""
    match = re.search(r'\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}', cc['Subject'])
    if match:
        substr = match.group(0)
        cc['Subject'] = cc['Subject'].replace(substr,"JJ-MM-YYYYThh:mm:ss")
        #convert utf-8 vers ascii  
        cc['Subject'] = str(make_header(decode_header(cc['Subject'])))

    return cc


def get_tnr_files():
    onlyfiles = [f for f in listdir("data") if isfile(join("data", f))]
    for item in onlyfiles:
        if 'TNR_' in item:
            print (item)
            data = read_json('data/'+item)
            print(data)
    return data

def changer_nom_flux(fichier_xml):
    tree = ET.parse(fichier_xml)
    b = tree.find('EnTete').find('NomFlux')
    new_name_arr=b.text.split('_')
    new_name = new_name_arr[0]+"_"+new_name_arr[1]+"_"+datetime.today().strftime('%Y%m%d')+"_"+new_name_arr[3]
    b.text=new_name
    tree.write(fichier_xml)


def read_json(file_path):
    with open(file_path) as f:
        d = json.load(f)
        #print(d)
    return d

def get_test_of_execution(id_execution,dev=False):
    #get itération test plans
    #endpoint dev
    if dev:
        endpoint = "https://squash-cloud01.dev.dgfip/squash/api/rest/latest/executions/"+str(id_execution)
        d = requests.get(endpoint, headers=headers_dev,verify=False).json()

    #headers = headers_dev
    #endpoint prod
    if not dev:
        endpoint = "https://squash1-cloud11.appli.dgfip/squash/api/rest/latest/executions/"+str(id_execution)
        d = requests.get(endpoint, headers=headers,verify=False).json()
    print(d)
    exec_name = d['name']
    test_plan_item = d['test_plan_item']['_links']['self']['href']
    d = requests.get(test_plan_item, headers=headers,verify=False).json()
    iteration = d['iteration']['_links']['self']['href']
    iteration_name = d['iteration']['name']
    iteration_id = d['iteration']['id']
    referenced_test_case = d['referenced_test_case']
    referenced_dataset = d['referenced_dataset']
    test_case_id = referenced_test_case['id']
    test_case_name = referenced_test_case['name']
    test_case_reference = referenced_test_case['reference']
    dataset_id = referenced_dataset['id']
    dataset_name = referenced_dataset['name']
    
    #print(test_plan_item,iteration)
    d = requests.get(iteration, headers=headers,verify=False).json()
    compign_parent = d["parent"]['_links']['self']['href']
    #print(compign_parent)
    d = requests.get(compign_parent, headers=headers,verify=False).json()
    path = d['path']
    c_name = d['name']
    dir_tnr = str(test_case_id)+"_"+str(dataset_id)
    return {'exceution_id':id_execution,
            'dir_tnr':dir_tnr,
            'exec_name':exec_name,
            'test_case_id':test_case_id,
            'test_case_name':test_case_name,
            'test_case_reference':test_case_reference,
            'dataset_id':dataset_id,
            'dataset_name':dataset_name,
            'iteration_name':iteration_name,
            'iteration_id':iteration_id,
            'c_name':c_name,
            'path':path
            }
            

def download_file(url):
    headers = {"Authorization": "Bearer eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiI2MDEiLCJ1dWlkIjoiZTg5YzJiZTktMDVhMi00MmVkLTlmMWMtODIxNzE1YjE1NWNiIiwicGVybWlzc2lvbnMiOiJSRUFEX1dSSVRFIiwiaWF0IjoxNzM3NDc4NzM1LCJleHAiOjE3NDY0ODk2MDB9.2FBxUDEfRAIJBMiNP1LfvVrEoOSjZiwuuZs6udFnGpQ7lFomvkWQeYWelrI0c1z3EMPKIcj1KrK8m5inD_BS6g"}
    
    local_filename = url.split('/')[-2]+".tar"
    # NOTE the stream=True parameter below
    with requests.get(url,headers=headers,verify=False, stream=True) as r:
        r.raise_for_status()
        with open(local_filename, 'wb') as f:
            for chunk in r.iter_content(chunk_size=8192): 
                # If you have chunk encoded response uncomment if
                # and set chunk_size parameter to None.
                #if chunk: 
                f.write(chunk)
    return local_filename

def get_attachements(id_execution):
    endpoint = "https://squash1-cloud11.appli.dgfip/squash/api/rest/latest/executions/"+str(id_execution)
    headers = {"Authorization": "Bearer eyJhbGciOiJIUzUxMiJ9.eyJzdWIiOiI2MDEiLCJ1dWlkIjoiZTg5YzJiZTktMDVhMi00MmVkLTlmMWMtODIxNzE1YjE1NWNiIiwicGVybWlzc2lvbnMiOiJSRUFEX1dSSVRFIiwiaWF0IjoxNzM3NDc4NzM1LCJleHAiOjE3NDY0ODk2MDB9.2FBxUDEfRAIJBMiNP1LfvVrEoOSjZiwuuZs6udFnGpQ7lFomvkWQeYWelrI0c1z3EMPKIcj1KrK8m5inD_BS6g"}
    data = {}
    d = requests.get(endpoint, data=data, headers=headers,verify=False).json()
    dataset = { "id" : d["id"],
                "name" : d["name"], 
                "execution_order" :d["execution_order"] ,
                "execution_mode" : d["execution_mode"],
                "reference" : d["reference"],
                "dataset_label" :d["dataset_label"] 
                }
    attachements = d['attachments']
    for att in attachements:
        href = att['_links']['self']['href']
        d2 = requests.get(href, data=data, headers=headers,verify=False).json()
        #print(d2['id'],d2['name'],d2['_links']['content']['href'])
        name_att = d2['name']
        id_att = d2['id']
        content_url = d2['_links']['content']['href']
        if '-data.tar' in name_att:
            #file_name = download_file(content_url)
            #print("download_name:",file_name)
            dataset["data_url"] = content_url
            dataset["data_name"] = name_att
    print(dataset)
    return dataset

def extract_data(file_name):
    tar = tarfile.open(file_name)
    tar.extractall()
    tar.close()


if __name__ == '__main__':
    #id_execution = 1212901
    id_execution = input("enter execution id:")
    dataset = get_attachements(id_execution)
    file_name = download_file(dataset['data_url'])
    print("download_name:",file_name)
    extract_data(file_name)
    print("file", file_name,"extracted")
    #list files

    onlyfiles = [f for f in listdir("data") if isfile(join("data", f))]
    for item in onlyfiles:
        if 'TNR_' in item:
            print (item)
            data = read_json('data/'+item)
            print(data)