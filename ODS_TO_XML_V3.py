import xml.etree.ElementTree as ET                                                         # pour parser les fichiers xml
import copy
import json
import pyexcel
from pyexcel_ods3 import get_data


def maj_xml(listName,listValue,rootXmlTemplate):
    #attention : les donnees_file du fichier ods est une variable utilisée par la fonction alors que pas en paramètre
    rootTemp = copy.deepcopy(rootXmlTemplate)

    #liste qui permet de savoir si une balise de type "$" a déjà été traitée et fait l'objet d'un remove
    listBaliseDollar = []

    for i, (balise,value) in enumerate(zip(listName,listValue)):
        
        #print(i, balise, value)

        #premiere colonne correspond au nom de fichier à créer
        if i != 0:

            #cas des balises répétables - passer en paramètre le node xml à traiter / dupliquer quand on mettra en fonction
            if "#" in  balise:
                
                nomBaliseRep = balise[:-1]
                
                #recherche du noeud correspondant à la balise dans le xml et son parent - gérer le cas où un même noeud a différents nom selon le template
                for BaliseToRep in nomBaliseRep.split("|"):
                    baliseRepetable = rootTemp.find(".//" + BaliseToRep)
                    baliseRepetableParent = rootTemp.find(".//" + BaliseToRep + "/..")
                    if baliseRepetable is not None:
                        break

                if baliseRepetable is not None:
                    copyBaliseRepetable = copy.deepcopy(baliseRepetable)
                
                    #suppression de la balise à répéter avant modification des valeurs
                    baliseRepetableParent.remove(baliseRepetable)

                    #liste des identifiants dans la feuille correspondant au noeud répétable
                    listId = [row[0] for row in donnees_file[nomBaliseRep] if row !=[]]

                    #boucle sur les identifiants de balise à répéter
                    for n, iteration in enumerate(value.split('|')):
                        nodeRepetable = copy.deepcopy(copyBaliseRepetable)
                        valueXml = donnees_file[nomBaliseRep][listId.index(iteration)]   #ne retient qu'une ligne si plusieurs ont le même id
                        nodeMaj = maj_xml(donnees_file[nomBaliseRep][0], valueXml, nodeRepetable)
                        baliseRepetableParent.insert(n, nodeMaj)
                    
            #cas des attributs ds balises
            elif "@" in balise:

                if balise.split("@")[0]:
                #bloc dans le cas où balise contient le nom de balise avant le @
                    if rootTemp.tag == balise.split("@")[0]:
                        nodeToMajAttrib = rootTemp
                    else:
                        nodeToMajAttrib = rootTemp.find(".//" + balise.split("@")[0])
                else:
                #bloc dans le cas où seul est mentionné le nom de l'attribut pour la généricité entre les OS - on pourrait le mettre dans le else
                    if balise.split("@")[1] in rootTemp.attrib:
                        nodeToMajAttrib = rootTemp
                    else:
                        nodeToMajAttrib = rootTemp.find(".//*[@" + balise.split("@")[1] + "]")
                
                if nodeToMajAttrib is not None:
                    if value == "NULL":
                        nodeToMajAttrib.attrib.pop(balise.split("@")[1])  #a supprimer
                    else:
                        nodeToMajAttrib.set(balise.split("@")[1], str(value)) #TEST:OK
            
            #cas des balises répétables dont le contenu est dans la ligne directement
            elif "$" in  balise:
                if value:
                    nomBaliseRep = balise[:-1]
                    baliseRepetable = rootTemp.find(".//" + nomBaliseRep)
                    if ('eFisc' in nomBaliseRep) and ('IRepEF' not in value):
                        value = value+'|IRepEF:0' 

                    if baliseRepetable is not None:
                        copyBaliseRepetable = copy.deepcopy(baliseRepetable)
                        baliseRepetableParent = rootTemp.find(".//" + nomBaliseRep + "/..")

                        if nomBaliseRep not in listBaliseDollar:
                            baliseRepetableParent.remove(baliseRepetable)
                            listBaliseDollar.append(nomBaliseRep)
                            #print(listBaliseDollar,'remove:',baliseRepetable)
    
                        #boucle sur les données à mettre à jour pour créer liste balise et liste value à maj
                        

                        baliseXml = [x.split(":")[0] for x in value.split("|")]
                        baliseXml.insert(0,"") #gestion du premier rang normalement dévolu à l'id du cas
                        valueXml = [x.split(":")[1] for x in value.split("|")]
                        valueXml.insert(0,"") #gestion du premier rang normalement dévolu à l'id du cas
    
                        #maj xml
                        nodeMaj = maj_xml(baliseXml, valueXml, copyBaliseRepetable)
                        n = len(baliseRepetableParent)
                        baliseRepetableParent.insert(n,nodeMaj)
                    
                        

            #cas des balises simples
            else:
                if rootTemp.tag == balise:
                    nodeToMaj = rootTemp
                else:
                    nodeToMaj = rootTemp.find(".//" + balise)
                
                if nodeToMaj is not None:
                    if value == "NULL":
                        nodeParent = rootTemp.find(".//" + balise + "/..")
                        nodeParent.remove(nodeToMaj)  #a supprimer
                    else:
                        nodeToMaj.text = str(value) #TEST:OK

    return rootTemp

