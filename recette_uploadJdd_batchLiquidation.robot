*** Settings ***
Documentation     Example Tests for MOLIERE Project.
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
Resource          resource_gen_moliere.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json



*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${env}    MOA


*** Test Cases ***
Test L'execution De Batch avec SSH via Bastion
   ${referance}=    Get Param    TC_REFERENCE
   ${jdd}=    Get Param    DSNAME
   ${nom_batch}    Get Param    DS_nom_batch
   ${champs_additionelle}    Get Param    DS_champs_additionelle    ${EMPTY}
   ${niveau_log}    Get Param    DS_niveau_log    DEBUG
   ${mode_bouchon}    Get Param    DS_mode_bouchon    False
   ${destinataires_mail_copie}    Get Param    DS_destinataires_mail_copie    ${EMPTY}
   ${date_systeme}    Get Param    DS_date_systeme    ${EMPTY}
   ${reinit_base_epro}    Get Param    DS_reinit_base_epro
   ${reinit_base}    Get Param    DS_reinit_base
   ${should_contain}  Get Param    DS_should_contain
   ${epro_os01}    Get Param    DS_epro_os01    ${EMPTY}
   ${epro_os33}    Get Param    DS_epro_os33    ${EMPTY}

   
   [documentation]
   ...  = Tester le lancement de batch ${nom_batch} =
   ...  _vider la base EPRO si parametre ${reinit_base_epro} valorisé_
   ...  _vider la base LIQUIDATION si parametre ${reinit_base} valorisé_
   ...  _changer la date système si parametre ${date_systeme} valorisé_
   ...  _charger la base EPRO avec des dépôts si parametre ${epro_os01} valorisé_ 
   ...  _invalider dans la base EPRO des dépôts si parametre ${epro_os02} valorisé_ 
   ...  _tester le lancement de batch ${nom_batch} sans parametres_
   ...  _si le batch échoue le test a échoué_
   [tags]  ${env} ${referance} ${jdd}
   
   #Récupérer timestamp début script
   ${start_script_time}    Get Current Date

   #Test présence variables resources
   Log    ${MOA}
   Log    ${EPRO}
   Log    ${serveur_ftp}

   #Step 1 - Chargement JDD
   
   #Vider la base EPRO
   IF    ${reinit_base_epro} == 1
       VAR    ${bdd}    bdd_epro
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

   #Charger JDD EPRO
   IF    '${epro_os01}' != '${EMPTY}'
       #transfert JDD sur l'environnement de test
       Connection SSH    serveur_ftp    ${env}
       SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os01}    ${serveur_test}[jdd_xml_epro]/${epro_os01}
       #appel soap
       @{xml_files_jdd}    OperatingSystem.List Files In Directory    ${serveur_test}[jdd_xml_epro]
       Log    ${xml_files_jdd}       
       #Connection SSH    serveur_execution_epro    ${env}           #Passer la connexion SSH en paramètre de l'appel SOAP ou en config du endpoint SOAP
       #SSHLibrary.Close All Connections
       Appel SOAP    EPRO    OS01    ${serveur_test}[jdd_xml_epro]    ${epro_os01}    ${REPF}
   END

   IF    '${epro_os33}' != '${EMPTY}'
       #transfert JDD sur l'environnement de test
       Connection SSH    serveur_ftp    ${env}
       SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/${epro_os33}    ${serveur_test}[jdd_xml_epro]/${epro_os33}
       #appel soap
       Connection SSH    serveur_execution_epro    ${env}           #Passer la connexion SSH en paramètre de l'appel SOAP ou en config du endpoint SOAP
       Appel SOAP    EPRO    OS33    ${serveur_test}[jdd_xml_epro]    ${epro_os33}    ${REPF}
   END


   #Step 2 - Paramétrage environnement batch

   #Connexion SSH
   Connection SSH    serveur_execution    ${env}

   #Vider base liquidation
   IF    ${reinit_base} == 1
       Log To Console    Ré-initialisation de la base 
       #Vidage base
       #Connection SSH    serveur_execution    ${env}
       ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/initdata/initdata   return_stderr=True
       Log To Console   ${stdout}
       Log   ${stdout}
       #Renseigner une première entrée dans la table traitement_batch
       Connection To Bdd    bdd_liquidation    ${env}
       DatabaseLibrary.Execute Sql String    INSERT INTO mlrliq.traitement_batch VALUES (DEFAULT,'2024-01-01 02:00:00','2024-01-01 16:41:12');
       Disconnect From Database 
   END

   #Archivage des fichiers logs OS
   #Connection SSH    serveur_execution    ${env}
   Log To Console    Archivage 
   ${stdout}    ${stderr}=    Execute Command   sudo su - mlr /app/mlr-batch-liquidation/scripts/backup/archive.sh    return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}

   #Changer date système
   #Connection SSH    serveur_execution    ${env}
   IF    '${date_systeme}' != '${EMPTY}'
       Log To Console    Changer date système
       ${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
       Log To Console   ${stdout}
       Log   ${stdout}
   END

   #Lancer batch
   #Connection SSH    serveur_execution    ${env}
   Log To Console    Lancer le batch 
   ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/${nom_batch} ${champs_additionelle} --niveau.log\=${niveau_log} --mode.bouchon\=${mode_bouchon} --destinataires.mail.copie\=${destinataires_mail_copie}   return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}
   Should Contain    ${stdout}    ${should_contain}    PASS


   #Step 3 : récupération fichiers et remise en état Paramétrage

   Create Directory    ${REPF}/report
   #Récupération des fichiers d'appel et retour OS
   @{list_files_OS}=    SSHLibrary.List Files In Directory    ${serveur_execution}[log_OS]
   FOR    ${file_OS}    IN    @{list_files_OS}
       SSHLibrary.Get File    ${serveur_execution}[log_OS]/${file_OS}    ${REPF}/report/
   END

   #Récupération des fichiers bilan
   @{list_files_bilan}=    SSHLibrary.List Files In Directory    ${serveur_execution}[bilan]
   FOR    ${file_bilan}    IN    @{list_files_bilan}
       SSHLibrary.Get File    ${serveur_execution}[bilan]/${file_bilan}    ${REPF}/report/
   END

   #Récupérer les données de la BDD
   Download Bdd Data    bdd_liquidation    ${env}

   #Remettre date système courante
   IF    '${date_systeme}' != '${EMPTY}'
       Log To Console    Changer date système à la date du jour
       ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
       Log To Console   ${stdout}
       Log   ${stdout}
       ${stdout}=    Execute Command    date
       Log To Console   ${stdout}
       Log   ${stdout}
   END
