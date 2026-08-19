from ODSReader import ODSReader
import re
import psycopg2
from datetime import timedelta, date
import pandas as pd


def get_dict_from_ods(doc,sheet_name,numid):
    table = doc.getSheet(sheet_name)
    big_length = 0
    for t in table:
        if len(t)>=big_length:
            big_length = len(t)
    #print(big_length)
    new_ods_list = [] 
    for t in table:
        new_t = t
        if len(t) < big_length:
            i = 0 
            while i<=(big_length-len(t)):
                new_t.append(None)
                i+=1
                #print(big_length-len(t))

        new_ods_list.append(new_t)

    list_dict_items = []
    for item in new_ods_list[1:]:
        j=0
        dict_items = {}
        while j<big_length:
            if j>=len(item):
                dict_items[new_ods_list[0][j]] = None
            else:
                dict_items[new_ods_list[0][j]] = item[j]

            j+=1
        #if numid == dict_items['num-id']:
        list_dict_items.append(dict_items)
    return list_dict_items
def insert_cana():
    sql_cmd = """
    INSERT INTO mlrnom.cana
    (code_cana, libelle, date_debut)
    VALUES
    ('U101', 'Produit destiné à être utilisé comme combustible', '2023-01-01'),
    ('U102', 'Produit destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U103', 'Produit présentant les caractéristiques d’une huile légère', '2023-01-01'),
    ('U104', 'Présentant les caractéristiques d’une huile moyenne', '2023-01-01'),
    ('U105', 'Produit présentant les caractéristiques d’une huile légère et destiné à être utilisé comme combustible', '2023-01-01'),
    ('U106', 'Produit présentant les caractéristiques d’une huile moyenne et destiné à être utilisé comme combustible', '2023-01-01'),
    ('U107', 'Produit présentant les caractéristiques d’une huile lourde et destiné à être utilisé comme combustible', '2023-01-01'),
    ('U108', 'Produit présentant les caractéristiques d’une huile légère et destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U109', 'Produit présentant les caractéristiques d’une huile moyenne et destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U110', 'Produit présentant les caractéristiques d’une huile lourde et destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U111', 'Produits destinés à être utilisé autrement que comme carburants ou combustibles', '2023-01-01'),
    ('U112', 'Produit destiné à être utilisé comme carburant ou combustible', '2023-01-01'),
    ('U113', 'Essences soumises à TICPE régionalisée', '2023-01-01'),
    ('U114', 'Produit d’une teneur en plomb n’excedant pas 0,005 g par litre et contenant un additif antirécession de soupape (ARS) à base de potassium ou contenant tout autre additif reconnu de qualité équivalente dans un autre EM de l’EEE et destiné à être utilisé comme carburant', '2023-01-01'),
    ('U115', 'Produit destiné à être utilisé dans le cadre de la construction, du développement, de la mise au point, des essais ou de l’entretien des aéronefs commerciaux et de leurs moteurs', '2023-01-01'),
    ('U118', 'Produit destiné à être utilisé comme carburant', '2023-01-01'),
    ('U125', 'Produit destiné à être utilisé dans le cadre de la construction, du développement, de la mise au point, des essais ou de l’entretien des navires commerciaux et de leurs moteurs', '2023-01-01'),
    ('U135', 'Produit destiné à être utilisé autrement que comme carburant', '2023-01-01'),
    ('U137', 'Cires de pétrole ou de minéraux bitumineux destiné à être utilisé comme combustible', '2023-01-01'),
    ('U138', 'Paraffine et résidus paraffineux destiné à être utilisé comme combustible', '2023-01-01'),
    ('U141', 'Produit destiné à être incorporé dans du supercarburant des positions 2710 12 45 et 2710 12 49 ne contenant pas un additif anti-récession de soupape (ARS) à base de potassium ou tout autre additif reconnu de qualité équivalente dans un autre EM de l’EEE.', '2023-01-01'),
    ('U142', 'Produit destiné à être incorporé dans des carburants ou combustibles autre que le supercarburant des positions 2710 12 45 et 2710 12 49 ne contenant pas un additif anti-récession de soupape (ARS) à base de potassium ou tout autre additif reconnu de qualité équivalente dans un autre EM de l’EEE', '2023-01-01'),
    ('U145', 'Émulsion d’eau dans du gazole stabilisée par des agents tensioactifs, dont la teneur en eau est égale ou supérieure à 7% en volume sans dépasser 20% en volume, autre, destinées à un usage autre que carburant ou combustible', '2023-01-01'),
    ('U146', 'Autres qu’émulsions d’eau dans du gazole stabilisée par des agents tensioactifs, dont la teneur en eau est égale ou supérieure à 7 % en volume sans dépasser 20 % en volume, destinés à un usage combustible', '2023-01-01'),
    ('U147', 'Produit destiné à être incorporé dans du gazole de la position 2710 19 43 autre que sous conditions d’emploi', '2023-01-01'),
    ('U148', 'Produit destiné à être incorporé dans des carburants ou combustibles qui ne sont ni les supercarburants des positions 2710 12 45 et 2710 12 49 ne contenant pas un additif anti-récession de soupape (ARS) à base de potassium ou tout autre additif reconnu de qualité équivalent dans un autre EM de l’EEE, ni le gazole de la position 2710 19 43 autre que sous conditions d’emploi.', '2023-01-01'),
    ('U152', 'E85 superéthanol produit composé d’un minimum de 65 % d’alcool éthylique et d’un minimum de 15 % de supercarburant et destiné à être utilisé comme carburant', '2023-01-01'),
    ('U159', 'Carburant pour moteurs d’avion, utilisé comme carburant ou combustible à bord des aéronefs de tourisme privé', '2023-01-01'),
    ('U161', 'Carburant pour moteurs d’avion, utilisé comme carburant ou combustible à bord des aéronefs, à l’exclusion des aéronefs de tourisme privé', '2023-01-01'),
    ('U168', 'Produit faisant l’objet d’un double usage', '2023-01-01'),
    ('U169', 'Produit utilisé dans un procédé de fabrication de produits minéraux non métalliques', '2023-01-01'),
    ('U170', 'Produit destiné à être utilisé pour la navigation maritime, y compris la pêche, autre qu’à bord de bateaux de plaisance privés', '2023-01-01'),
    ('U171', 'Produit destiné à être utilisé pour la production d’électricité', '2023-01-01'),
    ('U172', 'Supercarburant E10', '2023-01-01'),
    ('U173', 'GNR', '2023-01-01'),
    ('U175', 'Produit destiné à être utilisé comme carburant ou combustible pour la navigation sur les eaux intérieures autre que la navigation de plaisance privée', '2023-01-01'),
    ('U176', 'Carburant « Diplo » art.158 septies', '2023-01-01'),
    ('U181', 'Carburant destiné aux moteurs fixes d’Electricité de France', '2023-01-01'),
    ('U182', 'Carburant destiné aux moteurs fixes autres que ceux d’EDF', '2023-01-01'),
    ('U183', 'Gazole destiné à l’alimentation de chaudières à vapeur à usage professionnel destinées aux entreprises exerçant une activité reprise entre les codes 10.1 et 11.0 ou au code 96.01A de la nomenclature d’activité française', '2023-01-01'),
    ('U184', 'Produit énuméré à l’annexe I du décret du 17 juin 1999 modifié pris pour l’application de la taxe générale sur les activités polluantes et destiné à être utilisé comme carburant ou combustible', '2023-01-01'),
    ('U185', 'Produit non repris à l’annexe I du décret du 17 juin 1999 modifié pris pour l’application de la taxe générale sur les activités polluantes et destiné à être utilisé comme carburant ou combustible.', '2023-01-01'),
    ('U186', 'Produit énuméré à l’annexe I du décret du 17 juin 1999 modifié pris pour l’application de la taxe générale sur les activités polluantes et destiné à être utilisé autrement que comme carburant ou combustible', '2023-01-01'),
    ('U187', 'Produit non repris à l’annexe I du décret du 17 juin 1999 modifié pris pour l’application de la taxe générale sur les activités polluantes et destiné à être utilisé autrement que comme carburant ou combustible', '2023-01-01'),
    ('U188', 'Cires de pétrole ou de minéraux bitumineux destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U189', 'Paraffine et résidus paraffineux destiné à être utilisé autrement que comme combustible', '2023-01-01'),
    ('U191', 'B100', '2023-01-01'),
    ('U200', 'Gazoles consommés pour les besoins de la traction des engins transportant des personnes ou des marchandises sur le réseau ferroviaire au sens de l’article L. 2122-1 du code des transports', '2023-01-01'),
    ('U819', 'Carburant ED95 constitué d’un mélange d’au minimum 90 % d’alcool éthylique d’origine agricole, d’eau et d’additifs favorisant l’auto-inflammation et la lubrification, destiné à l’alimentation de moteurs thermiques à allumage par compression', '2023-01-01'),
    -- ISOPE-DOM Seulement
    ('U165', 'Produit destiné à être utilisé comme carburant par des exploitants agricoles ou des pêcheurs professionnels', '2023-01-01'),
    ('U174', 'FOD', '2023-01-01'),
    ('U177', 'Produit destiné aux navires de pêche', '2023-01-01'),
    ('U178', 'Produit destiné aux navires des compagnies maritimes', '2023-01-01'),
    ('U179', 'Produit destiné à des bateaux exonérés à titre exceptionnel', '2023-01-01'),
    ('U180', 'Carburant destiné aux agriculteurs et forestiers', '2023-01-01'),
    ('U192', 'Carburant destiné à l’alimentation des équipements nautiques de la station de pilotage maritime des ports et rivières de Guyane et des équipements nécessaires aux opérations de pilotage, de remorquage et de lamanage', '2023-01-01'),
    ('U193', 'Produit destiné à un usage de carburant pour l’alimentation des embarcations en charge du dragage des chenaux des ports de Guyane', '2023-01-01'),
    ('U194', 'Carburant destiné aux navires de pêche ou à l’alimentation de moyens nautiques utilisés par les opérateurs touristiques dans le domaine fluvial ou maritime (excursions, parcours découvertes, activités sportives', '2023-01-01'),
    -- Source: BOD DetT octobre 2024.pdf
    ('U136', 'Produit comprimé et destiné à être utilisé comme carburant', '2024-10-01'),
    ('U164', 'Produit destiné à être utilisé comme carburant par des collectivités territoriales ou par leurs groupements', '2024-10-01'),
    ('U820', 'Gazoles destinés à être utilisés pour les besoins de travaux agricoles aux sens de l’article L. 722-2 du code rural et de la pêche maritime et/ou de travaux forestiers au sens de l’article L. 722-3 du même code.', '2024-10-01'),
    ('U199', 'Produit non repris à l’annexe I du décret du 17 juin 1999 modifié pris pour l’application de la taxe générale sur les activités polluantes.', '2024-10-01');
    """
    return [sql_cmd]

