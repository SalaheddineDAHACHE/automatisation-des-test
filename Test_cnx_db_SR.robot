*** Settings ***
Suite Setup       Connect To Database    psycopg2    ${DBName}    ${DBUser}    ${DBPass}    ${DBHost}    ${DBPort}
Library           DatabaseLibrary
Library           OperatingSystem
Library           Collections
Library           squash_tf.TFParamService
Library           SSHLibrary

*** Variables ***
${DBHost}    172.23.254.31
${DBName}    Pandora MOA
${DBPass}    pandoramaster
${DBPort}    5632
${DBUser}    pandoramaster



*** Test Cases ***

Test Count Person Table
    #Verify Execute SQL String - Row Count person table
    ${output} =    Execute SQL String    SELECT COUNT(*) FROM public.person;
    Log    ${output}
    
