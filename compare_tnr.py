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
from pypdf import PdfReader
import hashlib
import sys
import json
from pprint import pprint
import collections
import base64
import pandas as pd
import xml.etree.ElementTree as ET
import codecs
import pymupdf
import fitz
import ast
import json
import collections
from jsonpath_ng import parse

import json
from operator import itemgetter

def organiser_reponse_api2(json_data):
  data_list = json.loads(json_data)
  i=0
 # print(" debug data list" ,data_list)
  if type(data_list) == type([]):
    data = json.dumps(data_list, indent=4)
    return data
  try:
    if data_list['listeErreur']:
        data = json.dumps(data_list, indent=4)
        return data
  except:
    pass
    

  for item in data_list["taricCanaTarif"]:
       item = sorted(item['formulaires'],key=itemgetter('codeNdoc'))
       data_list["taricCanaTarif"][i]['formulaires'] = item
       i+=1
 # print("debug après datalist")     
  data = json.dumps(data_list, indent=4)
  return data



def getFromDict(data):
    return reduce(operator.getitem, data)

def get_paths(source):
    paths = []
   # print 
    if isinstance(source, collections.abc.MutableMapping):  # found a dict-like structure...
        for k, v in source.items():  # iterate over it; Python 2.x: source.iteritems()
            paths.append([k])  # add the current child path
            paths += [[k] + x for x in get_paths(v)]  # get sub-paths, extend with the current
        #print("first")
    # else, check if a list-like structure, remove if you don't want list paths included
    elif isinstance(source, collections.abc.Sequence) and not isinstance(source, str):
        #                          Python 2.x: use basestring instead of str ^
        for i, v in enumerate(source):
            paths.append([i])
            paths += [[i] + x for x in get_paths(v)]  # get sub-paths, extend with the current
        #print("second")
    return paths

def get_item_data(data,index):
	if type(data) != type(""):
		return data[index]
	else:
		return data

def cle_tri(item):
    """Renvoie la valeur du champ choisi, convertie en nombre si possible."""
    champ  =  "id_depot_epro"
    val = item.get(champ, "")
    # le champ id_ligne_etat_liquidatif est numérique ; on le convertit
    try:
        return int(val)
    except (ValueError, TypeError):
        return val   # chaîne de caractères pour id_depot_epro

# tri

def cle_tri_etatliquidatif(item):
    """Renvoie la valeur du champ choisi, convertie en nombre si possible."""
    champ  =  "siren"
    val = item.get(champ, "")
    # le champ id_ligne_etat_liquidatif est numérique ; on le convertit
    try:
        return str(val)
    except (ValueError, TypeError):
        return val   # chaîne de caractères pour id_depot_epro


def normaliser_json_bdd(dump_bdd,template):
	paths1 = get_paths(template)
#	print(paths1)
	dict_verification = {}
	for p in paths1:
		if "estASupprimer" in p :
			stro = ""
			for ite in p[:-1]:
				stro += "_"+ite
			#print(stro[1:])
			dict_verification[stro[1:]] = True

    #print(dict_verification)
	paths1 = get_paths(dump_bdd)
	a_supprimer = []
	res_out = {}
#	print(paths1)
	for item in paths1 :
		#print(item)
		a_verifier = "" 
		for it in item:
			if type(it) == type(""): 
				a_verifier += it + "_"

		for k,v in dict_verification.items():
		#	print(k,":",a_verifier[:-1])
			if k == a_verifier[:-1]:
			#	print(a_verifier[:-1],dict_verification[a_verifier[:-1]])
				if dict_verification[a_verifier[:-1]] == True:
					temp_data = dump_bdd
					for d in item: 
						value = temp_data[d]
						temp_data = value
					if isinstance(value, list):
						for it in value:
							if type(it) == type(""):
							#	print(item,a_verifier[:-1],":", it)
								a_supprimer.append(item+[it])
							if isinstance(it, dict):
								pass
					if isinstance(value, dict):
				#	if type(value) == type({}):
						for k,v in value.items():
							if type(v) == type(""):
							#	print(item,a_verifier[:-1]+"_"+k,":",v)
								a_supprimer.append(item+[k])
							if type(v) == type([]):
								pass
			
					#print(get_item_data(item))

	for item in a_supprimer:
		strnew = "$"
		for it in item:
			if type(it) == type(""):
				strnew +="."+it
			if type(it) == type(1):
				strnew +=".[%s]"%(it)
		#print(strnew)
		jsonpath_expression = parse(strnew)
		jsonpath_expression.filter(lambda d: True, dump_bdd)

	depot = dump_bdd.get("DEPOT_CONSOMME", [])
	if len(depot)>0:
		depot.sort(key=cle_tri, reverse=False)
		dump_bdd['DEPOT_CONSOMME'] = depot
		print(dump_bdd)
	redevable = dump_bdd.get("Redevable", [])
	if len(redevable)>0:
		print(redevable)
		redevable.sort(key=cle_tri_etatliquidatif, reverse=False)
		dump_bdd['Redevable'] = redevable
		print(dump_bdd)
    
	return dump_bdd


