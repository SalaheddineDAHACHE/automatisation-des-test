# on importe la librairie pandas pour convertir une feuille tableur en tableau python exploitable
import pandas as pd

def ods_to_txt(odsFilePath=''):
    list_urls = []
    try:
        # on récupère 3 tableaux pour les 3 feuilles tableur dont on a besoin pour le traitement
        dfTEST = pd.read_excel(odsFilePath, sheet_name='TEST', usecols=range(0, 7))
        dfF = pd.read_excel(odsFilePath, sheet_name='FORMULAIRES', usecols=range(0, 2))
        dfEF = pd.read_excel(odsFilePath, sheet_name='ELEMENTS_FISCAUX', usecols=range(0, 2))
        
        # pour chaque ligne de la feuille 'TEST'
        for index, keyTEST in dfTEST.iterrows():
            finalUrl = "?"
            # on accède au valeur des cellules spécifiés. Si elles ne sont pas vide, alors on rajoute la valeur à l'URL
            if pd.notna(keyTEST['siren']):
                finalUrl+= "siren="+ str(keyTEST['siren']).replace(".0", "")
            if pd.notna(keyTEST['idOcfi']):
                finalUrl+= "&idOcfi="+ str(keyTEST['idOcfi']).replace(".0", "")
            if pd.notna(keyTEST['borneInfRecherche']):
                finalUrl+= "&borneInfRecherche="+ str(keyTEST['borneInfRecherche'])
            if pd.notna(keyTEST['borneSupRecherche']):
                finalUrl+= "&borneSupRecherche="+ str(keyTEST['borneSupRecherche'])
            if pd.notna(keyTEST['listeFormulaires']):
                for index, keyF in dfF.iterrows():
                    if keyF['listeformulaires'] == keyTEST['listeFormulaires']:
                        finalUrl+= "&listeFormulaires="+ str(keyF['formulaires'])
            if pd.notna(keyTEST['listeElementsFiscaux']):
                for index, keyEF in dfEF.iterrows():
                    if keyEF['listeElementsFiscaux'] == keyTEST['listeElementsFiscaux']:
                        finalUrl+= "&listeElementsFiscaux="+ str(keyEF['elementFiscaux'])
            # on crée le fichier .txt contenant l'URL finale puis on ajoute son path à la liste des path des fichiers générés par le script
            generatedFileName= str(keyTEST['id_cas'])+ '.txt'
            with open(generatedFileName, 'w') as file:
                file.write(finalUrl)
                list_urls.append(generatedFileName)
        # si tout est ok alors on retourne la liste de path des fichiers générés        
        print("SCRIPT STATUS : SUCCESS")
        return list_urls
    
    except Exception as e:
        print("SCRIPT STATUS : FAIL |", e)
        return f"ERROR: {e}"
    #return list_urls

#ods_to_txt(odsFilePath)