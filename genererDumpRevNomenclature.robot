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

*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/nomenclature/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_reversement][host]
${machine_execution_host}  ${${env}}[serveur_execution_reversement][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${env}    MOA

*** Test Cases ***
Rechargement BDD reversement

    #recuperation des parametre de la BDD
    ${db_name}   Set Variable   ${${env}}[bdd_reversement][name]
    ${db_host}   Set Variable   ${${env}}[bdd_reversement][host]
    ${db_port}   Set Variable   ${${env}}[bdd_reversement][port]
    ${db_username}  Set Variable   ${${env}}[bdd_reversement][user]
    ${db_password}  Set Variable   ${${env}}[bdd_reversement][password]

    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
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
    ${jdd_ods}=    Get Param    DS_jdd_ods   ${EMPTY}
    Set To Dictionary    ${list_param}    jdd_ods=${jdd_ods}
    ${reinit_base_reversement}    Get Param    DS_reinit_base_reversement    0
    Set To Dictionary    ${list_param}    reinit_base_reversement=${reinit_base_reversement}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${no_purge}    Get Param    DS_purge_bdd    0
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${jdd}=    Get Param    DSNAME
    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    
    
    #Connection SSH au serveur de reversement
    Connection SSH    serveur_execution_reversement    ${env}

    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            #${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    IF    '${jdd_ods}' != '${EMPTY}' or '${reinit_base_reversement}' != '0'
        SSHLibrary.Create Local SSH Tunnel 	5545 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5545
        
        Execute Command    sudo -u mlr cp -rf /app/mlr-batch-reversement/scripts/initdata/mlrrev/ /tmp/ && sudo chmod -R 777 /tmp/mlrrev/
        SSHLibrary.List Files In Directory    /tmp/mlrrev
        SSHLibrary.Get File    /tmp/mlrrev/create_schema_mlrrev.sql     create_schema.sql
        SSHLibrary.Get File    /tmp/mlrrev/delete_schema_mlrrev.sql     delete_schema.sql
         
        #surcharger le fichier jdd_ods
        IF  '${jdd_ods}' != '${EMPTY}'
            #executer le script sql
            Connection SSH    serveur_ftp    ${env}
            ${output}=    Execute Sql File    dbname=mlrreversement  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=delete_schema.sql
            ${output}=    Execute Sql File    dbname=mlrreversement  user=admmlr  host=127.0.0.1  port=5545  password=admmlr_lic  sqlfile=create_schema.sql
            IF  '${jdd_ods}' != 'all'
                SSHLibrary.Get File    /home/mlr/testdir/reversement/input_ods/${jdd_ods}     ${jdd_ods}
                TRY
                    SSHLibrary.Get File    /home/mlr/testdir/reversement/input_ods/scripte_chargement_nomenclature_rev_v2.sh    scripte_chargement_nomenclature_rev.sh 
                EXCEPT
                    LOG   pas de fichier sh pour le fichier ${jdd_ods}
                END
            END 
            #chargement des donnée après la réinitialisation de donnée  
            ${output_chmod}=  OperatingSystem.Run    chmod +x ${EXECDIR}/scripte_chargement_nomenclature_rev.sh
            ${output}=  OperatingSystem.Run    ${EXECDIR}/scripte_chargement_nomenclature_rev.sh -f ${jdd_ods} -h localhost -p 5545
            
            Log to console  ${output}
            LOG  ${output}
            Should Not Contain    ${output}    Error    PASS
            Should Not Contain    ${output}    ERREUR    PASS 

            
        END
        Disconnect From Database
        #Telecharger BDD Dump 
        Connection SSH   serveur_execution_bdd    ${env}
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command   pg_dump -U admmlr -h mlr-01-vm-bdd-01-rec-data -p 5432 -d mlrreversement --format=c -c -n mlrrev > mlrrev_reversement_dump.sql  return_stderr=True
        ${jdd_sql}=   Replace String    ${jdd_ods}   \.ods   \.sql
        SSHLibrary.Get File  /home/cloudadm/mlrrev_reversement_dump.sql    ${REPF}/${jdd_sql}
        #copier le dump dans FTP
        Connection SSH    serveur_ftp    ${env}
        
        SSHLibrary.PUT File  ${REPF}/${jdd_sql}    /home/mlr/testdir/reversement/output_sql/${jdd_sql}
    END


    #Remettre date système courante
    Connection SSH    serveur_execution_reversement    ${env}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système à la date du jour
            ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
            ${stdout}=    Execute Command    date
            Log To Console   ${stdout}
            Log   ${stdout}
    END  