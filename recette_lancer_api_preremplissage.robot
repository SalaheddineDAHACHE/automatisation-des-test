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
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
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
Test Curl Get Request API Rest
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
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${preremplissage}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    ${x_request_id}   Get Param    DS_x_request_id   ${preremplissage}[x_request_id]
    Set To Dictionary    ${list_param}    x_request_id=${x_request_id}   
    ${pilot_id}   Get Param    DS_pilot_id   ${preremplissage}[pilot_id]
    Set To Dictionary    ${list_param}    pilot_id=${pilot_id}
    ${id_cas}    Get Param    DS_id_cas   #récupere le cas id
    Set To Dictionary    ${list_param}    id_cas=${id_cas}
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
    ${Insert_bdd_pr_sql}=    Get Param    DS_Insert_bdd_pr_sql   ${EMPTY}
    Set To Dictionary    ${list_param}    Insert_bdd_pr_sql=${Insert_bdd_pr_sql}
    ${reinit_base_pr}    Get Param    DS_reinit_base_pr  0
    Set To Dictionary    ${list_param}    reinit_base_pr=${reinit_base_pr}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${no_purge}    Get Param    DS_purge_bdd    0
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${dateFinValidite}=       Get Param    DS_dateFinValidite   ${EMPTY}
    Set To Dictionary    ${list_param}    dateFinValidite=${dateFinValidite}
    ${dateDebutValidite}=       Get Param    DS_dateDebutValidite   ${EMPTY}
    Set To Dictionary    ${list_param}    dateDebutValidite=${dateDebutValidite}
    ${save_tnr}   Get Param    DS_save_tnr   0
    Set To Dictionary    ${list_param}    save_tnr=${save_tnr}
    Set global variable  ${save_tnr}   ${save_tnr}
    ${tnr_file}   Get Param    DS_tnr_file    ${EMPTY}
    Set global variable  ${tnr_file}   ${tnr_file}

    ${METHOD}   Get Param    DS_METHOD    GET
    Set To Dictionary    ${list_param}    METHOD=${METHOD}

    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    SSHLibrary.Get file    ${preremplissage}[repertoire_fichiers_json]${id_cas}  
    ${text_url}  OperatingSystem.Get File   ${id_cas}
    Log    ${text_url}

    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime

    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    ${RepStr}=    Replace String     ${id_cas}    \.txt    ${EMPTY}
    ${dir_save}    Set Variable    ${REPF}/${jdd}_${RepStr}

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
        SSHLibrary.Execute Command   ssh -N -L 2277:mlr-01-vm-api-preremplissage-01-rec:22 cloudadm@mlr-01-vm-api-preremplissage-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END 
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2277|wc -l   return_stderr=True
    IF  '${stdout}' != '1' 
        LOG  port 2266 working
    ELSE 
        SSHLibrary.Execute Command   ssh -N -L 2266:mlr-01-vm-bdd-preremplissage-01-rec:22 cloudadm@mlr-01-vm-bdd-preremplissage-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END 

    #Connection SSH au serveur de preremplissage
    Connection SSH    serveur_execution_preremplissage    ${env}

    #cleanup des anciens log
    ${stdout}    ${stderr}=    Execute Command    sudo -u apipreremplissage rm -rf /var/log/apipreremplissage/apipreremplissage01/api/api-logs/ && sudo -u apipreremplissage mkdir /var/log/apipreremplissage/apipreremplissage01/api/api-logs  return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u apipreremplissage rm -rf /tmp/api-logs/  return_stderr=True

    #Vider base preremplissage
    IF    ${reinit_base_pr} == 1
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


    IF    '${Insert_bdd_pr_sql}' != '${EMPTY}' or '${reinit_base_pr}' != '0'        
        SSHLibrary.Create Local SSH Tunnel 	5545 	${db_host} 	${db_port} 	bind_address=127.0.0.1
        Log To Console    \ntester la Connexion a la base de donnée ${db_name}
        DatabaseLibrary.Connect To Database    psycopg2   ${db_name}   ${db_username}   ${db_password}   127.0.0.1   5545
        Connection SSH    serveur_execution_preremplissage    ${env}

        #surcharger le fichier Insert_bdd_pr_sql
        IF  '${Insert_bdd_pr_sql}' != '${EMPTY}'
            Connection SSH    serveur_ftp    ${env}
            IF  '${Insert_bdd_pr_sql}' != 'all'
                SSHLibrary.Get File    /home/mlr/testdir/preremplissage/jdd_sql/${Insert_bdd_pr_sql}     ${Insert_bdd_pr_sql}
                
            ELSE
                Connection SSH    serveur_ftp    ${env}
                    SSHLibrary.Get File    /home/mlr/testdir/preremplissage/jdd_sql/*.sql
            END 
            
            ${output}=    Execute Sql File  dbname=${db_name}  user=${db_username}  host=127.0.0.1  port=5545  password=${db_password}  sqlfile=${Insert_bdd_pr_sql}
            #${output}=    DatabaseLibrary.Execute Sql Script   ${Insert_bdd_pr_sql}
            
            Log to console  ${output}
            LOG  ${output}
            IF  '${Insert_bdd_pr_sql}' != 'all'
                Create File    ${REPF}/insertion_jdd.sql    ${Insert_bdd_pr_sql}   UTF-8
            ELSE
                Connection SSH   serveur_execution_preremplissage_bdd    ${env}
                ${stdout}  ${stderr}=  SSHLibrary.Execute Command   pg_dump -U admmlr -h mlr-01-vm-bdd-preremplissage-01-rec-data -d preremplissage -Fc -n c > mlrpreremp_preremplissage_dump.sql  return_stderr=True
                SSHLibrary.Get File  /home/cloudadm/mlrpreremp_preremplissage_dump.sql    ${REPF}/mlrpreremp_preremplissage_dump.sql
            END

        END
        Disconnect From Database
    END

    #éxécuter la requete curl POST ou GET 
    Connection SSH    serveur_execution_preremplissage    ${env}
    
    Log    ${url_cible_parametre}
    Log    ${text_url}
    IF  '${METHOD}' == 'GET'
        ${stdoutcurl}    ${stderr}=    Execute Command   curl -k -X 'GET' '${url_cible_parametre}${text_url}' -H 'X-Request-ID: ${x_request_id}' -H 'Pilote-ID: ${pilot_id}' -H 'accept: application/json' -H 'Content-Type:application/json; charset=utf8' -H 'X-Correlation-ID: ${x_correlation_id}'    return_stderr=True
    ELSE 
        ${stdoutcurl}    ${stderr}=    Execute Command   curl -k -X 'POST' '${url_cible_parametre}' -H 'X-Request-ID: ${x_request_id}' -H 'Pilote-ID: ${pilot_id}' -H 'accept: application/json' -H 'Content-Type:application/json; charset=utf8' -H 'X-Correlation-ID: ${x_correlation_id}' --data '${text_url}'   return_stderr=True
    END
    log  ${stdoutcurl}
    log to console  ${stdoutcurl}
    #telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u apipreremplissage cp -rf /var/log/apipreremplissage/apipreremplissage01/api/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    #Create Directory   ${dir_save}/informatif
    #Create Directory   ${dir_save}/reference
    #Create Directory   ${dir_save}/horsComparaison
    IF    '${date_systeme}' != '${EMPTY}'
        Log    Changer date système
        ${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
    END
    
    # telecharger les fichiers
    Connection SSH    serveur_execution_preremplissage    ${env}
    ${stdout}    ${stderr}=    Execute Command    sudo -u apipreremplissage cp -rf /var/log/apipreremplissage/apipreremplissage01/api/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    
    OperatingSystem.Create Directory    ${REPF}/report_apipreremplissage
    TRY
        SSHLibrary.Get Directory       /tmp/api-logs  ${REPF}/report_apipreremplissage
    EXCEPT
        LOG  'pass'
    END
    ${stdout}=    Run    cd ${REPF}/report_apipreremplissage/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[apipreremplissage\].json\"\' \\\;
    OperatingSystem.List Directory        ${REPF}/report_apipreremplissage/api-logs