def insert_group_produit():
    #SET search_path TO mlrnom;
    sql_cmd =""" 
            -- Source: www.legifrance.gouv.fr
            INSERT INTO mlrnom.groupe_produit
                (libelle_court, libelle_long, date_debut)
            VALUES
                -- Code des impositions sur les biens et services (2024-12-04)
                -- Article L312-35
                ('G', 'Gazoles', '2024-01-01'),
                ('CA', 'Carburéacteurs', '2024-01-01'),
                ('SP95/SP98', 'Essences', '2024-01-01'),
                ('GPL', 'Gaz de pétrole liquéfiés carburant', '2024-01-01'),
                ('GNC', 'Gaz naturels carburant', '2024-01-01'),
                -- Ajouté arbitrairement pour permettre l’import des tarifs régionalisés
                ('E10', 'E10', '1970-01-01'),
                -- Article L312-36
                ('CH', 'Charbons', '2024-01-01'),
                ('FL', 'Fiouls lourds', '2024-01-01'),
                ('FD', 'Fiouls domestiques', '2024-01-01'),
                ('PL', 'Pétroles lampants', '2024-01-01'),
                ('GPLC', 'Gaz de pétrole liquéfiés combustible', '2024-01-01'),
                ('GNCO', 'Gaz naturels combustible', '2024-01-01'),
                -- Article L312-37
                ('MA', 'Ménages et assimilés', '2023-01-01'),
                ('PME', 'Petites et moyennes entreprises', '2023-01-01'),
                ('HP', 'Haute puissance', '2023-01-01');
                -- Article L312-79
            """
    return [sql_cmd]
def insert_formulaire():
    sql_cmd ="""
    INSERT INTO mlrnom.formulaire
    (code_ndoc, libelle)
    VALUES
        ('PPE-SG', 'Accise sur les énergies - Déclaration unique SG (Supercarburants et Gazoles)'),
        ('PPE-AH', 'Accise sur les énergies - Déclaration unique AH (Autres Huiles)'),
        ('PPE-OM', 'Accise sur les énergies - Déclaration des produits énergétiques dans les départements et régions d’Outre-mer'),
        ('PPE-DCAQ', 'Accise sur les énergies - Déclaration complémentaire sur les ventes de carburants en acquitté'),
        ('PPE-RSS', 'Accise sur les énergies - Déclaration de reprise sur stocks');
    """
    return [sql_cmd]

def insert_taxe():
    sql_cmd = """INSERT INTO mlrnom.taxe
            (code_taxe, libelle)
        VALUES
            ('TICPE', 'Taxe intérieure de consommation sur les produits énergétiques (TICPE)'),
            ('VF_TVA', 'Valeur forfaitaire imposable à la TVA hors droits et taxes'),
            ('CPSSP', 'Rémunération du Comité Professionel des Stocks Stratégiques Pétroliers'),
            ('TVAI', 'Taxe sur la valeur ajoutée à l’importation'),
            ('TVAP', 'Taxe sur la valeur ajouteée pétrolière');

        INSERT INTO mlrnom.taxe
            (code_taxe, libelle, complement)
        VALUES
            ('TSC', 'Fraction perçue en outre-mer sur les produits énergétiques', 'Martinique'),
            ('TSC', 'Fraction perçue en outre-mer sur les produits énergétiques', 'Guadeloupe'),
            ('TSC', 'Fraction perçue en outre-mer sur les produits énergétiques', 'Guyane'),
            ('TSC', 'Fraction perçue en outre-mer sur les produits énergétiques', 'La Réunion'),
            ('TSC', 'Fraction perçue en outre-mer sur les produits énergétiques', 'Mayotte');
    """
    return [sql_cmd]



