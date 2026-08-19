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
Library           ODS_TO_XML_V2.py
Resource          resource_gen_moliere.robot
Variables         config_reseau.json
Variables         config_service.json
Variables         config_repository.json


*** Variables ***
${TEST_PROJECT}         %{TEST_PROJECT}    # Utiliser cette ligne pour une exécution depuis Squash TM
${REPF}                 ${TEST_PROJECT}/target/data
${MESSAGLOG}    Nous avons effectué le test avec succès
${env}    MOA

*** Tasks ***
Test générer bouchon EPRO
    [Documentation]    Générer les fichiers XML à destination ou produits par EPRO
    ...    utilise un script python

    #Variables Task

   
    #Test SOAP
    Connection SSH    serveur_ftp    ${env}
    SSHLibrary.Get File    ${serveur_ftp}[jdd_xml_epro]/OS01_TEST_01.xml    ${serveur_test}[jdd_xml_epro]/OS01_TEST_01.xml
    Create Directory    ${REPF}/report
    #Appel SOAP    EPRO    OS01    ${serveur_test}[jdd_xml_epro]    ${epro_os01}    ${REPF}/report
    ${SOAP_XML}    OperatingSystem.Get File    ${serveur_test}[jdd_xml_epro]/OS01_TEST_01.xml
    ${accept_type}=    Set Variable    text/xml
    ${headers}=    Create Dictionary    content-type    ${accept_type}
    #${resp}=    POST    ${EPRO}[OS01][soap_url]   headers=${headers}    data=${SOAP_XML}
    ${proxies}=    Create Dictionary    http    None    https    None
    ${resp}=    POST    ${EPRO}[OS01][soap_url]   headers=${headers}    proxies=${proxies}    data=${SOAP_XML}
    Create Binary File    ${REPF}/report/OS01_TEST_01.xml    ${resp.content}
    Log    ${resp.status_code}
    Log    ${resp.headers}    




    