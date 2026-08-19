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

*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}
${jsonFolderName}    ${TEST_PROJECT}/jdd    # Chemin d'accès au dossier contenant les fichiers JDD json
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}        Nous avons effectué le test avec succès
${bastion}  10.125.10.243
${cloud_user}  cloudadm
${cle_ssh}  /home/squash-agent/.ssh/id_rsa
${env}  MOA
${machine_execution}  172.18.0.62
${machine_execution_host}  czp-01-vm-mas-02-rec
${sftp_server}    mlidgsa003.a3025
${sftp_user}    mlr
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}  9224
${serveur_deploiement_oda_user}  admmli
${url_cible_parametre}   http:\/\/172.16.0.163:8080/apicourtierpe-web/api/agrement-pe


*** Test Cases ***
Test Python Script Generate JDD_xxx.json Files From Ods File
    ${ods_file_source}=     Get Param    DS_ods_file_source
    ${referance}=    Get Param    TC_REFERENCE
    ${jdd}=    Get Param    DSNAME
    
    #ouverture de connexion au serveur ftp via le serveur de déploiement serveur_deploiement_oda --- etap 1
    Open Connection    ${serveur_deploiement_oda}   alias=bastion  port=${serveur_deploiement_oda_port}
    Login With Public Key     ${serveur_deploiement_oda_user}    keyfile=${cle_ssh}
    Open Connection   ${sftp_server}    alias=${sftp_server}
    Login With Public Key  username=${sftp_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion
    #source file par default sur le serveur sftp : /home/mlr/testdir/ods/fichierMaitreMono.ods
    # Télécharger le fichier ods est maitre sur l'agent de squash 
    #SSHLibrary.Get File  ${ods_file_source}    ${TEST_PROJECT}/tests/MOE/dev/courtier-pe/fichierMaitreMono.ods   mode=0770
    #copier le fichier ods vers le repport   
    SSHLibrary.Get File  ${ods_file_source}    ${REPF}/jdd/fichierMaitreMono.ods   mode=0770 
    Create Directory    ${jsonFolderName}
    # éxecuter le script de convertisement de ods vers json 
    #${result} =     Run Process   python3 ${CURDIR}/script.py   alias=myproc 	shell=True
    #${result3} =     Run   python3 -m pip install odfpy
    ${result4} =     Run   python3 ${CURDIR}/script_convert.py  
	
    #${res} = 	Wait For Process 	myproc			
    #${result2} = 	Get Process Result 	 myproc
    Log To Console    ${result4}
    Log   ${result4}
    #Log To Console   ${result2.stdout}
    #Log To Console   ${result2.stderr}
    # véréfier que les fichier json sont bien produit 
    ${result} =     OperatingSystem.List Directory    ${jsonFolderName}

    #Create Directory    ${REPF}/jdd
    OperatingSystem.Copy Directory     ${jsonFolderName}   ${REPF}/jdd
    #copy jdd directory vers le serveur sftp  
    SSHLibrary.Put Directory   ${jsonFolderName}    /home/mlr/testdir/ods/
    ${result} =     OperatingSystem.List Directory    ${jsonFolderName}