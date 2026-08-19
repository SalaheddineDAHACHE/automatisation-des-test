import xml.etree.ElementTree as ET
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
import codecs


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
            #print (data1)
            #print(data2)
            str_not_matched = ""
            list_str_not_matched = []
            l=0
            plage_diff = 20
            list_exclude = []#['r;`','@^<','~>g}','%wQ I','[3[277]','W [3','/W [','xref','CreationDate','JasperReports','ModDate','trailer','R/W [','stream','15 0 R/W','19 0 R/W','>>stream','/Length','PrintScaling','PAGE_ANCHOR','Descriptor 19 0 R/W','FlateDecode','Filter','Font','nendobj','Fonts','DescendantFonts','ItalicAngle','FontDescriptor','ArialMT','Arial-BoldMT','FontName','BaseFont','Info 25 0 R/ID','Root 24 0 R/Size']
            for it in data:
                if it !=  data2[l]:
                    str_not_matched+=str(it)
                else:
                    if str_not_matched != "":
                        not_in = True
                        for item in list_exclude:
                            if item  in str(data[-plage_diff+l-len(str_not_matched):100-plage_diff+l-len(str_not_matched)]):
                                not_in = False
                        if not_in:
                            list_str_not_matched.append({"position":l-len(str_not_matched),"string":str_not_matched,"data1":data[-plage_diff+l-len(str_not_matched):100-plage_diff+l-len(str_not_matched)],"data2":data2[-plage_diff+l-len(str_not_matched):100-plage_diff+l-len(str_not_matched)]})
                            str_not_matched = ""
                l+=1
            for item in list_str_not_matched:
                print("*******************************************")
                print("pdf1 : ",item["data1"])
                print("pdf2 : ", item["data2"])
                print("position: ",item["position"])
                print("*******************************************")  
            f = open('fileout.txt','w')
            f.write(str(data2))
            f.close()
            pdf_2 = "test2.pdf"
            pdf_1 = "test1.pdf"
            r = compare_pdf_files(pdf_1,pdf_2)
            if r["lines_not_matched"] == 0:
                print("un probléme dans le format")
        elif k == 'PpeConstitutive':
            j=0
            for item in v:
                if item == diccompar2[k][j]:
                    #print(k,":",item," == ",diccompar2[k][j])
                    pass
                else:
                    print(k,":",item," != ",diccompar2[k][j])
                j+=1
        else:
            print(k ,":", v," != ",diccompar2[k])

if __name__ == '__main__':
	compare_xml_ensudad(file_1='MOLIERE_EL_20250429_0002.xml',file_2='MOLIERE_EL_20250429_0003.xml')
	#print(diccompar)