def insert_taric_old(filename):
    #data = pd.ExcelFile(filename)
    data = pd.read_excel(filename, sheet_name='Sheet1')
    dic_data = data.to_dict()
    i=0
    list_insert = []
    while i<len(dic_data['Goods code']):
        code_taric_fr = str(dic_data['Goods code'][i]).replace(' ','')
        date_debut = dic_data['Start date'][i]

        date_fin = dic_data['End date'][i]
        if str(date_fin) == 'nan':
            date_fin = 'null'
        langauage = dic_data['Language'][i]
        profondeur = len(str(dic_data['Indent'][i]).replace(' ',''))
        libelle = str(dic_data['Description'][i]).replace("'","`")
        date_maj = dic_data['Start date'][i]
        date_fin = '2024-10-01'
        sql_insert = "INSERT INTO mlrnom.taric(code_taric_fr, libelle, profondeur, date_debut, date_fin, date_maj) select '%s', '%s', %d, '%s', %s, '%s'  WHERE NOT EXISTS  ( select code_taric_fr from mlrnom.taric where code_taric_fr='%s');"%(code_taric_fr,libelle,profondeur,date_debut,date_fin,date_maj,code_taric_fr)
        #print(sql_insert)
        i+=1
        list_insert.append(sql_insert)
    return list_insert

def insert_taric(filename):
    #data = pd.ExcelFile(filename)
    data = pd.read_excel(filename, sheet_name='Sheet1')
    dic_data = data.to_dict()
    i=0
    list_insert = []
    while i<len(dic_data['Goods code']):
        code_taric_fr = str(dic_data['Goods code'][i]).replace(' ','')
        date_debut = dic_data['Start date'][i]

        date_fin = dic_data['End date'][i]
        if str(date_fin) == 'nan':
            date_fin = 'null'
        #date_fin = '2025-10-01'
        langauage = dic_data['Language'][i]
        profondeur = len(str(dic_data['Indent'][i]).replace(' ',''))
        libelle = str(dic_data['Description'][i]).replace("'","`")
        date_maj = dic_data['Descr. start date'][i]
        sql_insert = "INSERT INTO mlrnom.taric(code_taric_fr, libelle, profondeur, date_debut, date_fin, date_maj) VALUES ('%s', '%s', %d, '%s', %s, '%s');"%(code_taric_fr,libelle,profondeur,date_debut,date_fin,date_maj)
        #print(sql_insert)
        i+=1
        list_insert.append(sql_insert)
    return list_insert

def insert_tarif_regionaux(filename):
    #data = pd.ExcelFile(filename)
    data = pd.read_excel(filename, sheet_name='recette_man_tarifs_regionaux')
    dic_data = data.to_dict()
    i=0
    list_insert = []
    list_sql = []
    while i<len(dic_data['code_region']):
        code_region = dic_data['code_region'][i]
        libelle = str(dic_data['libelle'][i]).replace(' ','')
        date_debut = dic_data['date_debut'][i]
        Reg1 = str(dic_data['Reg1'][i]).replace(',','.')
        Reg2 = str(dic_data['Reg2'][i]).replace(',','.')
        Reg3 = str(dic_data['Reg3'][i]).replace(',','.')
        date_fin1 = str(dic_data['date_debut'][i]).split(' ')
        date_fin1 = date_fin1[0].replace('/','')
        if i != 0 and code_region == dic_data['code_region'][i-1]:
            date_fin1 = str(dic_data['date_debut'][i-1]).split(' ')
            date_fin1 = date_fin1[0].replace('/','')
            #y,m,d = date_fin.split(' ')[0].split('-')
            #print(int(d),int(m),int(y))
            #print(date_fin1)

            y,m,d = date_fin1.split('-')
            start_date = date(int(y), int(m), int(d))
            date_fin = start_date - timedelta(1)
            month = str(date_fin.month)
            day = str(date_fin.day)
            if len(str(date_fin.month)) == 1:
                month = '0'+str(date_fin.month)
            if len(str(date_fin.day)) == 1:
                day = '0'+str(date_fin.day)
            date_fin = str(date_fin.year)+'-'+month+'-'+day
        else:
            date_fin1 = str(dic_data['date_debut'][i]).split(' ')
            date_fin1 = date_fin1[0].replace('/','')
            date_fin = 'null'
        if date_fin == 'null':
            sql_insert1 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg1,dic_data['date_debut'][i],code_region,'Gazoles')
            #print(sql_insert1)
            sql_insert2 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg2,dic_data['date_debut'][i],code_region,'Essences')
            sql_insert3 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg3,dic_data['date_debut'][i],code_region,'E10')
        else:
            sql_insert1 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,date_fin,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s','%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg1,dic_data['date_debut'][i],date_fin,code_region,'Gazoles')
            sql_insert2 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,date_fin,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s','%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg2,dic_data['date_debut'][i],date_fin,code_region,'Essences')
            sql_insert3 = """INSERT INTO mlrnom.tarif_regionalise (tarif, date_debut,date_fin,id_taxe, id_region, id_groupe_produit) 
                VALUES (%s,'%s','%s',(select id_taxe from mlrnom.taxe where code_taxe = 'TICPE'),
                    (select id_region from mlrnom.n_region where code_region = '%s'),
                    (select id_groupe_produit from mlrnom.groupe_produit where libelle_long='%s'));"""%(Reg3,dic_data['date_debut'][i],date_fin,code_region,'E10')
        list_sql.append(sql_insert1)
        list_sql.append(sql_insert2)
        list_sql.append(sql_insert3)
        #print(sql_insert1)
        #print(sql_insert2)
        #print(sql_insert3)
        i+=1
    return list_sql

def read_ods_nomenclature(name_datasheet,numid):
    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    list_data_sheet = [u'recette_man_metropole']
    list_dict_items = get_dict_from_ods(doc,u'recette_man_metropole','')    
    return list_dict_items

def read_ods_nomenclature_dom(name_datasheet,numid):
    doc = ODSReader(name_datasheet, clonespannedcolumns=True)
    list_data_sheet = [u'recette_man_dom']
    list_dict_items = get_dict_from_ods(doc,u'recette_man_dom','')    
    return list_dict_items

def calculate_previous_date(date_):
    y,m,d = date_.split('-')
    start_date = date(int(y), int(m), int(d))
    date_fin = start_date - timedelta(1)
    month = str(date_fin.month)
    day = str(date_fin.day)
    if len(str(date_fin.month)) == 1:
        month = '0'+str(date_fin.month)
    if len(str(date_fin.day)) == 1:
        day = '0'+str(date_fin.day)
    date_fin = str(date_fin.year)+'-'+month+'-'+day
    return date_fin

def convert_to_tarif(s):
    match = re.match(r'^\d+,\d+$',s)
    if match and match.group(0):
        s= s.replace(',','.')
        return s
    else:
        match = re.match(r'^\d+$',s)
        if match and match.group(0):
            return s
        else:
            return 'null'

def convert_to_type_tarif(s):
    match = re.match(r'^\d+(,\d+)?$',s)
    if match:
        return 'VF'
    else:
        if s in ['Ex','Ex.','Ex. ']:
            return 'EX'
        elif re.match(r'^Equ',s):
            return 'EQU'
        elif s in ['Equ','EQU.','Equ. ']:
            return 'EQU'
        elif re.match(r'^Rég',s):
            return 'REG'
        elif re.match(r'^REG',s):
            return 'REG'
        elif re.match(r'VR',s):
            return 'VR'
        elif re.match(r'^Equ',s):
            return 'EQU'
        elif s in ['-','_']:
            return 'null'
        else:
            return 'ERROR'




