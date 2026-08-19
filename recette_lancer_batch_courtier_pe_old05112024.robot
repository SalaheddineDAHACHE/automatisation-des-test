*** Settings ***
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           DateTime
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library ocess
Library           String
Library           AllureLibrary
Library           squash_tf.TFParamService
Library           SSHLibrary

*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/courtier-pe/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.10.243
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${machine_execution}  172.18.0.31
${machine_execution_host}  czp-01-vm-mas-01-rec
${sftp_server}    mlidgsa003.a3025
${sftp_user}    mlr
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}  9224
${serveur_deploiement_oda_user}  admmli
${url_cible_parametre}   http:\/\/172.16.0.21:8080/apicourtierpe-web/api/rechercherAgrementPE


*** Test Cases ***

Test Curl Get Request API Rest CourtierPE
    #Lister les fichers json géneré 
    ${jsonFolder}    OperatingSystem.List Directory    ${jsonFolderName}
    ${x_correlation_id}   Get Param    DS_x_correlation_id
    #${jsonfilepath}    Get Param    DS_jsonfilepath
    ${id_cas}    Get Param    DS_id_cas

    #${url_cible_parametre}   Get Param  DS_url_cible_parametre
    #ouverture de connexion au serveur ftp via le serveur de déploiement serveur_deploiement_oda --- etap 1
    Open Connection    ${serveur_deploiement_oda}   alias=bastion  port=${serveur_deploiement_oda_port}
    Login With Public Key     ${serveur_deploiement_oda_user}    keyfile=${cle_ssh}
    Open Connection   ${sftp_server}    alias=${sftp_server}
    Login With Public Key  username=${sftp_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion
    SSHLibrary.Get file    /home/mlr/testdir/ods/jdd/${id_cas}  
    ${json}  OperatingSystem.Get File   ${id_cas}
    Close Connection

    #Connection SSH au serveur de courtier-pe
    #connection au bastion 
    Open Connection    ${bastion}   alias=bastion
    Login With Public Key     ${cloud_user}    ${cle_ssh}
    #connection a la machine d'execution  
    Open Connection    ${machine_execution}    alias=${machine_execution_host}
    Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}  jumphost_index_or_alias=bastion

    #cleanup des logs
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /var/log/apicourtierpe/apicourtierpe/api-logs/ && sudo -u cpe mkdir /var/log/apicourtierpe/apicourtierpe/api-logs  return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /tmp/api-logs/  return_stderr=True

    
    # éxécuter les requete curl dépuis la machine de courtier pe 
    ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" -d '${json}' ${url_cible_parametre}  return_stderr=True 
    
    # telecharger les fichiers 
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe cp -rf /var/log/apicourtierpe/apicourtierpe/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    OperatingSystem.Create Directory    ${REPF}/report
    SSHLibrary.Get Directory       /tmp/api-logs  ${REPF}/report
    #OperatingSystem.Copy file     ${jsonFolderName}/${id_cas}    ${REPF}/report/testfile.json
    OperatingSystem.Copy file     ${id_cas}    ${REPF}/report/testfile.json  
    OperatingSystem.List Directory        ${REPF}/report/api-logs