def sorted_lines(filename):  # returns sorted text lines
    lines = []  # the result
    doc = fitz.open(filename)
    for page in doc:
        page_lines = []  # lines on this page
        all_text = page.get_text("dict", flags=fitz.TEXTFLAGS_TEXT)
        for block in all_text["blocks"]:
            for line in block["lines"]:
                text = "".join([span["text"] for span in line["spans"]])
                bbox = fitz.Rect(line["bbox"])  # the wrapping rectangle
                # append line text and its top-left coord
                page_lines.append((bbox.y0, bbox.x0, text))
        # sort the page lines by vertical, then by horizontal coord
        page_lines.sort(key=lambda l: (l[0], l[1]))
        lines.append(page_lines)  # append to lines of the document
    return lines

def extract_xref_object_pdf(pdf_file_name):
	doc = pymupdf.open(pdf_file_name)
	list_o = []
	for xref in range(1, doc.xref_length()):
	     list_o.append(doc.xref_object(xref))

	m=0
	list_json = {"data_pdf":[]}

	while m<len(list_o):
		lines = list_o[m][2:-2].split('\n')
		if 'ModDate' in list_o[m][2:-2]:
			m+=1
			continue
		if len(lines) == 1:
			if "/XYZ" in lines[0]:
				out='{"XYZ":"'+str(lines[0])+'"}'
				#print(ast.literal_eval(out))
				list_json["data_pdf"].append(ast.literal_eval(out))
				m+=1
				continue

		#m+=1
		out="{"
		for item in lines:
			#print(item.replace('  ','').replace('<<','":{').replace('>>','},'))
			if '[' not in item: 
				d = (item.replace('  ','').replace('<<','":{').replace('>>','},').replace(' /','":/').replace('/','"/')+",").replace('{,','{').replace(',,',',').replace('},','};').replace(',','",').replace("};",'},')  
				d.replace('"//','')
			else:
				d3 = item.split(' ')
				nl= []
				for it in d3:
					if it != "":
						nl.append(it)

				#print(nl)
				ss = ""
				for k in nl[2:-1]:
					ss+='"'+k+'",'
				d = '"'+nl[0]+'":['+ss
				out+=d+'],'
				continue
			if '",' != d:
				if ':' not in d and d != "},":
					#print(d)
					if 'ProcSet' in d:
						print(d)
					d2 = d.replace('"','').split(' ')[:-1]
					#print(d2)
					#print(str(d2[0])+'"',':',str(d2[1:]),',')
					if '[' not in d:
						out+='"'+str(d2[0])+'":'+str(d2[1:])+','
					else:
						out+='"'+str(d2[0])+'":'+d.replace(d2[0],'')
						#print('"'+str(d2[0])+'":'+d.replace(d2[0],''))
					#print(out)
				else:
					#print(str(d))
					if 'ProcSet' in d:
						print(d)
					out+=str(d)
		out+="}"
		strout = out.replace(',]',']').replace(',}','}').replace('"/','"').replace(' ','')
		strout = re.sub(r'\"([\w])+\+Arial', '"Arial', strout)
		#print(strout)
		#print(ast.literal_eval(strout))
		list_json["data_pdf"].append(ast.literal_eval(strout))
		m+=1
	import pprint
	#pprint.pprint(list_json, compact=True)
	pretty_json_str = pprint.pformat(list_json, compact=True).replace("'",'"')
	with open('pdf_tnr.json', 'w') as f:
	    f.write(pretty_json_str)
	return  pretty_json_str

def compare_pdf_files_data_format(file_1,file_2):
    res1 = extract_xref_object_pdf(file_1)
    res2 = extract_xref_object_pdf(file_2)
    a = json.loads(res1)
    b = json.loads(res2)
    format_comparaison = sorted(a.items()) == sorted(b.items())
    print("comparaison", format_comparaison)
    lines1 = sorted_lines("test1.pdf")
    lines2 = sorted_lines("test2.pdf")
    if len(lines1) != len(lines2):
        nmbr_ligne_diff = 1
        print("Nombre des lignes different entre les deux PDFs: ",nmbr_ligne_diff)
        return [nmbr_ligne_diff,format_comparaison,res1,res2]
	#print(lines1[1])
    p= 0
    nmbr_ligne_diff = 0
    while p<len(lines1):
        j=0
        while j<len(lines1[p]):
            if lines1[p][j] != lines2[p][j]: 
                print(str(lines1[p][j]) +' != '+ str(lines2[p][j]))
                nmbr_ligne_diff +=1
            j+=1
        p = p+ 1
    print("Number of ligne differents: ",nmbr_ligne_diff)
    return [nmbr_ligne_diff,format_comparaison,res1,res2]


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
        return {"lines_not_matched":0}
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



