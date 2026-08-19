*** Settings ***
Documentation     Example Tests for MOLIERE Project.
Library           OperatingSystem
Library           DatabaseLibrary
Library           RequestsLibrary
Library           Collections
Library           Process
Library           String
Library           squash_tf.TFParamService
Library           DateTime
Library           AllureLibrary
Library           decimal
Resource          resource_gen_moliere.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json



*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}    Nous avons effectué le test avec succès
${env}    MOA
${bdd}    bdd_liquidation


*** Test Cases ***

Download Bdd Data
    [Documentation]    Get data of all tables in the database
    Connection SSH    serveur_execution    ${env}                                                                     #step 1 - connexion SSH
    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .sql et le répertoire destination FTP   
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${bdd}    ${date}.sql                                           #step 3 - initialisation du fichier .sql de sortie
    Create File    /tmp/${file_out}    -- Fichier SQL produit le ${date_time} \n
    Connection To Bdd    ${bdd}    ${env}                                                                             #step 4 - connexion à la BDD
    ${tables}=    Get Table Names    ${${env}}[${bdd}][table_schema]                                                  #step 5 - récupération des noms des tables

    ${foreignConstraints}=    Get Foreign Constraint    ${tables}                                                     #step 5 bis - récupération des contraintes de clé étrangères pour les lever dans le fichier .sql
    ${alterConstraintsList}    Evaluate    [f"ALTER TABLE ${${env}}[${bdd}][table_schema].{row[0]} ALTER CONSTRAINT {row[1]} DEFERRABLE INITIALLY DEFERRED;" for row in @{foreignConstraints}]
    ${alterConstraints}    Evaluate    ''.join(${alterConstraintsList})
    Append To File    /tmp/${file_out}    ${alterConstraints.replace(";", ";\n")}

    FOR    ${table}    IN    @{tables}                                                                                #step 6 - récupération des données des tables, mise sous forme de INSERT SQL et ajout au fichier .sql
        Log To Console    \n${table}
        ${datas}    Query    SELECT * FROM ${${env}}[${bdd}][table_schema].${table}
        ${dataString}=    Convert Query Select Data To String With Quote    ${datas}                                  #conversion des données en chaine de caractère par robotframwork car problème dans l'evaluate avec les datatypes
        ${insert_list}    Evaluate    [f"INSERT INTO ${${env}}[${bdd}][table_schema].${table} VALUES ({','.join([str(cell) for cell in row])})" for row in @{dataString}]
        ${inserts}    Evaluate    ';'.join(${insert_list})
        Log To Console    ${inserts}
        Append To File    /tmp/${file_out}    ${inserts.replace(";", ";\n")} 
        Append To File    /tmp/${file_out}    ;\n                                                                     #ajout du ; de fin et retour chariot entre les tables
    END
   
    Disconnect From Database                                                                                          #step 7 - déconnexion de la BDD    
    Connection SSH    serveur_ftp    ${env}                                                                           #step 8 - connexion au serveur FTP
    SSHLibrary.Put File    /tmp/${file_out}   /home/mlr/bilans/${date}_${rest}/   mode=0770                           
    
    Create Directory    ${REPF}/report
    Copy File       /tmp/${file_out}    ${REPF}/report

    Attach File    /tmp/${file_out}                                                                                   #step 9 - fichier .sql mis en pj du rapport Allure


*** Keywords ***
Get Table Names
    [Arguments]    ${table_schema}
    [Documentation]    Get names of all tables in the database
    Log To Console    \nChargement des noms de table
    ${tables}    Query    select table_name from information_schema.tables where table_schema = '${${env}}[${bdd}][table_schema]'
    ${tables}    Evaluate    [table[0] for table in @{tables}]
    Log To Console    ${tables}
    RETURN    ${tables}

Get Foreign Constraint
    [Arguments]    ${listTable}
    [Documentation]    Get all foreign constraint for tables in the database
    Log To Console    \nRécupération des contraintes de clé étrangère
    ${listForeignConstraint}    Create List
    FOR    ${table}    IN    @{listTable}
        ${foreignConstraints}    Query    SELECT t.relname, conname AS constraint_name FROM pg_catalog.pg_constraint cons JOIN pg_catalog.pg_class t ON t.oid = cons.conrelid WHERE t.relname ='${table}' and cons.contype = 'f';
        IF    ${foreignConstraints}
            FOR    ${constraint}    IN    @{foreignConstraints}
                Append To list    ${listForeignConstraint}    ${constraint} 
            END    
        END
    END
    RETURN    ${listForeignConstraint}

