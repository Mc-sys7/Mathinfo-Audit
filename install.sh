#!/bin/bash

# Installation de l'environnement Mathinfo Audit

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "===== INSTALLATION MATHINFO AUDIT ====="

# Vérification des droits admin
if [ "$EUID" -ne 0 ]; then
    echo "Erreur : lancez le script avec sudo."
    exit 1
fi

# Installation des dépendances
echo "[1/6] Installation des dépendances..."
apt-get update
apt-get install -y git build-essential libssl-dev zlib1g-dev libbz2-dev libgmp-dev

# Téléchargement de John the Ripper Jumbo
echo "[2/6] Téléchargement de John Jumbo..."
if [ ! -d /opt/john-jumbo ]; then
    git clone --depth 1 https://github.com/openwall/john.git /opt/john-jumbo
fi

# Compilation de John Jumbo
echo "[3/6] Compilation de John Jumbo..."
cd /opt/john-jumbo/src
./configure
make -s clean
make -sj"$(nproc)"

# Vérification de John
echo "[4/6] Vérification de John..."
if [ ! -x /opt/john-jumbo/run/john ]; then
    echo "Erreur : compilation de John impossible."
    exit 1
fi

# Installation des fichiers
echo "[5/6] Préparation des répertoires..."
mkdir -p /opt/mathinfo-audit
mkdir -p /logs

cp "$SCRIPT_DIR/pw_audit.sh" /opt/mathinfo-audit/
cp "$SCRIPT_DIR/create_user.sh" /opt/mathinfo-audit/
cp "$SCRIPT_DIR/rockyou_small.txt" /opt/mathinfo-audit/

chmod +x /opt/mathinfo-audit/*.sh
chmod 600 /opt/mathinfo-audit/rockyou_small.txt

# Préparation du fichier de référence
echo "[6/6] Préparation du fichier de référence..."
if [ ! -f /root/mathinfo_passwords.txt ]; then
    echo "Attention : le fichier de référence doit être généré par create_user.sh."
fi

echo "===== INSTALLATION TERMINEE ====="
echo "John Jumbo : /opt/john-jumbo/run/john"
echo "Projet : /opt/mathinfo-audit/"
echo "Vous pouvez maintenant lancer create_user.sh."

chmod 755 /opt/mathinfo-audit/pw_audit.sh
chmod 755 /opt/mathinfo-audit/create_user.sh
chmod 600 /opt/mathinfo-audit/rockyou_small.txt