def get_dic_comparison_ensudad(file_name):
        tree = ET.parse(file_name)
        ns = {'ensu_ns': 'http://ensu.dgfip.finances.gouv.fr/document'}
    
        try: 
            b = tree.find('ensu_ns:ENSUDocuments',ns).find('ensu_ns:ENSUDocument',ns)
        except:
            b = tree.find('ensu_ns:ENSUDocument',ns)
        d = b.find('ensu_ns:Document',ns)
        IdUnique = d.find('ensu_ns:IdUnique',ns).text
        Metier = d.find('ensu_ns:Metier',ns)
        PJ = d.find('ensu_ns:PJ',ns)
        contenuBase64 = PJ.find('ensu_ns:Contenu',ns).text
        list_ppe_constitutive = Metier.find('ensu_ns:PpeConstitutive',ns).text.split('$')
        nl = sorted(list_ppe_constitutive)
        Usager  = Metier.find('ensu_ns:Usager',ns)
        dictout = Usager.attrib
        dictout['IdUnique'] = IdUnique
        dictout['DateProdDoc'] = Metier.find('ensu_ns:DateProdDoc',ns).text
        dictout['IdOcfiTVA'] = Metier.find('ensu_ns:IdOcfiTVA',ns).text
        dictout['TotAPay'] = Metier.find('ensu_ns:TotAPay',ns).text
        dictout['TotTropVers'] = Metier.find('ensu_ns:TotTropVers',ns).text
        dictout['TotTvaPetrole'] = Metier.find('ensu_ns:TotTvaPetrole',ns).text
        dictout['TotTvai'] = Metier.find('ensu_ns:TotTvai',ns).text
        dictout['PpeConstitutive'] = nl
        dictout['PJ'] = contenuBase64
        return dictout

def compare_xml_ensudad(file_1,file_2):
    diccompar1 = get_dic_comparison_ensudad(file_1)
    diccompar2 = get_dic_comparison_ensudad(file_2)
    #list_str_not_matched = []
    nmbr_not_matched = 0
    message_return = ""
    if len(diccompar1) != len(diccompar2):
        print('nbr des lignes pas identique entre les deux fichies')
        nmbr_not_matched = 1
        message_return = 'nbr des lignes pas identique entre les deux fichies'
        return [nmbr_not_matched,message_return]
    for k,v in diccompar1.items():
        if diccompar2[k] == v and k not in ['PpeConstitutive','PJ']:
            print(k ,":", v," == ",diccompar2[k])
        elif k == 'PJ' and diccompar2[k] == v:
            print("piece Joint en base64 Identiques")
        elif k=='PJ' and diccompar2[k] != v:
            print("piece Joint en base64 sont pas Identiques")
            #base64String = byte(diccompar2[k])
            base64String = bytes(diccompar2[k], 'utf-8')
             
            with open("test1.pdf", "wb") as f:
                data = codecs.decode(base64String, "base64")
                #print(data)
                f.write(data)
            base64String2 = bytes(v, 'utf-8')
            with open("test2.pdf", "wb") as f:
                data2 = codecs.decode(base64String2, "base64")
                f.write(data2)
            
            pdf_2 = "test2.pdf"
            pdf_1 = "test1.pdf"
            #r = compare_pdf_files(pdf_1,pdf_2)
            res = compare_pdf_files_data_format(pdf_1,pdf_2)
            if res[0]>0:
                print("Number of ligne differents: ",res[0])
                nmbr_not_matched += 1
            if res[1] != True:
                print("Format des fichiers pdf pas compatible:")
                print(res[2], ' != ' , res[3])
                nmbr_not_matched += 1

        elif k == 'PpeConstitutive':
            j=0
            if len(v) != len(diccompar2[k]):
                print('nbr des lignes pas identique dans PpeConstitutive')
                nmbr_not_matched += 1
                message_return = 'nbr des lignes pas identique dans PpeConstitutive'
                return [nmbr_not_matched,message_return]

            for item in v:
                if item == diccompar2[k][j]:
                    #print(k,":",item," == ",diccompar2[k][j])
                    pass
                else:
                    print(k,":",item," != ",diccompar2[k][j])
                j+=1
        else:
            if len(v) != len(diccompar2[k]):
                print('nbr des lignes pas identique')
                nmbr_not_matched += 1
                message_return = 'nbr des lignes pas identique'
                return [nmbr_not_matched,message_return]

            print(k ,":", v," != ",diccompar2[k])
            nmbr_not_matched += 1
            message_return += '\n'+k+":"+v+" != "+ diccompar2[k]

    return [nmbr_not_matched,message_return]

