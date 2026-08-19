*** Settings ***
Documentation     Example Tests for MOLIERE Project.
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           DateTime
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library           Process
Library           String
Library           squash_tf.TFParamService
Library           SSHLibrary



*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data/courtier
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.10.243
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  dev
${machine_execution}  172.18.0.31
${machine_execution_host}  czp-01-vm-mas-01-rec


*** Test Cases ***
Test L'execution De Batch avec SSH via Bastion
   ${referance}=    Get Param    TC_REFERENCE
   ${jdd}=    Get Param    DSNAME
   ${nom_batch}    Get Param    DS_nom_batch
   ${parametres}   Get Param    DS_parametres
   ${should_contain}  Get Param    DS_should_contain
   ${nom_api}=    Get Param    DS_nom_api
   ${arg1}=       Get Param    DS_arg1
   ${arg2}=       Get Param    DS_arg2

   [documentation]
   ...  = Tester le lancement de batch ${nom_batch} =
   ...  _vider la base si parametre ${reinit_base} valorisé_
   ...  _changer la date système si parametre ${date_systeme} valorisé_
   ...  _tester le lancement de batch ${nom_batch} sans parametres_
   ...  _si le batch échoué le test a échoué_
   [tags]  ${env} ${referance} ${jdd}
   
   #Connection SSH
   Open Connection    ${bastion}   alias=bastion
   Login With Public Key     ${cloud_user}    ${cle_ssh}
    
   Open Connection    ${machine_execution}    alias=${machine_execution_host}
   Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}  jumphost_index_or_alias=bastion
   
   #Lancer batch
   Log To Console    \ntester le lancement de batch 
   ${stdout}    ${stderr}=    Execute Command    sudo -u cpe /app/apicourtierpe/scripts/batch/${nom_batch}    return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}
   Should Contain    ${stdout}    ${should_contain}    PASS
   # verfier les fichier sont present dans le répertoire nomenclature
   Log To Console    \nverfier les fichier sont present dans le répertoire nomenclature
   ${stdout}    ${stderr}=    Execute Command    sudo -u cpe ls -ltr /app/apicourtierpe/nomenclature     return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}

   #Appeler l'API avec curl
   Log To Console    \nAppel API avec des donnée  
   IF  ${{$arg2 is not None}} 
         ${stdout}    ${stderr}=    Execute Command   curl http://172.16.0.21:8080/apicourtierpe-web/api/${nom_api}/${arg1}/${arg2}  return_stderr=True
         Log To Console   ${stdout}
         Log   ${stdout}
   ELSE
         ${stdout}    ${stderr}=    Execute Command   curl http://172.16.0.21:8080/apicourtierpe-web/api/${nom_api}/${arg1}  return_stderr=True
         Log To Console   ${stdout}
         Log   ${stdout}
   END
   
   Log To Console    \nVérification des logs tomcat de l'api
   #Verification dossier log tomcat
   ${stdout}    ${stderr}=    Execute Command    sudo -u tomcat ls -ltrh /var/log/apicourtierpe/apicourtierpe/nomenclature     return_stderr=True

   Log To Console   ${stdout}
   Log   ${stdout}