def convert_reg_to_id_groupe_produit(s):
    v = ''
    if 'Rég1' == s:
        v = 'G'
    if 'Rég2' == s:
        v = 'SP95/SP98'
    if 'Rég3' == s:
        v = 'E10'
    if v != '':
        sql = "select id_groupe_produit from mlrnom.groupe_produit where libelle_court = '%s'"%(v)
    else:
        sql = ''

    return sql

def insert_access_formulaire(ligne):
    code_taric_fr = ligne['taric']
    code_cana = ligne['cana']
    date_debut = ligne['date_debut']
    date_fin = ligne['date_fin']
    if str(date_fin) == 'None':
        date_fin = 'null'
    list_code_ndoc = ['PPE-SG','PPE-AH','PPE-OM','PPE-DCAQ','PPE-RSS']
    list_insert_access_formulaire = []
    #for code_ndoc in list_code_ndoc:
    if str(ligne['sg']).lower() == 'x':
        code_ndoc = 'PPE-SG'
        if date_fin != 'null':
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut,date_fin)
        else:
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut)
        #print(sql_insert_formulaire)
        list_insert_access_formulaire.append(sql_insert_formulaire)
    if str(ligne['ah']).lower() == 'x':
        code_ndoc = 'PPE-AH'
        if date_fin != 'null':
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut,date_fin)
        else:
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut)
        #print(sql_insert_formulaire)
        list_insert_access_formulaire.append(sql_insert_formulaire)
    if str(ligne['om']).lower() == 'x':
        code_ndoc = 'PPE-OM'
        if date_fin != 'null':
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut,date_fin)
        else:
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut)
        #print(sql_insert_formulaire)
        list_insert_access_formulaire.append(sql_insert_formulaire)
    if str(ligne['dcaq']).lower() == 'x':
        code_ndoc = 'PPE-DCAQ'
        if date_fin != 'null':
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut,date_fin)
        else:
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut)
        #print(sql_insert_formulaire)
        list_insert_access_formulaire.append(sql_insert_formulaire)
    if str(ligne['rss']).lower() == 'x':
        code_ndoc = 'PPE-RSS'
        if date_fin != 'null':
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut,date_fin)
        else:
            sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) ORDER BY id_taric_cana DESC LIMIT 1), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,code_ndoc,date_debut)
        #print(sql_insert_formulaire)
        list_insert_access_formulaire.append(sql_insert_formulaire)
    return list_insert_access_formulaire

def insert_access_formulaire_dom(ligne):
    code_taric_fr = ligne['taric']
    code_cana = ligne['cana']
    date_debut = ligne['date_debut']
    date_fin = ligne['date_fin']
    list_code_ndoc = ['PPE-OM']
    list_insert_access_formulaire = []
    #for code_ndoc in list_code_ndoc:
    code_ndoc = 'PPE-OM'
    if str(date_fin) == 'None':
        date_fin = 'null'
    if date_fin != 'null':
        #select * from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = 2710194323 and code_taric_fr % 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = 'U118') AND daterange(date_debut, date_fin, '[]') && daterange('2025-01-01', '2025-03-16', '[]');
        sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut, date_fin) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s') AND daterange(date_debut, date_fin, '[]') && daterange('%s', '%s', '[]')), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s','%s');"%(code_taric_fr,'%',code_cana,date_debut,date_fin,code_ndoc,date_debut,date_fin)
        print(sql_insert_formulaire)
    else:
        sql_insert_formulaire = "INSERT INTO mlrnom.acces_formulaire (id_taric_cana, id_formulaire, date_debut) VALUES ((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s') AND date_debut='%s' and date_fin is null), (SELECT id_formulaire FROM formulaire WHERE code_ndoc = '%s'),'%s');"%(code_taric_fr,'%',code_cana,ligne['date_debut'],code_ndoc,ligne['date_debut'])
    #print(sql_insert_formulaire)
    list_insert_access_formulaire.append(sql_insert_formulaire)
    
    return list_insert_access_formulaire

def insert_tsc_dom(ligne):
    code_taric_fr = ligne['taric']
    code_cana = ligne['cana']
    

    list_columns = ['Martinique','Guadeloupe','Guyane','La Réunion','Mayotte']
    list_insert = []
    #print('-------------------------------------tctt---------------------------')
    for item in list_columns:
        if item == 'Martinique':
            code_taxe = 'TSC'
            code_region = '02'
        if item == 'Guadeloupe':
            code_taxe = 'TSC'
            code_region = '01'
        if item == 'Guyane':
            code_taxe = 'TSC'
            code_region = '03'
        if item == 'La Réunion':
            code_taxe = 'TSC'
            code_region = '04'
        if item == 'Mayotte':
            code_taxe = 'TSC'
            code_region = '06'

        #print(' item: ',ligne[item])
        tarif = convert_to_tarif(ligne[item])
        type_tarif = convert_to_type_tarif(ligne[item])
        if type_tarif != 'null':
            if ligne['date_fin'] != None:
                sql_insertion = "INSERT INTO mlrnom.taric_cana_taxe_tarif (id_taric_cana,id_taxe,tarif, type_tarif) VALUES((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s') AND daterange(date_debut, date_fin, '[]') && daterange('%s', '%s', '[]')),(SELECT id_taxe FROM taxe WHERE code_taxe = '%s' and complement = '%s'),%s, '%s');"%(code_taric_fr,'%',code_cana,ligne['date_debut'],ligne['date_fin'],code_taxe,item,tarif,type_tarif)
            else:
                sql_insertion = "INSERT INTO mlrnom.taric_cana_taxe_tarif (id_taric_cana,id_taxe,tarif, type_tarif) VALUES((select id_taric_cana from mlrnom.taric_cana where id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s') AND date_debut='%s' and date_fin is null),(SELECT id_taxe FROM taxe WHERE code_taxe = '%s' and complement = '%s'),%s, '%s');"%(code_taric_fr,'%',code_cana,ligne['date_debut'],code_taxe,item,tarif,type_tarif)

            #if tarif != 'null':
            #print(sql_insertion)
            list_insert.append(sql_insertion)
    #print('-----------------------------------fin--tctt---------------------------')
    return list_insert


def insert_tctt(ligne):
    code_taric_fr = ligne['taric']
    code_cana = ligne['cana']
    list_columns = ['cpssp','accise','valeur_imposable']
    list_insert = []
    #print('-------------------------------------tctt---------------------------')
    for item in list_columns:
        if item == 'cpssp':
            code_taxe = 'CPSSP'
        if item == 'accise':
            code_taxe = 'TICPE'
        if item == 'valeur_imposable':
            code_taxe = 'VF_TVA'
        #print(' item: ',ligne[item])
        tarif = convert_to_tarif(ligne[item])
        type_tarif = convert_to_type_tarif(ligne[item])
        if type_tarif != 'null':
            sql_insertion = "INSERT INTO mlrnom.taric_cana_taxe_tarif (id_taric_cana,id_taxe,tarif, type_tarif) VALUES((select id_taric_cana from mlrnom.taric_cana where date_fin is Null and id_taric=(select id_taric from mlrnom.taric where code_taric_fr/100 = %s and code_taric_fr %s 100 = 80) and id_cana=(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null)),(SELECT id_taxe FROM taxe WHERE code_taxe = '%s'),%s, '%s');"%(code_taric_fr,'%',code_cana,code_taxe,tarif,type_tarif)
            #if tarif != 'null':
            #print(sql_insertion)
            list_insert.append(sql_insertion)
    #print('-----------------------------------fin--tctt---------------------------')
    return list_insert
    