def convert_xls_dict(input_file):
    dfMAIN = pd.read_excel(input_file)
    json_out = dfMAIN.to_json()
    dict_py = json.loads(json_out)
    return dict_py

# Chargement du fichier
def lire_fichier(chemin_fichier):
    with open(chemin_fichier, "r", encoding="utf-8") as fichier:
        list_all = fichier.readlines()

        #include only CPT
        new_list = []
        for item in list_all:
            if "CPT" in item:
                new_list.append(item)
            
        return new_list

def lire_fichier_log_os_intern(chemin_fichier):
   # print('debug log - ',chemin_fichier)
    with open(chemin_fichier, "r", encoding="utf-8") as fichier:
        
        if 'log_reponse_api2_' in chemin_fichier:
            json_data = fichier.read()
            data = organiser_reponse_api2(json_data)
           # print('debug log 2- ',chemin_fichier)
            f = open('log_reponse_api2_temp.json','w')
            f.write(data)
            f.close()
            f = open('log_reponse_api2_temp.json','r')
            list_all = f.readlines()
            f.close()
        else:
            list_all = fichier.readlines()
        

        new_list = []
        for item in list_all:
            item = re.sub(r'numDepot\=\"[\d]+"', 'numDepot="<<remplace par robotframework>>"', item)
            #les exclure des bilans tnr  
            item = re.sub(r'traitement( )?\:( )?\d{2}-\d{2}-\d{4}T\d{2}:\d{2}:\d{2}', 'traitement : DD-MM-YYYYTHH:mm:ss', item)
            item = re.sub(r'effectué,\xa0\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}', 'effectué,\xa0YYYY-MM-DDTHH:mm:ss', item)
            item = re.sub(r'version( )?\:( )?V[0-9]+.[0-9]+.[0-9]', 'version : Vxx.yy.zz', item)
            #fin des exclures de bilans  
            item = re.sub(r'dateTraitement\=\"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z\"', 'dateTraitement="YYYY-MM-DDTHH:mm:ss.msZ"', item)
            item = re.sub(r'"horodatage"( )?\:( )?\"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z\"', '"horodatage":"YYYY-MM-DDTHH:mm:ssZ"', item)
            item = re.sub(r'"horodatage"( )?\:( )?\"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(.)(\d)+Z\"', '"horodatage":"YYYY-MM-DDTHH:mm:ss.msZ"', item)
            item = re.sub(r'"dateTraitement" \: \"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z\"', '"dateTraitement" : "YYYY-MM-DDTHH:mm:ssZ"', item)
            item = re.sub(r'dateEnregistrementEPRO\=\"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z\"', 'dateEnregistrementEPRO="YYYY-MM-DDTHH:mm:ss.msZ"', item)
            item = re.sub(r'dateMajInvalidationEpro\=\"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z\"', 'dateMajInvalidationEpro="YYYY-MM-DDTHH:mm:ss.msZ"', item)
            item = re.sub(r"id_\d+", "id_123456789",item)
            remplacement = "DateDebut: YYYY-MM-JJTHH:MM:SS.MS"
            item = re.sub(r"DateDebut:\s*\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z",remplacement,item)
            item = re.sub(r'(?<=\d{4}-\d{2}-\d{2}\s)\d{2}:\d{2}:\d{2}\.\d{6}',"00:00:00",item)
            item = re.sub(r'(réalisé en )(\d+:\d+:\d+)', '0:0:0',item)
            new_list.append(item)
        return new_list

def lire_fichier_log_os_jdd(chemin_fichier):
    with open(chemin_fichier, "r", encoding="utf-8") as fichier:
        list_all = fichier.readlines()
        new_list = []
        for item in list_all:
            item = re.sub(r'<numDepot>[\d]+', '<numDepot><<remplace par robotframework>>', item)
            item = re.sub(r'<dateEnregistrementEpro>\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z', '<dateEnregistrementEPRO>YYYY-MM-DDTHH:mm:ss.msZ', item)
            item = re.sub(r'<dateMajInvalidationEpro>\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z', '<dateMajInvalidationEpro>YYYY-MM-DDTHH:mm:ss.msZ', item)
            item = re.sub(r"id_\d+", "id_123456789",item)
            item = re.sub(r'(?<=\d{4}-\d{2}-\d{2}\s)\d{2}:\d{2}:\d{2}\.\d{6}',"00:00:00",item)
            #remplacement = "DateDebut: YYYY-MM-JJTHH:MM:SS.MS"
            # Application du remplacement
            #item = re.sub(r"DateDebut:\s*\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z",remplacement,item)
            new_list.append(item)
        return new_list

