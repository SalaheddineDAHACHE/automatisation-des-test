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
Variables         config_reseau_v2.json
Variables         config_service.json
Variables         config_repository.json

*** Variables ***
${env}    MOA
${environment}    MOA
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/nomenclature/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_nomenclature][host]
${machine_execution_host}  ${${env}}[serveur_execution_nomenclature][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/mlr-01-vm-api-nomenclature-01-rec-int:8080${nomenclature}[url_cible_parametre]


*** Test Cases ***

Test Curl Get Request API Rest
    #recuperation des parametre de la BDD
    ${db_name}   Set Variable   ${${env}}[bdd_nomenclature][name]
    ${db_host}   Set Variable   ${${env}}[bdd_nomenclature][host]
    ${db_port}   Set Variable   ${${env}}[bdd_nomenclature][port]
    ${db_username}  Set Variable   ${${env}}[bdd_nomenclature][user]
    ${db_password}  Set Variable   ${${env}}[bdd_nomenclature][password]
    ${env}  Set Global Variable   ${env}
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
    ${reinit_base_nomenclaturePE}    Get Param    DS_reinit_base_nomenclaturePE    0
    Set To Dictionary    ${list_param}    reinit_base_nomenclaturePE=${reinit_base_nomenclaturePE}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${jdd}=    Get Param    DSNAME
    Set Global Variable   ${env}   MOA
    #${environment}    Set Global Variable   MOA
    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    
    Connection SSH    serveur_deploiement    MOA
    
    SSHLibrary.Execute Command   ssh -L 2222:mlr-01-vm-api-nomenclature-01-rec:22 cloudadm@mlr-01-vm-api-nomenclature-01-rec > /dev/null 2>&1 &
    #Connection SSH    serveur_execution_nomenclature    MOA

    #Connection SSH au serveur de nomenclature
    Connection SSH    serveur_execution_nomenclature    MOA
    #cleanup des anciens log
    
    ${stdouttmplogs}    ${stderr}=    Execute Command    sudo su - apinomenclaturepe -c 'find /tmp/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    ${stdoutapi1}    ${stderr}=    Execute Command    sudo su - apinomenclaturepe -c 'find /app/apinomenclaturepe/logs/apinomenclaturepe01/api2/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    ${stdoutapi2}    ${stderr}=    Execute Command    sudo su - apinomenclaturepe -c 'find /app/apinomenclaturepe/logs/apinomenclaturepe01/api2/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    LOG   ${stdouttmplogs}
    LOG   ${stdoutapi1}
    LOG   ${stdoutapi2}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    IF    '${jdd_sql}' != '${EMPTY}' or '${reinit_base_nomenclaturePE}' != '0'        
        SSHLibrary.Create Local SSH Tunnel 	5545 	${db_host} 	${db_port} 	bind_address=127.0.0.1

        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5545
        Connection SSH    serveur_execution_nomenclature    ${env}
        Execute Command    sudo -u apinomenclaturepe cp -rf /app/apinomenclaturepe/scripts/db/scripts_sql/ /tmp/ && sudo chmod -R 777 /tmp/scripts_sql/*
        Execute Command    sudo -u apinomenclaturepe cp -rf /app/apinomenclaturepe/scripts/db/import_data.sql /tmp/scripts_sql/ && sudo chmod -R 777 /tmp/scripts_sql/*
        #SSHLibrary.List Files In Directory    /tmp/scripts_sql
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata//create_schema_mlrnom.sql     create_schema.sql
        SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata/delete_schema_mlrnom.sql     delete_schema.sql
        
        IF  '${reinit_base_nomenclaturePE}' != '0'
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=delete_schema.sql
            #${output}=    DatabaseLibrary.Execute Sql Script   delete_schema.sql
            Log to console  ${output}
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=create_schema.sql
            #${output}=    DatabaseLibrary.Execute Sql Script   create_schema.sql
            Log to console  ${output}
            #${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=import_data.sql
            #${output}=    DatabaseLibrary.Execute Sql Script   import_data.sql
            #Log to console  ${output}


        END
        #surcharger le fichier jdd_sql
        IF  '${jdd_sql}' != '${EMPTY}'
            #executer le script sql
            Connection SSH    serveur_ftp    ${env}
            IF  '${jdd_sql}' != 'all'
                SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/${jdd_sql}     ${jdd_sql}
                TRY
                    SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/${jdd_sql}.csv    ${jdd_sql}.csv 
                EXCEPT
                    LOG   pas de csv pour ${jdd_sql}
                END
            ELSE
                SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata/*.sql
                SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata/*.csv  
            END 
            ${output}=    Execute Nom Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=${jdd_sql}
            #${output}=    DatabaseLibrary.Execute Sql Script   ${jdd_sql}
            Log to console  ${output}
            LOG  ${output}
            Create File    ${REPF}/insertion_jdd.sql    '${output}'   UTF-8

        END
        Disconnect From Database
    END


    # éxécuter les requete curl dépuis la machine de nomenclature
    Connection SSH    serveur_execution_nomenclature    ${env}
    ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" ${url_cible_parametre}/${nom_api}  return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    Create File    ${REPF}/${now}_response.json    ${stdout}   UTF-8 
    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u mlr cp -rf /app/apinomenclaturepe/logs/apinomenclaturepe01/api1/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    ${stdout2}    ${stderr}=    Execute Command    sudo -u mlr cp -rf /app/apinomenclaturepe/logs/apinomenclaturepe01/api2/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log To Console   ${stdout2}
    Log   ${stdout}
    LOG   ${stdout2}
    
    OperatingSystem.Create Directory    ${REPF}/report_${nom_api}
    TRY
        SSHLibrary.Get Directory       /tmp/api-logs  ${REPF}/report_${nom_api}
    EXCEPT
        LOG  'pass'
    END
    ${stdout}=    Run    cd ${REPF}/report_${nom_api}/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[${nom_api}\].json\"\' \\\;
    OperatingSystem.List Directory        ${REPF}/report_${nom_api}/api-logs

    #IF    '${jdd_sql}' != '${EMPTY}' or '${reinit_base_nomenclaturePE}' != '0'
    #        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=delete_schema.sql
    #        #${output}=    DatabaseLibrary.Execute Sql Script   delete_schema.sql
    #        Log to console  ${output}
    #        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=create_schema.sql
    #        #${output}=    DatabaseLibrary.Execute Sql Script   create_schema.sql
    #        Log to console  ${output}     
    #END

    #Remettre date système courante
    Connection SSH    serveur_execution_nomenclature    ${env}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système à la date du jour
            ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
            ${stdout}=    Execute Command    date
            Log To Console   ${stdout}
            Log   ${stdout}
    END  

