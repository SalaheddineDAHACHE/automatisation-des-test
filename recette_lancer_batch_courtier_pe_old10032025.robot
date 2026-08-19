*** Settings ***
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
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json

*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/courtier-pe/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès

${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${bastion}  ${${env}}[bastion_cpe][host]
${machine_execution}  ${${env}}[serveur_execution_cpe_mas_1][host]
${machine_execution_host}  ${${env}}[serveur_execution_cpe_mas_1][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/${${env}}[serveur_execution_cpe_mas_1][host]-int:8080${CPE}[url_cible_parametre]
${id_cas}     Get Param    DS_id_cas

*** Test Cases ***

Test Curl Get Request API Rest CourtierPE
    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    #${jsonFolder}    OperatingSystem.List Directory    ${jsonFolderName}
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
    # récuperer x_correlation_id dépuis les parametres de fichier json ou passer en parametres
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${CPE}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    ${id_cas}    Get Param    DS_id_cas   #récupere le cas id
    Set To Dictionary    ${list_param}    id_cas=${id_cas}
    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    SSHLibrary.Get file    ${CPE}[repertoire_fichiers_json]${id_cas}  
    ${json}  OperatingSystem.Get File   ${id_cas}

    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8

    #Connection SSH au serveur de courtier-pe
    Connection SSH    serveur_execution_cpe_mas_1    ${env}

    #cleanup des logs avant l'éxécution
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /var/log/apicourtierpe/apicourtierpe/api-logs/ && sudo -u cpe mkdir /var/log/apicourtierpe/apicourtierpe/api-logs  return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /tmp/api-logs/  return_stderr=True

    # éxécuter les requete curl dépuis la machine de courtier pe 
    ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" -d '${json}' ${url_cible_parametre}  return_stderr=True
    
    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe cp -rf /var/log/apicourtierpe/apicourtierpe/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    OperatingSystem.Create Directory    ${REPF}/report_${id_cas}
    SSHLibrary.Get Directory       /tmp/api-logs  ${REPF}/report_${id_cas}
    ${stdout}=    Run    cd ${REPF}/report_${id_cas}/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[${id_cas}\].json\"\' \\\;
    OperatingSystem.Copy file     ${id_cas}    ${REPF}/report_${id_cas}/test_${id_cas}.json  

    OperatingSystem.List Directory        ${REPF}/report_${id_cas}/api-logs

    #ajouter une étape pour sauvgarder l'ancien répertoire data 
    #vérifier que le répertoire data précedent n'exsite pas
    TRY 
        ${check_rep}=    OperatingSystem.List Directory    data_prev 
        OperatingSystem.Run  cp -rf data_prev/* ${TEST_PROJECT}/target/data/
        OperatingSystem.Run  cp -rf ${TEST_PROJECT}/target/data/* data_prev/
    EXCEPT    
        OperatingSystem.Create Directory   data_prev
        OperatingSystem.Run  cp -rf ${TEST_PROJECT}/target/data/* data_prev/
    END

