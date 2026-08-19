*** Settings ***
Documentation     Example Tests for MOLIERE Project.
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           Collections
Library           RequestsLibrary
Library           OperatingSystem
Library           Process
Library           String
Library           squash_tf.TFParamService
Library           SSHLibrary
Library           AllureLibrary

*** Variables ***
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.11.179
${sftp_server}    mlidgsa003.a3025
${sftp_user}    mlr
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}  9224
${serveur_deploiement_oda_user}  admmli
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  recette
${machine_execution}  172.18.0.116
${machine_execution_host}  mlr-01-vm-mapb-liquidation-01-rec
${dir_destination}    /app/mlr-batch-liquidation/bin/bouchon/

*** Test Cases ***

Test Upload Directory via Sftp
    ${dir_source}=     Get Param    DS_dir_source
    ${dir_destination}=    Get Param    DS_dir_destination   
    ${referance}=    Get Param    TC_REFERENCE
    ${jdd}=    Get Param    DSNAME

    Open Connection    ${serveur_deploiement_oda}   alias=bastion  port=${serveur_deploiement_oda_port}
    Login With Public Key     ${serveur_deploiement_oda_user}    keyfile=${cle_ssh}
   
    Open Connection   ${sftp_server}    alias=${sftp_server}
    Login With Public Key  username=${sftp_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion

    @{directories_sftp_tmp}    SSHLibrary.List Directories In Directory    ${dir_source}
    Log    Upload des fichiers sur l'espace temp
    Log    ${directories_sftp_tmp}
    FOR    ${dir_sftp_tmp}    IN    @{directories_sftp_tmp}
        Log    ${dir_sftp_tmp}
        SSHLibrary.Get Directory  ${dir_source}/${dir_sftp_tmp}  /tmp/${dir_source}  mode=0770
    END
   
    Open Connection    ${bastion}   alias=bastion2
    Login With Public Key     ${cloud_user}    keyfile=${cle_ssh}

    Open Connection    ${machine_execution}    alias=${machine_execution}
    Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion2

    @{directories_tmp}    OperatingSystem.List Directories In Directory    /tmp/${dir_source}
    Log    Upload des fichiers sur le serveur d'exécution
    Log    ${directories_tmp}
    FOR    ${dir_tmp}    IN    @{directories_tmp}
        Log    ${dir_tmp}
        SSHLibrary.Put Directory    /tmp/${dir_source}/${dir_tmp}   ${dir_destination}   mode=0770   recursive=False
    END

    @{directories}    SSHLibrary.List Directories In Directory    ${dir_destination}
    Log    Vérification contenu du serveur d'exécution
    Log    ${directories}
    FOR    ${dir}    IN    @{directories}
        Log    ${dir}
        @{files}    SSHLibrary.List Files In Directory    ${dir_destination}/${dir}
        Log    ${files}
    END

    ${stdout}    ${stderr}=    Execute Command   sudo chown -R mlr:mlr /app/mlr-batch-liquidation/bin/bouchon   return_stderr=True
    ${stdout}    ${stderr}=     Start Command    proid=$(pidof java) && sudo kill -9 $proid && sudo -u mlr java -jar /app/mlr-batch-liquidation/bin/bouchon/WsEPRO-0.0.1-SNAPSHOT.jar 2&>1 > bouchon.log & disown   return_stderr=False
    