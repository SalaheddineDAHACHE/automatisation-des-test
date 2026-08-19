
*** Settings ***
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           DateTime
Library           Collections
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
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/nomenclature/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${bastion}  ${${env}}[bastion_zu][host]
${machine_execution}  ${${env}}[serveur_execution_nomenclature][host]
${machine_execution_host}  ${${env}}[serveur_execution_nomenclature][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
#${url_cible_parametre}    http:\/\/${${env}}[serveur_execution_nomenclature][host]-int:8080${nomenclature}[url_cible_parametre]
${url_cible_parametre}    http:\/\/mlr-01-vm-api-nomenclature-01-rec-int:8080${nomenclature}[url_cible_parametre]



*** Test Cases ***

Test Curl Get Request API
    #recuperation des parametre de la BDD
    ${db_name}   Set Variable   ${${env}}[bdd_nomenclature_manpe][name]
    ${db_host}   Set Variable   ${${env}}[bdd_nomenclature_manpe][host]
    ${db_port}   Set Variable   ${${env}}[bdd_nomenclature_manpe][port]
    ${db_username}  Set Variable   ${${env}}[bdd_nomenclature_manpe][user]
    ${db_password}  Set Variable   ${${env}}[bdd_nomenclature_manpe][password]
    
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
    ${dateFinValidite}=       Get Param    DS_dateFinValidite   ${EMPTY}
    Set To Dictionary    ${list_param}    dateFinValidite=${dateFinValidite}
    ${dateDebutValidite}=       Get Param    DS_dateDebutValidite   ${EMPTY}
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
    ${no_purge}    Get Param    DS_no_purge    1
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${jdd}=    Get Param    DSNAME
    ${id_cas}     Get Param    DS_id_cas    ${EMPTY}

    ${save_tnr}   Get Param    DS_save_tnr   0
    Set To Dictionary    ${list_param}    save_tnr=${save_tnr}
    Set global variable  ${save_tnr}   ${save_tnr}
    ${tnr_file}   Get Param    DS_tnr_file    ${EMPTY}
    Set global variable  ${tnr_file}   ${tnr_file}
    Set To Dictionary    ${list_param}    tnr_file=${tnr_file}
    ${type_analyse_resultat}  Get Param    DS_type_analyse_resultat   MAN_PE
    Set To Dictionary    ${list_param}    type_analyse_resultat=${type_analyse_resultat}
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

    ${RepStr}=    Replace String     ${id_cas}    \.txt    ${EMPTY}
    ${dir_save}    Set Variable    ${REPF}/API_NOMENCLATURE_PE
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

    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 6555|wc -l   return_stderr=True
    IF  '${stdout}' != '1'
        LOG  port 6555 working
    ELSE 
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 6555:mpe-01-vm-api-admin-nomenclature-01-${prefix}:22 cloudadm@mpe-01-vm-api-admin-nomenclature-01-${prefix} > /dev/null 2>&1 & disown
        sleep  2s
    END 

    TRY
        Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    EXCEPT
        Log    Fatal Error    “échec de connexion”
    END

    #cleanup des anciens log
    ${stdouttmplogs}    ${stderr}=    Execute Command    sudo su - nomenclaturepe -c 'find /tmp/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    ${stdoutapi1}    ${stderr}=    Execute Command    sudo su - nomenclaturepe -c 'find /app/nomenclaturepe/logs/nomenclaturepe01/api1/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    ${stdoutapi2}    ${stderr}=    Execute Command    sudo su - nomenclaturepe -c 'find /app/nomenclaturepe/logs/nomenclaturepe01/api2/api-logs -type f -print0| xargs -0 rm'   return_stderr=True
    #restarter l'api sudo systemctl restart nomenclaturepe.service
    ${stdoutrestart}    ${stderr}=    Execute Command    sudo systemctl restart nomenclaturepe01.service   return_stderr=True

    LOG   ${stdouttmplogs}
    LOG   ${stdoutapi1}
    LOG   ${stdoutapi2}
    LOG   ${stdoutrestart}

    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            #${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    IF    '${jdd_sql}' != '${EMPTY}' or '${reinit_base_nomenclaturePE}' != '0'        
        SSHLibrary.Create Local SSH Tunnel 	5885 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5885
        #Connection SSH    serveur_execution_nomenclature_manpe    ${env}  
        #Execute Command    sudo -u nomenclaturepe mkdir -p /tmp/scripts_sql && cp -rf /app/nomenclaturepe/scripts/db/scripts_sql/ /tmp/ && sudo chmod -R 777 /tmp/scripts_sql/*
        #Execute Command    sudo -u nomenclaturepe cp -rf /app/nomenclaturepe/scripts/db/import_data.sql /tmp/scripts_sql/ && sudo chmod -R 777 /tmp/scripts_sql/*
        #SSHLibrary.List Files In Directory    /tmp/scripts_sql/
        
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/create_schema_ihm_manpe.sql     create_schema.sql
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/delete_schema_ihm_manpe.sql     delete_schema.sql
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/dump/mlrnom_nomenclature_dump_sans_modif.sql     mlrnom_nomenclature_dump_sans_modif.sql


        #surcharger le fichier jdd_sql
        IF  '${jdd_sql}' != '${EMPTY}'
            #executer le script sql
            Connection SSH    serveur_ftp    ${env}
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=${db_password}  sqlfile=delete_schema.sql
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=${db_password}  sqlfile=create_schema.sql
            IF  '${jdd_sql}' != 'all'
                SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/${jdd_sql}     ${jdd_sql}
                    TRY
                        SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/${jdd_sql}.csv    ${jdd_sql}.csv 
                    EXCEPT
                        LOG   pas de csv pour ${jdd_sql}
                    END
                ELSE
                    Connection SSH    serveur_ftp    ${env}
                    SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata2/*.sql
                    SSHLibrary.Get File    /home/mlr/testdir/jdd_sql/initdata2/*.csv 

            END 
            
            ${output}=    Execute Nom Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=${db_password}  sqlfile=${jdd_sql}
            #${output}=    DatabaseLibrary.Execute Sql Script   ${jdd_sql}
            Log to console  ${output}
            LOG  ${output}
            IF  '${jdd_sql}' != 'all'
                Create File    /tmp/insertion_jdd.sql    ${output}   UTF-8
            ELSE
                Connection SSH   serveur_execution_nomenclature_bdd    ${env}
                ${stdout}  ${stderr}=  SSHLibrary.Execute Command   pg_dump -U admmlr -h mlr-01-vm-bdd-nomenclature-01-rec-data -d nomenclature -Fc -n mlrnom > mlrnom_nomenclature_dump.sql  return_stderr=True
                SSHLibrary.Get File  /home/cloudadm/mlrnom_nomenclature_dump.sql    ${REPF}/mlrnom_nomenclature_dump.sql
            END

        END
        Disconnect From Database
    END


    # éxécuter les requete curl dépuis la machine de nomenclature
    Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    ${arg_vals}  Set Variable  ${EMPTY} 
    IF  '${dateDebutValidite}' != '${EMPTY}'
      ${arg_vals}=   Set Variable   \?dateDebutValidite=${dateDebutValidite}
    END
    IF  '${dateFinValidite}' != '${EMPTY}'
        IF   '${arg_vals}' != '${EMPTY}'
            ${arg_vals}=   Set Variable   ${arg_vals}\&dateFinValidite=${dateFinValidite}
        ELSE
            ${arg_vals}=   Set Variable   \?dateFinValidite=${dateFinValidite}
        END
    END 
    IF  '${nom_api}' == 'nomenclatures-taric'
        ${url_cible_parametre}=   Set Variable   http:\/\/mlr-01-vm-api-nomenclature-01-rec-int:8080${manpe_api1}[url_cible_parametre]
    ELSE
        ${url_cible_parametre}=   Set Variable   http:\/\/mlr-01-vm-api-nomenclature-01-rec-int:8080${manpe_api2}[url_cible_parametre]
    END


    Sleep  10s
    ${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" '${url_cible_parametre}/${arg_vals}'  return_stderr=True
    
    Log To Console   ${stdout}
    Log   ${stdout}
    Create File    /tmp/response.json    ${stdout}   UTF-8 

    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u mlr cp -rf /app/nomenclaturepe/logs/nomenclaturepe01/api1/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    ${stdout2}    ${stderr}=    Execute Command    sudo -u mlr cp -rf /app/nomenclaturepe/logs/nomenclaturepe01/api2/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log To Console   ${stdout2}
    Log   ${stdout}
    LOG   ${stdout2}
    Create Directory   ${dir_save}/informatif
    Create Directory   ${dir_save}/reference
    Create Directory   ${dir_save}/horsComparaison
    Create Directory   ${dir_save}/horsComparaison/output_curl/
    Create Directory   ${dir_save}/informatif/log_OS_JDD/

    #OperatingSystem.Create Directory    ${dir_save}/${jdd}_${id_cas}/reference/
    ${list_des_expreg}=   Set Variable  ${${type_analyse_resultat}}[log_OS_interne][detailFic]
    #cleanup tmp 
    OperatingSystem.Run    rm -rf /tmp/api-logs
    SSHLibrary.Get Directory       /tmp/api-logs   /tmp/api-logs

    ${stdout_classification}=   Organiser Les Os Manpe    list_des_expreg=${list_des_expreg}  path_os_interne=/tmp/api-logs   path_dest=${dir_save} 
    IF  '${jdd_sql}' != '${EMPTY}'
        OperatingSystem.Copy file  /tmp/insertion_jdd.sql   ${dir_save}/informatif/log_OS_JDD/
    END
    OperatingSystem.Copy file  /tmp/response.json       ${dir_save}/horsComparaison/output_curl/
    ${stdout}=    Run    cd ${dir_save} \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[TNR].json\"\' \\\;


    #IF    '${jdd_sql}' != '${EMPTY}' or '${reinit_base_nomenclaturePE}' != '0'
    #        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=${db_password}  sqlfile=delete_schema.sql
    #        #${output}=    DatabaseLibrary.Execute Sql Script   delete_schema.sql
    #        Log to console  ${output}
    #        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5545  password=${db_password}  sqlfile=create_schema.sql
    #        #${output}=    DatabaseLibrary.Execute Sql Script   create_schema.sql
    #        Log to console  ${output}     
    #END

    #Remettre date système courante
    Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système à la date du jour
            ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
            ${stdout}=    Execute Command    date
            Log To Console   ${stdout}
            Log   ${stdout}
    END  
    IF  '${reinit_base_nomenclaturePE}' != '0' and '${no_purge}' != '1'
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=  sqlfile=delete_schema.sql  
            Log to console  ${output}    
            Connection SSH   serveur_ftp    ${env}
            SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/dump/mlrnom_nomenclature_dump.sql  mlrnom_nomenclature_dump.sql 
            Connection SSH   serveur_execution_nomenclature_bdd    ${env}
            SSHLibrary.Put File    mlrnom_nomenclature_dump.sql   /home/cloudadm/ 
            ${stdout}  ${stderr}=  SSHLibrary.Execute Command   pg_restore -U admmlr -h mlr-01-vm-bdd-nomenclature-01-rec-data -d nomenclature -1 mlrnom_nomenclature_dump.sql  return_stderr=True              
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/informatif
    ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/horsComparaison
    ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/reference
    Log To Console   ${stdout}
    Log   ${stdout}

        Connection SSH    serveur_ftp    ${env} 
    IF  '${save_tnr}' == '1'
         #cleanup de répertoire
         ${rc}=    SSHLibrary.Execute Command    rm -rf /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/
         SSHLibrary.Put Directory   ${dir_save}    /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/     recursive=True
    END
    Set global variable  ${dir_save}    ${dir_save}
    
#TNR 
#comparaison de sortie API 
    

Analyse des Résultats
    [documentation]
    ...  = Analyser les resultats de Test  =
    ...  _rechercher le répertoire référence [id_cas_de_test]_[id_jdd]_
    ...  _si le répertoire existe en passe a létape de comparision_
    ...  _si le répertoire n'existe pas, terminer le traitement_
    ...  _si le répertoire exisite passage a la sous tache Comparer référence avec résultats_
    ...  _lorsque la comparaison est fait en produit le resultas d'analyse_
    [tags]  ${env} ${reference} ${jdd} analyse tnr
 
    ${save_tnr}   Get Param    DS_save_tnr   0
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
    
    #étape 1: recherche la presence de fichier référence 
    #récuperer les ids de référence de test  
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}
    LOG To Console   ${ids_test}
    LOG   ${ids_test}   

    #Vérifier si le répertoire ${ids_test}[dir_tnr] existe sur le serveur sftp 
    # Connexion au serveur ftp  
    Connection SSH    serveur_ftp    ${env}

    #lister les fichier de répertoire tnr
    ${repertoire_existe}  Set Variable   'False'
    ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
    ${log_compare}  Set Variable   \[INFO\] Analyse des resultas du ${time_now}\n
    TRY
        @{files}= 	SSHLibrary.List Directory 	 	/home/mlr/testdir/TNR/${ids_test}[dir_tnr]
        LOG     ${files}
        LOG     "\[INFO\] répértoire de référance /home/mlr/testdir/TNR/${ids_test}[dir_tnr] existe"
        ${repertoire_existe}  Set Variable   True
    EXCEPT
        ${repertoire_existe}  Set Variable   False
        ${save_tnr}   Set Variable     '2'
        LOG     "pas de répértoire de référance /home/mlr/testdir/TNR/${ids_test}[dir_tnr] ,skipper l'analyse!"
        ${log_compare}  Set Variable   \[ERREUR\] ${log_compare}\n${time_now} pas de répértoire de référance /home/mlr/testdir/TNR/${ids_test}[dir_tnr],skipper l'analyse!
    END
    ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
    IF   ${repertoire_existe} == True 
        IF  '${save_tnr}' == '0'
            LOG  "Continuer l'analyse de répertoire /home/mlr/testdir/TNR/${ids_test}[dir_tnr] avec le fichier produit!"
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} \[INFO\] Continuer l'analyse de répertoire /home/mlr/testdir/TNR/${ids_test}[dir_tnr] avec les fichier produit!
            #reperer le répertoire utilisé par la comparaison, seul le dernier répertoire avec le numéro plus élévé sera retenu
            ${log_msg}  Set Variable      \[INFO\] reperer le répertoire utilisé par la comparaison, seul le dernier répertoire avec le numéro plus élévé sera retenu
            LOG  "${log_msg}"
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
            ${dernier_repertoir}  Set Variable   ''
            FOR    ${file}    IN    @{files}
                IF  "." not in "${file}" 
                    ${log_msg}  Set Variable      \[INFO\] répertoire de travail\: ${file}
                    LOG  "${log_msg}"
                    ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                    ${dernier_repertoir}  Set Variable    ${file}
                ELSE
                    ${log_msg}  Set Variable   \[INFO\] not directory!
                    LOG  "${log_msg}"
                    ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                END 
            END
            #find de modification
            LOG  "dernier répertoire a prendre ${dernier_repertoir}"
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} \[INFO\] dernier répertoire a prendre ${dernier_repertoir}
            ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
            #Initialisation de la comparaison
            ${estResultatOk}   Set Variable    True
            ${anomalieComparaison}   Set Variable    0
            ${log_msg}  Set Variable    \[INFO\] Analyse du cas de test \[${ids_test}[test_case_name]\],id\=\[${ids_test}[test_case_id]\] – jeu de données\[${ids_test}[dataset_name]\] ,id\=\[${ids_test}[dataset_id]\]\nchemin squash\=${ids_test}[path] 
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
            ${log_msg}  Set Variable    \[INFO\] Analyse répertoire ${dernier_repertoir}
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
            ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
            #Boucle – Traitement des répertoires
            @{list_rep}=    OperatingSystem.List Directories In Directory    ${dir_save}
            LOG   vérifier les fichier dans le répertoire current\n@{list_rep}
            FOR    ${rep}    IN   @{list_rep}
                    IF  'horsComparaison' != '${rep}'  
                            ${log_msg}  Set Variable    \[INFO\] Analyse de Sous-répertoire \[${rep}\]
                            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                            LOG  ${log_msg}
                            #lister les fichier sous le répertoire d'execution
                            ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime 
                            @{list_rep_type}=    OperatingSystem.List Directories In Directory          ${dir_save}/${rep}/
                            @{list_rep_tnr_type}= 	 SSHLibrary.List Directories In Directory 	 	/home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${rep}/
                            ${cnt_tnr}=    Get length    ${list_rep_tnr_type}
                            ${cnt_test}=    Get length    ${list_rep_type}
                            IF   ${cnt_test} > ${cnt_tnr} 
                                ${log_msg}  Set Variable    \[ERREUR\] Nombre de fichiers d’exécution supérieur aux fichiers image TNR \[${cnt_test}\]
                                ${anomalieComparaison}    Evaluate    ${anomalieComparaison} + 1
                                IF   '${rep}' == 'reference'
                                    ${estResultatOk}   Set Variable     False
                                END
                            END
                            IF   ${cnt_test} == ${cnt_tnr}

                                    ${log_msg}  Set Variable    \[INFO\] Nombre de répertoire sous le répertoire ${rep} d’exécution et TNR identique \[${cnt_test}\]
                                    ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                    FOR    ${rep2}   IN  @{list_rep_tnr_type}
                                        @{list_files}=    OperatingSystem.List Files In Directory    ${dir_save}/${rep}/${rep2}
                                        @{list_files_tnr}= 	 SSHLibrary.List Files In Directory 	 	/home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${rep}/${rep2}
                                        ${cnt_tnr2}=    Get length    ${list_files_tnr}
                                        ${cnt_test2}=    Get length    ${list_files}
                                        IF   ${cnt_test2} == ${cnt_tnr2}
                                            ${log_msg}  Set Variable    \[INFO\] Nombre de fichiers sous le répertoire ${rep2} d’exécution et TNR identique \[${cnt_test}\]
                                            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                            FOR    ${file}   IN   @{list_files}
                                                ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime  
                                                ${log_msg}  Set Variable    \[INFO\] Analyse de Fichier \[${file}\]\-\[${rep2}\] 
                                                ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                                LOG  ${log_msg}
                                                #recherche de fichier dans le répertoire tnr
                                                ${check_cnd}    Evaluate   '${file}' in ${list_files_tnr}   
                                                IF   ${check_cnd} == True
                                                    ${log_msg}  Set Variable    \[INFO\] Le Fichier \[${file}\]\-\[${rep2}\] présent sous les deux répertoire TNR et d'execution
                                                    ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                                    # débuter la comparaison 
                                                    
                                                    SSHLibrary.Get File    /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${rep}/${rep2}/${file}    /tmp/${file}
                                                    ${file_tnr_tmp}=   Set Variable    /tmp/${file}
                                                    ${res}=  OperatingSystem.List Files in Directory    ${EXECDIR}/${dir_save}/${rep}/${rep2}
                                                    LOG   ${res}

                                                    ${resultcomp}=   Compare Avec Tnr Files    file_exec=${EXECDIR}/${dir_save}/${rep}/${rep2}/${file}   file_tnr=${file_tnr_tmp}   cu=${dernier_repertoir}   type_comparaison=${rep}   type_fichier=${rep2}
                                                    log   ${resultcomp}
                                                    IF   ${resultcomp}[anomalie_c] > 0
                                                        ${log_compare}  Set Variable   ${log_compare}\n${time_now} \[ERREUR\] ${resultcomp}[msg]\n \[ERREUR\] ${resultcomp}[info]
                                                    ELSE
                                                        ${log_compare}  Set Variable   ${log_compare}\n${time_now} \[INFO\] ${resultcomp}[msg]\n${resultcomp}[info]
                                                    END

                                                    ${anno}   Set Variable     ${resultcomp}[anomalie_c]
                                                    ${anomalieComparaison}    Evaluate    ${anomalieComparaison} + ${anno}
                                                    IF   '${resultcomp}[estResultatOk]' == 'False'
                                                        ${estResultatOk}   Set Variable     False
                                                    END
                                                    
                                                END
                                                IF   ${check_cnd} == False
                                                    ${log_msg}  Set Variable    \[ERREUR\] Le Fichier \[${file}\]\-\[${rep2}\] Fichier absent de l’exécution
                                                    ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                                    ${anomalieComparaison}    Evaluate    ${anomalieComparaison} + 1
                                                END
                                                IF   '${rep}' == 'reference' and ${check_cnd} == False
                                                    ${estResultatOk}   Set Variable     False
                                                END
                                            END
                                        ELSE
                                            ${log_msg}  Set Variable    \[ERREUR\] Nombre de fichiers d’exécution pas identique \[${cnt_test}\]
                                            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                                            ${anomalieComparaison}    Evaluate    ${anomalieComparaison} + 1
                                                IF   '${rep}' == 'reference'
                                                    ${estResultatOk}   Set Variable     False
                                                END
                                        END
                                    END
                            
                            ELSE
                                ${log_msg}  Set Variable    \[ERREUR\] Nombre de fichiers d’exécution inférieur aux fichiers image TNR
                            END    
                    END
                    IF  'horsComparaison' == '${rep}'
                        ${log_msg}  Set Variable    \[INFO\] Skipping Sous-répertoire \[${rep}\]
                        ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
                        LOG  ${log_msg}
                    END

            END        
        END
    ELSE
        IF  ${repertoire_existe} == True 
            IF  '${save_tnr}' == '1'
                ${log_msg}  Set Variable   '\[INFO\]Analyse terminé les résultat sont l"objet de sauvgarde de la TNR, si vous voudrai analyser désactiver le parametre save_tnr=1'
                LOG  "${log_msg}"
                ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg} 
                ${out}=    Change Save Tnr Parameter   id_execution=${tc_exec_id}
            ELSE
                ${log_msg}  Set Variable     \[INFO\]Analyse terminé pas de répertoire d'analyse présent
                LOG  "${log_msg}"
                ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
            END
        END
    END
    #la dernier étape de sauvgarde des logs  
    ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
    IF  ${repertoire_existe} == True
        IF  '${save_tnr}' != '1' 
            ${log_msg}  Set Variable     \[INFO\] << Nombre d'anomalie\: ${anomalieComparaison}, estResultatOk\: ${estResultatOk} >>
            IF  '${estResultatOk}' == 'False'
                ${log_msg}  Set Variable     ${log_msg}\n${time_now} \[INFO\]<< Échec du CDT : \[${anomalieComparaison}\] anomalies détectées >>
            END
            IF  '${estResultatOk}' == 'True'
                ${result}  Set Variable   OK
            END 
            IF  '${estResultatOk}' == 'True' and ${anomalieComparaison} == 0
                ${log_msg}  Set Variable    ${log_msg}\n${time_now} [INFO\]« Réussite du CDT : aucune anomalie détectée »
            END
            
        END 
        IF  '${save_tnr}' != '1'
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg} 
            #écriture de fichier de log
            ${log_msg}  Set Variable     \[INFO\] écriture de fichier de log ${REPF}/log_comparaison_${ids_test}[dir_tnr]_${now}.txt
            LOG  "${log_msg}"
            ${html_out}=    Render Html    code_text=${log_compare}
            Create File    ${REPF}/log_comparaison_${ids_test}[dir_tnr]_${now}.html     ${html_out}
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} ${log_msg}
            Create File    ${REPF}/log_comparaison_${ids_test}[dir_tnr]_${now}.txt    ${log_compare}
        Run keyword if  ${estResultatOk}==False   Log   <<Analyse des Résultats>> Warning:<< Échec du CDT : \[${anomalieComparaison}\] anomalies détectées >> Merci de vérifier le log de comparaison!   WARN
        Run keyword if  ${estResultatOk}==False   FAIL  <<Analyse des Résultats>> Warning:<< Échec du CDT : \[${anomalieComparaison}\] anomalies détectées >> Merci de vérifier le log de comparaison!
        END
        IF  '${save_tnr}' == '1' 
            ${out}=    Change Save Tnr Parameter   id_execution=${tc_exec_id}
        END    
    END
