*** Settings ***
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           DateTime
Library           Collections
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
    ${fichier_aide}    Get Param    DS_fichier_aide   ${EMPTY}
    Set To Dictionary    ${list_param}    fichier_aide=${fichier_aide}
    ${squash_env}    Get Param    DS_squash_env     prod
    Set To Dictionary    ${list_param}    squash_env=${squash_env}
    ${reinit_date_systeme}    Get Param    DS_reinit_date_systeme  ${EMPTY}
    Set To Dictionary    ${list_param}    reinit_date_systeme=${reinit_date_systeme}
    #${type_analyse_resultat}  Get Param    DS_type_analyse_resultat  API_PE  
    ${LIQ_TOUT_DataToExclude}   Get Param    DS_LIQ_TOUT_DataToExclude  LIQ_BDD_MAIL_BILAN
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${nom_api}   Get Param    DS_nom_api    ${EMPTY}
    Set To Dictionary    ${list_param}    nom_api=${nom_api}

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
    
    #server ftp
    Connection SSH    serveur_ftp    ${env} 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    ${dir_save}    Set Variable    ${REPF}/${jdd}

    #telecharger les fichiers
    #Monter un tunnele
    Connection SSH    serveur_deploiement    MOA
        ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 3377|wc -l   return_stderr=True
    LOG  ${stdout} 
    IF  '${stdout}' != '1'
        LOG  port 3377 working 
    ELSE
        SSHLibrary.Execute Command   ssh -N -L 3377:mlr-01-vm-api-rmdpe-01-rec:22 cloudadm@mlr-01-vm-api-rmdpe-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END


    Connection SSH    serveur_execution_masr_rmdpe    ${env}

    # Copie des logs API1 et/ou API2 dans des sous-dossiers /tmp distincts
    # pour éviter l'écrasement de api1 par api2 quand les deux sont demandés
    IF   '${nom_api}' != '${EMPTY}'
        IF  '${nom_api}' == 'API01'
            ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs /tmp/api-logs-api1 && sudo chmod -R 777 /tmp/api-logs-api1   return_stderr=True
        ELSE
            ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs /tmp/api-logs-api2 && sudo chmod -R 777 /tmp/api-logs-api2   return_stderr=True
        END
    ELSE
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs /tmp/api-logs-api1 && sudo chmod -R 777 /tmp/api-logs-api1   return_stderr=True
        ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs /tmp/api-logs-api2 && sudo chmod -R 777 /tmp/api-logs-api2   return_stderr=True
    END

    Log To Console   ${stdout}
    Log   ${stdout}
 
    #Create Directory   ${dir_save}/reference
    #Create Directory   ${dir_save}/horsComparaison
    Create Directory   ${dir_save}/informatif

    # telecharger les fichiers
    Connection SSH    serveur_execution_masr_rmdpe    ${env}

    #${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api cp -rf /var/log/rmdpe-api/rmdpe-api01/api1/api-logs /tmp/ /tmp/ && sudo chmod -R 777 /tmp/api-logs    return_stderr=True
    #Log To Console   ${stdout}
    #Log   ${stdout}

    # Téléchargement dans des sous-dossiers locaux distincts API01 / API02
    # pour conserver les logs des deux APIs séparément
    IF   '${nom_api}' != '${EMPTY}'
        IF  '${nom_api}' == 'API01'
            OperatingSystem.Create Directory    ${dir_save}/informatif/API01
            TRY
                SSHLibrary.Get Directory       /tmp/api-logs-api1  ${dir_save}/informatif/API01
            EXCEPT    message=*    type=GLOB
                LOG  Echec téléchargement logs API01 : ${PREV STATUS}
            END
            OperatingSystem.List Directory  ${dir_save}/informatif/API01
        ELSE
            OperatingSystem.Create Directory    ${dir_save}/informatif/API02
            TRY
                SSHLibrary.Get Directory       /tmp/api-logs-api2  ${dir_save}/informatif/API02
            EXCEPT    message=*    type=GLOB
                LOG  Echec téléchargement logs API02 : ${PREV STATUS}
            END
            OperatingSystem.List Directory  ${dir_save}/informatif/API02
        END
    ELSE
        OperatingSystem.Create Directory    ${dir_save}/informatif/API01
        TRY
            SSHLibrary.Get Directory       /tmp/api-logs-api1  ${dir_save}/informatif/API01
        EXCEPT    message=*    type=GLOB
            LOG  Echec téléchargement logs API01 : ${PREV STATUS}
        END
        OperatingSystem.List Directory  ${dir_save}/informatif/API01

        OperatingSystem.Create Directory    ${dir_save}/informatif/API02
        TRY
            SSHLibrary.Get Directory       /tmp/api-logs-api2  ${dir_save}/informatif/API02
        EXCEPT    message=*    type=GLOB
            LOG  Echec téléchargement logs API02 : ${PREV STATUS}
        END
        OperatingSystem.List Directory  ${dir_save}/informatif/API02
    END

    #${list_des_expreg}=   Set Variable  ${${type_analyse_resultat}}[log_OS_interne][detailFic]

    #${stdout_classification}=   Organiser Les Os Preremplissage    list_des_expreg=${list_des_expreg}  path_os_interne=${dir_save}/informatif/${nom_api}/api-logs   path_dest=${dir_save}
    #Log To Console   ${stdout_classification}
    #Log   ${stdout_classification}
    
    #${stdout}    ${stderr}=    Run    cd ${dir_save}/informatif/${nom_api}/api-logs \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[masr_rmdpe\].json\"\' \\\;

    OperatingSystem.List Directory        ${dir_save}/informatif
    Log To Console   ${stderr}


    # Nettoyage : rm depuis /app (cohérent avec la copie) + mkdir dans /app (pas /var/log)
    # + suppression des dossiers temporaires /tmp/api-logs-api1 et api2
    #Nettoyage des anciens logs
    ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs/ && sudo -u rmdpe-api mkdir /app/rmdpe-api/logs/rmdpe-api01/api1/api-logs   return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs/ && sudo -u rmdpe-api mkdir /app/rmdpe-api/logs/rmdpe-api01/api2/api-logs   return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u rmdpe-api rm -rf /tmp/api-logs-api1/ && sudo -u rmdpe-api rm -rf /tmp/api-logs-api2/   return_stderr=True
    
    IF    '${date_systeme}' != '${EMPTY}'
        Log    Changer date système
        ${stdout}    ${stderr}=    Execute Command    sudo date -s "\$(start\=4;stop\=6;echo '${date_systeme}'|cut -c \$start-\$(($stop-1)))/\$(start=1;stop=3;echo '${date_systeme}'\|cut -c \$start-\$((\$stop-1)))/\$(start=7;stop=12; echo '${date_systeme}' | cut -c \$start-\$((\$stop-1)))"     return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
    END

    #remettre la date systeme
    Connection SSH    serveur_execution_masr_rmdpe    ${env}
    IF    ${reinit_date_systeme} == 1
        Log    Changer date système à la date du jour
        ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
        Log To Console   ${stdout}
        Log   ${stdout}
        ${stdout}=    Execute Command    date
        Log To Console   ${stdout}
        Log   ${stdout}
    END  

    ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/informatif
    #${stdout}=     Exlude Date From Files   files_dir=${dir_save}/horsComparaison
    #${stdout}=     Exlude Date From Files   files_dir=${dir_save}/reference
    Log To Console   ${stdout}
    Log   ${stdout}