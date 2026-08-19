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
${machine_execution}  mlr-01-vm-mapb-liquidation-01-rec
${machine_execution_host}  mlr-01-vm-mapb-liquidation-01-rec
${sftp_server}    mlidgsa003.a3025
${sftp_user}    mlr
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}  9224
${serveur_deploiement_oda_user}  admmli


*** Test Cases ***
Test L'execution De Batch avec SSH via Bastion
   ${referance}=    Get Param    TC_REFERENCE
   ${jdd}=    Get Param    DSNAME
   ${nom_batch}    Get Param    DS_nom_batch
   ${should_contain}  Get Param    DS_should_contain
   ${nom_fichier_ensudad}  Get Param    DS_nom_fichier_ensudad
   [documentation]
   ...  = Tester le lancement de batch ${nom_batch} =
   ...  _si le batch échoué le test a échoué_
   [tags]  ${env} ${referance} ${jdd}
   
   Open Connection    ${serveur_deploiement_oda}   alias=bastion  port=${serveur_deploiement_oda_port}
   Login With Public Key     ${serveur_deploiement_oda_user}    keyfile=${cle_ssh}
   Open Connection   ${sftp_server}    alias=${sftp_server}
   Login With Public Key  username=${sftp_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion
   #SSHLibrary.Get file    /home/mlr/testdir/ensudad/${nom_fichier_ensudad} 
   SSHLibrary.Get File  /home/mlr/testdir/ensudad/${nom_fichier_ensudad}    ${TEST_PROJECT}/   mode=0770 
   Close Connection
   

   #Connection SSH
   Open Connection    ${bastion}   alias=bastion
   Login With Public Key     ${cloud_user}    ${cle_ssh}

   Open Connection    ${machine_execution}    alias=${machine_execution_host}
   Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}  jumphost_index_or_alias=bastion
   
   #envoyer le fichier xml 
   SSHLibrary.Put File  ${TEST_PROJECT}/${nom_fichier_ensudad}    /tmp/ensudad/reception/ 
   
   ${stdout}    ${stderr}=    Execute Command    sudo cp /tmp/ensudad/reception/${nom_fichier_ensudad} /app/mlr-batch-liquidation/reception/ && sudo chown mlr:mlr /app/mlr-batch-liquidation/reception/*   return_stderr=True  
   Log To Console   ${stdout}
   Log   ${stdout}
   #Lancer le batch
   Log To Console    \ntester le lancement de batch 
   ${stdout}    ${stderr}=    Execute Command    sudo -u mlr /app/mlr-batch-liquidation/scripts/batch/${nom_batch}   return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}
   Should Contain    ${stdout}    ${should_contain}    PASS
   ${stdout}    ${stderr}=    Execute Command    sudo -u cloudadm cp -rf /app/mlr-batch-liquidation/ensudad /tmp/ && sudo chmod -R 777 /tmp/ensudad   return_stderr=True

   
   #Récupération des fichiers d'appel et retour OS
   SSHLibrary.Get Directory       /tmp/ensudad   ${REPF}
   
