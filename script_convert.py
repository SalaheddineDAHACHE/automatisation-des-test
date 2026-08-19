import pandas as pd
import json

import os 
cwd = os.getcwd()

csvFilePath=cwd+'/mlr-automatisation-tests/target/data/jdd/fichierMaitreMono.ods'

### function permit to transform csv file to json data file
def csv_to_json(csvFilePath):
    try:
        dfTEST = pd.read_excel(csvFilePath, sheet_name='TEST', usecols=range(0, 7))

        for index, keyTEST in dfTEST.iterrows():
            finalUrl = "/agrement-pe?"

            if pd.notna(keyTEST['siren']):
                finalUrl+= "siren="+ str(keyTEST['siren']).replace(".0", "")
            if pd.notna(keyTEST['idRosaRelation']):
                finalUrl+= "&idRosaRelation="+ str(keyTEST['idRosaRelation']).replace("/","%2F")
            if pd.notna(keyTEST['typeRelation']):
                finalUrl+= "&typeRelation="+ str(keyTEST['typeRelation'])
            if pd.notna(keyTEST['idLocProduit']):
                finalUrl+= "&idLocProduit="+ str(keyTEST['idLocProduit'])
            if pd.notna(keyTEST['typeDemande']):
                finalUrl+= "&typeDemande="+ str(keyTEST['typeDemande'])
            if pd.notna(keyTEST['dateValidite']):
                finalUrl+= "&dateValidite="+ str(keyTEST['dateValidite'])[:10]

            cwd = os.getcwd()
            resultFile=cwd+'/mlr-automatisation-tests/jdd/' +str(keyTEST['id_cas']).replace("/","-")+ '.txt'
            print(resultFile)
            with open(resultFile, 'w') as file:
                file.write(finalUrl)
        
        print("SCRIPT STATUS : SUCCESSFUL")
        return("SCRIPT SUCCESSFUL")
    except Exception as e:
        print("SCRIPT STATUS : FAILED |", e)
        return("SCRIPT FAILED : ", e)

#### call function to execute script
if __name__ == "__main__":
   csv_to_json(csvFilePath)