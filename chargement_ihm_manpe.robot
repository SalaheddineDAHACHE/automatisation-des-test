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
${url_cible_parametre}    https://api.manpe-dev-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/${manpe_ihm_api}[url_cible_parametre]
${env}    MOA
${BASE_URL}   https://api.manpe-rec-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr
${ENDPOINT}   /admin-nomenclature-pe-api/api/
${REFERER}    https://api.manpe-rec-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/front/
${CORRELATION_ID}    62d8e8ff-ce4f-4e50-b318-1edd2dab0f9f
${REQUEST_ID}   11
${SERVER_ID}    adminnomenclaturepeapi1
 
*** Test Cases ***
Test chargement ihm admin manpe
    [documentation]
    ...  = Tester le lancement dechargement MANPE =
    ...  Un cas de test de l’IHM ADMIN MANPE se déroulera de la façon suivante :
    ...  chargement des données MANPE, le cas échéant : action à automatiser ;
    ...  accès à la plateforme de recette pour interaction avec le service : 
    ...  action manuelle (voir pour automatiser dans un second temps certains cas pour la TNR) ;
    ...  récupération des logs internes au service (ex : appels API MANPE) et 
    ...  d’un dump de la base de données, le cas échéant : action à automatiser ;
    ...  exemple de curl : 
    ...  curl 'https://api.manpe-rec-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/api/tarics-campagne' \
    ...  -X GET -H 'Referer: https://api.manpe-rec-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/front/      editerCampagnePage' \ 
    ...  -H 'content-type: application/json' \ 
    ...  -H 'x-correlation-id: 62d8e8ff-ce4f-4e50-b318-1edd2dab0f9f' \ 
    ...  -H 'x-request-id: 11' -H ' SERVERID=adminnomenclaturepeapi1' \
    ...  -H 'Sec-Fetch-Dest: empty' \
    ...  -H 'Sec-Fetch-Mode: cors' \
    ...  -H 'Sec-Fetch-Site: same-origin' \
    ...  -H 'Priority: u=0' \
    ...  -H 'TE: trailers' \
    ...  --data-raw '{"anomalie":false,"modification":false}' \
    ...  --insecure \
    [tags]  ${env} ${reference} ${jdd}

    #Récupérer les paramètres Squash
    ${db_name}   Set Variable   ${${env}}[bdd_nomenclature_manpe][name]
    ${db_host}   Set Variable   ${${env}}[bdd_nomenclature_manpe][host]
    ${db_port}   Set Variable   ${${env}}[bdd_nomenclature_manpe][port]
    ${db_username}  Set Variable   ${${env}}[bdd_nomenclature_manpe][user]
    ${db_password}  Set Variable   ${${env}}[bdd_nomenclature_manpe][password]
    ${list_param}    Create Dictionary
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    ${TC_UUID}   Get Param    TC_UUID
    ${TC_ID}   Get Param    TC_ID
    Set To Dictionary    ${list_param}    uuid=${TC_UUID}
    Set To Dictionary    ${list_param}    jdd=${jdd}

    ${date_systeme}    Get Param    DS_date_systeme   ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}

    ${date_creation_campagne}    Get Param    DS_date_creation_campagne   ${EMPTY}
    Set To Dictionary    ${list_param}    date_creation_campagne=${date_creation_campagne}

    ${reinit_base_manpe}    Get Param    DS_reinit_base_manpe    0
    Set To Dictionary    ${list_param}    reinit_base_manpe=${reinit_base_manpe}

    ${fichier_sql}    Get Param    DS_fichier_sql   ${EMPTY}
    Set To Dictionary    ${list_param}    fichier_sql=${fichier_sql}

    ${chargement_tables_modification}    Get Param    DS_chargement_tables_modification   0
    Set To Dictionary    ${list_param}    chargement_tables_modification=${chargement_tables_modification}

    ${fichier_bilan_campagne}    Get Param    DS_fichier_bilan_campagne   ${EMPTY}
    Set To Dictionary    ${list_param}    fichier_bilan_campagne=${fichier_bilan_campagne}

    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${squash_env}=   Set Variable   PROD
    

    ${no_purge}    Get Param    DS_no_purge   1
    Set To Dictionary    ${list_param}    no_purge=${no_purge}

    ${purge_log}    Get Param    DS_purge_log   0
    Set To Dictionary    ${list_param}    purge_log=${purge_log}

    ${dump_bdd}   Get Param    DS_dump_bdd   0
    Set To Dictionary    ${list_param}    dump_bdd=${dump_bdd}
    
    ${reinit_date_systeme}   Get Param    DS_reinit_date_systeme   0
    Set To Dictionary    ${list_param}    reinit_date_systeme=${reinit_date_systeme}

    ${id_cas_test}   Get Param    DS_id_cas_test      ${EMPTY}
    Set To Dictionary    ${list_param}    id_cas=${id_cas_test}
    #/app/mlr/testdir/ihm_manpe

    ${type_creation}   Get Param    DS_type_creation      ${EMPTY}
    Set To Dictionary    ${list_param}    type_creation=${type_creation}
    
      
    
    IF   '${squash_env}' == 'dev'
        ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}   dev=True
    ELSE
        ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}   dev=False
    END
    
    IF   '${env}' == 'MOA'
        ${prefix}=   Set variable  rec
    ELSE
        ${prefix}=   Set variable  dev
    END

    Set global variable  ${REPF}    ${REPF}/${ids_test}[dir_tnr]
    ${dir_save}    Set Variable    ${REPF}

    Create Directory   ${dir_save}/informatif
    Create Directory   ${dir_save}/reference
    Create Directory   ${dir_save}/horsComparaison
    #Create Directory   ${dir_save}/horsComparaison/output_curl/
    #Create Directory   ${dir_save}/informatif/log_OS_JDD/


    ${squash_env}       Set global variable    ${squash_env}
    ${env}   Get Param    DS_env   MOA
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8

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


    #Connection SSH au serveur de nomenclature ihm admin

    TRY
        Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    EXCEPT
        Log    Fatal Error    “échec de connexion”
    END
    
    #netoyage des anciens log
    #cleanup des anciens log
    Connection SSH    serveur_execution_nomenclature_manpe_admin    ${env}
    IF  '${purge_log}' == '1'
        ${stdouttmplogs}    ${stderr}=    Execute Command    sudo su - admin-nomenclature-pe-api -c 'find /tmp/fichierlog -type f -print0| xargs -0 rm'   return_stderr=True
        ${stdoutapi1}    ${stderr}=    Execute Command    sudo su - admin-nomenclature-pe-api -c 'find /app/admin-nomenclature-pe-api/logs/admin-nomenclature-pe-api01/fichierlog -type f -print0| xargs -0 rm'   return_stderr=True
    END

    

    IF  '${reinit_base_manpe}' != '0' or '${fichier_sql}' != '${EMPTY}'
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        SSHLibrary.Create Local SSH Tunnel 	5885 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        #backup dump 
        Connection SSH    serveur_execution_nomenclature_manpe_bdd    ${env}
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command   PGPASSWORD='password' pg_dump -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -Fc -n mlrnom > mlrnom_nomenclature_dump.sql  return_stderr=True
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command   PGPASSWORD='password' pg_restore -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -1 mlrnom_nomenclature_dump.sql  return_stderr=True
        SSHLibrary.Get File  /home/cloudadm/mlrnom_nomenclature_dump.sql    ${dir_save}/informatif/BDD/mlrnom_nomenclature_dump_avant.sql
    END 

    IF  '${reinit_base_manpe}' != '0'    
       # DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   password   127.0.0.1   5885
        #Connection SSH    serveur_execution_nomenclature_manpe    ${env}
        #Execute Command    sudo -u nomenclaturepe cp -rf /app/nomenclaturepe/scripts/db/scripts_sql/ /tmp/ && sudo chmod -R 777 /tmp/scripts_sql/*
        #Execute Command    sudo -u nomenclaturepe cp -rf /app/nomenclaturepe/scripts/db/import_data.sql /tmp/scripts_sql/ && sudo chmod -R 777 /tmp/scripts_sql/*
        
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/create_schema_ihm_manpe.sql     create_schema.sql
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/delete_schema_ihm_manpe.sql     delete_schema.sql
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/dump/mlrnom_nomenclature_dump_sans_modif.sql     mlrnom_nomenclature_dump_sans_modif.sql

        #SSHLibrary.List Files In Directory    /tmp/scripts_sql
        #SSHLibrary.Get File    /tmp/scripts_sql/create_schema_mlrnom.sql     create_schema.sql
        #SSHLibrary.Get File    /tmp/scripts_sql/delete_schema_mlrnom.sql     delete_schema.sql
        #SSHLibrary.Get File    /tmp/scripts_sql/create_schema_mlrnom.sql     ${dir_save}/informatif/BDD/create_schema.sql
        #SSHLibrary.Get File    /tmp/scripts_sql/delete_schema_mlrnom.sql     ${dir_save}/informatif/BDD/delete_schema.sql
        
        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=delete_schema.sql 
        #${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=create_schema.sql
        Connection SSH    serveur_execution_nomenclature_manpe_bdd    ${env}
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command   PGPASSWORD='password' pg_restore -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -1 dump_new_shema_no_modification.sql  return_stderr=True

        Disconnect From Database
    END

    Connection SSH    serveur_execution_nomenclature_manpe    ${env}

    IF  '${fichier_sql}' != '${EMPTY}'
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   password  127.0.0.1   5885
        Connection SSH    serveur_execution_nomenclature_manpe    ${env}

        #surcharger le fichier jdd_sql
        #executer le script sql
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/${fichier_sql}     ${fichier_sql}    
        ${output}=    Execute Nom Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=${fichier_sql}
        #${output}=    DatabaseLibrary.Execute Sql Script   ${jdd_sql}
        Log to console  ${output}
        LOG  ${output}
        Create File    /tmp/insertion_jdd.sql    ${dir_save}/informatif/BDD/${output}   UTF-8
        Disconnect From Database
    END
    
    IF  '${chargement_tables_modification}' == '1'
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   password  127.0.0.1   5885
        #remplissage_table_modifications.sql
        ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=delete_schema.sql
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/dump/remplissage_table_modifications.sql     remplissage_table_modifications.sql
        #charger les tables de modifications
        #${output}=    Execute Sql File    dbname=nomenclature  schema=mlrnom  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=remplissage_table_modifications.sql
        Connection SSH   serveur_execution_nomenclature_manpe_bdd    ${env}
        SSHLibrary.Put File  remplissage_table_modifications.sql   /home/cloudadm/remplissage_table_modifications.sql
        SSHLibrary.Put File  mlrnom_nomenclature_dump_sans_modif.sql   /home/cloudadm/mlrnom_nomenclature_dump_sans_modif.sql
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command    PGPASSWORD='password' pg_restore -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -1 mlrnom_nomenclature_dump_sans_modif.sql  return_stderr=True
        #${stdout}  ${stderr}=  SSHLibrary.Execute Command    PGPASSWORD='password' psql -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -v schema=mlrnom  -v ON_ERROR_STOP=1 -1 -f remplissage_table_modifications.sql  return_stderr=True
        ${output}=    Execute Sql File    dbname=nomenclature  schema=mlrnom  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=remplissage_table_modifications.sql
        Log to console   Charger les tables de modifications
        LOG  Charger les tables de modifications
        Disconnect From Database

    END
    Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    #Changement de la date systeme
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END
    
    #fichier_bilans_compagne
    IF  '${fichier_bilan_campagne}' != '${EMPTY}'
        Create Directory    ${dir_save}/informatif/fichier_bilan_campagne/
        # Nettoyer les fichiers existants
        Connection SSH    serveur_execution_nomenclature_manpe_admin    ${env}
        ${stdout}    ${stderr}=    Execute Command
        ...    sudo rm -rf /home/cloudadm/fichier_bilan_campagne && sudo rm -rf /app/admin-nomenclature-pe-api/fichier_bilan_campagne* && sudo -u mlr mkdir /app/admin-nomenclature-pe-api/fichier_bilan_campagne
        ...    return_stderr=True

        # Connexion FTP
        Connection SSH    serveur_ftp    ${env}

        @{list_fichier_bilan_campagne}=    SSHLibrary.List Files In Directory
        ...    /home/mlr/testdir/MANPE/fichier_bilan_campagne/${fichier_bilan_campagne}

        FOR    ${file}    IN    @{list_fichier_bilan_campagne}

            SSHLibrary.Get File
            ...    /home/mlr/testdir/MANPE/fichier_bilan_campagne/${fichier_bilan_campagne}/${file}
            ...    ${dir_save}/informatif/fichier_bilan_campagne/

        END

        Log    ${list_fichier_bilan_campagne}

        # Connexion serveur cible
        Connection SSH    serveur_execution_nomenclature    ${env}

        Execute Command    mkdir -p /home/cloudadm/fichier_bilan_campagne/

        FOR    ${file}    IN    @{list_fichier_bilan_campagne}

            SSHLibrary.Put File
            ...    ${dir_save}/informatif/fichier_bilan_campagne/${file}
            ...    /home/cloudadm/fichier_bilan_campagne/${file}

            ${stdout}    ${stderr}=    Execute Command
            ...    sudo mv /home/cloudadm/fichier_bilan_campagne/${file} /app/admin-nomenclature-pe-api/fichier_bilan_campagne
            ...    return_stderr=True
            ${stdout}    ${stderr}=    Execute Command
            ...    sudo chown admin-nomenclature-pe-api:admin-nomenclature-pe-api /app/admin-nomenclature-pe-api/fichier_bilan_campagne/${file}
            ...    return_stderr=True

        END

        Execute Command    sudo chmod -R 755 /app/admin-nomenclature-pe-api/fichier_bilan_campagne/

    END

    IF  '${date_creation_campagne}' != '${EMPTY}'
        # Créer une instance dans la table creation_compagne: 
        #valoriser le champ id_creation_compagne, id_technique de la table 
        #valoriser le champ date_creation_campagne avec la valeur saisie
        
        DatabaseLibrary.Connect To Database    psycopg2    nomenclature    admmlr    password    127.0.0.1  5885          
        ${rows}=    DatabaseLibrary.Execute Sql String   INSERT INTO mlrnom.creation_campagne(date_creation_campagne) VALUES ('${date_creation_campagne}');
        Log to console   valorisation de la table creation_campagne avec la date ${date_creation_campagne} 
        LOG  valorisation de la table creation_campagne avec la date ${date_creation_campagne}
    END
    #lancer un curl 
    IF  '${type_creation}' != '${EMPTY}'
        IF  '${type_creation}' == 'taric'
            ${url_creation}=   Set Variable   tarics-campagne
        END
        IF  '${type_creation}' == 'cana'
            ${url_creation}=   Set Variable   canas-campagne
        END
        IF  '${type_creation}' == 'positions-tarifaires'
            ${url_creation}=   Set Variable   positions-tarifaires-campagne
        END
        IF  '${type_creation}' == 'tarif-regionalise'
            ${url_creation}=   Set Variable   tarif-regionalise-campagne
        END

    END 
    IF  '${id_cas_test}' != '${EMPTY}'
        Connection SSH    serveur_ftp    ${env}
        SSHLibrary.Get File    /app/mlr/testdir/ihm_manpe/${id_cas_test}     ${id_cas_test}
        SSHLibrary.Get File    /app/mlr/testdir/ihm_manpe/${id_cas_test}     ${dir_save}/informatif/JDD/${id_cas_test}
        OperatingSystem.List Files In Directory   .
        ${cmd}=    Catenate    SEPARATOR=    curl -s -S \
            ...        "${BASE_URL}${ENDPOINT}${url_creation}" \
            ...        -X    POST \
            ...        -H    "Referer: ${REFERER}" \
            ...        -H    "Content-Type: application/json" \
            ...        -H    "x-correlation-id: ${CORRELATION_ID}" \
            ...        -H    "x-request-id: ${REQUEST_ID}" \
            ...        -H    "SERVERID: ${SERVER_ID}" \
            ...        -H    "Sec-Fetch-Dest: empty" \
            ...        -H    "Sec-Fetch-Mode: cors" \
            ...        -H    "Sec-Fetch-Site: same-origin" \
            ...        -H    "Priority: u=0" \
            ...        -H    "TE: trailers" \
            ...        --data @${EXECDIR}/${id_cas_test} \
            ...        --insecure 
        ${result}=    Run Process    ${cmd}   
            ...           stdout=True    stderr=True   shell=True
        Log    Stdout: ${result.stdout}
        Log    Stderr: ${result.stderr}
        Should Be Equal As Integers    ${result.rc}    0
        #${stdout}    ${stderr}=    Run Process    curl 'https://api.manpe-dev-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/api/${url_creation}' -X GET -H 'Referer: https://api.manpe-rec-manpe.dgfip.nuage01.fi.francecloud.rie.gouv.fr/admin-nomenclature-pe-api/front/editerCampagnePage' -H 'content-type: application/json' -H 'x-correlation-id: 62d8e8ff-ce4f-4e50-b318-1edd2dab0f9f' -H 'x-request-id: 11' -H ' SERVERID=adminnomenclaturepeapi1' -H 'Sec-Fetch-Dest: empty' -H 'Sec-Fetch-Mode: cors' -H 'Sec-Fetch-Site: same-origin' -H 'Priority: u=0' -H 'TE: trailers' --data @${id_cas_test} --insecure     return_stderr=True
        #${data}=    Parse Curl JSON    ${result.stdout}
        ${raw}=       Set Variable    ${result.stdout}
        # 2️⃣ Décoder le JSON (on le transforme d’abord en dict Python)
        ${data}=      Evaluate    json.loads("""${raw}""")    modules=json
        # 3️⃣ Re‑encoder avec indentation
        ${pretty}=    Evaluate    json.dumps(${data}, indent=4, ensure_ascii=False)    modules=json
        Create File    ${dir_save}/informatif/log_api/api_response.json    ${pretty}    UTF-8
    END

    
    #récuperer le dump après le traitement
    IF  '${dump_bdd}' == '1'
        Connection SSH   serveur_execution_nomenclature_manpe_bdd    ${env}
        ${stdout}  ${stderr}=  SSHLibrary.Execute Command   PGPASSWORD='password' pg_dump -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -Fc -n mlrnom > mlrnom_nomenclature_dump.sql  return_stderr=True
        SSHLibrary.Get File  /home/cloudadm/mlrnom_nomenclature_dump.sql    ${dir_save}/informatif/BDD/mlrnom_nomenclature_dump_apres.sql
    END
    Connection SSH    serveur_execution_nomenclature_manpe_admin    ${env}
    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u admin-nomenclature-pe-api cp -rf /app/admin-nomenclature-pe-api/logs/admin-nomenclature-pe-api01/fichierlog /tmp/ && sudo chmod -R 777 /tmp/fichierlog    return_stderr=True
    
    Log To Console   ${stdout}

    
    SSHLibrary.Get Directory       /tmp/fichierlog      ${dir_save}/informatif/fichierlog

    #remettre la date systeme
    Connection SSH    serveur_execution_nomenclature_manpe    ${env}
    IF    '${reinit_date_systeme}' == '1' 
        Log    Changer date système à la date du jour
        ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
        ${stdout}=    Execute Command    date
        Log To Console   ${stdout}
        Log   ${stdout}
    END  
    
    IF  '${reinit_base_manpe}' != '0' and '${no_purge}' != '1'
            ${output}=    Execute Sql File    dbname=nomenclature  user=admmlr  host=127.0.0.1  port=5885  password=password  sqlfile=delete_schema.sql  
            Log to console  ${output}    
            Connection SSH   serveur_ftp    ${env}
            SSHLibrary.Get File    /app/mlr/testdir/jdd_sql/dump/mlrnom_nomenclature_dump_sans_modif.sql  mlrnom_nomenclature_dump_sans_modif.sql 
            Connection SSH   serveur_execution_nomenclature_manpe_bdd    ${env}
            SSHLibrary.Put File    mlrnom_nomenclature_dump.sql   /home/cloudadm/ 
            ${stdout}  ${stderr}=  SSHLibrary.Execute Command   PGPASSWORD='password' pg_restore -U admmlr -h mpe-01-vm-bdd-01-${prefix}-data -d nomenclature -1 mlrnom_nomenclature_dump_sans_modif.sql  return_stderr=True              
            Log To Console   ${stdout}
            Log   ${stdout}
    END

    Log To Console   ${stdout}
    Log   ${stdout}
