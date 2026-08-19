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
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json
Variables         config_traitements_fichier_compare.json
Library           compare_tnr.py

*** Variables ***
${env}    MOA
${TEST_PROJECT}         %{TEST_PROJECT}
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${machine_execution}  ${${env}}[serveur_execution_nomenclature_manpe][host]
${machine_execution_host}  ${${env}}[serveur_execution_nomenclature_manpe][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]


*** Test Cases ***
Test Chargement JDD nomenclature
    ${db_name}   Set Variable   ${${env}}[bdd_nomenclature_manpe][name]
    ${db_host}   Set Variable   ${${env}}[bdd_nomenclature_manpe][host]
    ${db_port}   Set Variable   ${${env}}[bdd_nomenclature_manpe][port]
    ${db_username}  Set Variable   ${${env}}[bdd_nomenclature_manpe][user]
    ${db_password}  Set Variable   ${${env}}[bdd_nomenclature_manpe][password]

    ${reinit_base_nomenclaturePE}    Get Param    DS_reinit_base_nomenclaturePE    1

    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}

    ${nomFichierOds}=       Get Param    DS_nomFichierOds   chargement_initial_model_01022026.ods
    Set To Dictionary    ${list_param}    nomFichierOds=${nomFichierOds}

    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${nomenclature}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}

    ${nomFichierNomenclatureEU}=       Get Param    DS_nomFichierNomenclatureEU   Nomenclature\ FR_02_2026.xlsx
    ${nomFichierNomenclatureEU}=    Evaluate    '${nomFichierNomenclatureEU}'.replace(' ','\ ')

    Set To Dictionary    ${list_param}    ${nomFichierNomenclatureEU}=${nomFichierNomenclatureEU}


    ${dateApplication}=       Get Param    DS_dateApplication    2026-02-01
    Set To Dictionary    ${list_param}    dateApplication=${dateApplication}

    ${elaguer}=       Get Param    DS_elaguer    0
    Set To Dictionary    ${list_param}    elaguer=${elaguer}


    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #créer un script de jdd d'entrée 
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}
    #sauvgarder les resultas dans un répertoire avec le nom de répértoire tnr
    Set To Dictionary    ${list_param}    repertoire_tnr=${ids_test}[dir_tnr]
    Set global variable  ${REPF}    ${REPF}/${ids_test}[dir_tnr]  
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    
    ${dir_save}    Set Variable    ${REPF}/chargment_initial
    #connection au serveur sftp 
    Connection SSH    serveur_ftp    ${env}
    SSHLibrary.Get File    /home/mlr/testdir/jdd_nomenclature/${nomFichierOds}    ${nomFichierOds}
    SSHLibrary.Get File    /home/mlr/testdir/jdd_nomenclature/${nomFichierNomenclatureEU}    ${nomFichierNomenclatureEU}
    IF   '${env}' == 'MOA'
        ${prefix}=   Set variable  rec
    ELSE
        ${prefix}=   Set variable  dev
    END

    #Connection SSH au serveur de nomenclature

    #Création d'un tunnel
    Connection SSH    serveur_deploiement    ${env}
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 6533|wc -l   return_stderr=True
    LOG  ${stdout}
    IF  '${stdout}' != '1'
        LOG  port 6533 working 
    ELSE
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 6533:mpe-01-vm-api-nomenclature-01-${prefix}:22 cloudadm@mpe-01-vm-api-nomenclature-01-${prefix} > /dev/null 2>&1 & disown
        sleep  2
    END 
    
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 6544|wc -l   return_stderr=True
    IF  '${stdout}' != '1'
        LOG  port 6544 working
    ELSE 
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 6544:mpe-01-vm-bdd-01-${prefix}:22 cloudadm@mpe-01-vm-bdd-01-${prefix} > /dev/null 2>&1 & disown
        sleep  2s
    END 

    
    Connection SSH    serveur_execution_nomenclature_manpe    ${env}

    IF  '${reinit_base_nomenclaturePE}' != '0'        
        SSHLibrary.Create Local SSH Tunnel 	5885 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5885
        Connection SSH    serveur_execution_nomenclature_manpe    ${env}

        SSHLibrary.Execute Command    sudo -u nomenclaturepe cp -rf /app/nomenclaturepe/scripts/db/scripts_sql/ /tmp/ && sudo chmod -R 777 /tmp/scripts_sql/*
        SSHLibrary.Execute Command    sudo -u nomenclaturepe cp -rf /app/nomenclaturepe/scripts/db/import_data.sql /tmp/scripts_sql/ && sudo chmod -R 777 /tmp/scripts_sql/*
        SSHLibrary.List Files In Directory    /tmp/scripts_sql/
        SSHLibrary.Get File    /tmp/scripts_sql/create_schema_mlrnom.sql     create_schema.sql
        SSHLibrary.Get File    /tmp/scripts_sql/delete_schema_mlrnom.sql     delete_schema.sql 
        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=delete_schema.sql 
        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=create_schema.sql
    END

    SSHLibrary.Put File    ${nomFichierOds}   /home/cloudadm/
    SSHLibrary.Put File    ${nomFichierNomenclatureEU}   /home/cloudadm/
    ${anee}    ${mois}    ${jour} =    Split String    ${dateApplication}    -

    ${stdout}    ${stderr}=    Execute Command    sudo mv ${nomFichierOds} /app/manpe-chargement-agent/ && sudo chown manpe-chargement-agent:manpe-chargement-agent /app/manpe-chargement-agent/${nomFichierOds}   return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo cp ${nomFichierNomenclatureEU} '/app/manpe-chargement-agent/files/src_py/nomenclature_data/Nomenclature_FR_${mois}_${anee}.xlsx' && sudo chown manpe-chargement-agent:manpe-chargement-agent /app/manpe-chargement-agent/files/src_py/nomenclature_data/Nomenclature_FR_${mois}_${anee}.xlsx   return_stderr=True
    
    LOG   ${stdout}
    #lancer le chargment 
    ${stdouttraitement}    ${stderr}=    Execute Command    sudo -u manpe-chargement-agent bash -c '/app/manpe-chargement-agent/venv_agent/bin/python /app/manpe-chargement-agent/lire_tables_maitre_nomenclaturepe_chargement_initial.py /app/manpe-chargement-agent/${nomFichierOds} ${dateApplication}'   return_stderr=True  
    LOG   ${stdouttraitement}
    
    #${stdout2}    ${stderr}=    Execute Command    sudo mv /app/manpe-chargement-agent/dump_recette_man.sql /home/cloudadm/ && sudo chown cloudadm:cloudadm /home/cloudadm/dump_recette_man.sql   return_stderr=True
    #SSHLibrary.Get File    /home/cloudadm/dump_recette_man.sql    ${REPF}/output_dump.sql

    Create File    ${REPF}/output_errors.txt    '${stdouttraitement}'   UTF-8
    #${stdouttraitement}    ${stderr}=    Execute Command   sudo cat /app/manpe-chargement-agent/dump_recette_man_errors.sql  return_stderr=True
    
    
    IF  '${elaguer}' == '1'
        ${stdout}    ${stderr}=    Execute Command   sudo systemctl restart nomenclaturepe01.service   return_stderr=True
        Sleep  10s
        ${url_cible_parametre}=   Set Variable   http:\/\/mpe-01-vm-api-nomenclature-01-rec-int:8080${manpe_api1}[url_cible_parametre]        
        ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" 'http://localhost:8080/nomenclaturepe/api/nomenclatures-taric'  return_stderr=True
        #${jsonCleanedAfter}    Evaluate    json.dumps(${dataAfter}, sort_keys=True, indent=4)
        ${json_string}=    evaluate    json.dumps(${stdout}, sort_keys=True, indent=4)    json
        Create File    ${REPF}/retour_api_taric_avant_elageur.json    ${json_string}   UTF-8

        ${stdout1}    ${stderr}   ${rc}=    Execute Command    sudo -u manpe-chargement-agent bash -c '/app/manpe-chargement-agent/venv_agent/bin/python /app/manpe-chargement-agent/elaguer_nomenclature.py'   return_stderr=True    return_rc=True
        IF   '${rc}' == '0'
            LOG   ${stdout1}
            LOG   ${stderr}
        END
        IF   '${rc}' != '0'
            LOG     echec dans le script d'elagage 
            LOG   ${stderr}
            LOG TO CONSOLE   ${stderr}
            LOG   ${stderr}
            LOG TO CONSOLE   ${stderr}
            Create File    ${REPF}/elaguer_out.txt    '${stderr}'   UTF-8
            Run keyword if   ${rc}==1    fail    Script d'élagage fail
        END
        
        Create File    ${REPF}/elaguer_out.txt    '${stdout1}'   UTF-8
        ${stdout}    ${stderr}=    Execute Command   sudo systemctl restart nomenclaturepe01.service   return_stderr=True
        Sleep  5s
        ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" 'http://localhost:8080/nomenclaturepe/api/nomenclatures-taric'  return_stderr=True
        

        # Vérifiez d'abord si stdout est vide ou None
        ${text_out}=    Set Variable If    '$stdout == $None'  \{\}    ${stdout}
        # Si stdout est vide, initialisez json_string avec une chaîne vide
        ${json_string}=    Set Variable If    '$text_out == ${EMPTY}'    ${EMPTY}    ${json_string}
        # Sinon, convertissez en JSON
        ${json_string}=    Evaluate
        ...    json.dumps(${text_out}, sort_keys=True, indent=4)    json
        Create File    ${REPF}/retour_api_taric_apres_elageur.json    ${json_string}    encoding=UTF-8

    END

    #IF    stdout != EMPTY and elaguer == 1
    #${json_string}=    Evaluate    json.dumps(${stdout}, sort_keys=True, indent=4)    json
    #Create File    ${REPF}/retour_api_taric_apres_elageur.json    ${json_string}    encoding=UTF-8
    #END
#
    #IF    stdout == EMPTY and elaguer == 1
    #Log    retour de l'api vide
    #Create File    ${REPF}/retour_api_taric_apres_elageur.json    ${EMPTY}    encoding=UTF-8
    #END
#
    #LOG TO CONSOLE   Test Terminé

    #Should Be Empty  ${stdouttraitement}



     
