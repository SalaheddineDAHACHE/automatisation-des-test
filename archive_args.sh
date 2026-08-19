#!/bin/bash
EXT=""
while getopts l:a:e: option
do
    case "${option}"
        in
        l)LOG_PATH=${OPTARG};;
        a)ARCHIVE_PATH=${OPTARG};;
	e)EXT=${OPTARG};;
    esac
done

#echo "LOG_PATH : $LOG_PATH"
#echo "ARCHIVE_PATH   : $ARCHIVE_PATH"

# Définir le chemin des logs
LOG_PATH="$LOG_PATH"

# Définir le chemin d'archivage
ARCHIVE_PATH="$ARCHIVE_PATH"

# Créer le répertoire d'archivage s'il n'existe pas
mkdir -p $ARCHIVE_PATH
 

hordatage=$(date +'%m_%d_%Y_%H_%M_%S')
# Créer un répertoire temporaire
mkdir -p $LOG_PATH/../archive-$hordatage

# Trouver tous les fichiers (.txt ou .log) originaux dans le répertoire des bilans et les déplacer vers le répertoire d'archivage temporaire
find $LOG_PATH -type f -name "*$EXT" -exec mv {} $LOG_PATH/../archive-$hordatage \;

# Compresser les fichiers d'archives

tar -czvf archive-$hordatage.tar.gz  $LOG_PATH/../archive-$hordatage  
mv archive-$hordatage.tar.gz  $ARCHIVE_PATH


# Supprimer les fichiers .txt tomporaire après la compression

find $LOG_PATH/../archive-$hordatage -name '*$EXT' -delete
rm -rf $LOG_PATH/../archive-$hordatage

echo "ARCHIVE_PATH   : $ARCHIVE_PATH/archive-$hordatage.tar.gz"

echo "Archivage des bilans terminé."