def changer_nom_flux(fichier_xml):
    tree = ET.parse(fichier_xml)
    b = tree.find('EnTete').find('NomFlux')
    new_name_arr=b.text.split('_')
    new_name = new_name_arr[0]+"_"+new_name_arr[1]+"_YYYYMMJJ_"+new_name_arr[3]
    b.text=new_name
    tree.write(fichier_xml)


def lire_fichier_log_ensu_jdd(chemin_fichier):
    changer_nom_flux(chemin_fichier)
    with open(chemin_fichier, "r", encoding="utf-8") as fichier:
        list_all = fichier.readlines()
        new_list = []
        for item in list_all:
            new_list.append(item)
        return new_list


# Comparaison avec le fichier de référence
def comparer_avec_reference(reference, comparaison):
    differences = []
    # [FIX] zip() s'arrête à la liste la plus courte et masque silencieusement
    # les lignes en trop/en moins entre exec et TNR. On compare d'abord les longueurs.
    nb_ref = len(reference)
    nb_comp = len(comparaison)

    for i, (ligne_ref, ligne_comp) in enumerate(zip(reference, comparaison), start=1):
        if ligne_ref.strip() != ligne_comp.strip():
            differences.append((i, ligne_ref.strip(), ligne_comp.strip()))

    if nb_ref != nb_comp:
        # [FIX] Signaler les lignes en trop (côté le plus long) comme anomalies
        plus_long = reference if nb_ref > nb_comp else comparaison
        nom_plus_long = "reference" if nb_ref > nb_comp else "comparaison"
        for i in range(min(nb_ref, nb_comp) + 1, max(nb_ref, nb_comp) + 1):
            ligne_supp = plus_long[i - 1].strip()
            differences.append((i, f"<absent côté {nom_plus_long}>" if nom_plus_long == "comparaison" else ligne_supp,
                                    ligne_supp if nom_plus_long == "comparaison" else f"<absent côté {nom_plus_long}>"))

    return differences

# Écriture des résultats dans le fichier de log
def ecrire_resultats_log(fichier_log, differences, fichier_reference, fichier_comparaison):
    with open(fichier_log, "w", encoding="utf-8") as log:
        log.write(f"Comparaison entre le fichier de référence ({fichier_reference}) et ({fichier_comparaison})\n")
        log.write("=" * 70 + "\n")
        
        if not differences:
            log.write("Aucune différence trouvée. Le fichier de comparaison est identique au fichier de référence.\n")
        else:
            log.write(f"{len(differences)} différence(s) trouvée(s) :\n")
            for ligne, val_ref, val_comp in differences:
                log.write(f"Ligne {ligne} :\n  Référence -> {val_ref}\n  Comparaison -> {val_comp}\n")
        log.write("=" * 70 + "\n")
    print(f"Résultats écrits dans le fichier : {fichier_log}")

def comparer_tnr_log_os_intern(chemin_reference, chemin_comparaison):
   # print("--4- debug - ")
    reference = lire_fichier_log_os_intern(chemin_reference)
    comparaison = lire_fichier_log_os_intern(chemin_comparaison)
   # print("--5- debug - ")
    fichier_log = "tnr_os_intern_out.log"
    # Comparaison
    differences = comparer_avec_reference(reference, comparaison)
   # print("--6- debug - ")
    # Écriture des résultats dans un fichier de log
    ecrire_resultats_log(fichier_log, differences, chemin_reference, chemin_comparaison)
   # print("--7- debug - ")
    out =  {"fichier_log":fichier_log, "differences":differences, "chemin_reference": chemin_reference, "chemin_comparaison":chemin_comparaison}
    return out

def comparer_tnr_log_os_jdd(chemin_reference, chemin_comparaison):
    reference = lire_fichier_log_os_jdd(chemin_reference)
    comparaison = lire_fichier_log_os_jdd(chemin_comparaison)
    fichier_log = "tnr_os_jdd_out.log"
    # Comparaison
    differences = comparer_avec_reference(reference, comparaison)
    # Écriture des résultats dans un fichier de log
    ecrire_resultats_log(fichier_log, differences, chemin_reference, chemin_comparaison)
    out =  {"fichier_log":fichier_log, "differences":differences, "chemin_reference": chemin_reference, "chemin_comparaison":chemin_comparaison}
    return out