def create_xml_from_ods(dirFicOds, ficOds, dirTemplate, dirXml, env_epro='ZA'):

    #print(dirFicOds)
    #print(ficOds)
    #print(dirTemplate)
    #print(dirXml)

    #ouverture du fichier ods
    global donnees_file
    #donnees_file = get_data(dirFicOds + ficOds)

    #print(json.dumps(donnees_file))

    #book_dict = pyexcel.get_book_dict(file_name=dirFicOds + ficOds)
    #for key, item in book_dict.items():
    #    print(json.dumps({key: item}))
    donnees_file = pyexcel.get_book_dict(file_name=dirFicOds + ficOds)
    #print('----------------------------------\n\n\n\n\n')  

    #print(book_dict['test'][0])
    for k,v in donnees_file.items():
        prev = donnees_file[k][0][0]
        i=0
        for item in donnees_file[k][0]:
            if item == '':
                item = prev
                donnees_file[k][0][i] = item
            prev= item
            i+=1
    #constitution du tableau des cas de tests et JDD par OS
    dicOS = {}
    for i, cell in enumerate(donnees_file["Main"][0]):
        if "OS" in cell:
            dicOS[i] = cell

    #constitution liste balise initiale dans l'onglet OS
    listBalise = donnees_file["OS"][0] #attention, contient le nom du cas de test, sinon rajouter[1:]

    #boucle sur les différents cas du fichier ods
    for testCase in donnees_file["Main"][1:]:
        if testCase != []:
            nameCase = testCase[0]
            #print(nameCase)
            

            #boucle sur les différentes OS à générer
            for i, caseOs in enumerate(testCase[1:max(dicOS.keys())+1]):
                #trouver l'OS à générer
                if caseOs:
                    #ouverture de la template xml
                    if env_epro == 'ZU':
                        tree = ET.parse(dirTemplate + dicOS[i+1] +"_ZU_template.xml")
                    else:
                        tree = ET.parse(dirTemplate + dicOS[i+1] +"template.xml")
                    rootInit = tree.getroot()

                    #recuperation des donnees du cas de test
                    for values in donnees_file["OS"][1:]:
                        if values != []:
                            #trouver les lignes à traiter
                            if values[0] == caseOs:
                                #maj xml template
                                xmlMaj = maj_xml(listBalise, values, rootInit)
                                #ecriture fichier
                                if env_epro == 'ZU':
                                    with open(dirXml + dicOS[i+1] + "_ZU_" + nameCase + ".xml", 'wb') as f:
                                        ET.ElementTree(xmlMaj).write(f, xml_declaration=True, method='xml', encoding='UTF-8')
                                else:
                                    with open(dirXml + dicOS[i+1] + "_" + nameCase + ".xml", 'wb') as f:
                                        ET.ElementTree(xmlMaj).write(f, xml_declaration=True, method='xml', encoding='UTF-8')
                                #ET.ElementTree(xmlMaj).write(dirXml + dicOS[i+1] + "_" + nameCase + ".xml", xml_declaration=True, method='xml', encoding='UTF-8')



#prévoir une fonction de controles des éléments : les balise existent-elles dans le fichier xml, etc.
