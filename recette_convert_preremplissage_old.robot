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
Library           get_api.py
Library           lire_tables_maitre_preremplissage.py
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json


*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/preremplissage/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_preremplissage][host]
${machine_execution_host}  ${${env}}[serveur_execution_preremplissage][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/mlr-01-vm-api-preremplissage-01-rec-int:8080${preremplissage}[url_cible_parametre]
${env}    MOA

*** Test Cases ***

INSERT BDD PREREMPLISSAGE

    #recuperation des parametre de la BDD
    ${db_name}   Set Variable   ${${env}}[bdd_preremplissage][name]
    ${db_host}   Set Variable   ${${env}}[bdd_preremplissage][host]
    ${db_port}   Set Variable   ${${env}}[bdd_preremplissage][port]
    ${db_username}  Set Variable   ${${env}}[bdd_preremplissage][user]
    ${db_password}  Set Variable   ${${env}}[bdd_preremplissage][password]

    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
    # récuperer x_correlation_id dépuis les parametres de fichier json ou passer en parametres
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${nomenclature}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}\[jdd]'
    ${nom_api}=    Get Param    DS_nom_api
    Set To Dictionary    ${list_param}    nom_api=${nom_api}
    ${dateFinValidite}=       Get Param    DS_dateFinValidite
    Set To Dictionary    ${list_param}    dateFinValidite=${dateFinValidite}
    ${dateDebutValidite}=       Get Param    DS_dateDebutValidite
    Set To Dictionary    ${list_param}    dateDebutValidite=${dateDebutValidite}
    ${db_host}=     Get Param    DS_db_host   ${db_host} 
    Set To Dictionary    ${list_param}    db_host=${db_host}
    ${db_port}=     Get Param    DS_db_port   ${db_port}
    Set To Dictionary    ${list_param}    db_port=${db_port}
    ${db_name}=     Get Param    DS_db_name    ${db_name}
    Set To Dictionary    ${list_param}    db_name=${db_name}
    ${db_username}=     Get Param    DS_db_username   ${db_username}
    Set To Dictionary    ${list_param}    db_username=${db_username}
    ${db_password}=   Get Param  DS_db_password   ${db_password}  
    Set To Dictionary    ${list_param}    db_password=${db_password}
    ${referance}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    referance=${referance}
    ${jdd_sql}=    Get Param    DS_fichier_sql   ${EMPTY}
    Set To Dictionary    ${list_param}    jdd_sql=${jdd_sql}
    ${reinit_base_preremplissage}    Get Param    DS_reinit_base_preremplissage    0
    Set To Dictionary    ${list_param}    reinit_base_preremplissage=${reinit_base_preremplissage}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}

    ${jdd_ods}    Get Param    DS_jdd_ods    Matrice_API_02_ex.ods   
    Set To Dictionary    ${list_param}    jdd_ods=${jdd_ods}

    ${id_cas}    Get Param    DS_id_cas    ${EMPTY}
    Set To Dictionary    ${list_param}    id_cas=${id_cas}

    ${no_purge}    Get Param    DS_purge_bdd    0
    Set To Dictionary    ${list_param}    date_systeme=${no_purge}
    
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}
    #sauvgarder le resultas dans un répertoire avec le nom de répértoire tnr
    Set global variable  ${REPF}    ${REPF}/${ids_test}[dir_tnr]


    ${jdd}=    Get Param    DSNAME
    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    Connection SSH    serveur_ftp    ${env}
    SSHLibrary.Get File  /home/mlr/testdir/preremplissage/ods/${jdd_ods}    ${jdd_ods}
    
    ${data}=   Read Ods Preremplissage  name_datasheet=${jdd_ods}    id_test=${id_cas}   
    log   ${data}
    log to console  ${data} 
    Create File    ${REPF}/Test_[${ids_test}[dir_tnr]]_${jdd_ods}_${id_cas}_insert_pr.sql    ${data}   UTF-8
    SSHLibrary.Put File  ${REPF}/Test_[${ids_test}[dir_tnr]]_${jdd_ods}_${id_cas}_insert_pr.sql  /home/mlr/testdir/preremplissage/jdd_sql/ 
    log to console    ${data}
