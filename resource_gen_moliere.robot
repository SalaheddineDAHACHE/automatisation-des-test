*** Settings ***
Documentation     Keywords génériques pour le projet MOLIERE
Library           OperatingSystem
Library           PostgreSQLDB.py
Library           DatabaseLibrary
Library           RequestsLibrary
Library           Collections
Library           OperatingSystem
Library           Process
Library           json
Library           String
Library           SSHLibrary
Library           DateTime
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json
Variables         template_bdd_liquidation.json



*** Keywords ***
Connection SSH
    [Arguments]    ${destination}    ${environment}
    Log To Console    \nConnection à ${destination}

    ${connected}=    Verify connection    ${destination}    ${environment}

    IF    ${connected} == 0
        ${is_jump}=    Evaluate    "jumphost_alias" in ${${environment}}[${destination}]
        IF    ${is_jump}
            Connection SSH    ${${environment}}[${destination}][jumphost_alias]    ${environment}
        END

        ${is_port}=    Evaluate    "port" in ${${environment}}[${destination}]
        IF    ${is_port}
            Open Connection    ${${environment}}[${destination}][host]    alias=${${environment}}[${destination}][alias]    port=${${environment}}[${destination}][port]
        ELSE
            Open Connection    ${${environment}}[${destination}][host]    alias=${${environment}}[${destination}][alias]
        END

        IF    ${is_jump}
            Login With Public Key  username=${${environment}}[${destination}][user]  keyfile=${cle_ssh}    jumphost_index_or_alias=${${environment}}[${destination}][jumphost_alias]
        ELSE
            Login With Public Key  username=${${environment}}[${destination}][user]  keyfile=${cle_ssh}
        END
    ELSE
        Switch Connection    ${${environment}}[${destination}][alias]
    END

Verify connection
    [Arguments]    ${connection_to_verify}    ${environment}
    ${currentConnections}    Get Connections                                                                          
    ${connection_status}=    Set Variable    0
    FOR    ${currentConnection}    IN    @{currentConnections}
        IF    '${currentConnection.alias}' == '${${environment}}[${connection_to_verify}][alias]'
            ${connection_status}=    Set Variable    1
            BREAK
        END
    END
    RETURN    ${connection_status}

Connection To Bdd
    [Arguments]    ${db_name}    ${environment}
    [Documentation]    Connection to the database before queries
    Log To Console    \nConnection à la base de donnée ${db_name}

    ${is_ssh_contraint}=    Evaluate    "ssh_contraint" in ${${environment}}[${db_name}]
    IF    ${is_ssh_contraint}
        Connection SSH    ${${environment}}[${db_name}][ssh_contraint]    ${environment}
    END

    ${is_tunnel}=    Evaluate    "ssh_tunnel" in ${${environment}}[${db_name}]
    IF    ${is_tunnel}
        TRY
            Create Local SSH Tunnel 	${${environment}}[${db_name}][ssh_tunnel][port] 	${${environment}}[${db_name}][host] 	${${environment}}[${db_name}][port] 	bind_address=${${environment}}[${db_name}][ssh_tunnel][bind]
        EXCEPT    
            Log    Erreur à la création du tunnel SSH
        END
        Connect To Database    psycopg2    ${${environment}}[${db_name}][name]    ${${environment}}[${db_name}][user]   ${${environment}}[${db_name}][password]    ${${environment}}[${db_name}][ssh_tunnel][bind]    ${${environment}}[${db_name}][ssh_tunnel][port]
    ELSE
        Connect To Database    psycopg2    dbName=${${environment}}[${db_name}][name]    dbUsername=${${environment}}[${db_name}][user]   dbPassword=${${environment}}[${db_name}][password]    dbPort=${${environment}}[${db_name}][port]    dbHost=${${environment}}[${db_name}][host]
    END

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