def update_taric_cana(list_update):
    already_treated = {}
    list_all_updates = []
    for d in list_update:
        #del(d['date_application'])
        #print(d)
        sql_reg = convert_reg_to_id_groupe_produit(d['accise'])

        query_sql = "select * from mlrnom.taric_cana where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null);"%(int(d['taric']),d['cana']);
        #print(query_sql)
        
        if d['date_fin'] == None:
            d['date_fin'] = 'null'

        if d['date_fin'] != 'null' and int(d['date_fin'].replace('-',''))<int(d['date_debut'].replace('-','')):
            #print('|||||||||||||||||||||erreur in : ',d)
            continue
        try:
            if already_treated[d['taric']+'_'+d['cana']] == True:
                treated = False
        except:
            already_treated[d['taric']+'_'+d['cana']] = True
            treated = True
            #print("------------insert------doubel-------------")
            #print(d)
            
            #group_insert.append(d)
            #list_all_updates += r_i
            #print(r_i)

        if treated:
            try:
                if d['accise'] !=None:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':

                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                    else:
                        if d['date_fin'] == 'null':

                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%',d['cana'],d['date_debut'])
                else:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])        
                    else:
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s'; "%(d['date_debut'],d['date_fin'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%',d['cana'],d['date_debut'])  

            except:
                if d['accise'] !=None:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s)  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                    else:
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW()  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],int(d['taric']),'%',d['cana'],d['date_debut'])
                else:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s)  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                    else:
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW()  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['unite_perception'],int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],d['date_fin'],d['unite_perception'],int(d['taric']),'%',d['cana'],d['date_debut'])

            #print(update)
            
            if d['date_fin'] == 'null':
                libelle_insert = "INSERT INTO mlrnom.cana(code_cana, libelle, date_debut) VALUES ('%s', '%s', '%s');"%(d['cana'],d['libelle'],d['date_debut'])
                list_all_updates.append(libelle_insert)
                #print(libelle_insert)
            
            libelle_update = "UPDATE mlrnom.cana SET libelle='%s',date_maj='%s'  WHERE code_cana='%s' and libelle !='%s';"%(d['libelle'],d['date_debut'],d['cana'],d['libelle'])
            list_all_updates.append(libelle_update)

            list_all_updates.append(update)

            
            
            
    return list_all_updates

def update_taric_cana_dom(list_update):
    already_treated = {}
    list_all_updates = []
    for d in list_update:
        #del(d['date_application'])
        #print(d)
        #sql_reg = convert_reg_to_id_groupe_produit(d['accise'])

        query_sql = "select * from mlrnom.taric_cana where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null);"%(int(d['taric']),d['cana']);
        #print(query_sql)
        sql_reg  = ""
        if d['date_fin'] == None:
            d['date_fin'] = 'null'

        if d['date_fin'] != 'null' and int(d['date_fin'].replace('-',''))<int(d['date_debut'].replace('-','')):
            #print('|||||||||||||||||||||erreur in : ',d)
            continue
        try:
            if already_treated[d['taric']+'_'+d['cana']] == True:
                treated = False
        except:
            already_treated[d['taric']+'_'+d['cana']] = True
            treated = True
            #print("------------insert------doubel-------------")
            #print(d)
            
            #group_insert.append(d)
            #list_all_updates += r_i
            #print(r_i)

        if treated:
            try:
                sql_search = '''select tc.id_taric_cana from mlrnom.taric t,mlrnom.cana c,mlrnom.taric_cana tc ,
                                mlrnom.acces_formulaire af,mlrnom.formulaire f,
                                mlrnom.taric_cana_taxe_tarif tctt,
                                mlrnom.taxe tx where t.code_taric_fr/100 = %d and c.code_cana='%s' 
                                and tc.id_taric = t.id_taric 
                                and tc.id_cana= c.id_cana 
                                and af.id_taric_cana=tc.id_taric_cana 
                                and f.id_formulaire = af.id_formulaire
                                and tctt.id_taric_cana = tc.id_taric_cana
                                and tx.id_taxe = tctt.id_taxe 
                                and tx.complement is not null
                                order by tc.date_debut,f.code_ndoc
                            '''%(int(d['taric']),d['cana'])


                if d['accise'] !=None:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric_cana in (%s);"%(d['date_debut'],d['date_fin'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),sql_search)
                    else:
                        if d['date_fin'] == 'null':

                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric_cana in (%s) ;"%(d['date_debut'],d['date_fin'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),sql_search)
                else:
                    if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW(),id_groupe_produit=(%s)  where id_taric_cana in (%s) and date_fin is null;"%(d['date_debut'],d['date_fin'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),sql_reg,sql_search)        
                    else:
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),int(d['taric']),'%','%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',renvois='%s',date_maj=NOW() where id_taric_cana in (%s) and date_fin is null; "%(d['date_debut'],d['date_fin'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),sql_search)  

            except:
                if sql_reg != '':
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s)  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',sql_reg,int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW(),id_groupe_produit=(%s) where id_taric_cana in (%s) and date_fin is null;"%(d['date_debut'],d['date_fin'],'HL',sql_reg,sql_search)
                else:
                        if d['date_fin'] == 'null':
                            update = "update mlrnom.taric_cana set date_debut ='%s',unite_perception='%s',date_maj=NOW()  where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80) and id_cana in (select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null) and date_debut = '%s';"%(d['date_debut'],'HL',int(d['taric']),'%',d['cana'],d['date_debut'])
                        else:
                            update = "update mlrnom.taric_cana set date_debut ='%s',date_fin='%s',unite_perception='%s',date_maj=NOW() where id_taric_cana in (%s) and date_fin is null;"%(d['date_debut'],d['date_fin'],'HL',sql_search)
                

            #print(update)

            if d['date_fin'] == 'null':
                libelle_insert = "INSERT INTO mlrnom.cana(code_cana, libelle, date_debut) VALUES ('%s', '%s', '%s');"%(d['cana'],d['libelle'],d['date_debut'])
                list_all_updates.append(libelle_insert)
                #print(libelle_insert)
            
            libelle_update = "UPDATE mlrnom.cana SET libelle='%s',date_maj='%s'  WHERE code_cana='%s' and libelle !='%s';"%(d['libelle'],d['date_debut'],d['cana'],d['libelle'])
            list_all_updates.append(libelle_update)

            #list_all_updates.append(update)

    return list_all_updates


