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
Library           SSHLibrary
Library           DateTime
Library           decimal
Library           squash_tf.TFParamService
Library           ODS_TO_XML_V3.py
Resource          resource_gen_moliere.robot
Variables         config.json


*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${MESSAGLOG}    Nous avons effectué le test avec succès
${env}    MOA

*** Tasks ***
Générer bouchon EPRO
    [Documentation]    Générer les fichiers XML à destination ou produits par EPRO
    ...    utilise un script python comme keyword
    ...    Rq : mettre les répertoires en paramètres d'appel

    #Variables Task
    ${ficJdd}    Get Param    DS_ficJdd    fichier_maitre.ods
    ${env_epro}    Get Param    DS_env_epro    ZA
    #${ficJdd}=    Set Variable    fichier_maitre.ods
    
    IF  '${env_epro}' == 'ZU'
        ${dirFicJdd}=    Set Variable    /var/log/moa_moliere/datamoa/bouchon_epro_zu
        ${dirFicJddTemp}=    Set Variable    /tmp/var/log/moa_moliere/datamoa/testupload/bouchon_epro_zu
        ${dirSortie}=    Set Variable    /var/log/moa_moliere/datamoa/bouchon_epro/output_bouchons
        ${dirSortieTemp}=    Set Variable    /tmp/var/log/moa_moliere/datamoa/testupload/bouchon_epro_zu/output_bouchons
    ELSE
        ${dirFicJdd}=    Set Variable    /var/log/moa_moliere/datamoa/bouchon_epro
        ${dirFicJddTemp}=    Set Variable    /tmp/var/log/moa_moliere/datamoa/testupload/bouchon_epro
        ${dirSortie}=    Set Variable    /var/log/moa_moliere/datamoa/bouchon_epro/output_bouchons
        ${dirSortieTemp}=    Set Variable    /tmp/var/log/moa_moliere/datamoa/testupload/bouchon_epro/output_bouchons
    END
    Log    ${TEST_PROJECT}

    #Vérification fichier présents sur le temp
    @{directories_tmp}    OperatingSystem.List Directories In Directory    /tmp/
    #FOR    ${dir}    IN    @{directories_tmp}
    #    Log    ${dir}
    #    @{files_tmp}    OperatingSystem.List Files In Directory    ${dir}  
    #    Log    ${files_tmp}
    #END


    #Traitement
    Connection SSH    serveur_ftp    ${env}

    @{files_sftp_tmp}    SSHLibrary.List Files In Directory    ${dirFicJdd}
    Log    Upload des fichiers sur l'espace temp
    Log    ${dirFicJdd}
    #OperatingSystem.Create Directory    ${dirFicJddTemp}/
    FOR    ${file_sftp}    IN    @{files_sftp_tmp}
        Log    ${file_sftp}
        SSHLibrary.Get file    source=${dirFicJdd}/${file_sftp}    destination=${dirFicJddTemp}/
    END
    #SSHLibrary.Get Directory    ${dirFicJdd}    /tmp

    #Afficher la liste des fichiers sur le répertoire temp
    Log To Console    Vérification liste fichiers produits
    @{files}    OperatingSystem.List Files In Directory    ${dirFicJddTemp}
    Log    ${files}

    #Créer répertoire de sortie
    Log To Console    Création répertoire de sortie 
    TRY
        OperatingSystem.Create Directory    ${dirSortieTemp}
    EXCEPT
        Log To Console    Erreur création répertoire
    END
    #Vider le répertoire de sortie si pré-existant
    OperatingSystem.Empty Directory    ${dirSortieTemp}
    
    create_xml_from_ods    ${dirFicJddTemp}/    ${ficJdd}    ${dirFicJddTemp}/    ${dirSortieTemp}/    ${env_epro}

    @{files_tmp_sftp}    OperatingSystem.List Files In Directory    ${dirSortieTemp}
    Log    Upload des fichiers produits sur FTP
    Log    ${dirSortieTemp}
    FOR    ${file_tmp}    IN    @{files_tmp_sftp}
        Log    ${file_tmp}
        SSHLibrary.Put file    ${dirSortieTemp}/${file_tmp}    ${dirSortie}/    mode=0770
    END

    #Afficher la liste des fichiers produits sur le serveur FTP
    Log To Console    Vérification liste fichiers produits
    @{files}    SSHLibrary.List Files In Directory    ${dirSortie}
    Log    ${files}