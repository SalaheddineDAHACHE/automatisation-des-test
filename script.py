import pandas as pd
import json

import os 
cwd = os.getcwd()

csvFilePath=cwd+'/mlr-automatisation-tests/tests/MOE/dev/courtier-pe/fichierMaitre.ods'

### function permit to transform csv file to json data file
def csv_to_json(csvFilePath):
    try:
        dfMAIN = pd.read_excel(csvFilePath, sheet_name='MAIN', usecols=['id_cas','id_TEST'])
        dfTEST = pd.read_excel(csvFilePath, sheet_name='TEST', usecols=range(0, 8))

        for indexMAIN, keyMAIN in dfMAIN.iterrows():
            fileName= str(keyMAIN['id_cas'])
            testList= str(keyMAIN['id_TEST'])
            testList= testList.split('|')

            print(fileName, testList)

            resultFileData = {"listeDemande": []}

            for test in testList:
                for index, keyTEST in dfTEST.iterrows():
                    if str(keyTEST['id_TEST']) == test:
                        fd = {
                                "siren": str(keyTEST['siren']).replace(".0", "") if pd.notna(keyTEST['siren']) else "",
                                "identificationDeclarant": {
                                    "idRosaRelation":  str(keyTEST['idRosaRelation']) if pd.notna(keyTEST['idRosaRelation']) else "",
                                    "typeRelation": str(keyTEST['typeRelation']) if pd.notna(keyTEST['typeRelation']) else "",
                                    "idLocProduit": str(keyTEST['idLocProduit']) if pd.notna(keyTEST['idLocProduit']) else "",
                                },
                                "typeDemande": str(keyTEST['typeDemande']) if pd.notna(keyTEST['typeDemande']) else "",
                                "dateValidite": str(keyTEST['dateValidite'])[:10] if pd.notna(keyTEST['dateValidite']) else "",
                        }
                        resultFileData["listeDemande"].append(fd)

            print(resultFileData)
            cwd = os.getcwd()
            resultFile=cwd+'/mlr-automatisation-tests/jdd/' +str(keyMAIN['id_cas'])+ '.json'
            print(resultFile)
            #resultFile='tests/MOE/dev/courtier-pe/jdd/' +str(keyMAIN['id_cas'])+ '.json'
            with open(resultFile, 'w') as jsonFile:
                jsonFile.write(json.dumps(resultFileData, indent=4))
        
        print("---------------\nSCRIPT STATUS : SUCCESSFUL\n---------------")
        return("SCRIPT SUCCESSFUL")
    except Exception as e:
        print("---------------\nSCRIPT STATUS : FAILED |", e,"\n---------------")
        return("SCRIPT FAILED : ", e)

#### call function to execute script
if __name__ == "__main__":
   csv_to_json(csvFilePath)