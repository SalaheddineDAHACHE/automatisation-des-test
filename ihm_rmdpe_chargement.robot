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
*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_masr_rmdpe][host]
${machine_execution_host}  ${${env}}[serveur_execution_masr_rmdpe][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/mlr-01-vm-api-rmdpe-01-rec-int:8080${masr_rmdpe_api1}[url_cible_parametre]
${env}    MOA

*** Test Cases ***
Test Multi Batch
    [documentation]
    ...  = Tester le lancement de 1 à n batch ${nom_batch} =
    ...  _vider la base EPRO si parametre ${reinit_base_epro} valorisé_
    ...  _vider la base PREREMPLISSAGE si parametre ${reinit_base_preremp} valorisé_
    ...  _changer la date système si parametre ${date_systeme} valorisé_
    ...  _charger la base EPRO avec des dépôts si parametre ${epro_os01} valorisé_ 
    ...  _invalider dans la base EPRO des dépôts si parametre ${epro_os33} valorisé_
    [tags]  ${env} ${reference} ${jdd}

    #Récupérer les paramètres Squash
    ${db_name}   Set Variable   ${${env}}[bdd_preremplissage][name]
    ${db_host}   Set Variable   ${${env}}[bdd_preremplissage][host]
    ${db_port}   Set Variable   ${${env}}[bdd_preremplissage][port]
    ${db_username}  Set Variable   ${${env}}[bdd_preremplissage][user]
    ${db_password}  Set Variable   ${${env}}[bdd_preremplissage][password] 
    ${list_param}    Create Dictionary
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    ${TC_UUID}   Get Param    TC_UUID
    ${TC_ID}   Get Param    TC_ID
    Set To Dictionary    ${list_param}    uuid=${TC_UUID}
    Set To Dictionary    ${list_param}    jdd=${jdd}
    ${champs_additionnel}    Get Param    DS_champs_additionnel    ${EMPTY}   #à corriger dans squash !!
    Set To Dictionary    ${list_param}    champs_additionnel=${champs_additionnel}
    ${niveau_log}    Get Param    DS_niveau_log    DEBUG
    Set To Dictionary    ${list_param}    niveau_log=${niveau_log}

    ${date_systeme}    Get Param    DS_date_systeme   ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}

    ${date_recherche_epro}    Get Param    DS_date_recherche_epro    2024-01-01 04:00:00
    Set To Dictionary    ${list_param}    date_recherche_epro=${date_recherche_epro}
    ${reinit_base_epro}    Get Param    DS_reinit_base_epro    0
    Set To Dictionary    ${list_param}    reinit_base_epro=${reinit_base_epro}
    ${reinit_base_preremp}    Get Param    DS_reinit_base_preremp    0
    Set To Dictionary    ${list_param}    reinit_base_preremp=${reinit_base_preremp}
    ${fichier_aide}    Get Param    DS_fichier_aide   ${EMPTY}
    Set To Dictionary    ${list_param}    fichier_aide=${fichier_aide}
    
    ${Insert_bdd_pr_sql}    Get Param    DS_preremp_insert_sql    ${EMPTY}
    Set To Dictionary    ${list_param}    Insert_bdd_pr_sql=${Insert_bdd_pr_sql}
    ${should_contain}  Get Param    DS_should_contain    SUCCES DU LANCEMENT DU BATCH.
    Set To Dictionary    ${list_param}    should_contain=${should_contain}
    ${epro_os01}    Get Param    DS_epro_os01    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os01=${epro_os01}
    ${epro_os33}    Get Param    DS_epro_os33    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os33=${epro_os33}
    ${squash_env}    Get Param    DS_squash_env     prod
    Set To Dictionary    ${list_param}    squash_env=${squash_env}
    ${sql_cu6}  Get Param    DS_sql_cu6     ${EMPTY}
    Set To Dictionary    ${list_param}    sql_cu6=${sql_cu6}
    ${type_extract_bdd}  Get Param    DS_type_extract_bdd      LIQ_TOUT
    Set To Dictionary    ${list_param}    type_extract_bdd=${type_extract_bdd}
    ${db_port}=    Get Param     DS_db_port    ${db_port}
    Set To Dictionary    ${list_param}    db_port=${db_port}
    ${db_name}=     Get Param    DS_db_name    ${db_name}
    Set To Dictionary    ${list_param}    db_name=${db_name}
    ${db_username}=     Get Param    DS_db_username   ${db_username}
    Set To Dictionary    ${list_param}    db_username=${db_username}
    ${db_password}=   Get Param  DS_db_password   ${db_password}  
    Set To Dictionary    ${list_param}    db_password=${db_password}
    ${type_analyse_resultat}  Get Param    DS_type_analyse_resultat  LIQ_BDD_MAIL_BILAN  
    ${LIQ_TOUT_DataToExclude}   Get Param    DS_LIQ_TOUT_DataToExclude  LIQ_BDD_MAIL_BILAN
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${list_fichier_aide}    Split String    ${fichier_aide}    ,

    IF   '${squash_env}' == 'dev'
        ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}   dev=True
    ELSE
        ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}   dev=False
    END
    ${squash_env}       Set global variable    ${squash_env}
    ${env}   Get Param    DS_env   MOA
    IF    '${env}' == 'MOE' 
        ${numero_epro}   Set Variable  20
        Set global variable  ${env}  MOE
    END

    IF    '${env}' == 'MOA' 
        ${numero_epro}   Set Variable  19
        Set global variable  ${env}  MOA
    END
    
    ${jdd}=    Get Param    DSNAME
    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    #monter un tunnele pour connecter au serveur de préremplissage recette  
    Connection SSH    serveur_deploiement    MOA

    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2277|wc -l   return_stderr=True
    LOG  ${stdout} 
    IF  '${stdout}' != '1'
        LOG  port 2277 working 
    ELSE
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 2277:mlr-01-vm-api-preremplissage-01-rec:22 cloudadm@mlr-01-vm-api-preremplissage-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END

    
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 3377|wc -l   return_stderr=True
    LOG  ${stdout} 
    IF  '${stdout}' != '1'
        LOG  port 3377 working 
    ELSE
    
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 3377:mlr-01-vm-api-rmdpe-01-rec:22 cloudadm@mlr-01-vm-api-rmdpe-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END

    
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2266|wc -l   return_stderr=True
    IF  '${stdout}' != '1' 
        LOG  port 2266 working
    ELSE 
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 2266:mlr-01-vm-bdd-01-rec:22 cloudadm@mlr-01-vm-bdd-01-rec> /dev/null 2>&1 & disown
        sleep  2
    END

    #Changement de la date systeme
    Connection SSH    serveur_execution_masr_rmdpe    ${env}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    ${dir_save}    Set Variable    ${REPF}/${jdd}

    #Vider la base EPRO
    ${bdd}  Set Variable  bdd_epro_recap_${numero_epro}
    IF    ${reinit_base_epro} == 1
        Connection To Bdd    ${bdd}    ${env}
        ${epro_sql_truncate}=    Catenate    TRUNCATE ${${env}}[${bdd}][table_schema].t_denombrement_depots, ${${env}}[${bdd}][table_schema].t_depot, ${${env}}[${bdd}][table_schema].t_evenement, ${${env}}[${bdd}][table_schema].t_tec_collecte,
        ...    ${${env}}[${bdd}][table_schema].t_calcul_ca, ${${env}}[${bdd}][table_schema].t_histo_ca, ${${env}}[${bdd}][table_schema].t_liste_ito, ${${env}}[${bdd}][table_schema].t_ref_code_ef_fisc,
        ...    ${${env}}[${bdd}][table_schema].t_ref_nref, ${${env}}[${bdd}][table_schema].t_formulaire_bordereau, ${${env}}[${bdd}][table_schema].t_element_fiscal_bordereau, ${${env}}[${bdd}][table_schema].t_formulaire_propart,
        ...    ${${env}}[${bdd}][table_schema].t_element_fiscal_propart, ${${env}}[${bdd}][table_schema].t_formulaire, ${${env}}[${bdd}][table_schema].t_section, ${${env}}[${bdd}][table_schema].t_element_fiscal,
        ...    ${${env}}[${bdd}][table_schema].t_detail_ca CASCADE;
        ${output} =    DatabaseLibrary.Execute Sql String    ${epro_sql_truncate}
        Log    ${output}
        Disconnect From Database 
    END

   #Vider base préremplissage
    IF    ${reinit_base_preremp} == 1
        Connection SSH    serveur_deploiement    MOA
        ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2277|wc -l   return_stderr=True
        LOG  ${stdout}
        IF  '${stdout}' != '1'
            LOG  port 2277 working 
        ELSE
            SSHLibrary.Execute Command   ssh -N -L 2277:mlr-01-vm-api-preremplissage-01-rec:22 cloudadm@mlr-01-vm-api-preremplissage-01-rec > /dev/null 2>&1 & disown
            sleep  2
        END 
        Log    Ré-initialisation de la base 
        #Vidage base
        Connection SSH    serveur_execution_preremplissage    ${env}
        ${stdout}    ${stderr}=    Execute Command    sudo -u apipreremplissage /app/apipreremplissage/scripts/initdata/initdata   return_stderr=True
        Log   ${stdout} 
        #Connection SSH    ${serveur_execution}    ${env}
    END


    IF    '${Insert_bdd_pr_sql}' != '${EMPTY}' or '${reinit_base_preremp}' != '0' 
        Connection SSH    serveur_execution_preremplissage_bdd    ${env} 
        SSHLibrary.Create Local SSH Tunnel 	5545 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5545
        #Connection SSH    serveur_execution_masr_rmdpe    ${env}

        #surcharger le fichier Insert_bdd_pr_sql
        IF  '${Insert_bdd_pr_sql}' != '${EMPTY}'
            Connection SSH    serveur_ftp    ${env}
            IF  '${Insert_bdd_pr_sql}' != 'all'
                SSHLibrary.Get File    /home/mlr/testdir/preremplissage/jdd_sql/${Insert_bdd_pr_sql}     ${Insert_bdd_pr_sql}
                
            ELSE
                Connection SSH    serveur_ftp    ${env}
                    SSHLibrary.Get File    /home/mlr/testdir/preremplissage/jdd_sql/*.sql
            END 
            
            #${output}=    DatabaseLibrary.Execute Sql Script   ${Insert_bdd_pr_sql}
            ${output}=    Execute Sql File  dbname=${db_name}  user=${db_username}  host=127.0.0.1  port=5545  password=${db_password}  sqlfile=${Insert_bdd_pr_sql}
            Log to console  ${output}
            LOG  ${output}
            IF  '${Insert_bdd_pr_sql}' != 'all'
                Copy File    ${Insert_bdd_pr_sql}   ${dir_save}/informatif/log_OS_JDD/insertion_jdd.sql 
            ELSE
                Connection SSH   serveur_execution_preremplissage_bdd    ${env}
                ${stdout}  ${stderr}=  SSHLibrary.Execute Command   pg_dump -U admmlr -h mlr-01-vm-bdd-preremplissage-01-rec-data -d rmdpe -Fc -n c > mlrpreremp_dump.sql  return_stderr=True
                SSHLibrary.Get File  /home/cloudadm/mlrpreremp_dump.sql    ${REPF}/mlrpreremp_dump.sql
            END

        END
        Disconnect From Database
    END

    #Connection SSH au serveur de rmdpe
    Connection SSH    serveur_execution_masr_rmdpe    ${env}

    #Charger JDD EPRO
    IF    '${epro_os01}' != '${EMPTY}'
            #transfert JDD sur l'environnement de test
            Connection SSH    serveur_ftp    ${env}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os01}    ${serveur_test}[jdd_xml_epro]/${epro_os01}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os01}    ${dir_save}/informatif/log_OS_JDD/jdd_os01_${epro_os01}
            #appel soap
            @{xml_files_jdd}    OperatingSystem.List Files In Directory    ${serveur_test}[jdd_xml_epro]
            Log    ${xml_files_jdd}       
            Appel SOAP    EPRO_RECAP_${numero_epro}    OS01    ${serveur_test}[jdd_xml_epro]    ${epro_os01}    ${dir_save}/informatif/log_OS_JDD/
    END
        
    IF    '${epro_os33}' != '${EMPTY}'
            #transfert JDD sur l'environnement de test
            Connection SSH    serveur_ftp    ${env}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os33}    ${serveur_test}[jdd_xml_epro]/${epro_os33}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os33}    ${dir_save}/informatif/log_OS_JDD/jdd_os33_${epro_os33}
            #appel soap
            Appel SOAP    EPRO_RECAP_${numero_epro}    OS33    ${serveur_test}[jdd_xml_epro]    ${epro_os33}    ${dir_save}/informatif/log_OS_JDD/
    END

    #Connection SSH au serveur de rmdpe
    Connection SSH    serveur_execution_masr_rmdpe    ${env}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END
#vider dir_save

#recuperation fichier_aide
   IF    '${fichier_aide}' != '${EMPTY}'
        Connection SSH    serveur_execution_masr_rmdpe    ${env}
        
        # Nettoyer les fichiers existants
        ${stdout}    ${stderr}=    Execute Command
        ...    sudo rm -rf /home/cloudadm/fichieraide/*
        ...    return_stderr=True
        ${stdout}    ${stderr}=    Execute Command
        ...    sudo rm -rf /app/rmdpe-api/fichieraide/ && sudo -u rmdpe-api mkdir /app/rmdpe-api/fichieraide/ && sudo chown -R rmdpe-api:rmdpe-api /app/rmdpe-api/fichieraide/
        ...    return_stderr=True


        Create Directory    ${dir_save}/fichier_aide


        # Connexion FTP
        Connection SSH    serveur_ftp    ${env}

        #@{list_fichier_aide}=    SSHLibrary.List Files In Directory
        #...    /home/mlr/testdir/RMDPE/fichier_aide/

        FOR    ${file}    IN    @{list_fichier_aide}

            SSHLibrary.Get File
            ...    /home/mlr/testdir/RMDPE/fichier_aide/${file}
            ...    ${dir_save}/fichier_aide/

        END

        Log    ${list_fichier_aide}

        # Connexion serveur cible
        Connection SSH    serveur_execution_masr_rmdpe    ${env}


        Execute Command    mkdir -p /home/cloudadm/fichier_aide/
        
        FOR    ${file}    IN    @{list_fichier_aide}

            SSHLibrary.Put File
            ...    ${dir_save}/fichier_aide/${file}
            ...    /home/cloudadm/fichier_aide/${file}

            Execute Command
            ...    sudo mv fichier_aide/* /app/rmdpe-api/fichieraide
            Execute Command
            ...    sudo chown -R rmdpe-api:rmdpe-api /app/rmdpe-api/fichieraide/
        END

        Execute Command    sudo chmod -R 755 /app/rmdpe-api/fichieraide/

    END

    OperatingSystem.Remove Directory    ${dir_save}/fichier_aide/${fichier_aide}    recursive=True

    #remettre la date systeme
    #Connection SSH    serveur_execution_masr_rmdpe    ${env}
    #IF    '${dateSysteme}' != '${EMPTY}'
    #    Log    Changer date système à la date du jour
    #    ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
    #    Log To Console   ${stdout}
    #    Log   ${stdout}
    #    ${stdout}=    Execute Command    date
    #    Log To Console   ${stdout}
    #    Log   ${stdout}
    #END  

    #Log To Console   ${stdout}
    #Log   ${stdout}