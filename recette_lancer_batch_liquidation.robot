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



*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.11.179
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  dev
${machine_execution}  172.18.0.170
${machine_execution_host}  mlr-01-vm-mapb-liquidation-01-rec


*** Test Cases ***
Test L'execution De Batch avec SSH via Bastion
   ${referance}=    Get Param    TC_REFERENCE
   ${jdd}=    Get Param    DSNAME
   ${nom_batch}    Get Param    DS_nom_batch
   ${champs_additionelle}    Get Param    DS_champs_additionelle
   ${niveau_log}    Get Param    DS_niveau_log
   ${mode_bouchon}    Get Param    DS_mode_bouchon
   ${destinataires_mail_copie}    Get Param    DS_destinataires_mail_copie
   ${date_systeme}    Get Param    DS_date_systeme
   ${reinit_base}    Get Param    DS_reinit_base
   ${should_contain}  Get Param    DS_should_contain
   
   [documentation]
   ...  = Tester le lancement de batch ${nom_batch} =
   ...  _vider la base si parametre ${reinit_base} valorisé_
   ...  _changer la date système si parametre ${date_systeme} valorisé_
   ...  _tester le lancement de batch ${nom_batch} sans parametres_
   ...  _si le batch échoué le test a échoué_
   [tags]  ${env} ${referance} ${jdd}
   
   #Connection SSH
   Open Connection    ${bastion}   alias=bastion
   Login With Public Key     ${cloud_user}    ${cle_ssh}
    
   Open Connection    ${machine_execution}    alias=${machine_execution_host}
   Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}  jumphost_index_or_alias=bastion
   
   #Vider base
   IF    ${reinit_base} == 1
       Log To Console    Ré-initialisation de la base 
       ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/initdata/initdata   return_stderr=True
       Log To Console   ${stdout}
       Log   ${stdout}
   END

   #Changer date système
   IF    '${date_systeme}' != '${EMPTY}'
       Log To Console    Changer date système
       ${stdout}    ${stderr}=    Execute Command    sudo date -s ${date_systeme}   return_stderr=True
       Log To Console   ${stdout}
   Log   ${stdout}
   END

   #Lancer batch
   Log To Console    \ntester le lancement de batch 
   ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/${nom_batch} ${champs_additionelle} --niveau.log\=${niveau_log} --mode.bouchon\=${mode_bouchon} --destinataires.mail.copie\=${destinataires_mail_copie}   return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}
   Should Contain    ${stdout}    ${should_contain}    PASS

   #Récupération des fichiers d'appel et retour OS
   OperatingSystem.Copy Directory    /app/mlr-batch-liquidation/logs/OS    ${REPF}        #mettre le repertoire source dans .config
   
   #Remettre date système courante
   IF    '${date_systeme}' != '${EMPTY}'
       Log To Console    Changer date système
       ${stdout}    ${stderr}=    Execute Command    sudo hwclock --hctosys   return_stderr=True
       Log To Console   ${stdout}
   Log   ${stdout}
   END