Convert Query Select Data To String With Quote
    [Arguments]    ${data}
    @{dataStr}    Create List
    FOR    ${row}    IN    @{data}
        @{rowStr}    Create List
        FOR    ${element}    IN    @{row}
            IF    '${element}' == 'None'
                ${elementStrQuote}=    Set Variable    NULL
            ELSE
                ${elementStr}    Convert To String    ${element}
                ${elementStrQuote}=    Catenate    SEPARATOR=    '    ${elementStr}    '
            END
            Append To list    ${rowStr}    ${elementStrQuote}
        END
        Append To list    ${dataStr}    ${rowStr} 
    END    
    RETURN    ${dataStr}

Appel SOAP
    [Arguments]    ${soap_projet}    ${soap_project_service}    ${soap_entry_dir}    ${soap_file}    ${soap_output_dir}
    [Documentation]    Keyword qui permet d'effectuer un appel SOAP en récupérant la réponse dans un répertoire donné
    ...    voir s'il faut faire évoluer le script pour prendre en compte l'environnement dans le fichier de config
    #create session  postepro    http://10.156.83.20:8684     disable_warnings=1

    ${SOAP_XML}    OperatingSystem.Get File    ${soap_entry_dir}/${soap_file}
    ${accept_type}=    Set Variable    text/xml; charset=utf-8
    ${headers}=    Create Dictionary    Content-Type=${accept_type}
    #Set Log Level   DEBUG
    #${stdout}    ${stderr}=    Execute Command    curl --noproxy '*' --location --request POST \'${${soap_projet}}[${soap_project_service}][soap_url]\' --header \'Content-Type: text/xml\' --data-raw \'${SOAP_XML}\'   return_stderr=True
    #Log To Console   ${stdout}
    #Log   ${stdout}
    #Log To Console   ${stderr}
    #Log    ${stderr}
    Set Environment Variable   NO_PROXY   *
    ${resp}=    POST    ${${soap_projet}}[${soap_project_service}][soap_url]    headers=${headers}    data=${SOAP_XML}   allow_redirects=True
    Create Binary File    ${soap_output_dir}/${soap_file}    ${resp.content}

    Log    ${resp.status_code}
    Log    ${resp.headers}

Download Bdd Data
    [Arguments]    ${db_name}    ${environment}
    [Documentation]    Get data of all tables in the database
    Connection SSH    serveur_execution    ${environment}                                                                     #step 1 - connexion SSH
    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .sql et le répertoire destination FTP   
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${db_name}    ${date}.sql                                           #step 3 - initialisation du fichier .sql de sortie
    Create File    /tmp/${file_out}    -- Fichier SQL produit le ${date_time} \n
    Connection To Bdd    ${db_name}    ${environment}                                                                             #step 4 - connexion à la BDD
    ${tables}=    Get Table Names    ${db_name}    ${${environment}}[${db_name}][table_schema]                                                 #step 5 - récupération des noms des tables
    ${foreignConstraints}=    Get Foreign Constraint    ${tables}                                                     #step 5 bis - récupération des contraintes de clé étrangères pour les lever dans le fichier .sql
    ${alterConstraintsList}    Evaluate    [f"ALTER TABLE ${${environment}}[${db_name}][table_schema].{row[0]} ALTER CONSTRAINT {row[1]} DEFERRABLE INITIALLY DEFERRED;" for row in @{foreignConstraints}]
    ${alterConstraints}    Evaluate    ''.join(${alterConstraintsList})
    Append To File    /tmp/${file_out}    ${alterConstraints.replace(";", ";\n")}

    FOR    ${table}    IN    @{tables}                                                                                #step 6 - récupération des données des tables, mise sous forme de INSERT SQL et ajout au fichier .sql
        Log To Console    \n${table}
        ${datas}    Query    SELECT * FROM ${${environment}}[${db_name}][table_schema].${table}
        ${dataString}=    Convert Query Select Data To String With Quote    ${datas}                                  #conversion des données en chaine de caractère par robotframwork car problème dans l'evaluate avec les datatypes
        ${insert_list}    Evaluate    [f"INSERT INTO ${${environment}}[${db_name}][table_schema].${table} VALUES ({','.join([str(cell) for cell in row])})" for row in @{dataString}]
        ${inserts}    Evaluate    ';'.join(${insert_list})
        Log To Console    ${inserts}
        Append To File    /tmp/${file_out}    ${inserts.replace(";", ";\n")} 
        Append To File    /tmp/${file_out}    ;\n                                                                     #ajout du ; de fin et retour chariot entre les tables
    END
   
    Disconnect From Database                                                                                          #step 7 - déconnexion de la BDD    

    Create Directory    ${REPF}/report
    Copy File       /tmp/${file_out}    ${REPF}/report

