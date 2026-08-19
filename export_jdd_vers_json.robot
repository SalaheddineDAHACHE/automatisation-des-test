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
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json


*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
#${REPF}                 ${TEST_PROJECT}/target/execution
${MESSAGLOG}        Nous avons effectué le test avec succès
${env}    MOE
${numero_epro}    19

*** Test Cases ***
Test Multi Batch
    [documentation]
    ...  = Tester le lancement de 1 à n batch ${nom_batch} =
    ...  _vider la base EPRO si parametre ${reinit_base_epro} valorisé_
    ...  _vider la base LIQUIDATION si parametre ${reinit_base_liq} valorisé_
    ...  _vider la base REVERSEMENT si parametre ${reinit_base_rev} valorisé_
    ...  _changer la date système si parametre ${date_systeme} valorisé_
    ...  _charger la base EPRO avec des dépôts si parametre ${epro_os01} valorisé_ 
    ...  _invalider dans la base EPRO des dépôts si parametre ${epro_os33} valorisé_ 
    ...  _lancer de batch ${nom_batch} sans parametres_
    ...  _récupérer les données produites y compris les données de BDD si parametre ${dump_bdd} valorisé_
    ...  _si le batch échoue le test a échoué_

    [tags]  ${env} ${reference} ${jdd}
    
    #Récupérer les paramètres Squash
    ${list_param}    Create Dictionary
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
    ${nom_batch}    Get Param    DS_nom_batch
    Set To Dictionary    ${list_param}    nom_batch=${nom_batch}
    ${champs_additionnel}    Get Param    DS_champs_additionnel    ${EMPTY}   #à corriger dans squash !!
    Set To Dictionary    ${list_param}    champs_additionnel=${champs_additionnel}
    ${niveau_log}    Get Param    DS_niveau_log    DEBUG
    Set To Dictionary    ${list_param}    niveau_log=${niveau_log}
    ${mode_bouchon}    Get Param    DS_mode_bouchon    false
    Set To Dictionary    ${list_param}    mode_bouchon=${mode_bouchon}
    ${destinataires_mail_copie}    Get Param    DS_destinataires_mail_copie    ${EMPTY}
    Set To Dictionary    ${list_param}    destinataires_mail_copie=${destinataires_mail_copie}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${date_rejeu_cu4}    Get Param    DS_date_rejeu_cu4    ${EMPTY}
    Set To Dictionary    ${list_param}    date_rejeu_cu4=${date_rejeu_cu4}
    ${date_recherche_epro}    Get Param    DS_date_recherche_epro    2024-01-01 04:00:00
    Set To Dictionary    ${list_param}    date_recherche_epro=${date_recherche_epro}
    ${reinit_base_epro}    Get Param    DS_reinit_base_epro    0
    Set To Dictionary    ${list_param}    reinit_base_epro=${reinit_base_epro}
    ${reinit_base_liq}    Get Param    DS_reinit_base_liq    0
    Set To Dictionary    ${list_param}    reinit_base_liq=${reinit_base_liq}
    ${reinit_base_rev}    Get Param    DS_reinit_base_rev    0
    Set To Dictionary    ${list_param}    reinit_base_rev=${reinit_base_rev}
    ${should_contain}  Get Param    DS_should_contain    SUCCES DU LANCEMENT DU BATCH.
    Set To Dictionary    ${list_param}    should_contain=${should_contain}
    ${epro_os01}    Get Param    DS_epro_os01    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os01=${epro_os01}
    ${epro_os33}    Get Param    DS_epro_os33    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os33=${epro_os33}
    ${dump_bdd}    Get Param    DS_dump_bdd    ${EMPTY}
    Set To Dictionary    ${list_param}    dump_bdd=${dump_bdd}    
    ${jdd_ensudad}  Get Param    DS_jdd_ensudad   ${EMPTY}
    Set To Dictionary    ${list_param}    jdd_ensudad=${jdd_ensudad}
    ${env}   Get Param    DS_env   MOE
    Set To Dictionary    ${list_param}    env=${env}
    ${numero_epro}   Get Param    DS_num_epro   27

    IF    '${env}' == 'MOA' 
        ${numero_epro}   Set Variable  13
    END
    Set To Dictionary    ${list_param}    numero_epro=${numero_epro}
    Log To Console    ${list_param}
    LOG   ${list_param}
    ${jsonCleaned}    Evaluate    json.dumps(${list_param}, sort_keys=True, indent=4) 
    #Create Directory    ${REPF}/report
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    Create File    ${REPF}/${now}_parametres.json    ${jsonCleaned}
    
   