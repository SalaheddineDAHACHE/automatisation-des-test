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
Variables         template_bdd_liquidation_v2.json
Variables         template_bdd_reversement.json
Variables         template_bdd_reversement_v2.json
Variables         tamplate_bdd_preremplissage.json
Library           compare_tnr.py
Library           get_api.py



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
            Open Connection    ${${environment}}[${destination}][host]    alias=${${environment}}[${destination}][alias]    port=${${environment}}[${destination}][port]   timeout=60
        ELSE
            Open Connection    ${${environment}}[${destination}][host]    alias=${${environment}}[${destination}][alias]    timeout=60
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
            ${elementStr_}    Convert To String    ${element}
            ${elementStr}=    Replace String     ${elementStr_}    \[    array\[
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
            ${is_type_str}=    Evaluate    "${element.__class__.__name__}" == "str"
            IF  '${is_type_str}' == 'True'
                ${element}=    Replace String     ${element}    \'    \`
            END

            IF    '${element}' == 'None'
                ${elementStrQuote}=    Set Variable    NULL
            ELSE
                ${elementStr}    Convert To String    ${element}
                #vérifier si le string une array 
                #${contains}=  Evaluate   "is [ in ${elementStr}"
                ${elementStrQuote_}=  Set Variable   ${elementStr}
                IF  '[' not in '${elementStr}'
                    ${elementStrQuote_}=    Catenate    SEPARATOR=    '    ${elementStr}    '
                END
            END
            ${elementStrQuote}=    Replace String     ${elementStrQuote_}    \[    array\[
            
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
    
    ${SOAP_XML_}    OperatingSystem.Get File    ${soap_entry_dir}/${soap_file}
    ${SOAP_XML}=    Replace String     ${SOAP_XML_}    '    "
    LOG   ${SOAP_XML}
    Create File  ${CURDIR}/${soap_file}  ${SOAP_XML}    UTF-8
     
    OperatingSystem.List Files In Directory  ${CURDIR}
    ${accept_type}=    Set Variable    text/xml; charset=utf-8
    ${headers}=    Create Dictionary    Content-Type=${accept_type}
    #Set Log Level   DEBUG
    ## décommenté et ajouté par messaoud
    
    IF  '${soap_projet}' == 'EPRO_RECAP_19' or '${soap_projet}' == 'EPRO_RECAP_20'
        ${stdout}    ${stderr}=  SSHLibrary.Execute Command  ps -ef |grep ssh |grep 3377|wc -l   return_stderr=True
        LOG  ${stdout} 
        IF  '${stdout}' != '1'
            LOG  port 3377 working 
        ELSE
            SSHLibrary.Execute Command   ssh -N -L 3377:mlr-01-vm-masr-rmdpe-01-rec:22 cloudadm@mlr-01-vm-masr-rmdpe-01-rec > /dev/null 2>&1 & disown
            sleep  2
        END
        Connection SSH    serveur_execution_masr_rmdpe    ${env}
    ELSE
        Connection SSH    serveur_execution    ${env}
    END

    #${resp}    ${stderr}=    Execute Command    curl --noproxy '*' --location --request POST \'${${soap_projet}}[${soap_project_service}][soap_url]\' --header \'Content-Type: text/xml; charset=utf-8\' --data-raw \'${SOAP_XML}\'   return_stderr=True
    SSHLibrary.Put File  ${CURDIR}/${soap_file}   /home/cloudadm/${soap_file}
    
    ${resp}    ${stderr}=    Execute Command    curl --noproxy '*' --location --request POST \'${${soap_projet}}[${soap_project_service}][soap_url]\' --header \'Content-Type: text/xml; charset=utf-8\' --data-binary \"@/home/cloudadm/${soap_file}"   return_stderr=True
    Log To Console   ${resp}
    Log   ${resp}
    Log To Console   ${stderr}
    Log    ${stderr}
    ## fin des modification messaoud 

    Set Environment Variable   NO_PROXY   *
    #${resp}=    POST    ${${soap_projet}}[${soap_project_service}][soap_url]    headers=${headers}    data=${SOAP_XML}   allow_redirects=True #commenté par messaoud
    #Create Binary File    ${soap_output_dir}/${soap_file}    ${resp.content} #commenté par messaoud
    ${resp_} = 	Encode String To Bytes 	${resp} 	UTF-8	
    Create Binary File    ${soap_output_dir}/${soap_file}    ${resp_} #ajouter par messaoud
    #Log    ${resp.status_code} # commenté par messaoud
    #Log    ${resp.headers} # commenté par messaoud

Download Bdd Data
    [Arguments]    ${db_name}    ${environment}    ${dir_out}   
    [Documentation]    Get data of all tables in the database
    Connection SSH    serveur_execution    ${environment}                                                                     #step 1 - connexion SSH
    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .sql et le répertoire destination FTP   
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${db_name}.sql                                           #step 3 - initialisation du fichier .sql de sortie
    Create File    /tmp/${file_out}    -- Fichier SQL produit le ${date_time} \n
    Connection To Bdd    ${db_name}    ${environment}                                                                             #step 4 - connexion à la BDD
    ${tables}=    Get Table Names    ${db_name}    ${${environment}}[${db_name}][table_schema]                                                 #step 5 - récupération des noms des tables
    ${foreignConstraints}=    Get Foreign Constraint    ${tables}
    ${schema}  Set variable   ${${environment}}[${db_name}][table_schema]
    ${truncate}=  catenate  SEPARATOR=
    ...  CREATE OR REPLACE FUNCTION ${schema}.truncate_tables(\n 
    ...  )\n 
    ...     RETURNS void \n  
    ...     LANGUAGE 'sql' \n 
    ...     COST 100 \n 
    ...     VOLATILE PARALLEL UNSAFE \n  
    ...   AS $BODY$ \n 
    ...   DO $$ DECLARE \n 
    ...      table_name text; \n 
    ...  BEGIN \n 
    ...     FOR table_name IN (SELECT tablename FROM pg_tables WHERE schemaname='${schema}') LOOP \n 
    ...         EXECUTE 'TRUNCATE TABLE ${schema}."' || table_name || '" CASCADE;'; \n 
    ...     END LOOP; \n 
    ...  END $$; \n 
    ...  $BODY$; \n 
    ...  --- ALTER FUNCTION ${schema}.truncate_tables() OWNER TO admmlr; \n 
    ...  select ${schema}.truncate_tables();\n 

    ...  CREATE OR REPLACE FUNCTION get_id_identity(table_ TEXT, schema_ TEXT) \
    ...  RETURNS name \n
    ...  LANGUAGE plpgsql \n
    ...  AS $$ \n
    ...      BEGIN \n
    ...          RETURN ( \n
    ...                  select t.attname \n 
    ...                      from pg_attribute t  \n
    ...                          where t.attnum > 0  \n
    ...                          and t.attrelid in (select oid from pg_class where relname = table_ and relnamespace in (select oid from pg_namespace where nspname \= schema_)) and attidentity != ''); \n 
    ...      END; \n
    ...  $$; \n
    ...  CREATE OR REPLACE PROCEDURE alter_identity(table_ TEXT, schema_ TEXT) \n
    ...  LANGUAGE plpgsql \n
    ...  AS $$ \n
    ...  	DECLARE \n
    ...          id_identity varchar; \n
    ...  		table_name varchar; \n
    ...  		schema_name varchar; \n
    ...      BEGIN \n
    ...  		table_name = table_; \n
    ...  		schema_name = schema_; \n
    ...  		id_identity = get_id_identity(table_, schema_); \n
    ...  		IF id_identity::varchar(255) != 'NULL'  THEN \n
    ...  		EXECUTE format('ALTER TABLE %I.%I ALTER COLUMN %I DROP IDENTITY IF EXISTS ;',schema_,table_,id_identity); \n        
    ...  		END IF; \n
    ...      END; \
    ...  $$; \n
    ...  DO $$ \n
    ...  DECLARE row_results record; \n
    ...  DECLARE table_schema_curr varchar; \n
    ...  BEGIN  \n
    ...     table_schema_curr = '${schema}'; \n
    ...     FOR row_results IN \n
    ...      SELECT table_name FROM information_schema.tables WHERE table_schema=table_schema_curr \n
    ...      LOOP \n
    ...          call alter_identity(row_results.table_name, table_schema_curr); \n
    ...      END LOOP; \n
    ...  END$$; \n

    Append To File  /tmp/${file_out}  ${truncate}\n                                                     #step 5 bis - récupération des contraintes de clé étrangères pour les lever dans le fichier .sql
    #IF  '${db_name}' == 'bdd_liquidation'
    #      Append To File    /tmp/${file_out}   TRUNCATE mlrliq.redevable,mlrliq.perd_declarant_redevable,mlrliq.depot,mlrliq.depot_futur,mlrliq.etat_depot,mlrliq.traitement_batch,mlrliq.ligne_etat_liquidatif,mlrliq.localisation,mlrliq.etat_liquidatif,mlrliq.statut,mlrliq.envoi_ensu CASCADE;\n
    #ELSE
    #     LOG  'A FAIRE le TRUNCATE'
    #END

    ${alterConstraintsList}    Evaluate    [f"ALTER TABLE ${${environment}}[${db_name}][table_schema].{row[0]} ALTER CONSTRAINT {row[1]} DEFERRABLE INITIALLY DEFERRED;" for row in @{foreignConstraints}]
    ${alterConstraints}    Evaluate    ''.join(${alterConstraintsList})
    Append To File    /tmp/${file_out}    ${alterConstraints.replace(";", ";\n")}

    FOR    ${table}    IN    @{tables}                                                                                #step 6 - récupération des données des tables, mise sous forme de INSERT SQL et ajout au fichier .sql
        Log To Console    \n${table}
        ${datas}    Query    SELECT * FROM ${${environment}}[${db_name}][table_schema].${table}
        ${dataString}=    Convert Query Select Data To String With Quote    ${datas}
       IF  'vue' not in '${table}' 
            #conversion des données en chaine de caractère par robotframwork car problème dans l'evaluate avec les datatypes
            ${insert_list}    Evaluate    [f"INSERT INTO ${${environment}}[${db_name}][table_schema].${table} VALUES ({','.join([str(cell) for cell in row])})" for row in @{dataString}]
            ${inserts}    Evaluate    ';'.join(${insert_list})
            Log To Console    ${inserts}
            Append To File    /tmp/${file_out}    ${inserts.replace(";", ";\n")} 
            Append To File    /tmp/${file_out}    ;\n
       END                                                                     
        #ajout du ; de fin et retour chariot entre les tables
    END
   
    Disconnect From Database                                                                                          #step 7 - déconnexion de la BDD    

    #Create Directory    ${REPF}/report
    Copy File       /tmp/${file_out}    ${dir_out}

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
    [Arguments]    ${db_name}    ${environment}    ${dir_out}   ${type_extract_bdd}
    [Documentation]    Get data of all tables of ${type_extract_bdd} in the database

    Connection SSH    serveur_execution    ${environment}                                                             #step 1 - connexion SSH

    ${date_time}=      Get Current Date      UTC      exclude_millis=yes                                              #step 2 - recuperation variables de travail
    ${date}    ${rest}    Split String    ${date_time}    ${SPACE}                                                    #gestion de l'horodatage traitmt pr le fichier .json et le nom du fichier produit 
    ${file_out}    Catenate    SEPARATOR=_    Dump    ${db_name}.json
    
    Connection To Bdd    ${db_name}    ${environment}                                                                 #step 2 - connexion BDD

    ${response}    Create Dictionary                                                                                  #step 3 - traitement 
    IF   '${db_name}' == 'bdd_liquidation'
        FOR    ${obj}    IN    @{${type_extract_bdd}}                                                                              #boucle sur la template qui structure la requête et le format du json en sortie
            Log    ${${type_extract_bdd}}[${obj}]
            ${responseItem}    Iteration json sql    ${db_name}    ${environment}    ${${type_extract_bdd}}[${obj}]    ${obj}        #renommer avec du sens - Iteration Sql Query With Template Json
            Set To Dictionary    ${response}    ${obj}=${responseItem}
        END
    END

    IF    '${db_name}' == 'bdd_reversement'
        FOR    ${obj}    IN    @{TemplateRev}                                                                                #boucle sur la templateRev qui structure la requête et le format du json en sortie
            Log    ${TemplateRev}[${obj}]
            # [FIX] Utilisation de Iteration json sql v2 (Python) avec cache colonnes
            # Evite les requêtes INFORMATION_SCHEMA répétées à chaque nœud du template
            ${responseItem}    Iteration json sql v2    ${db_name}    ${environment}    ${TemplateRev}[${obj}]    ${obj}     #renommer avec du sens - Iteration Sql Query With TemplateRev Json
            Set To Dictionary    ${response}    ${obj}=${responseItem}
        END
    END
    IF    '${db_name}' == 'bdd_preremplissage'
        FOR    ${obj}    IN    @{${type_extract_bdd}}                                                                                #boucle sur la PREREMP qui structure la requête et le format du json en sortie
            Log    ${${type_extract_bdd}}[${obj}]
            ${responseItem}    Iteration json sql    ${db_name}    ${environment}    ${${type_extract_bdd}}[${obj}]    ${obj}        #renommer avec du sens - Iteration Sql Query With PREREMP Json
            Set To Dictionary    ${response}    ${obj}=${responseItem}
            ${response}    Delete data from nested dict or list    ${response}    ${DataToExcludepreremp}
        END

    END
    Log    ${response}

    Disconnect From Database
     
    IF   '${db_name}' == 'bdd_liquidation'
        ${responseCleaned}    Delete data from nested dict or list    ${response}    ${DataToExclude}                     #step 4 - nettoyage de la réponse selon une liste de clé à supprimer en fichier config
    ELSE
        ${responseCleaned}    Delete data from nested dict or list    ${response}    ${DataToExcludeRev}                     #step 4 - nettoyage de la réponse selon une liste de clé à supprimer en fichier config
    END
    
    #IF  ${${type_extract_bdd}_DataToExclude}
    #    ${responseCleaned}    Delete data from nested dict or list    ${responseCleaned}    ${${type_extract_bdd}_DataToExclude}
    #END

    #${jsonCleaned}    Evaluate    json.dumps(${responseCleaned}, sort_keys=True, indent=4)                            #step 5 - transformation en json - permet un tri sur les clé y compris imbriquées
    #Log    ${jsonCleaned}
    
    #Create Directory    ${REPF}/report
    Create File    ${dir_out}/${file_out}    
    ${dataAfter}=   Normaliser Json Bdd   dump_bdd=${responseCleaned}   template=${${type_extract_bdd}}
    ${jsonCleanedAfter}    Evaluate    json.dumps(${dataAfter}, sort_keys=True, indent=4) 
    log  ${jsonCleanedAfter}                           #step 5 - transformation en json - permet un tri sur les clé y compris imbriquées
    Create File    ${dir_out}/${file_out}    ${jsonCleanedAfter}

Iteration json sql
    [Arguments]    ${db_name}    ${environment}    ${jsonObject}    ${jsonObjectName}    ${jsonObjectParent}=${EMPTY}    ${jsonObjectParentName}=${EMPTY}
    [Documentation]    Effectuer des requetes Sql selon une arborescence passée en paramètre
    ...    l'objet passé en paramètre contient les éléments de sélection des données et le type de la restitution (list ou dic)
    
  
    ${is_estASupprimer}=   Evaluate    "estASupprimer" in ${jsonObject}
    
    LOG  ${jsonObject}
    LOG  ${jsonObjectParent}
    #Requete Sql
    #-----------
    #récupération nom des données de la table
    ${dataName}    Query    SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '${jsonObject}[table]' ORDER by ordinal_position ASC
    ${dataNameString}=    Convert Query Select Data To String Without Quote    ${dataName}
    
    #constitution et exécution query
    ${query1}    Set Variable    SELECT * FROM ${${environment}}[${db_name}][table_schema].${jsonObject}[table]

    ${is_identifiant_parent}=    Evaluate    "identifiantParent" in ${jsonObject}
    
    IF    ${is_identifiant_parent}
        ${id_parent_key}=    Set Variable    ${jsonObject}[identifiantParent]
        ${is_parent_dict}=    Evaluate    isinstance($jsonObjectParent, dict)
        IF    ${is_parent_dict}
            ${id_parent_value}=    Get From Dictionary    ${jsonObjectParent}    ${id_parent_key}
            ${query2}    Set Variable    WHERE ${id_parent_key} = '${id_parent_value}'
        ELSE
            ${query2}    Set Variable    ${EMPTY}
        END
    ELSE
        ${query2}    Set Variable    ${EMPTY}
    END

    ${queryConcat}    Catenate    ${query1}    ${query2}    ;
    Log    ${queryConcat}  
    ${is_null}    Evaluate    "NULL" in "${queryConcat}"
    ${dataString}=    Create List
    IF    ${is_null}
        RETURN    ${EMPTY}
    ELSE
        ${data}    Query    ${queryConcat}
        ${dataString}=    Convert Query Select Data To String Without Quote    ${data}
    END
    

    #Préparation de la sortie
    #------------------------
    
    IF   '${jsonObject}[type]' == 'dic'
        ${newDic}    Create Dictionary
        FOR    ${name}    ${value}    IN ZIP    ${dataNameString}    ${dataString}[0]
            ${is_dict} =    Evaluate  issubclass(type($value), dict)
            ${a_supprimer} =  Set Variable   ${EMPTY}
            Run Keyword If   ${is_identifiant_parent}   LOG   ${name}[0],${jsonObject}[identifiantParent],${jsonObjectParent},${is_estASupprimer},${is_dict}      
            #Run Keyword If  ('identifiantParent' in '${value}')   Run Keyword If    issubclass(type($value), dict) and ('${value}[identifiantParent]' == '${name}[0]')      Set To Dictionary    ${newDic}    ${name}[0]=${value}
            #Run Keyword If    ('${name}[0]' == '${jsonObject}[identifiantParent]') or ('${name}[0]' == 'id_depot') or (not ${is_estASupprimer}) or ((not ${is_dict}) and (not ${is_estASupprimer}))      Set To Dictionary    ${newDic}    ${name}[0]=${value}
            #Run Keyword If  ${is_estASupprimer} and ('${name}[0]' != 'id_depot')   ${a_supprimer} =  Set Variable   a_supprimer_
            Set To Dictionary    ${newDic}    ${a_supprimer}${name}[0]=${value}

        END
    END
    
    IF    '${jsonObject}[type]' == 'list'
        ${newList}    Create List
        FOR     ${row}    IN    @{dataString}
            ${newDic}    Create Dictionary
            FOR    ${name}    ${dataRow}    IN ZIP    ${dataNameString}    ${row}
                ${a_supprimer}=  Set Variable   ${EMPTY}
                #Run Keyword If  ${is_estASupprimer} and ('${name}[0]' != 'id_depot')   ${a_supprimer}=  Set Variable   a_supprimer_
                Set To Dictionary    ${newDic}    ${a_supprimer}${name}[0]=${dataRow}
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
                IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type','estASupprimer']
                    ${newIteration}    Iteration json sql    ${db_name}    ${environment}    ${jsonObject}[${element}]    ${element}    ${iteration}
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
            IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type','estASupprimer']
                ${newIteration}    Iteration json sql    ${db_name}    ${environment}    ${jsonObject}[${element}]    ${element}    ${newDic}
                ${is_dict} =    Evaluate  issubclass(type($element), dict)
                #Run Keyword If  ('identifiantParent' in '${element}')    Run Keyword If    isinstance(${element}, dict) and ('${element}[identifiantParent]' == '${name}[0]')      Set To Dictionary    ${element}=${newIteration}
                #Run Keyword If    not ${is_estASupprimer} or ('${value}' != 'NULL' and ${is_dict} and ${is_estASupprimer})      Set To Dictionary  ${newDic}   ${element}=${newIteration}
                #Run Keyword If    ('${element}[0]' == '${jsonObject}[identifiantParent]') or ('${element}[0]' == 'id_depot') or (not ${is_estASupprimer}) or ((not ${is_dict}) and (not ${is_estASupprimer}))      Set To Dictionary    ${newDic}   ${element}=${newIteration}
                Set To Dictionary   ${newDic}  ${element}=${newIteration}
            END
        END
        Log    ${newDic}
        RETURN    ${newDic}
    END

Iteration json sql v2
    [Arguments]    ${db_name}    ${environment}    ${jsonObject}    ${jsonObjectName}    ${jsonObjectParent}=${EMPTY}    ${jsonObjectParentName}=${EMPTY}    &{columnCache}
    [Documentation]    Version optimisée de "Iteration json sql" avec cache des colonnes.
    ...    Evite de requêter INFORMATION_SCHEMA à chaque nœud du template (une seule fois par table).
    ...    Utiliser pour bdd_reversement à la place de "Iteration json sql".

    ${is_estASupprimer}=   Evaluate    "estASupprimer" in ${jsonObject}

    LOG  ${jsonObject}
    LOG  ${jsonObjectParent}

    #Requete Sql
    #-----------
    # Cache colonnes : requête INFORMATION_SCHEMA uniquement si la table n'est pas encore dans le cache
    ${table_name}=    Set Variable    ${jsonObject}[table]
    ${is_in_cache}=    Evaluate    '${table_name}' in $columnCache

    IF    not ${is_in_cache}
        ${dataName}    Query    SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = '${table_name}' ORDER by ordinal_position ASC
        ${dataNameString}=    Convert Query Select Data To String Without Quote    ${dataName}
        Set To Dictionary    ${columnCache}    ${table_name}=${dataNameString}
        Log    [CACHE] Colonnes chargées pour '${table_name}'
    ELSE
        ${dataNameString}=    Get From Dictionary    ${columnCache}    ${table_name}
        Log    [CACHE] Colonnes '${table_name}' récupérées depuis le cache
    END

    #constitution et exécution query
    ${query1}    Set Variable    SELECT * FROM ${${environment}}[${db_name}][table_schema].${jsonObject}[table]

    ${is_identifiant_parent}=    Evaluate    "identifiantParent" in ${jsonObject}

    IF    ${is_identifiant_parent}
        ${id_parent_key}=    Set Variable    ${jsonObject}[identifiantParent]
        ${is_parent_dict}=    Evaluate    isinstance($jsonObjectParent, dict)
        IF    ${is_parent_dict}
            ${id_parent_value}=    Get From Dictionary    ${jsonObjectParent}    ${id_parent_key}
            ${query2}    Set Variable    WHERE ${id_parent_key} = '${id_parent_value}'
        ELSE
            ${query2}    Set Variable    ${EMPTY}
        END
    ELSE
        ${query2}    Set Variable    ${EMPTY}
    END

    ${queryConcat}    Catenate    ${query1}    ${query2}    ;
    Log    ${queryConcat}
    ${is_null}    Evaluate    "NULL" in "${queryConcat}"
    ${dataString}=    Create List
    IF    ${is_null}
        RETURN    ${EMPTY}
    ELSE
        ${data}    Query    ${queryConcat}
        ${dataString}=    Convert Query Select Data To String Without Quote    ${data}
    END

    #Préparation de la sortie
    #------------------------

    IF   '${jsonObject}[type]' == 'dic'
        ${newDic}    Create Dictionary
        ${cnt}=  Get length   ${dataString}
        IF   ${cnt} != 0
            FOR    ${name}    ${value}    IN ZIP    ${dataNameString}    ${dataString}[0]
                ${a_supprimer}=  Set Variable   ${EMPTY}
                Set To Dictionary    ${newDic}    ${a_supprimer}${name}[0]=${value}
            END
        END
    END

    IF    '${jsonObject}[type]' == 'list'
        ${newList}    Create List
        FOR     ${row}    IN    @{dataString}
            ${newDic}    Create Dictionary
            FOR    ${name}    ${dataRow}    IN ZIP    ${dataNameString}    ${row}
                ${a_supprimer}=  Set Variable   ${EMPTY}
                Set To Dictionary    ${newDic}    ${a_supprimer}${name}[0]=${dataRow}
            END
            Log    ${newDic}
            Append To List     ${newList}    ${newDic}
            Log    ${newList}
        END
    END

    #Suite des données de l'arborescence : récursif (cache propagé)
    #-----------------------------------
    IF    '${jsonObject}[type]' == 'list'
        ${listUpdated}    Create List
        FOR    ${iteration}    IN    @{newList}
            FOR    ${element}    IN    @{jsonObject}
                IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type','estASupprimer']
                    ${newIteration}    Iteration json sql v2    ${db_name}    ${environment}    ${jsonObject}[${element}]    ${element}    ${iteration}    &{columnCache}
                    Set To Dictionary    ${iteration}    ${element}=${newIteration}
                END
            END
            Append To List    ${listUpdated}    ${iteration}
        END
        Log    ${listUpdated}
        RETURN    ${listUpdated}
    ELSE    #dict
        FOR    ${element}    IN    @{jsonObject}
            IF    '${element}' not in ['table', 'identifiant', 'identifiantParent', 'type','estASupprimer']
                ${newIteration}    Iteration json sql v2    ${db_name}    ${environment}    ${jsonObject}[${element}]    ${element}    ${newDic}    &{columnCache}
                Set To Dictionary   ${newDic}  ${element}=${newIteration}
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