def comparer_tnr_log_ensu_jdd(chemin_reference, chemin_comparaison):
    reference = lire_fichier_log_ensu_jdd(chemin_reference)
    comparaison = lire_fichier_log_ensu_jdd(chemin_comparaison)
    fichier_log = "tnr_os_jdd_out.log"
    # Comparaison
    differences = comparer_avec_reference(reference, comparaison)
    # Écriture des résultats dans un fichier de log
    ecrire_resultats_log(fichier_log, differences, chemin_reference, chemin_comparaison)
    out =  {"fichier_log":fichier_log, "differences":differences, "chemin_reference": chemin_reference, "chemin_comparaison":chemin_comparaison}
    return out


def comparer_tnr_bilans(chemin_reference, chemin_comparaison):
    reference = lire_fichier_log_os_intern(chemin_reference)
    comparaison = lire_fichier_log_os_intern(chemin_comparaison)
    fichier_log = "tnr_bilan_out.log"
    # Comparaison
    differences = comparer_avec_reference(reference, comparaison)
    # Écriture des résultats dans un fichier de log
    ecrire_resultats_log(fichier_log, differences, chemin_reference, chemin_comparaison)
    out =  {"fichier_log":fichier_log, "differences":differences, "chemin_reference": chemin_reference, "chemin_comparaison":chemin_comparaison}
    return out

def get_dic_or_list(pk,o,text_prec,ll):
    #print(text_prec)
    #print(text_prec)
    if type(o) == type({}):
        for k,v in o.items():
            #print(k)
            #print(text_prec+'_'+str(k))
            if type(v) == type([]):
                for it in v:
                    get_dic_or_list(pk,it,text_prec.lower()+'.'+str(k).lower(),ll)
            elif type(v) == type({}):
                for k2,v2 in v.items():
                    get_dic_or_list(pk,v2,text_prec.lower()+'.'+str(k2).lower(),ll)
            elif type(v) == type(u'unicode') or type(v) == type('string'):
                #print(text_prec+'_'+str(k)+' : '+v.encode('utf-8'))
                ll.append({text_prec.lower()+'_'+str(k).lower() : v.encode('utf-8')})
                #return {text_prec+'_'+str(k),v}
                #return {text_prec:v}
    elif type(o) == type([]):
        #print(text_prec)
        for item in o:
            get_dic_or_list(pk,item,text_prec.lower(),ll)            
    else: 
        #print("text_seul:",pk,text_prec)
        return text_prec.lower()
    return ll
   
def normalize_json(file_input):
    #file_input = 'Dump_bdd_liquidation_2024-11-25.json'
    with open(file_input) as json_data:
        d = json.load(json_data)
        json_data.close()
    ll= []
    for k,v in d.items():
        #print(k)
        list_lines = get_dic_or_list(k,v,str(k),ll)

    dic_out = {}
    passed = []
    for it in list_lines:
        for k,v in it.items():
            if k not in passed:
                dic_out[k]=[v]
                passed.append(k)
            else:
                dic_out[k].append(v)        
    
    #print(list_lines)
    #print(dic_out)
    sorted_dic = {k: v for k, v in sorted(dic_out.items(), key=lambda item: item[0])}
    #file_out = "tnr_file_new.txt"
    #f = open(file_out,"w")
    #f2 = open("tnr_file.txt","r")

    #ajouter les champs a exclure de la list de comparaison 
    list_exclude = ['redevable.etatliquidatif.ligneetatliquidatif_id_ligne_etat_liquidatif','redevable.etatliquidatif.ligneetatliquidatif_id_perd_declarant_redevable','redevable.etatliquidatif.statut_id_etat_liquidatif','redevable.etatliquidatif.statut_id_statut','redevable.etatliquidatif.ligneetatliquidatif_id_etat_depot','envoiensu_nom_flux','redevable.etatliquidatif.statut_horodatage','redevable.etatliquidatif.ligneetatliquidatif.depot_date_depot','redevable.etatliquidatif.ligneetatliquidatif.depot_date_depot','redevable.etatliquidatif.ligneetatliquidatif.depot_date_enregistrement_epro','redevable.etatliquidatif.ligneetatliquidatif.depot_date_limite_depot_reelle','redevable.etatliquidatif.ligneetatliquidatif.depot_debut_periode','redevable.etatliquidatif.ligneetatliquidatif.depot_fin_periode']
    #list_exclude = []
    sorted_d = collections.OrderedDict(sorted_dic)
    new_d = {}
    for k,v in sorted(sorted_d.items()):
        if k not in list_exclude:
            nl=[]
            for i in v:
                if '[' in i.decode("utf-8"):
                    list_sorted = sorted(i.decode("utf-8").replace(' ','').strip('[').strip(']').split(','))
                    nl.append(list_sorted)
                else:
                    nl.append(i.decode("utf-8"))
            new_d[k] =  str(sorted(nl))
            #print (k+' : '+str(sorted(nl)))
            #f.write(k+' : '+str(sorted(nl))+"\n")

    #f.close()
    return new_d

    #ouvrir l'anciene fichier
