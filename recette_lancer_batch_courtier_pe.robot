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
Library           compare_tnr.py
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json
Variables         config_traitements_fichier_compare.json

*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
#${jsonFolderName}    ${TEST_PROJECT}/tests/MOE/dev/courtier-pe/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès

${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${bastion}  ${${env}}[bastion_cpe][host]
${machine_execution}  ${${env}}[serveur_execution_cpe_mas_1][host]
${machine_execution_host}  ${${env}}[serveur_execution_cpe_mas_1][host]
${sftp_server}    ${${env}}[serveur_ftp][host] 
${sftp_user}    ${${env}}[serveur_ftp][user]
${serveur_deploiement_oda}   ${${env}}[serveur_deploiement][host]
${serveur_deploiement_oda_port}  ${${env}}[serveur_deploiement][port]
${serveur_deploiement_oda_user}  ${${env}}[serveur_deploiement][user]
${url_cible_parametre}    http:\/\/${${env}}[serveur_execution_cpe_mas_1][host]-int:8080${CPE}[url_cible_parametre]
${id_cas}     Get Param    DS_id_cas

*** Test Cases ***

Test Curl Get Request API Rest CourtierPE
    ${list_param}    Create Dictionary
    #Lister les fichers json géneré 
    #${jsonFolder}    OperatingSystem.List Directory    ${jsonFolderName}
    ${reference}=    Get Param    TC_REFERENCE
    Set To Dictionary    ${list_param}    reference=${reference}
    ${jdd}=    Get Param    DSNAME
    Set To Dictionary    ${list_param}    jdd=${jdd}
    # récuperer x_correlation_id dépuis les parametres de fichier json ou passer en parametres
    ${x_correlation_id}   Get Param    DS_x_correlation_id    ${CPE}[x_correlation_id]
    ${x_request_id}   Get Param    DS_x_request_id    ${CPE}[x_request_id]
    Set To Dictionary    ${list_param}    x_request_id=${x_request_id}
    ${pilot_id}   Get Param    DS_pilot_id    ${CPE}[pilot_id]
    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    ${deletenom}=    Get Param    DS_deletenom
    Set To Dictionary    ${list_param}    deletenom=${deletenom}

    Set To Dictionary    ${list_param}    x_correlation_id=${x_correlation_id}
    ${id_cas}    Get Param    DS_id_cas   #récupere le cas id
    Set To Dictionary    ${list_param}    id_cas=${id_cas}
    
    ${save_tnr}   Get Param    DS_save_tnr   0
    Set To Dictionary    ${list_param}    save_tnr=${save_tnr}
    Set global variable  ${save_tnr}   ${save_tnr}
    ${tnr_file}   Get Param    DS_tnr_file    ${EMPTY}
    Set global variable  ${tnr_file}   ${tnr_file}
    Set To Dictionary    ${list_param}    tnr_file=${tnr_file}

    # récuperer le fichier dépuis le server ftp 
    Connection SSH    serveur_ftp    ${env} 
    SSHLibrary.Get file    ${CPE}[repertoire_fichiers_json]${id_cas}  
    ${text_url}  OperatingSystem.Get File   ${id_cas}
    #${json}  OperatingSystem.Get File   ${id_cas}

    #récuperer l'heur d'execution 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 

    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}
    #sauvgarder le resultas dans un répertoire avec le nom de répértoire tnr
    Set global variable  ${REPF}    ${REPF}/${ids_test}[dir_tnr]  

    Create File    ${REPF}/${now}_parametres.json    '${list_param}'   UTF-8
    ${RepStr}=    Replace String     ${id_cas}    \.txt    ${EMPTY}
    ${dir_save}    Set Variable    ${REPF}/${jdd}_${RepStr}

    #Connection SSH au serveur de courtier-pe
    Connection SSH    serveur_execution_cpe_mas_1    ${env}

    #cleanup des logs avant l'éxécution
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /var/log/apicourtierpe/apicourtierpe/api-logs/ && sudo -u cpe mkdir /var/log/apicourtierpe/apicourtierpe/api-logs  return_stderr=True
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe rm -rf /tmp/api-logs/  return_stderr=True

    #Supprimer les fichiers nomenclature cpe
    IF   '${deletenom}' == '1'
          ${stdout}    ${stderr}=    Execute Command   sudo -u cpe rm -rf /app/apicourtierpe/nomenclature/ && sudo -u cpe mkdir /app/apicourtierpe/nomenclature/   return_stderr=True
          Log To Console   ${stdout}
    END
    
    # éxécuter les requete curl dépuis la machine de courtier pe 
    ${stdoutcurl}    ${stderr}=    Execute Command   curl -X 'GET' '${url_cible_parametre}${text_url}' -H 'X-Request-ID: ${x_request_id}' -H 'Pilote-ID: ${pilot_id}' -H 'accept: application/json' -H 'X-Correlation-ID: ${x_correlation_id}'   return_stderr=True
    #${stdout}    ${stderr}=    Execute Command   curl -XGET -H 'X-Correlation-ID: ${x_correlation_id}' -H "Content-type: application/json" -d '${json}' ${url_cible_parametre}  return_stderr=True
    
    # telecharger les fichiers
    ${stdout}    ${stderr}=    Execute Command    sudo -u cpe cp -rf /var/log/apicourtierpe/apicourtierpe/api-logs /tmp/ && sudo chmod -R 777 /tmp/api-logs   return_stderr=True
    Log To Console   ${stdout}
    Log   ${stdout}
    Create Directory   ${dir_save}/informatif
    Create Directory   ${dir_save}/reference
    Create Directory   ${dir_save}/horsComparaison

    #OperatingSystem.Create Directory    ${dir_save}/${jdd}_${id_cas}/reference/
    ${list_des_expreg}=   Set Variable  ${API_PE}[log_OS_interne][detailFic]
    #cleanup tmp 
    OperatingSystem.Run    rm -rf /tmp/api-logs
    SSHLibrary.Get Directory       /tmp/api-logs   /tmp/api-logs

    ${stdout_classification}=   Organiser Les Os Cpe    list_des_expreg=${list_des_expreg}  path_os_interne=/tmp/api-logs   path_dest=${dir_save} 
    #SSHLibrary.Get Directory       /tmp/api-logs  ${dir_save}
    ${stdout}=    Run    cd ${dir_save} \&\& find \. -depth -name "*.json" -exec sh -c \'f=\"\{\}\"\; mv \-\- \"\$f\" \"\$\{f\%\.json\}\_\[${id_cas}\].json\"\' \\\;
    
    OperatingSystem.Copy file     ${id_cas}    ${dir_save}/informatif/log_OS_JDD/test_${id_cas}.txt  
    #${jsonCleaned}    Evaluate    json.dumps('${stdoutcurl}', sort_keys=True, indent=4)
    OperatingSystem.Create file   ${dir_save}/reference/log_API/output_curl_${id_cas}.json  ${stdoutcurl}
    #OperatingSystem.List Directory        ${dir_save}/reference/log_OS_interne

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
            #pour le courtier ajouter cette ligne
            ${dernier_repertoir}  Set Variable    ${EMPTY}
            #find de modification pour le courtierpe
            LOG  "dernier répertoire a prendre ${dernier_repertoir}" 
            ${log_compare}  Set Variable   ${log_compare}\n${time_now} \[INFO\] dernier répertoire a prendre ${dernier_repertoir}
            ${time_now}    Evaluate    '{dt.year}/{dt.month}/{dt.day} [{dt.hour}:{dt.minute}:{dt.second}.{dt.microsecond}]'.format(dt=datetime.datetime.now())    modules=datetime
            #Initialisation de la comparaison - partie 3.2.2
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
                            @{list_rep_tnr_type}= 	 SSHLibrary.List Directories In Directory 	 	/home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${dernier_repertoir}/${rep}/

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
                                        @{list_files_tnr}= 	 SSHLibrary.List Files In Directory 	 	/home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${dernier_repertoir}/${rep}/${rep2}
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
                                                    
                                                    SSHLibrary.Get File    /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${dernier_repertoir}/${rep}/${rep2}/${file}    /tmp/${file}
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