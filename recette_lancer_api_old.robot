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
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/nomenclature/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOE
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_nomenclature][host]
${machine_execution_host}  ${${env}}[serveur_execution_nomenclature][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/${${env}}[serveur_execution_nomenclature][host]-int:8080${nomenclature}[url_cible_parametre]
#${id_cas}    Get Param    DS_id_cas

*** Test Cases ***

Test Curl Get Request API Rest
    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    #${jsonFolder}    OperatingSystem.List Directory    ${jsonFolderName}
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
    # récuperer x_correlation_id dépuis les parametres de fichier json ou passer en parametres
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${nomenclature}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    #${id_cas}    Get Param    DS_id_cas   #récupere le cas id
    #Set To Dictionary    ${list_param}    id_cas=${id_cas}
    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    #SSHLibrary.Get file    ${mlr}[repertoire_fichiers_json]${id_cas}  
    #${json}  OperatingSystem.Get File   ${id_cas}
    ${nom_api}=    Get Param    DS_nom_api
    Set To Dictionary    ${list_param}    nom_api=${nom_api}
    ${dateFinValidite}=       Get Param    DS_dateFinValidite
    Set To Dictionary    ${list_param}    dateFinValidite=${dateFinValidite}
    ${dateDebutValidite}=       Get Param    DS_dateDebutValidite
    Set To Dictionary    ${list_param}    dateDebutValidite=${dateDebutValidite}


    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8

    #Connection SSH au serveur de nomenclature
    Connection SSH    serveur_execution_nomenclature    ${env}

    #cleanup des logs avant l'éxécution
    #${stdout}    ${stderr}=    Execute Command    sudo -u mlr rm -rf /var/log/apinomenclature/apinomenclature/api1/api-logs && sudo -u mlr mkdir /var/log/apinomenclature/apinomenclature/api1/api-logs return_stderr=True
    #${stdout}    ${stderr}=    Execute Command    sudo -u mlr rm -rf /var/log/apinomenclature/apinomenclature/api2/api-logs/ && sudo -u mlr mkdir /var/log/apinomenclature/apinomenclature/api2/api-logs return_stderr=True
    #${stdout}    ${stderr}=    Execute Command    sudo -u mlr rm -rf /tmp/api-logs/  return_stderr=True

    # éxécuter les requete curl dépuis la machine de nomenclature
    ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" ${url_cible_parametre}/${nom_api}  return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    Create File    ${REPF}/${now}_response.json    '${stdout}'   UTF-8 
    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u mlr cp -rf /var/log/apinomenclature/apinomenclature/api1/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    OperatingSystem.Create Directory    ${REPF}/report_${nom_api}
    SSHLibrary.Get Directory       /tmp/api-logs  ${REPF}/report_${nom_api}
    ${stdout}=    Run    cd ${REPF}/report_${nom_api}/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[${nom_api}\].json\"\' \\\;

    OperatingSystem.List Directory        ${REPF}/report_${nom_api}/api-logs