def compare_dict(old,new):
    p=0
    np=0
    list_non_pass = []
    list_passed = []
    dic2 = old
    dic3 = new
    for k,v in dic2.items():
        #print(dic3[k],v)
        if dic3[k] == v:
            print(k+": passed",dic3[k],' == ',v)
            list_passed.append({"key":k,"val":[v,dic3[k]]})
            p+=1
        else:
            print(k,": not passed",dic3[k],' != ',v,'<--------------------')
            list_non_pass.append({"key":k,"val":[v,dic3[k]]})
            np+=1

    print("cas des tests passent:",p)
    print("cas des tests non passent:",np)
    return {"cas_passent":p,"cas_non_passent":np,"list_passed":list_passed,"list_not_passed":list_non_pass}

def render_html(code_text):
    code_text = re.sub(r'\[ERREUR\]', '<span style="font-weight: bold;color:red">[ERREUR]</span>', code_text)
    m = re.search('\[ERREUR\][^(\\n)]+(\\n)', code_text)
    while m:
        code_text = code_text.replace(m.group(0),'<span style="font-weight: bold;font-style:italic;color:red">'+m.group(0)+'</span>')
        m = re.search('(\[ERREUR\][^(\\n)]+(\\n))(?!(</span>))', code_text)
        #code_text+='\n'
        if not m:
            break
    code_text = re.sub(r'\[INFO\]', '<span style="font-weight: bold;color:blue">[INFO]</span>', code_text)
    m = re.search('\d{4}/\d{1,2}/\d{1,2} \[\d{1,2}:\d{1,2}:\d{1,2}.([\d])+\]', code_text)
    while m:
        code_text = code_text.replace(m.group(0),'<span style="font-weight: bold;color:green">'+m.group(0)+'</span>')
        m = re.search('(\d{4}/\d{1,2}/\d{1,2} \[\d{1,2}:\d{1,2}:\d{1,2}.([\d])+\])(?!(</span>))', code_text)
        if not m:
            break
    
    html = '''<html><head>
    <link rel="stylesheet"
            href="https://cdnjs.cloudflare.com/ajax/libs/highlight.js/10.0.3/styles/default.min.css">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/highlight.js/10.0.3/highlight.min.js"></script>
    <script>hljs.initHighlightingOnLoad();</script>
    </head>
    <body>
    <pre><code class="shell">
    '''
    html+=code_text+'''</code></pre>
    </body></html>'''
    return html
