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
${url_cible_parametre}    http:\/\/mlr-01-vm-api-nomenclature-01-rec-int:8080${nomenclature}[url_cible_parametre]
${env}    MOA

*** Test Cases ***

Test Connection nomenclature
    
    Connection SSH    serveur_deploiement    MOA
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2233|wc -l   return_stderr=True
    LOG  ${stdout}
    IF  '${stdout}' != '1'
        LOG  port 2233 working 
    ELSE
        SSHLibrary.Execute Command   ssh -N -L 2233:mlr-01-vm-api-nomenclature-01-rec:22 cloudadm@mlr-01-vm-api-nomenclature-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END 
    ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 2244|wc -l   return_stderr=True
    IF  '${stdout}' != '1'
        LOG  port 2244 working
    ELSE 
        SSHLibrary.Execute Command   ssh -N -L 2244:mlr-01-vm-bdd-nomenclature-01-rec:22 cloudadm@mlr-01-vm-bdd-nomenclature-01-rec > /dev/null 2>&1 & disown
        sleep  2
    END 
    
    Connection SSH    serveur_execution_nomenclature    ${env}
    Connection SSH   serveur_execution_nomenclature_bdd    ${env}
    