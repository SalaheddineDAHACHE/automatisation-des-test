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
Library           DateTime
Library           AllureLibrary
Library           decimal


*** Variables ***
${MESSAGLOG}    Nous avons effectué le test avec succès
${bastion}    10.125.11.179
${cloud_user}    cloudadm
${cle_ssh}    /app/squash-agent/.ssh/id_rsa
${sftp_server}    mlidgsa003.a3025
${sftp_user}    mlr
${serveur_deploiement_oda}   10.156.80.12
${serveur_deploiement_oda_port}    9224
${serveur_deploiement_oda_user}    admmli
${env}    recette
${machine_execution}    172.18.0.116
${machine_execution_host}    mlr-01-vm-mapb-liquidation-01-rec
${db_host}     172.14.0.7
${db_port}     5432
${db_name}     mlrliquidation
${db_table_schema}    mlrliq
${db_username}    admmlr
${db_password}    admmlr_lic

*** Test Cases ***

Download Bdd Data
    [Documentation]    Get data of all tables in the database
    Connection SSH                                                                                                    #step 1 - connexion SSH
    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .sql et le répertoire destination FTP   
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${db_name}    ${date}.sql                                       #step 3 - initialisation du fichier .sql du sortie
    Create File    /tmp/${file_out}    -- Fichier SQL produit le ${date_time} \n
    Connection To Bdd    ${db_name}                                                                                   #step 4 - connexion à la BDD
    ${tables} =    Get Table Names    ${db_table_schema}                                                              #step 5 - récupération des noms des tables
    FOR    ${table}    IN    @{tables}                                                                                #step 6 - récupération des données des tables, mise sous forme de INSERT SQL et ajout au fichier .sql
        Log To Console    \n${table}
        ${datas}    Query    SELECT * FROM ${db_table_schema}.${table}
        ${dataString}=    Convert Query Select Data To String    ${datas}                                             #conversion des données en chaine de caractère par robotframwork car problème dans l'evaluate avec les datatypes
        ${insert_list}    Evaluate    [f"INSERT INTO ${db_table_schema}.${table} VALUES ({','.join([str(cell) for cell in row])})" for row in @{dataString}]
        ${inserts}    Evaluate    ';'.join(${insert_list})
        Log To Console    ${inserts}
        Append To File    /tmp/${file_out}    ${inserts.replace(";", ";\n")} 
        Append To File    /tmp/${file_out}    ;\n                                                                     #ajout du ; de fin et retour chariot entre les tables
    END
    
    ${currentConnections}    Get Connections                                                                          #step facultatif - récupération des connexions actives pour voir comment ça fonctionne
    FOR    ${currentConnection}    IN    @{currentConnections}
        Log To Console    ${currentConnection.index}_${currentConnection.host}_${currentConnection.alias}
    END
    
    Disconnect From Database                                                                                          #step 7 - déconnexion de la BDD    
    Connection FTP                                                                                                    #step 8 - connexion au serveur FTP
    SSHLibrary.Put File    /tmp/${file_out}   /home/mlr/bilans/${date}_${rest}/   mode=0770                           #a ré-écrire pour intégrer le mot clef connection SSH avec vérification de la connection au bastion et un éventuel switch
    
    Attach File    /tmp/${file_out}                                                                                   #step 9 - fichier .sql mis en pj du rapport Allure


*** Keywords ***
Connection SSH
    #[Arguments]    ${final_host}    ${jump_host}
    Open Connection    ${bastion}   alias=bastion
    Login With Public Key     ${cloud_user}    keyfile=${cle_ssh}
    #voir si connection à la machine d'exécution est utile ou non 
    Open Connection    ${machine_execution}    alias=${machine_execution_host}
    Login With Public Key  username=${cloud_user}  keyfile=${cle_ssh}    jumphost_index_or_alias=bastion
    #si BDD alors création d'un tunnel SSH sinon inutile
    Create Local SSH Tunnel 	5433 	${db_host} 	${db_port} 	bind_address=127.0.0.1

Connection FTP
   Open Connection    ${serveur_deploiement_oda}   alias=bastion  port=${serveur_deploiement_oda_port}                #corriger le alias pour le différer de celui du bastion
   Login With Public Key     ${serveur_deploiement_oda_user}    keyfile=${cle_ssh}
   
   Open Connection   ${sftp_server}    alias=${sftp_server}
   Login With Public Key  username=${sftp_user}  keyfile=${cle_ssh}     jumphost_index_or_alias=bastion

Connection To Bdd
    [Arguments]    ${db_nam}
    [Documentation]    Connection to the database before queries
    Log To Console    \nConnection à la base de donnée ${db_nam}
    Connect To Database    psycopg2    ${db_nam}    ${db_username}    ${db_password}    127.0.0.1    5433

Get Table Names
    [Arguments]    ${table_schema}
    [Documentation]    Get names of all tables in the database
    Log To Console    \nChargement des noms de table
    ${tables}    Query    select table_name from information_schema.tables where table_schema = '${db_table_schema}'
    ${tables}    Evaluate    [table[0] for table in @{tables}]
    Log To Console    ${tables}
    RETURN    ${tables}

Convert Query Select Data To String
    [Arguments]    ${data}
    @{dataStr}    Create List
    FOR    ${row}    IN    @{data}
        @{rowStr}    Create List
        FOR    ${element}    IN    @{row}
            ${elementStr}    Convert To String    ${element}
            Append To list    ${rowStr}    ${elementStr}
        END
        Append To list    ${dataStr}    ${rowStr} 
    END    
    RETURN    ${dataStr}


    