def insert_taric_cana(list_insert):
    list_all_ins = []
    for d in list_insert:
        list_insert_tctt = insert_tctt(d)
        list_insert_af = insert_access_formulaire(d)
        if d['accise'] != None:
            sql_reg = convert_reg_to_id_groupe_produit(d['accise'])
            if sql_reg == '':
                d['accise'] = 'null'

        if d['date_fin'] == None:
            d['date_fin'] = 'null'
        else:
            #print(d)
            if d['date_fin'] != 'null' and int(d['date_fin'].replace('-',''))<int(d['date_debut'].replace('-','')):
                #print('|||||||||||||||||||||erreur in : ',d)
                continue
        try:
            if d['accise'] != 'null':
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,renvois,date_debut,id_groupe_produit) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s','%s',(%s));"%(int(d['taric']),'%',d['cana'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),d['date_debut'],sql_reg)
                libelle_update = "UPDATE mlrnom.cana SET libelle='%s',date_maj='%s'  WHERE code_cana='%s' and libelle !='%s';"%(d['libelle'],d['date_debut'],d['cana'],d['libelle'])
            else:
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,renvois,date_debut) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s','%s');"%(int(d['taric']),'%',d['cana'],d['unite_perception'],str(d['list_renvois']).replace('[','{').replace(']','}'),d['date_debut'])
        except:
            if d['accise'] != 'null':
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,date_debut,id_groupe_produit) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s',(%s));"%(int(d['taric']),'%',d['cana'],d['unite_perception'],d['date_debut'],sql_reg)       
            else:
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,date_debut) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s');"%(int(d['taric']),'%',d['cana'],d['unite_perception'],d['date_debut'])  
        #print(insert_sql)
        if d['date_fin'] == 'null':
                libelle_insert = "INSERT INTO mlrnom.cana(code_cana, libelle, date_debut) VALUES ('%s', '%s', '%s');"%(d['cana'],d['libelle'],d['date_debut'])
                #print(libelle_insert)
                list_all_ins.append(libelle_insert)
        libelle_update = "UPDATE mlrnom.cana SET libelle='%s',date_maj='%s'  WHERE code_cana='%s' and libelle !='%s';"%(d['libelle'],d['date_debut'],d['cana'],d['libelle'])
        list_all_ins.append(libelle_update)

        list_all_ins.append(insert_sql)
        list_all_ins+=list_insert_tctt
        list_all_ins+=list_insert_af


    return list_all_ins

def insert_taric_cana_dom(list_insert):
    list_all_ins = []

    for d in list_insert:
        list_insert_tsc = insert_tsc_dom(d)
        list_insert_af = insert_access_formulaire_dom(d)
        #if d['accise'] != None:
        #sql_reg = convert_reg_to_id_groupe_produit(d['accise'])
        #    if sql_reg == '':
        #        d['accise'] = 'null'

        if d['date_fin'] == None:
            d['date_fin'] = 'null'
        else:
            if d['date_fin'] != 'null' and int(d['date_fin'].replace('-',''))<int(d['date_debut'].replace('-','')):
                #print('|||||||||||||||||||||erreur in : ',d)
                continue
        try:            
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,renvois,date_debut) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s','%s');"%(int(d['taric']),'%',d['cana'],'HL',str(d['list_renvois']).replace('[','{').replace(']','}'),d['date_debut'])
        except:      
                insert_sql = "insert into mlrnom.taric_cana (id_taric,id_cana,unite_perception,date_debut) values ((select id_taric from mlrnom.taric where code_taric_fr/100 = %d and code_taric_fr %s 100 = 80),(select id_cana from mlrnom.cana where code_cana = '%s' and date_fin is null),'%s','%s');"%(int(d['taric']),'%',d['cana'],'HL',d['date_debut'])  
        #print(insert_sql)
        
        if d['date_fin'] == 'null':
                libelle_insert = "INSERT INTO mlrnom.cana(code_cana, libelle, date_debut) VALUES ('%s', '%s', '%s');"%(d['cana'],d['libelle'],d['date_debut'])
                list_all_ins.append(libelle_insert)
        
        libelle_update = "UPDATE mlrnom.cana SET libelle='%s',date_maj='%s'  WHERE code_cana='%s' and libelle !='%s';"%(d['libelle'],d['date_debut'],d['cana'],d['libelle'])
        list_all_ins.append(libelle_update)
        
        #list_all_ins.append(insert_sql)
        list_all_ins+=list_insert_tsc
        list_all_ins+=list_insert_af

    return list_all_ins

def traintement_recette_man_dom(data):
    n = 0
    new_data_list = []
    for item in data:
        new_dict = item
        new_dict['date_application'] = '2024-10-01'
        new_dict['date_debut'] = '2024-10-01'
        for k,v in item.items():
            if v != None:
                check = v.lower()
            else:
                check = ''

            if k == 'date_debut1' and check == 'x':
                new_dict['date_application'] = '2024-10-01'
            elif k == 'date_debut2' and check == 'x':
                new_dict['date_application'] = '2025-01-01'
            elif k == 'date_debut3' and check == 'x':
                new_dict['date_application'] = '2025-01-16'
            elif k == 'date_debut4' and check == 'x':
                new_dict['date_application'] = '2025-04-01'
            elif k == 'date_fin' and check == 'x':
                new_dict['date_fin'] = 'x'

        del(new_dict['date_debut1'])
        del(new_dict['date_debut2'])
        del(new_dict['date_debut3'])
        del(new_dict['date_debut4'])
        
        regex = "([\s\S])+((:( ))(([0-9]+)((( )+(-|–)( )+([0-9]+))+)?))"
        pattern = re.compile(regex)
        if new_dict['libelle']:
            check = pattern.match(new_dict['libelle'])
            if check:
                matches = re.findall(r'[0-9]{5,}', new_dict['libelle'])
                end_libelle = new_dict['libelle'].find('(Renvois')
                new_dict['libelle'] = new_dict['libelle'][:end_libelle]
                libelle_update = "UPDATE mlrnom.cana SET libelle='%s'  WHERE code_cana='%s';"%(new_dict['libelle'][:end_libelle],new_dict['cana'])
                new_liste_renvois= []
                for item in matches:
                    new_liste_renvois.append(int(item))
                new_dict['list_renvois'] = new_liste_renvois
            else:

                libelle_update = "UPDATE mlrnom.cana SET libelle='%s'  WHERE code_cana='%s';"%(new_dict['libelle'],new_dict['cana'])
            #print(libelle_update)

        if new_dict['taric'] != None:
            new_dict['taric'] = new_dict['taric'].replace(' ','')
        
        ajouter = True
        if new_dict['Martinique'] == None:
            ajouter = False
        if new_dict['Guadeloupe'] == None:
            ajouter = False
        if new_dict['Guyane'] ==  None:
            ajouter = False
        if new_dict['La Réunion'] ==  None:
            ajouter = False
        if new_dict['Mayotte'] == None:
            ajouter = False
        if new_dict['cana'] == None:
            new_dict['cana'] = ''
            ajouter = False
        if ajouter:
            new_data_list.append(new_dict)
            n+=1
    
    #print(len(data),n)
    return new_data_list

 