Get Table Names
    [Arguments]    ${bdd}    ${table_schema}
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

Convert Query Select Data To String Without Quote
    [Arguments]    ${data}
    @{dataStr}    Create List
    FOR    ${row}    IN    @{data}
        @{rowStr}    Create List
        FOR    ${element}    IN    @{row}
            IF    '${element}' == 'None'
                ${elementStr}=    Set Variable    NULL
            ELSE
                ${elementStr}    Convert To String    ${element}
            END
            Append To list    ${rowStr}    ${elementStr}
        END
        Append To list    ${dataStr}    ${rowStr} 
    END    
    RETURN    ${dataStr}

Download Bdd Data Json
    [Arguments]    ${db_name}    ${environment}
    [Documentation]    Get data of all tables in the database

    Connection SSH    serveur_execution    ${environment}                                                             #step 1 - connexion SSH

    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .json et le nom du fichier produit 
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${db_name}    ${date}.json
    
    Connection To Bdd    ${db_name}    ${environment}                                                                 #step 2 - connexion BDD

    ${response}    Create Dictionary                                                                                  #step 3 - traitement 
    FOR    ${obj}    IN    @{Template}                                                                                #boucle sur la template qui structure la requête et le format du json en sortie
        Log    ${Template}[${obj}]
        ${responseItem}    Iteration json sql    ${Template}[${obj}]    ${obj}        #renommer avec du sens - Iteration Sql Query With Template Json
        Set To Dictionary    ${response}    ${obj}=${responseItem}
    END
    Log    ${response}

    Disconnect From Database

    ${responseCleaned}    Delete data from nested dict or list    ${response}    ${DataToExclude}                     #step 4 - nettoyage de la réponse selon une liste de clé à supprimer en fichier config
    ${jsonCleaned}    Evaluate    json.dumps(${responseCleaned}, sort_keys=True, indent=4)                            #step 5 - transformation en json - permet un tri sur les clé y compris imbriquées
    Log    ${jsonCleaned}
    
    Create Directory    ${REPF}/report
    Create File    ${REPF}/report/${file_out}    ${jsonCleaned}

