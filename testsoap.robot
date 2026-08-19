*** Settings ***
Documentation     Keywords génériques pour le projet MOLIERE
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           Collections
Library           String
Library           SSHLibrary
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           Process
Library           squash_tf.TFParamService


*** Variables ***
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.11.179
${sftp_server}    mlidgsa001.a3025
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}  9224
${serveur_deploiement_oda_user}  admmli
${cloud_user}  cloudadm
${cle_ssh}  /app/squash-agent/.ssh/id_rsa
${env}  recette


*** Variables ***
${MESSAGLOG}        Nous avons effectué le test avec succès
${cloud_user}  cloudadm
${cle_ssh}  /app/squash-agent/.ssh/id_rsa
${env}  dev
${machine_execution}  172.18.0.116
${machine_execution_host}  mlr-01-vm-mapb-liquidation-01-rec



*** Test Cases ***

Appel SOAP
    [Documentation]    Keyword qui permet d'effectuer un appel SOAP en récupérant la réponse dans un répertoire donné
    ...    voir s'il faut faire évoluer le script pour prendre en compte l'environnement dans le fichier de config
    
    ${result} =     Run Process     pwd   
    Log    ${result.stdout} 
    Open Connection    ${bastion}   alias=bastion  
    Login With Public Key     ${cloud_user}   keyfile=${cle_ssh}
   
    Open Connection    ${machine_execution}    alias=${machine_execution_host}
    Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}    jumphost_index_or_alias=bastion

    Create Local SSH Tunnel 	8686 	172.20.0.6 	8680 	bind_address=127.0.0.1
   

    ${stdout}    ${stderr}=    Execute Command    curl --noproxy '*' http://10.156.83.20:8686/epromas/services/EPROMAS/CONTRAT_EPROMAS_INTEGRATIONZAV3/IntegrationDepotZASynchroneInterface   return_stderr=True
   Log To Console   ${stdout}
   Log   ${stdout}

    Log To Console   ${stdout}

    