def traintement_recette_man_metropole(data):
    n = 0
    new_data_list = []
    for item in data:
        new_dict = item
        new_dict['date_application'] = '2024-10-01'
        new_dict['date_debut'] = '2024-10-01'
        for k,v in item.items():
            if v != None:
                check = v.lower()
            else:
                check = ''

            if k == 'date_debut1' and check == 'x':
                new_dict['date_application'] = '2024-10-01'
            elif k == 'date_debut2' and check == 'x':
                new_dict['date_application'] = '2024-12-01'
            elif k == 'date_debut3' and check == 'x':
                new_dict['date_application'] = '2025-01-01'
            elif k == 'date_debut4' and check == 'x':
                new_dict['date_application'] = '2025-01-16'
            elif k == 'date_debut5' and check == 'x':
                new_dict['date_application'] = '2025-02-18'
            elif k == 'date_debut6' and check == 'x':
                new_dict['date_application'] = '2025-03-01'
            elif k == 'date_debut7' and check == 'x':
                new_dict['date_application'] = '2025-04-01'
            elif k == 'date_fin' and check == 'x':
                new_dict['date_fin'] = 'x'

        del(new_dict['date_debut1'])
        del(new_dict['date_debut2'])
        del(new_dict['date_debut3'])
        del(new_dict['date_debut4'])
        del(new_dict['date_debut5'])
        del(new_dict['date_debut6'])
        del(new_dict['date_debut7'])
        regex = "([\s\S])+((:( ))(([0-9]+)((( )+(-|–)( )+([0-9]+))+)?))"
        pattern = re.compile(regex)
        if new_dict['libelle']:
            check = pattern.match(new_dict['libelle'])
            if check:
                matches = re.findall(r'[0-9]{5,}', new_dict['libelle'])
                end_libelle = new_dict['libelle'].find('(Renvois')
                new_dict['libelle'] = new_dict['libelle'][:end_libelle]

                new_liste_renvois= []
                for item in matches:
                    new_liste_renvois.append(int(item))
                new_dict['list_renvois'] = new_liste_renvois

        if new_dict['taric'] != None:
            new_dict['taric'] = new_dict['taric'].replace(' ','')
        
        ajouter = True
        if new_dict['valeur_imposable'] == None:
            ajouter = False
        if new_dict['unite_perception'] == None:
            ajouter = False
        if new_dict['accise'] ==  None:
            ajouter = False
        if new_dict['cpssp'] ==  None:
            ajouter = False
        if new_dict['cana'] == None:
            new_dict['cana'] = ''
            ajouter = False

        if ajouter:
            #print(new_dict)
            new_data_list.append(new_dict)
            n+=1
    
    #print(len(data),n)
    return new_data_list

def verifier_les_dates(data,dom=False):
    #print(data)
    #loop sur les donnée des lignes

    previous_taric_cana = {} 
    l= 0
    new_data = []
    group_insert= []
    group_not_changed = []

    for ligne in data:
        already_added_first = False
        if not ligne['date_fin'] and ligne['date_debut'] == '2024-10-01' and ligne['date_application'] == '2024-10-01':
            group_not_changed.append(ligne)
            already_added_first = True
            if '2710124510' in ligne['taric'] and 'U113' in ligne['cana']:
                print('first changed : ',ligne)

        #print(ligne)
        couple_taric_cana = ligne['taric']+'_'+ligne['cana']
        if ligne['date_fin'] == 'x':
                y,m,d = ligne['date_application'].split('-')
                start_date = date(int(y), int(m), int(d))
                date_fin = start_date - timedelta(1)
                month = str(date_fin.month)
                day = str(date_fin.day)
                if len(str(date_fin.month)) == 1:
                    month = '0'+str(date_fin.month)
                if len(str(date_fin.day)) == 1:
                    day = '0'+str(date_fin.day)

                date_fin = str(date_fin.year)+'-'+month+'-'+day
                ligne['date_fin'] = date_fin
                #print('******************ligne a suppriemer***************')
                #print(ligne)
                #if int(ligne['date_fin'].replace('-',''))>int(ligne['date_debut'].replace('-','')):

                new_data.append({'data':ligne,'type':'update'})
                #print('******************fin ligne a suppriemer***************')
        #first condition 
        try:
            previous = previous_taric_cana[couple_taric_cana] 
            ligne['date_debut'] = ligne['date_application']
            date_fin_ = calculate_previous_date(ligne['date_debut'])
            
            if previous['data']['date_application'] != ligne['date_application']:
                #print('Le couple taric_cana:',couple_taric_cana,' exsiste déja! avec la valeur; p_date',previous['data']['date_application'],',c_date:',ligne['date_application'])
                previous['data']['date_fin'] = date_fin_

                # vérifier si la ligne a supprimer 
                #if previous_couple_taric_cana:
                #del(ligne['date_application'])
                #del(previous['data']['date_application'])
                #print('******************ligne a modifier***************')
                #print('p_ligne:',previous['data'])
                #print('c_ligne:',ligne)
                if previous['data']['date_fin'] and ('-' in previous['data']['date_fin']):
                    new_data.append({'data':previous['data'],'type':'update','date_debut':previous['data']['date_debut']}) 
                    new_data.append({'data':ligne,'type':'insert'})
                    if '2710124510' in ligne['taric'] and 'U113' in ligne['cana']:
                        print('insert: ',ligne)


                previous_taric_cana[couple_taric_cana] = {'data':ligne,'ligne':l}


                #print('******************fin ligne a modifier***************')
                
            else:

                print('******************ligne en double***************')
                print('Le couple taric_cana:',couple_taric_cana,'!!!!ligne en double!!!! exsiste ',ligne,l)
                print('******************terminé la ligne en double***************')
              
                
        except:
            #if ligne['date_fin'] != None:
            '''
            try:
                previous = previous_taric_cana[couple_taric_cana]
                enter_here = False
            except:
                if ligne['date_fin'] == None or ligne['date_fin'] == '':
                    ligne['date_debut'] = ligne['date_application']
                    #new_data.append({'data':ligne,'type':'insert',})
                    group_not_changed.append(ligne)
                    enter_here = True

            if not enter_here:
            '''
            
            donotenter = False
            try:
                previ = previous_taric_cana[couple_taric_cana]
            except:
                if  ligne['date_fin'] != '' or ligne['date_fin'] != None:
                    ligne['date_debut'] = ligne['date_application']
                    if '2710124510' in ligne['taric'] and 'U113' in ligne['cana']:
                        print('cond changed: ',ligne)
                    if  not already_added_first: 
                        #new_data.append({'data':ligne,'type':'insert'})
                        group_not_changed.append(ligne)
                    
                    previous_taric_cana[couple_taric_cana] = {'data':ligne,'ligne':l}
                    donotenter = True
                    

            if not donotenter:
                new_data.append({'data':ligne,'type':'update','date_debut':ligne['date_debut']})    
                previous_taric_cana[couple_taric_cana] = {'data':ligne,'ligne':l}
                    

            #new_data.append(ligne)
            
        #print(couple_taric_cana,':',previous_taric_cana[couple_taric_cana])
        l+=1
    list_all_data = []
    if dom != True:
        #print('--------------------Insert Not changed------------------------------')
        list_all_data = insert_taric_cana(group_not_changed)
        #print('----------------------Fin Insert Not changed-----------------------------')
        
        #print('--------------------Update or insert------------------------------')
        for item in new_data:
            if item['type'] == 'update':
                list_all_data += update_taric_cana([item['data']])
            if item['type'] == 'insert':
                list_all_data += insert_taric_cana([item['data']])
        #print('----------------------Fin Update--or insert---------------------------')
        
        #print('--------------------New Insert------------------------------')
        #list_all_data += insert_taric_cana(group_insert)
        #print('----------------------Fin New Insert-----------------------------')
    else:
        #print('--------------------Insert Not changed------------------------------')
        list_all_data = insert_taric_cana_dom(group_not_changed)
        #print('----------------------Fin Insert Not changed-----------------------------')
        
        #print('--------------------Update or insert------------------------------')
        for item in new_data:
            if item['type'] == 'update':
                list_all_data += update_taric_cana_dom([item['data']])
            if item['type'] == 'insert':
                list_all_data += insert_taric_cana_dom([item['data']])
        #print('----------------------Fin Update--or insert---------------------------')
        
        #print('--------------------New Insert------------------------------')
        #list_all_data += insert_taric_cana(group_insert)
        #print('----------------------Fin New Insert-----------------------------')
    return list_all_data

