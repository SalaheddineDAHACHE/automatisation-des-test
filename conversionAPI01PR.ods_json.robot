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
Library           preremplissage_convert_ods_to_json.py
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json

*** Variables ***
${TEST_PROJECT}          %{TEST_PROJECT}
${REPF}                  ${TEST_PROJECT}/target/data
${MESSAGLOG}             Nous avons effectué le test avec succès
${cloud_user}            cloudadm
${cle_ssh}               /home/squash-agent/.ssh/id_rsa
${env}                   MOE
${bastion}               ${${env}}[bastion_zu][host]
${machine_execution}   ${${env}}[serveur_execution_preremplissage][host]
${machine_execution_host}  ${${env}}[serveur_execution_preremplissage][host]
${sftp_server}    ${${env}}[serveur_ftp][host]
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}   ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}   ${${env}}[serveur_deploiement][user]
${url_cible_parametre}   http:\/\/mlr-01-vm-api-preremplissage-01-dev-int:8080${preremplissage}[url_cible_parametre]

*** Test Cases ***
API01_ods_to_json
    ${list_param}    Create Dictionary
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
    ${referance}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    referance=${referance}
    ${jdd_sql}=    Get Param    DS_fichier_sql   ${EMPTY}
    Set To Dictionary    ${list_param}    jdd_sql=${jdd_sql}
    ${reinit_base_nomenclaturePE}    Get Param    DS_reinit_base_nomenclaturePE    0
    Set To Dictionary    ${list_param}    reinit_base_nomenclaturePE=${reinit_base_nomenclaturePE}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    
    # Initialisation des paramètres
    ${db_name}=           Set Variable   ${${env}}[bdd_preremplissage][name]
    ${db_host}=           Set Variable   ${${env}}[bdd_preremplissage][host]
    ${db_port}=           Set Variable   ${${env}}[bdd_preremplissage][port]
    ${db_username}=       Set Variable   ${${env}}[bdd_preremplissage][user]
    ${db_password}=       Set Variable   ${${env}}[bdd_preremplissage][password]
    ${reference}=         Get Param    TC_REFERENCE
    ${jdd_ods}=           Get Param    DS_jdd_ods    fichierMaitreAPI01_PR.ods
    ${tc_exec_id}=        Get Param    TC_EXECUTION_ID
    ${ids_test}=          Get Test Of Execution   id_execution=${tc_exec_id}
    ${dir_tnr}=           Get From Dictionary     ${ids_test}  dir_tnr
    Set Global Variable   ${REPF}  ${REPF}/${dir_tnr}


    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    
    #connexion au serveur_ftp
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    Connection SSH    serveur_ftp    ${env}
    SSHLibrary.Get File  /home/mlr/testdir/preremplissage/ods/${jdd_ods}    ${TEST_PROJECT}/${jdd_ods}

    Log To Console    ${TEST_PROJECT}
    Log To Console    ${CURDIR}
    #Appel de la fonction Convert Ods Vers Json pour générer le contenu json
    ${result}=    Convert Ods Vers Json    odsFilePath=${TEST_PROJECT}/${jdd_ods}   jddDirectory=${CURDIR}
    Log To Console    Résultat de convert_ods_vers_json : ${result}
    Log    ${result}

    #Création du fichier texte avec le contenu généré
    FOR   ${file}  IN   @{result}
        #OperatingSystem.Copy File   ${TEST_PROJECT}${file}   ${file}        
        Log To Console    Fichier transféré : ${file}
        SSHLibrary.Put File   ${file}    /home/mlr/testdir/preremplissage/id_case
    END