# on importe la librairie pandas pour convertir une feuille tableur en tableau python exploitable
import pandas as pd
import json

def convert_ods_vers_json(odsFilePath, jddDirectory):
    generatedFilesList = []
    try:
        # on récupère 4 tableaux pour les 4 feuilles tableur dont on a besoin pour le traitement
        dfTEST = pd.read_excel(odsFilePath, sheet_name='TEST', usecols=['id_cas','identification'])
        dfID = pd.read_excel(odsFilePath, sheet_name='identification', usecols=range(0, 8))
        dfLF = pd.read_excel(odsFilePath, sheet_name='listeFormulaires', usecols=range(0, 3))
        dfLEF = pd.read_excel(odsFilePath, sheet_name='listeElementsFiscaux', usecols=range(0, 4))
        
        # pour chaque ligne de la feuille 'TEST'
        for indexTEST, keyTEST in dfTEST.iterrows():
            # pour chaque ligne de la feuille 'identification'
            for index, keyID in dfID.iterrows():
                # on compare l'id venant de TEST avec chaque ID venant de ID, si elle existe alors on ajoute des données à l'objet JSON
                if keyID['identification'] == keyTEST['identification']:
                    jsonFinalOuput = {
                        "siren": str(keyID['siren']) if pd.notna(keyID['siren']) else "",
                        "idOcfi":  str(keyID['idOcfi']) if pd.notna(keyID['idOcfi']) else "",
                        "dateDebutPeriode": str(keyID['dateDebutPeriode']) if pd.notna(keyID['dateDebutPeriode']) else "",
                        "dateFinPeriode": str(keyID['dateFinPeriode']) if pd.notna(keyID['dateFinPeriode']) else "",
                        "groupeFormulaires": keyID['groupeFormulaires'] if pd.notna(keyID['groupeFormulaires']) else "",
                        "dateCreationSource": str(keyID['dateCreationSource']) if pd.notna(keyID['dateCreationSource']) else "",
                        "listeFormulaires": []
                    }
                    listeFormulairesData = str(keyID['listeFormulaires']).split("|")
                    # de meme ici avec la listeFormulaires
                    for formulaire in listeFormulairesData:
                        for index, keyLF in dfLF.iterrows():
                            if formulaire == str(keyLF['listeFormulaires']):
                                listeFormulaires = {
                                    "numFormulaire": keyLF['num_formulaire'] if pd.notna(keyLF['num_formulaire']) else "",
                                    "listeElementsFiscaux":[]
                                }
                                jsonFinalOuput["listeFormulaires"].append(listeFormulaires)

                                listeElementsFiscauxData = str(keyLF['listeElementsFiscaux']).split("|")
                                # de meme ici avec la listeElementsFiscaux
                                for elementFiscal in listeElementsFiscauxData:
                                    for index, keyLEF in dfLEF.iterrows():
                                        if elementFiscal == str(keyLEF['listeElementsFiscaux']):
                                            listeElementsFiscaux = {
                                                "cdEFisc": str(keyLEF['cdEFisc']) if pd.notna(keyLEF['cdEFisc']) else "",
                                                "vlEFisc": keyLEF['vlEFisc'] if pd.notna(keyLEF['vlEFisc']) else "",
                                                "irepEFisc": str(keyLEF['irepEFisc']) if pd.notna(keyLEF['irepEFisc']) else "",                                                
                                            }
                                            jsonFinalOuput["listeFormulaires"][listeFormulairesData.index(formulaire)]["listeElementsFiscaux"].append(listeElementsFiscaux)
            # on crée le fichier .json contenant l'objet JSON final puis on ajoute son path à la liste des path des fichiers générés par le script
            resultFile= jddDirectory +'/'+str(keyTEST['id_cas'])+ '.json'
            with open(resultFile, 'w') as jsonFile:
                jsonFile.write(json.dumps(jsonFinalOuput, indent=4))
            generatedFilesList.append(resultFile)
        print(generatedFilesList)
        print(len(generatedFilesList),"/",len(dfTEST.index), "generated")
        # si tout est ok alors on retourne la liste de path des fichiers générés
        return(generatedFilesList)
    except Exception as e:
        print(generatedFilesList)
        print(e)
        return(e)

#ods_to_json(odsFilePath)