def open_db_connection():
    conn = psycopg2.connect(host='localhost',dbname='nomenclaturepe_moe', user='admmlr',port=5599,options="-c search_path=mlrnom",password='admmlr_lic')
    conn.set_isolation_level(psycopg2.extensions.ISOLATION_LEVEL_AUTOCOMMIT)
    cursor = conn.cursor()
    return conn,cursor
    

if __name__ == '__main__':
    ODS_NAME = u'moa_bsi3_jdd.ods'
    numid = 'JDDBSI3'
    filename_taric = 'Nomenclature FR.xlsx'
    data = read_ods_nomenclature(ODS_NAME,numid)
    data_dom = read_ods_nomenclature_dom(ODS_NAME,numid)
    list_data = []
    conn,cursor = open_db_connection()
    #print('insert taric')
    #fbsi3 = open('surchage_bsi3.txt','r')
    #bsi3_lines = fbsi3.readlines()
    #fbsi3.close()
    '''
    for it in bsi3_lines:
        cursor.execute(it)
        conn.commit()
    '''
    #list_insert_taric = insert_taric(filename_taric)
    '''
    list_insert_taric += insert_taric_old('Nomenclature FR_old.xlsx')   
    '''
    #insert taric 
    #list_data += list_insert_taric
    list_data +=  insert_cana()
    list_data += insert_taxe()
    list_data += insert_formulaire()
    list_data += insert_group_produit()
    list_data += insert_tarif_regionaux('moa_bsi3_jdd.ods')
    #print('------------------------------------')
    metropole_data = traintement_recette_man_metropole(data)
    list_data += verifier_les_dates(metropole_data)
    print('------------------------------------')
    dom_data = traintement_recette_man_dom(data_dom) 
    #print(metropole_data)
    list_data += verifier_les_dates(dom_data,dom=True)
    #for item in list_data:
    #    print(item)
    print('------------------------------------')
    f = open('dump_recette_man_metropole.sql','w')
    
    
    print('connection is made !')
    print('----------------Logging queries with errors:!-------------------')
    for d in list_data:

        try:
            cursor.execute(d)
            conn.commit()
        except:
            pass
            if 'insert into mlrnom.taric_cana' in d:
                print('je suis la,',d)
                f.write(d+'\n')
    f.close()
    print('--------------------fin queries with errors ------------')
    conn.close()
    
    #print(data)
    #f = open("insert.sql", 'w')
    #f.write(data)
    #f.close()
    
#erreur ici
#update mlrnom.taric_cana set date_debut ='2025-01-01',date_fin='2024-12-31',unite_perception='100KG',date_maj=NOW() where id_taric in (select id_taric from mlrnom.taric where code_taric_fr/100 = 2710199940) and id_cana in (select id_cana from mlrnom.cana where code_cana = 'U185');


'''
select tc.id_taric_cana,t.code_taric_fr,c.code_cana,t.libelle,f.code_ndoc,tc.date_debut,tc.date_fin,tc.date_maj,tctt.tarif,tctt.type_tarif  
,tx.code_taxe,tx.complement,tc.renvois,tc.unite_perception,tc.id_groupe_produit
from mlrnom.taric t,mlrnom.cana c,mlrnom.taric_cana tc ,
mlrnom.acces_formulaire af,mlrnom.formulaire f,
mlrnom.taric_cana_taxe_tarif tctt,
mlrnom.taxe tx
where t.code_taric_fr = 271019422180 and c.code_cana='U111'
and tc.id_taric = t.id_taric
and tc.id_cana= c.id_cana
and af.id_taric_cana=tc.id_taric_cana
and f.id_formulaire = af.id_formulaire
and tctt.id_taric_cana = tc.id_taric_cana
and tx.id_taxe = tctt.id_taxe
and tx.complement is  null
order by tc.date_debut,f.code_ndoc;

WITH doublons AS (
    SELECT
        tc.id_taric as id_taric,
        tc.id_cana as id_cana,
        tc.id_taric_cana,
        tx.id_taxe,
        tx.code_taxe,
        tx.complement,
        tr.id_region,
        nr.libelle as region,
        tr.id_groupe_produit,
        gp.libelle_court,
        tr.date_debut as date_debut_tr,
        tr.date_fin as date_fin_tr,
        tt.tarif,
        tt.type_tarif,
        tc.date_debut,
        tc.date_fin,
        COUNT(*) as duplicates
    FROM
        mlrnom.taric_cana tc,
        mlrnom.taric_cana_taxe_tarif tt,
        mlrnom.tarif_regionalise tr,
        mlrnom.n_region nr,
        mlrnom.groupe_produit gp,
        mlrnom.taxe tx  where tt.id_taric_cana = tc.id_taric_cana and tx.id_taxe = tt.id_taxe and tr.id_taxe = tx.id_taxe and nr.id_region = tr.id_region and gp.id_groupe_produit = tr.id_groupe_produit 
    GROUP BY
        tc.id_taric_cana,
        tc.id_taric,
        tc.id_cana,
        tx.id_taxe,
        tr.id_region,
        nr.libelle,
        tr.id_groupe_produit,
        gp.libelle_court,
        tt.tarif,
        tt.type_tarif,
        tc.unite_perception,
        tc.date_debut,
        tc.date_fin,
        tr.date_debut,
        tr.date_fin,
        tc.date_maj,
        tc.date_invalidation,
        tc.renvois,
        tc.id_groupe_produit
    order by nr.libelle
)
SELECT tc.*
FROM
doublons d,
mlrnom.taric_cana tc
WHERE
d.duplicates = 1
AND d.id_taric  = tc.id_taric
AND d.id_cana = tc.id_cana
ORDER BY tc.id_taric, tc.id_cana ASC
;


'''


"""

    BEGIN
        IF (
            SELECT count(*)
            FROM taric_cana tc
            WHERE tc.id_taric = NEW.id_taric
            AND tc.id_cana = NEW.id_cana
            AND daterange(tc.date_debut, tc.date_fin, '[]')
                && daterange(NEW.date_debut, NEW.date_fin, '[]')
        ) > 1 THEN
            RAISE EXCEPTION 'Violation de la règle de gestion sur la table taric_cana %', NEW; 
        END IF; 

        IF EXISTS (
            SELECT *
            FROM mlrnom.taric t
            WHERE t.id_taric = NEW.id_taric
            AND t.code_taric_fr % 100 != 80
        ) THEN
            RAISE EXCEPTION 'Si TARIC.estTitre, alors il ne peut y avoir de TARIC_CANA lié %', NEW; 
        END IF; 

        RETURN NEW; 
    END; 
"""