def compare_avec_tnr_files(file_exec,file_tnr,cu,type_comparaison,type_fichier):
    msg = cu+" - Comparaison de fichier de l'execution: "+file_exec+" avec le fichier de la tnr: "+file_tnr+",type_comparaison: "+type_comparaison+", type_fichier: "+type_fichier
    print(msg)    
    #cwd = os.getcwd()
    #print(cwd)
    estResultatOk = True
    anomalieComparaison = 0
    info= ""
    if type_fichier == 'bilan':
        res = comparer_tnr_bilans(file_exec, file_tnr)
        #{'fichier_log': 'tnr_bilan_out.log', 'differences': [], 'chemin_reference': '/home/squash-agent/f888717c-021a-4ff7-b36a-96b0d78a0192/mlr-automatisation-tests/target/data/241505_50682/1_CU1/reference/bilan/BILAN_FONCT_CU1-.txt', 'chemin_comparaison': '/tmp/BILAN_FONCT_CU1-.txt'}
        if len(res['differences']) > 0:
            info = res
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False
    if type_fichier == 'mail':
        f = open(file_exec,'r')
        data_mail_exec = json.load(f)
        f.close()
        f = open(file_tnr,'r')
        data_mail_tnr = json.load(f)
        f.close()
        passed = True
        conteur = 0
        for k,v in data_mail_exec.items():
            if k not in ["Date","Message-ID","attachement_base64"]:
                multipart_regex = r"(( )?Part( )[0-9]( )([0-9]+).([0-9]+)(([\-])+)?(\=)?)+"
                data_mail_tnr[k] = re.sub(multipart_regex, "", data_mail_tnr[k])
                v = re.sub(multipart_regex, "",v)
                if data_mail_tnr[k] != v:
                    
                    msg+= "\n [ERRUER][MAIL]["+str(k)+"] exec != tnr "+str(v)+" != "+str(data_mail_tnr[k])
                    print(k,"exec != tnr",v, " != ", data_mail_tnr[k])
                    passed = False
                conteur+=1
            if k == "attachement_base64":
                if v == data_mail_tnr[k] == "":
                    msg+= "\n [INFO][MAIL][attachement] pas d'attachement dans l'email !"
                elif v == "" or data_mail_tnr[k] == "":
                    passed = False
                    msg+= "\n [ERRUER][MAIL][attachement] un des fichiers contient pas d'attachement!"
                else:
                    file1_cnt = base64.b64decode(v)
                    file2_cnt = base64.b64decode(data_mail_tnr[k])
                    f1 = open("tmpfile1base64.xls","wb")
                    f1.write(file1_cnt)
                    f1.close()
                    f2 = open("tmpfile2base64.xls","wb")
                    f2.write(file2_cnt)
                    f2.close()
                    dict1 = convert_xls_dict("tmpfile1base64.xls")
                    dict2 = convert_xls_dict("tmpfile2base64.xls")
                    result = compare_dict(dict1,dict2)
                    list_not_passed = result['list_not_passed']
                    nombre_de_cas_passent = result['cas_passent']
                    nombre_de_cas_non_passent = result['cas_non_passent']
                    if nombre_de_cas_non_passent > 0:
                        passed = False
                        msg+= "\n [ERRUER][MAIL][attachement] nombre de CDT non passent: " + str(nombre_de_cas_non_passent)+ "nombre de cas passent: "+str(nombre_de_cas_passent)+ " list: "+str(list_not_passed)
                    else:
                        msg+= "\n [INFO][MAIL][attachement] tout les CDT passé avec succès !"       


        if not passed:
            anomalieComparaison += 1
            if type_comparaison == "reference":
                    estResultatOk = False
    if type_fichier == 'dump_bdd':
        res = comparer_tnr_log_os_intern(file_exec, file_tnr)
        if len(res['differences']) > 0:
            info = res
            anomalieComparaison += 1
            msg+= "\n [ERRUER][BDD] fichier json pas identique!"
            if type_comparaison == "reference":
                estResultatOk = False
    '''     
    if type_fichier == 'dump_bdd':
        rfex = normalize_json(file_exec)
        rftnr = normalize_json(file_tnr)
        rdict = compare_dict(rfex,rftnr)
        list_not_passed = rdict['list_not_passed']
        nombre_de_cas_passent = rdict['cas_passent']
        nombre_de_cas_non_passent = rdict['cas_non_passent']
        if nombre_de_cas_non_passent > 0:
            anomalieComparaison += 1
            if type_comparaison == "reference":
                    estResultatOk = False
            msg+= "\n [ERRUER][BDD] Nombre de CDT non passent: " + str(nombre_de_cas_non_passent)+ "nombre de cas passent: "+str(nombre_de_cas_passent)+ " list: "+str(list_not_passed)
        else:
            msg+= "\n [INFO][BDD] tout les CDT passé avec succès !"
    '''

    if type_fichier == 'log_OS_interne':
        res = comparer_tnr_log_os_intern(file_exec, file_tnr)
        if len(res['differences']) > 0:
            info = res
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False
    if type_fichier == 'log_OS_JDD':
        res = comparer_tnr_log_os_jdd(file_exec, file_tnr)
        if len(res['differences']) > 0:
            info = res
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False

    if type_fichier == 'log_ensu_JDD':
        res = comparer_tnr_log_ensu_jdd(file_exec, file_tnr)
        if len(res['differences']) > 0:
            info = res
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False

    if type_fichier == 'flux_ensu':
        if '.xml' in file_exec and '.xml' in file_tnr:
            res = compare_xml_ensudad(file_1=file_exec,file_2=file_tnr)
            if res[0] > 0:
                info = res[1]
                anomalieComparaison += 1
                if type_comparaison == "reference":
                    estResultatOk = False
        else:
            print('skipping les fichiers non xml!')

    if type_fichier == 'log_API':
       # print('1 debug -- type:fichier')
        res = comparer_tnr_log_os_intern(file_exec, file_tnr)
      #  print('2 debug -- type:fichier')
        if len(res['differences']) > 0:
           # print('3 debug -- type:fichier')
            info = res
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False
    '''
    if type_fichier == 'log_API':
        with open(file_exec) as json_data:
            data1 = json.load(json_data)
            json_data.close()
        with open(file_tnr) as json_data:
            data2 = json.load(json_data)
            json_data.close()

        a, b = json.dumps(data1, sort_keys=True), json.dumps(data2, sort_keys=True)
        if a != b:
            anomalieComparaison += 1
            if type_comparaison == "reference":
                estResultatOk = False
            msg+= "\n [ERRUER][api-logs]  " + " le fichier: "+ file_exec + " != "+ file_tnr  
        else:
            msg+= "\n [INFO][api-logs] CDT passé avec succès !"
    '''
    results = {"msg":msg,"estResultatOk":estResultatOk,"anomalie_c":anomalieComparaison, "info":info}
    return results