Iteration json sql
    [Arguments]    ${jsonObject}    ${jsonObjectName}    ${jsonObjectParent}=${EMPTY}    ${jsonObjectParentName}=${EMPTY}
    [Documentation]    Effectuer des requetes Sql selon une arborescence passée en paramètre
    ...    l'objet passé en paramètre contient les éléments de sélection des données et le type de la restitution (list ou dic)

    #Requete Sql
    #-----------
    #récupération nom des données de la table
    ${dataName}    Query    SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '${jsonObject}[table]' ORDER by ordinal_position ASC
    ${dataNameString}=    Convert Query Select Data To String Without Quote    ${dataName}
    
    #constitution et exécution query
    ${query1}    Set Variable    SELECT * FROM ${db_schema}.${jsonObject}[table]

    ${is_identifiant_parent}=    Evaluate    "identifiantParent" in ${jsonObject}
    IF    ${is_identifiant_parent}
        ${query2}    Set Variable    WHERE ${jsonObject}[identifiantParent] = '${jsonObjectParent}[${jsonObject}[identifiantParent]]'
    ELSE
        ${query2}    Set Variable    ${EMPTY}
    END

    ${queryConcat}    Catenate    ${query1}    ${query2}    ;
    Log    ${queryConcat}  
    ${is_null}    Evaluate    "NULL" in "${queryConcat}"
    IF    ${is_null}
        RETURN    ${EMPTY}
    ELSE
        ${data}    Query    ${queryConcat}
        ${dataString}=    Convert Query Select Data To String Without Quote    ${data}
    END
    

    #Préparation de la sortie
    #------------------------
    IF    '${jsonObject}[type]' == 'dic'
        ${newDic}    Create Dictionary
        FOR    ${name}    ${value}    IN ZIP    ${dataNameString}    ${dataString}[0]
            Set To Dictionary    ${newDic}    ${name}[0]=${value}    
        END
        Log    ${newDic}
    ELSE IF    '${jsonObject}[type]' == 'list'
        ${newList}    Create List
        FOR     ${row}    IN    @{dataString}
            ${newDic}    Create Dictionary
            FOR    ${name}    ${dataRow}    IN ZIP    ${dataNameString}    ${row}
                Set To Dictionary    ${newDic}    ${name}[0]=${dataRow} 
            END
            Log    ${newDic}
            Append To List     ${newList}    ${newDic}
            Log    ${newList}
        END
    END  

    #Suite des données de l'arborescence : récursif
    #-----------------------------------
    IF    '${jsonObject}[type]' == 'list'
        ${listUpdated}    Create List
        #boucle sur les éléments de la liste
        FOR    ${iteration}    IN    @{newList}
            #                                                                        Faut-il créer un nouveau dic pour éviter de modifier l'objet en cours de parsing ? /!\
            #boucle sur les données enfant de chaque élément de la liste
            FOR    ${element}    IN    @{jsonObject}
                IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type']
                    ${newIteration}    Iteration json sql    ${jsonObject}[${element}]    ${element}    ${iteration}
                    Set To Dictionary    ${iteration}    ${element}=${newIteration}
                END
            END
            Append To List    ${listUpdated}    ${iteration}
        END
        Log    ${listUpdated}
        RETURN    ${listUpdated}
    ELSE    #dict
        #                                                                        Faut-il créer un nouveau dic pour éviter de modifier l'objet en cours de parsing ? /!\
        FOR    ${element}    IN    @{jsonObject}
            IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type']
                ${newIteration}    Iteration json sql    ${jsonObject}[${element}]    ${element}    ${newDic}
                Set To Dictionary    ${newDic}    ${element}=${newIteration}
            END
        END
        Log    ${newDic}
        RETURN    ${newDic}
    END

Delete data from nested dict or list
    [Arguments]    ${objectToMaj}    ${keyToDelete}
    ${newDic}    Create Dictionary
    ${newList}    Create List
    TRY
        ${typeDic}    Evaluate    type(${objectToMaj}).__name__
        IF    '${typeDic}' == 'dict'
            FOR    ${element}    IN    @{objectToMaj}
                IF    '${element}' not in ${keyToDelete}
                    ${newElement}=    Delete data from nested dict or list    ${objectToMaj}[${element}]    ${keyToDelete}
                    Set To Dictionary    ${newDic}    ${element}=${newElement}
                END
            END
            RETURN    ${newDic}
    
        ELSE IF    '${typeDic}' == 'list'
            FOR    ${index}    ${element}    IN ENUMERATE    @{objectToMaj}
                IF    ${element} not in ${keyToDelete}
                    ${newElement}=    Delete data from nested dict or list    ${objectToMaj}[${index}]    ${keyToDelete}
                    Append To List    ${newList}    ${newElement}      
                END     
            END
            RETURN    ${newList}
        ELSE
            RETURN    ${objectToMaj}
        END
    EXCEPT
        RETURN    ${objectToMaj}
    END
