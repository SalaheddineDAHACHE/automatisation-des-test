*** Settings ***
Documentation     Example Tests for MOLIERE Project.
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           get_api.py
Library           compare_tnr.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           DateTime
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library           Process
Library           String
Library           convert_ods_cu4_sql_to_json.py
Library           squash_tf.TFParamService
Library           SSHLibrary
Resource          resource_gen_moliere_v2.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json
Variables         config_traitements_fichier_compare.json


*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
#${REPF}                 ${TEST_PROJECT}/target/execution
${MESSAGLOG}        Nous avons effectué le test avec succès
${env}    MOA


*** Test Cases ***
Test Multi Batch
    [documentation]
    ...  = Tester le lancement de 1 à n batch ${nom_batch} =
    ...  _vider la base EPRO si parametre ${reinit_base_epro} valorisé_
    ...  _vider la base LIQUIDATION si parametre ${reinit_base_liq} valorisé_
    ...  _vider la base REVERSEMENT si parametre ${reinit_base_rev} valorisé_
    ...  _changer la date système si parametre ${date_systeme} valorisé_
    ...  _charger la base EPRO avec des dépôts si parametre ${epro_os01} valorisé_ 
    ...  _invalider dans la base EPRO des dépôts si parametre ${epro_os33} valorisé_ 
    ...  _lancer de batch ${nom_batch} sans parametres_
    ...  _récupérer les données produites y compris les données de BDD si parametre ${dump_bdd} valorisé_
    ...  _si le batch échoue le test a échoué_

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
    ${nom_batch}    Get Param    DS_nom_batch
    Set To Dictionary    ${list_param}    nom_batch=${nom_batch}
    ${champs_additionnel}    Get Param    DS_champs_additionnel    ${EMPTY}   #à corriger dans squash !!
    Set To Dictionary    ${list_param}    champs_additionnel=${champs_additionnel}
    ${niveau_log}    Get Param    DS_niveau_log    DEBUG
    Set To Dictionary    ${list_param}    niveau_log=${niveau_log}
    ${mode_bouchon}    Get Param    DS_mode_bouchon    false
    Set To Dictionary    ${list_param}    mode_bouchon=${mode_bouchon}
    ${destinataires_mail_copie}    Get Param    DS_destinataires_mail_copie    ${EMPTY}
    Set To Dictionary    ${list_param}    destinataires_mail_copie=${destinataires_mail_copie}
    ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
    Set To Dictionary    ${list_param}    date_systeme=${date_systeme}
    ${date_rejeu_cu4}    Get Param    DS_date_rejeu_cu4    ${EMPTY}
    Set To Dictionary    ${list_param}    date_rejeu_cu4=${date_rejeu_cu4}
    ${date_recherche_epro}    Get Param    DS_date_recherche_epro    2024-01-01 04:00:00
    Set To Dictionary    ${list_param}    date_recherche_epro=${date_recherche_epro}
    ${reinit_base_epro}    Get Param    DS_reinit_base_epro    0
    Set To Dictionary    ${list_param}    reinit_base_epro=${reinit_base_epro}
    ${reinit_base_liq}    Get Param    DS_reinit_base_liq    0
    Set To Dictionary    ${list_param}    reinit_base_liq=${reinit_base_liq}
    ${reinit_base_rev}    Get Param    DS_reinit_base_rev    0
    Set To Dictionary    ${list_param}    reinit_base_rev=${reinit_base_rev}
    ${should_contain}  Get Param    DS_should_contain    SUCCES DU LANCEMENT DU BATCH.
    Set To Dictionary    ${list_param}    should_contain=${should_contain}
    ${epro_os01}    Get Param    DS_epro_os01    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os01=${epro_os01}
    ${epro_os33}    Get Param    DS_epro_os33    ${EMPTY}
    Set To Dictionary    ${list_param}    epro_os33=${epro_os33}
    ${dump_bdd}    Get Param    DS_dump_bdd    ${EMPTY}
    Set To Dictionary    ${list_param}    dump_bdd=${dump_bdd}    
    ${jdd_ensudad}  Get Param    DS_jdd_ensudad   ${EMPTY}
    Set To Dictionary    ${list_param}    jdd_ensudad=${jdd_ensudad}
    ${env}   Get Param    DS_env   MOA
    ${coef_nomcl}    Get Param    DS_coef_nomcl    ${EMPTY}
    Set To Dictionary    ${list_param}    coef_nomcl=${coef_nomcl}
    ${taux_nomcl}    Get Param    DS_taux_nomcl    ${EMPTY}
    Set To Dictionary    ${list_param}    taux_nomcl=${taux_nomcl}

    ${sql_cu1}  Get Param    DS_sql_cu1     ${EMPTY}
    Set To Dictionary    ${list_param}    sql_cu1=${sql_cu1}

    ${sql_cu2}  Get Param    DS_sql_cu2     ${EMPTY}
    Set To Dictionary    ${list_param}    sql_cu2=${sql_cu2}

    ${sql_cu3}  Get Param    DS_sql_cu3     ${EMPTY}
    Set To Dictionary    ${list_param}    sql_cu3=${sql_cu3}

    ${sql_cu4}  Get Param    DS_sql_cu4     ${EMPTY}
    Set To Dictionary    ${list_param}    sql_cu4=${sql_cu4}

    ${type_extract_bdd}  Get Param    DS_type_extract_bdd      LIQ_TOUT
    Set To Dictionary    ${list_param}    type_extract_bdd=${type_extract_bdd}
    
    ${type_analyse_resultat}  Get Param    DS_type_analyse_resultat  LIQ_BDD_MAIL_BILAN  
    

    ${check_mail}   Get Param    DS_check_mail   0
    Set To Dictionary    ${list_param}    check_mail={check_mail}
    Set To Dictionary    ${list_param}    env=${env}
    ${tc_exec_id}=    Get Param    TC_EXECUTION_ID
    Set To Dictionary    ${list_param}    tc_exec_id=${tc_exec_id}
    ${ids_test}=   Get Test Of Execution     id_execution=${tc_exec_id}
    #sauvgarder le resultas dans un répertoire avec le nom de répértoire tnr
    Set global variable  ${REPF}    ${REPF}/${ids_test}[dir_tnr]  

    LOG  ${ids_test}
    ${numero_epro}   Get Param    DS_num_epro    19

    IF    '${env}' == 'MOA' 
        ${numero_epro}   Set Variable  13
        Set global variable  ${env}  MOA
    END
    IF    '${env}' == 'TNR'
        ${numero_epro}   Set Variable  30
        Set global variable  ${env}  TNR
    END
    
    Set To Dictionary    ${list_param}    numero_epro=${numero_epro}

    ${save_tnr}   Get Param    DS_save_tnr   0
    Set To Dictionary    ${list_param}    save_tnr=${save_tnr}
    Set global variable  ${save_tnr}   ${save_tnr}   
    ${tnr_file}   Get Param    DS_tnr_file    ${EMPTY}
    Set global variable  ${tnr_file}   ${tnr_file}
    Set To Dictionary    ${list_param}    tnr_file=${tnr_file}

    ${typologie}   Get Param    DS_typologie    ${EMPTY}
    Set To Dictionary    ${list_param}    typologie=${typologie}  
    Set global variable    ${typologie}     ${typologie}
    ${typologie_cible}   Get Param    DS_typologie_cible    ${EMPTY}
    Set To Dictionary    ${list_param}    typologie_cible=${typologie_cible}
    Set global variable   ${typologie_cible}    ${typologie_cible}
    Log To Console    ${list_param}
    LOG   ${list_param}
    ${jsonCleaned}    Evaluate    json.dumps(${list_param}, sort_keys=True, indent=4) 
    ${now}    Evaluate    '{dt.year}_{dt.month}_{dt.day}_{dt.hour}{dt.minute}{dt.second}{dt.microsecond}'.format(dt=datetime.datetime.now())    modules=datetime
    #crée un script de jdd d'entrée 
    Create File    ${REPF}/${now}_parametres.json    ${jsonCleaned}

    #Paramètres du script
    ${lower_nom_batch}    Convert To Lower Case    ${nom_batch}
    ${list_lower_nom_batch}    Split String    ${lower_nom_batch}    ,
    ${list_nom_batch}    Split String    ${nom_batch}    ,
    ${list_date_systeme}    Split String    ${date_systeme}    ,
    ${list_date_rejeu_cu4}    Split String    ${date_rejeu_cu4}    ,
    ${list_date_recherche_epro}    Split String    ${date_recherche_epro}    ,
    ${list_reinit_base_epro}    Split String    ${reinit_base_epro}    ,
    ${list_reinit_base_liq}    Split String    ${reinit_base_liq}    ,
    ${list_reinit_base_rev}    Split String    ${reinit_base_rev}    ,
    ${list_epro_os01}    Split String    ${epro_os01}    ,
    ${list_epro_os33}    Split String    ${epro_os33}    ,
    ${list_dump_bdd}    Split String    ${dump_bdd}    , 
    ${iteration_batch}    Set Variable    1  
    ${list_coef_nomcl}   Split String    ${coef_nomcl}    ,
    ${list_taux_nomcl}   Split String    ${taux_nomcl}    ,

    #Récupérer timestamp début script
    ${start_script_time}    Get Current Date    UTC    exclude_millis=yes    

    #Test présence variables resources
    Log    ${${env}}
    #Log    ${EPRO${numero_epro}}
    Log    ${serveur_ftp}    
    Log    ${reference}
    Log    ${jdd}
    # verifier les fichier squash attaché 
    
    #Boucle sur chacun des traitements à exécuter
    #--------------------------------------------
    #
    FOR    ${lowerNomBatch}    ${nomBatch}    ${dateSysteme}    ${dateRechercheEpro}
    ...    ${reinitBaseEpro}    ${reinitBaseLiq}    ${reinitBaseRev}    ${eproOs01}    ${eproOs33}    ${dumpBdd}    ${date_rejeu_cu4}   ${c_nomcl}    ${t_nomcl}
    ...    IN ZIP
    ...    ${list_lower_nom_batch}    ${list_nom_batch}    ${list_date_systeme}    ${list_date_recherche_epro}
    ...    ${list_reinit_base_epro}    ${list_reinit_base_liq}    ${list_reinit_base_rev}    ${list_epro_os01}	${list_epro_os33}    ${list_dump_bdd}    ${list_date_rejeu_cu4}   ${list_coef_nomcl}   ${list_taux_nomcl}
    ...    mode=LONGEST    fill=${EMPTY}       

        
        Log    ${lowerNomBatch}-${nomBatch}-${dateSysteme}-${dateRechercheEpro}-${reinitBaseEpro}-${reinitBaseLiq}-${reinitBaseRev}-${eproOs01}-${eproOs33}-${dumpBdd}-${iteration_batch}-${list_date_rejeu_cu4}

        #Création répertoire pour le traitement
        ${dir_save}    Set Variable    ${REPF}/${iteration_batch}_${nomBatch}
        Create Directory    ${dir_save}

        #Step 1 - Chargement JDD
        #------

        ${bdd}  Set Variable  bdd_epro${numero_epro}
      
        #Vider la base EPRO
        IF    ${reinitBaseEpro} == 1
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
        #Archivage de cu3 et cu3bis 
        IF    '${nomBatch}' == 'CU3' or '${nomBatch}' == 'CU3BIS'      
            ${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${${serv_execution}}[envoi_ensu] -a ${${serv_execution}}[archive_envoi_ensu]"    return_stderr=True
        END
        #Charger JDD ENSUDAD
        IF    '${nomBatch}' == 'CU3BIS'
            #Nétoyage des fichier ensudad précédents
            Connection SSH    serveur_execution    ${env}
            ${stdoutlist}    ${stderrlist}=    Execute Command  ls -ltrh /tmp/ensudad/reception/    return_stderr=True
            Log  ${stdoutlist}
            #${stdoutnetoyage}    ${stderrnetoyage}=    Execute Command    sudo -u cloudadm sudo rm -rf /app/mlr-batch-liquidation/reception/* && sudo rm -rf /app/mlr-batch-liquidation/ensudad/* && rm -rf /tmp/ensudad/reception/*   return_stderr=True
            ${stdoutnetoyage}    ${stderrnetoyage}=    Execute Command    sudo -u cloudadm sudo rm -rf /app/mlr-batch-liquidation/reception/* && rm -rf /tmp/ensudad/reception/*   return_stderr=True
            OperatingSystem.Run   rm -rf /tmp/ensudad/reception/*
            ${stdoutlist}    ${stderrlist}=    Execute Command  ls -ltrh /tmp/ensudad/reception/    return_stderr=True
            Log  ${stdoutlist}
            #transfert JDD sur l'environnement de test
            Connection SSH    serveur_ftp    ${env}
            IF    '.xml' in '${jdd_ensudad}'
                SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_ensudad]/${jdd_ensudad}    ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}
                #lister les fichiers 
                @{xml_files_jdd}    OperatingSystem.List Files In Directory    ${serveur_test}[jdd_xml_ensudad]
                Log    ${xml_files_jdd}    
                #envoyer le fichier xml
                ${serv_execution}    Set Variable    serveur_execution 
                Connection SSH    ${serv_execution}    ${env}
                get_api.Changer Nom Flux      fichier_xml=${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}
                Copy File   ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}    ${dir_save}/${${type_analyse_resultat}}[log_ensu_JDD][typeComparaison]/log_ensu_JDD/fichier_ensudad.xml   
                SSHLibrary.Put File  ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}    /tmp/ensudad/reception/
                ${stdout}    ${stderr}=    Execute Command    sudo cp /tmp/ensudad/reception/${jdd_ensudad} /app/mlr-batch-liquidation/reception/ && sudo chown mlr:mlr /app/mlr-batch-liquidation/reception/*   return_stderr=True
            ELSE
                SSHLibrary.Get Directory    ${serveur_ftp}[jdd_xml_ensudad]/${jdd_ensudad}    ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}
                @{xml_files_jdd}    OperatingSystem.List Files In Directory    ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}
                Log    ${xml_files_jdd}
                #envoyer les fichiers xml
                ${serv_execution}    Set Variable    serveur_execution 
                Connection SSH    ${serv_execution}    ${env}
                FOR    ${file_ensudad}    IN    @{xml_files_jdd}
                    #changer lr nom de flux Ensudad
                    get_api.Changer Nom Flux      fichier_xml=${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}/${file_ensudad}
                    Copy File   ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}/${file_ensudad}    ${dir_save}/${${type_analyse_resultat}}[log_ensu_JDD][typeComparaison]/log_ensu_JDD/fichier_ensudad.xml
                    #Copy File   fichier_xml=${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}/${file_ensudad}    ${dir_save}/${${type_analyse_resultat}}[log_ensu_JDD][typeComparaison]/ensudad/${file_ensudad} 
                    SSHLibrary.Put File    ${serveur_test}[jdd_xml_ensudad]/${jdd_ensudad}/${file_ensudad}    /tmp/ensudad/reception/
                    ${stdout}    ${stderr}=    Execute Command    sudo cp /tmp/ensudad/reception/${file_ensudad} /app/mlr-batch-liquidation/reception/ && sudo chown mlr:mlr /app/mlr-batch-liquidation/reception/*   return_stderr=True
                END
                ${stdoutlist}    ${stderrlist}=    Execute Command  ls -ltrh /tmp/ensudad/reception/    return_stderr=True
                Log  ${stdoutlist}
                #${stdout}    ${stderr}=    Execute Command    sudo cp /tmp/ensudad/reception/* /app/mlr-batch-liquidation/reception/ && sudo chown mlr:mlr /app/mlr-batch-liquidation/reception/*   return_stderr=True
            END
        END
        
        #Charger JDD EPRO
        IF    '${eproOs01}' != '${EMPTY}'
            #transfert JDD sur l'environnement de test
            Connection SSH    serveur_ftp    ${env}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${eproOs01}    ${serveur_test}[jdd_xml_epro]/${eproOs01}
            #appel soap
            @{xml_files_jdd}    OperatingSystem.List Files In Directory    ${serveur_test}[jdd_xml_epro]
            Log    ${xml_files_jdd}       
            Appel SOAP    EPRO${numero_epro}    OS01    ${serveur_test}[jdd_xml_epro]    ${eproOs01}    ${dir_save}/${${type_analyse_resultat}}[log_OS_JDD][typeComparaison]/log_OS_JDD/
            #temp 60s
            #sleep  60s
        END
        
        IF    '${eproOs33}' != '${EMPTY}'
            #transfert JDD sur l'environnement de test
            Connection SSH    serveur_ftp    ${env}
            SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${eproOs33}    ${serveur_test}[jdd_xml_epro]/${eproOs33}
            #appel soap temp 60s
            #sleep  60s
            Appel SOAP    EPRO${numero_epro}    OS33    ${serveur_test}[jdd_xml_epro]    ${eproOs33}    ${dir_save}/${${type_analyse_resultat}}[log_OS_JDD][typeComparaison]/log_OS_JDD/
        END
      
        
        #Step 2 - Paramétrage environnement batch
        #----------------------------------------

        ${traitement_liquidation}    Set Variable    ['CU1','CU2','CU3','CU3BIS','sql_cu1','sql_cu2','sql_cu3']
        IF    '${nomBatch}' in ${traitement_liquidation}
            ${traitement}    Set Variable    liquidation
            ${serv_execution}    Set Variable    serveur_execution
            ${bdd_traitement}    Set Variable    bdd_liquidation
        ELSE
            ${traitement}    Set Variable    reversement
            ${serv_execution}    Set Variable    serveur_execution_reversement
            ${bdd_traitement}    Set Variable    bdd_reversement
        END        

        #Connexion SSH
        Connection SSH    ${serv_execution}    ${env}
        
        #Vider base liquidation
        IF    ${reinitBaseLiq} == 1
            Log    Ré-initialisation de la base 
            #Vidage base
            #Connection SSH    ${serveur_execution}    ${env}
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/initdata/initdata   return_stderr=True
            Log   ${stdout}
            #Renseigner une première entrée dans la table traitement_batch
            Connection To Bdd    ${bdd_traitement}    ${env}
            DatabaseLibrary.Execute Sql String    INSERT INTO mlrliq.traitement_batch VALUES (DEFAULT,'${dateRechercheEpro}','${dateRechercheEpro}','${date_recherche_epro}');
            Disconnect From Database 
        END

        #Vider base reversement
        IF    '${reinitBaseRev}' == '1'
            Log    Ré-initialisation de la base 
            #Vidage base
            #Connection SSH    ${serveur_execution}    ${env}
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-reversement/scripts/initdata/initdata   return_stderr=True
            Log   ${stdout}
        END
        IF   '${nomBatch}' == 'CU5'
            ${path_bilan}   Set Variable   ${${serv_execution}}[bilan_cu5] 
        ELSE
            ${path_bilan}   Set Variable   ${${serv_execution}}[bilan]
        END

        #Archivage des fichiers logs OS et bilan
        #Connection SSH    ${serveur_execution}    ${env}
        Log    Archivage 
        ${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${${serv_execution}}[bilan] -a ${${serv_execution}}[archive_bilan] -e .txt"    return_stderr=True
        #${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${serveur_execution}[bilan] -a ${serveur_execution}[archive_bilan] -e .log"    return_stderr=True
        IF    '${traitement}' == 'liquidation'        
            ${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${${serv_execution}}[log_OS]/${lower_nom_batch} -a ${${serv_execution}}[archive_log_OS]/${lower_nom_batch}"    return_stderr=True
        END
        IF    '${traitement}' == 'reversement'        
            ${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${${serv_execution}}[log_OS] -a ${${serv_execution}}[archive_log_OS] -e .csv"    return_stderr=True
        END
        #${stdout}    ${stderr}=    Execute Command   sudo su - mlr -c "/bin/bash /app/mlr-batch-${traitement}/scripts/backup/archive_args.sh -l ${serveur_execution}[log_OS]/${lower_nom_batch} -a ${serveur_execution}[archive_log_OS]/${lower_nom_batch} -e .xml"    return_stderr=True
        
        
        #Changer date système
        #Connection SSH    ${serveur_execution}    ${env}
        
        IF    '${dateSysteme}' != '${EMPTY}'
            Log    Changer date système
            ${stdout}    ${stderr}=    Execute Command    sudo date -s ${dateSysteme}   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
        END
        
        #Lancer batch
        #Connection SSH    ${serveur_execution}    ${env}
        Log    Lancer le batch 
        IF    '${nomBatch}' == 'CU1'
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/traitementbatchliquidation_lancer.sh ${champs_additionnel} --niveau.log\=${niveau_log} --mode.bouchon\=${mode_bouchon} --destinataires.mail.copie\=${destinataires_mail_copie}   return_stderr=True
        END
        IF    '${nomBatch}' == 'CU2'
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/traitementbatchliquidationcu2_lancer.sh --niveau.log\=${niveau_log} --destinataires.mail.copie\=${destinataires_mail_copie}   return_stderr=True
        END
        IF    '${nomBatch}' == 'CU3'
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/./traitementbatchliquidationcu3_lancer.sh --niveau.log\=${niveau_log}   return_stderr=True
        END
        IF    '${nomBatch}' == 'CU3BIS'
            ${stdout0}    ${stderr0}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/traitementbatchliquidationcu3bis_lancer.sh --niveau.log\=${niveau_log}   return_stderr=True
            ${stdout2}    ${stderr2}=    Execute Command    sudo -u cloudadm cp -rf /app/mlr-batch-liquidation/ensudad /tmp/ && sudo chmod -R 777 /tmp/ensudad   return_stderr=True
            ${stdout}  Set Variable  ${stdout0}
        END
        IF    '${nomBatch}' == 'CU4'
            #vérifier les insertion jdd nomcl 
            IF   '${c_nomcl}' != '${EMPTY}' or '${t_nomcl}' != '${EMPTY}'
                #télécharger le fichier jdd
                Connection SSH    serveur_ftp    ${env}
                SSHLibrary.Get file   /home/mlr/testdir/jdd_cu4/jdd_cu4_sql_nomcl.ods  jdd_cu4.ods
                #convertir le fichier ods vers json 
                @{data_json}=    Excel To Json Sql   file_path=jdd_cu4.ods
                LOG   ${data_json}
                Connection To Bdd    bdd_reversement    ${env}
                FOR   ${command}  IN   @{data_json}
                    LOG  ${command}
                    ${id_jdd}   Set Variable  ${command['id_jdd']} 
                    ${table}   Set Variable  ${command['table']} 
                    ${sql}   Set Variable  ${command['sql']}
                    IF  '${id_jdd}' == '${c_nomcl}'
                        LOG   exécuter coef ${c_nomcl} requette sur la table ${table}
                        ${output} =    DatabaseLibrary.Execute SQL String    ${sql} 
                        Log    ${output}
                        Should Be Equal As Strings    ${output}    None
                    END
                    IF  '${id_jdd}' == '${t_nomcl}'
                        LOG   exécuter taux ${t_nomcl} requette sur la table ${table}
                        ${output} =    DatabaseLibrary.Execute SQL String    ${sql} 
                        Log    ${output}
                        Should Be Equal As Strings    ${output}    None
                    END
                END
                DatabaseLibrary.Disconnect From Database
            END
            Connection SSH    ${serv_execution}    ${env}
            IF    '${date_rejeu_cu4}' != '${EMPTY}'
                ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-reversement/scripts/batch/traitementbatchreversementcu4_lancer.sh --niveau.log\=${niveau_log} --datesystem=${date_rejeu_cu4}  return_stderr=True
            ELSE     
                ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-reversement/scripts/batch/traitementbatchreversementcu4_lancer.sh --niveau.log\=${niveau_log}  return_stderr=True
            END
        END
        IF    '${nomBatch}' == 'CU5'
            ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-reversement/scripts/batch/traitementbatchreversementcu5_lancer.sh --niveau.log\=${niveau_log}  return_stderr=True    
        END

        IF    '${nomBatch}' == 'sql_cu2'
                LOG  'envoyer une requette SQL avec le fichier ${sql_cu2}'
                #téléchager le fichier sql de cu2
                Connection SSH    serveur_ftp    ${env}
                SSHLibrary.Get File   /home/mlr/testdir/sql/${sql_cu2}   sql_cu2.sql
                Connection To Bdd  bdd_liquidation   ${env}
                ${output}=    Execute Sql Script   ./sql_cu2.sql
                Log to console  ${output}
                Disconnect From Database

        END
        
        Log   ${stdout}
        IF    '${nomBatch}' != 'sql_cu2'
            Should Contain    ${stdout}    ${should_contain}    PASS
        END
        Log   ${stdout}

        #Should Contain    ${stdout}    ${should_contain}    PASS

        #sauvgarder le log de traitement    
        Create File    ${dir_save}/horsComparaison/log_traitements/${nomBatch}_traitement_log.txt    ${stdout}
        
        IF  '${save_tnr}' == '1'
            #surcharger le fichier de comparision vers le serveur sftp
            Connection SSH    serveur_ftp    ${env}
            
        END

        IF    '${nomBatch}' == 'CU1' or '${nomBatch}' == 'CU2'
            Create Directory  ${EXECDIR}/${dir_save}/horsComparaison/mail
            ${smtp_out}=   Get Smtp Content From Log       file_name=${dir_save}/horsComparaison/log_traitements/${nomBatch}_traitement_log.txt   outdir=${EXECDIR}/${dir_save}/horsComparaison/mail
            log   ${smtp_out}
            ${jsonCleaned}    Evaluate    json.dumps(${smtp_out}, sort_keys=True, indent=4,ensure_ascii=False)
            
            Create File    ${dir_save}/${${type_analyse_resultat}}[mail][typeComparaison]/mail/${nomBatch}_mail_log.json    ${jsonCleaned}
            IF  '${save_tnr}' == '1'
                Connection SSH    serveur_ftp    ${env}
            END 
        END
        #Step 3 : récupération fichiers et remise en état Paramétrage

        #organiser les répertoire selon le fichier de configuration de la tnr  
        #création des répertoire informatif,reference,horsComparaison 
        Create Directory   ${dir_save}/informatif
        Create Directory   ${dir_save}/reference
        Create Directory   ${dir_save}/horsComparaison
        

        #Récupération des fichiers d'appel et retour OS
        Connection SSH    ${serv_execution}    ${env}
        IF    '${traitement}' == 'liquidation'
            ${stdout}    ${stderr}=    Execute Command    sudo chmod -R 755 /app/mlr-batch-liquidation/   return_stderr=True
            LOG   ${${serv_execution}}[log_OS]/${lowerNomBatch}
            @{list_files_OS}=    SSHLibrary.List Files In Directory    ${${serv_execution}}[log_OS]/${lowerNomBatch}
            FOR    ${file_OS}    IN    @{list_files_OS}
                SSHLibrary.Get File    ${${serv_execution}}[log_OS]/${lowerNomBatch}/${file_OS}    ${dir_save}/${${type_analyse_resultat}}[log_OS_interne][typeComparaison]/log_OS_interne/
            END
        END
        #serveur_execution_reversement
        #Récupération des fichiers d'appel et retour log reversement
        IF    '${nomBatch}' == 'CU4'
            ${stdout}    ${stderr}=    Execute Command    sudo chmod -R 755 /app/mlr-batch-reversement   return_stderr=True
            @{list_files_OS}=    SSHLibrary.List Files In Directory    ${serveur_execution_reversement}[log_OS]/
            FOR    ${file_OS}    IN    @{list_files_OS}
                SSHLibrary.Get File    ${serveur_execution_reversement}[log_OS]/${file_OS}    ${dir_save}/${${type_analyse_resultat}}[log_OS_interne][typeComparaison]/log_OS_interne/
            END
        END

        #Récupération des fichiers produit pour l'ENSU
        IF    '${nomBatch}' == 'CU3'
            @{list_files_OS}=    SSHLibrary.List Files In Directory    ${${serv_execution}}[envoi_ensu]
            ${stdout}    ${stderr}=    Execute Command    sudo chmod -R 755 ${${serv_execution}}[envoi_ensu]/   return_stderr=True
            FOR    ${file_OS}    IN    @{list_files_OS}
                SSHLibrary.Get File    ${${serv_execution}}[envoi_ensu]/${file_OS}    ${dir_save}/${${type_analyse_resultat}}[flux_ensu][typeComparaison]/flux_ensu/
            END
            # Comparer les pdf ensudad
            IF  '${save_tnr}' == '1'
                Connection SSH    serveur_ftp    ${env} 
                ${stdout}=     Exlude Date From Files   files_dir=${dir_save}
            ELSE
                Connection SSH    serveur_ftp    ${env}
            END
        END
        

        #Récupération des fichiers bilan
        Connection SSH    ${serv_execution}    ${env}
        @{list_files_bilan}=    SSHLibrary.List Files In Directory    ${${serv_execution}}[bilan]
        ${stdout}    ${stderr}=    Execute Command    sudo chmod -R 755 ${${serv_execution}}[bilan]   return_stderr=True
        FOR    ${file_bilan}    IN    @{list_files_bilan}
            SSHLibrary.Get File    ${${serv_execution}}[bilan]/${file_bilan}    ${dir_save}/${${type_analyse_resultat}}[bilan][typeComparaison]/bilan/
            Log To Console   ${stdout}
            LOG   ${stdout}
        END
        
        #Récupérer les données de la BDD sous forme d'un script sql
        IF    '${dumpBdd}' != '${EMPTY}'
            Download Bdd Data    ${dumpBdd}    ${env}    ${dir_save}/horsComparaison/dump_bdd/
        END
        
        #Remettre date système courante
        Connection SSH    ${serv_execution}    ${env}
        IF    '${dateSysteme}' != '${EMPTY}'
            Log    Changer date système à la date du jour
            ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
            Log To Console   ${stdout}
            Log   ${stdout}
            ${stdout}=    Execute Command    date
            Log To Console   ${stdout}
            Log   ${stdout}
        END   
        #exclure les date dépuis le fichiers de retours 
        ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/informatif
        ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/horsComparaison
        ${stdout}=     Exlude Date From Files   files_dir=${dir_save}/reference
        Log To Console   ${stdout}
        Log   ${stdout}
        ${iteration_batch}    Evaluate    ${iteration_batch} + 1

    END

    #Récupérer les données de la BDD au format JSON pour la comparaison
    Download Bdd Data Json    bdd_liquidation    ${env}    ${dir_save}/${${type_analyse_resultat}}[dump_bdd][typeComparaison]/dump_bdd/   ${type_extract_bdd}
    IF    'CU4' in ${list_nom_batch}
        Download Bdd Data Json    bdd_reversement    ${env}    ${dir_save}/${${type_analyse_resultat}}[dump_bdd][typeComparaison]/dump_bdd/    
    END
    Connection SSH    serveur_ftp    ${env}    
    IF  '${save_tnr}' == '1'
         #cleanup de répertoire
         ${iteration_batch}    Evaluate    ${iteration_batch} - 1
         ${rc}=    SSHLibrary.Execute Command    rm -rf /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/
         SSHLibrary.Put Directory   ${dir_save}    /home/mlr/testdir/TNR/${ids_test}[dir_tnr]/${nomBatch}_${iteration_batch}     recursive=True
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
                                IF   '${rep}' == 'reference'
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
                ${log_msg}  Set Variable     ${log_msg}\n${time_now} \[INFO\]<< Échec du CDT : \[${anomalieComparaison}\] anomalies détectées >>
            END
            IF  '${estResultatOk}' == 'True'
                ${result}  Set Variable   OK
            END 
            IF  '${estResultatOk}' == 'True' and ${anomalieComparaison} == 0
                ${log_msg}  Set Variable    ${log_msg}\n${time_now} [INFO\]« Réussite du CDT : aucune anomalie détectée »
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
            #LOG  ${out}
        END    
    END