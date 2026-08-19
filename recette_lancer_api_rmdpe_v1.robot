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
${machine_execution}  ${${env}}[serveur_execution_mapr_rmdpe][host]
${machine_execution_host}  ${${env}}[serveur_execution_mapr_rmdpe][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/mlr-01-vm-api-rmdpe-01-rec-int:8080${masr_rmdpe_api1}[url_cible_parametre]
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
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${masr_rmdpe}[x_correlation_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    ${x_request_id}   Get Param    DS_x_request_id   ${masr_rmdpe}[x_request_id]
    
    Set To Dictionary    ${list_param}    x_request_id=${x_request_id}   
    ${pilot_id}   Get Param    DS_pilot_id   ${masr_rmdpe}[pilot_id]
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
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${Insert_bdd_pr_sql}=    Get Param    DS_Insert_bdd_pr_sql   ${EMPTY}
    Set To Dictionary    ${list_param}    Insert_bdd_pr_sql=${Insert_bdd_pr_sql}
    ${reinit_base_pr}    Get Param    DS_reinit_base_preremp    0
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
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}   dev=False

    ${env}   Get Param    DS_env   MOA

    ${METHOD}   Get Param    DS_METHOD    GET
    Set To Dictionary    ${list_param}    METHOD=${METHOD}
    ${nom_api}   Get Param    DS_nom_api    ${EMPTY}
    Set To Dictionary    ${list_param}    nom_api=${nom_api}

    ${type_analyse_resultat}  Get Param    DS_type_analyse_resultat   API_RMDPE
    Set To Dictionary    ${list_param}    type_analyse_resultat=${type_analyse_resultat}


    ${siren}   Get Param    DS_siren    ${EMPTY}
    Set To Dictionary    ${list_param}    siren=${siren}

    ${reinit_base_epro}   Get Param    DS_reinit_base_epro    0
    Set To Dictionary    ${list_param}   reinit_base_epro=${reinit_base_epro}
    ${epro_os01}   Get Param    DS_epro_os01    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os01=${epro_os01}
    ${epro_os33}   Get Param    DS_epro_os33    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os33=${epro_os33}
    
    ${preremp_api01}   Get Param    DS_preremp_api01    ${EMPTY}
    Set To Dictionary    ${list_param}    preremp_api01=${preremp_api01}
    
    IF    '${env}' == 'MOE' 
        ${numero_epro}   Set Variable  20
        Set global variable  ${env}  MOE
    END

    IF    '${env}' == 'MOA' 
        ${numero_epro}   Set Variable  19
        Set global variable  ${env}  MOA
    END

    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    SSHLibrary.Get file    ${masr_rmdpe}[repertoire_fichiers_json]${preremp_api01}  
    #${text_url}  OperatingSystem.Get File   ${id_cas}
    #Log    ${text_url}
    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime

    #Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    #${RepStr}=    Replace String     ${id_cas}    \.txt    ${EMPTY}
    ${dir_save}    Set Variable    ${REPF}/${jdd}

        ${bdd}  Set Variable  bdd_epro_recap_${numero_epro}
    #Vider la base EPRO
    IF    '${reinit_base_epro}' == '1'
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
        SSHLibrary.Execute Command   ssh -N -L 3377:mlr-01-vm-api-rmdpe-01-rec:22 cloudadm@mlr-01-vm-api-rmdpe-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END

    
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2266|wc -l   return_stderr=True
    IF  '${stdout}' != '1' 
        LOG  port 2266 working
    ELSE 
        SSHLibrary.Execute Command   ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -N -L 2266:mlr-01-vm-bdd-preremplissage-01-rec:22 cloudadm@mlr-01-vm-bdd-preremplissage-01-rec > /dev/null 2>&1 & disown
        sleep  2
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

    #Vider base préremplissage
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
    IF    '${date_systeme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
    END
    #cleanup des anciens log
    IF  '${nom_api}' == 'API01'
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs/ && sudo -u rmdpe-api mkdir /var/log/rmdpe-api/rmdpe-api01/api1/api-logs  return_stderr=True
    ELSE
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs/ && sudo -u rmdpe-api mkdir /var/log/rmdpe-api/rmdpe-api01/api2/api-logs  return_stderr=True
    END 
    
    ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /tmp/api-logs/  return_stderr=True

    #éxécuter la requete curl POST ou GET 
    Log    ${url_cible_parametre}
    #Log    ${text_url}
    IF  '${nom_api}' == 'API01'
        ${url_cible_parametre}=   Set Variable   http:\/\/mlr-01-vm-api-rmdpe-01-rec-int:8080${masr_rmdpe_api1}[url_cible_parametre]
    ELSE
        ${url_cible_parametre}=   Set Variable   http:\/\/mlr-01-vm-api-rmdpe-01-rec-int:8080${masr_rmdpe_api2}[url_cible_parametre]
    END

    IF  '${METHOD}' == 'GET'
        ${stdoutcurl}    ${stderr}=    Execute Command   curl -k -X 'GET' '${url_cible_parametre}?siren=${siren}&dateDebutValidite=${dateDebutValidite}&dateFinValidite=${dateFinValidite}' -H 'X-Request-ID: ${x_request_id}' -H 'Pilote-ID: ${pilot_id}' -H 'accept: application/json' -H 'Content-Type:application/json; charset=utf8' -H 'X-Correlation-ID: ${x_correlation_id}'    return_stderr=True
    ELSE 
        ${stdoutcurl}    ${stderr}=    Execute Command   curl -k -X 'POST' '${url_cible_parametre}' -H 'X-Request-ID: ${x_request_id}' -H 'Pilote-ID: ${pilot_id}' -H 'accept: application/json' -H 'Content-Type:application/json; charset=utf8' -H 'X-Correlation-ID: ${x_correlation_id}' --data '${text_url}'   return_stderr=True
    END
    log  ${stdoutcurl}
    log to console  ${stdoutcurl}
    OperatingSystem.Create File   ${dir_save}/informatif/log_OS_reponse/reponse_curl.json    ${stdoutcurl}   
    #telecharger les fichiers

    IF  '${nom_api}' == 'API01'
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    ELSE
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    END

    Log To Console   ${stdout}
    Log   ${stdout}
    Create Directory   ${dir_save}/informatif
    Create Directory   ${dir_save}/reference
    Create Directory   ${dir_save}/horsComparaison
    Create Directory   ${dir_save}/informatif/log_OS_interne/
    IF    '${date_systeme}' != '${EMPTY}'
        Log    Changer date système
        ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
    END
    
    
    # telecharger les fichiers
    Connection SSH    serveur_execution_masr_rmdpe    ${env}
    
    #${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /var/log/rmdpe-api/rmdpe-api01/api1/api-logs /tmp/ /tmp/ && sudo chmod -R 777 /tmp/api-logs    return_stderr=True
    #Log To Console   ${stdout}
    #Log   ${stdout}
    
    OperatingSystem.Create Directory    ${dir_save}/reference/${nom_api}
    TRY
        SSHLibrary.Get Directory       /tmp/api-logs  ${dir_save}/reference/${nom_api}
    EXCEPT
        LOG  'pass'
    END
    OperatingSystem.List Directory  ${dir_save}/reference/${nom_api}
    ${list_des_expreg}=   Set Variable  ${${type_analyse_resultat}}[log_OS_interne][detailFic]
    ${stdout_classification}=   Organiser Les Os Preremplissage    list_des_expreg=${list_des_expreg}  path_os_interne=${dir_save}/reference/${nom_api}/api-logs   path_dest=${dir_save}
    Log To Console   ${stdout_classification}
    Log   ${stdout_classification}
    
    #${stdout}    ${stderr}=    Run    cd ${dir_save}/reference/${nom_api}/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[masr_rmdpe\].json\"\' \\\;
    
    OperatingSystem.List Directory        ${dir_save}/reference/${nom_api}
    Log To Console   ${stderr}

    
    OperatingSystem.Remove Directory    ${dir_save}/reference/${nom_api}    recursive=True

    
    #remettre la date systeme
    Connection SSH    serveur_execution_masr_rmdpe    ${env}
    IF    '${dateSysteme}' != '${EMPTY}'
        Log    Changer date système à la date du jour
        ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
        ${stdout}=    Execute Command    date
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
