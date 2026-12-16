#!/bin/bash

# Audit des mots de passe Mathinfo

LOG="/logs/pw_audit.log"
REF="/root/mathinfo_passwords.txt"
JOHN="/opt/john-jumbo/run/john"
WORDLIST="/opt/mathinfo-audit/rockyou_small.txt"

# 1. Vérification root
if [ "$EUID" -ne 0 ]; then
    echo "Erreur : utilisez sudo"
    exit 1
fi

mkdir -p /logs

# 2. Choix de l'utilisateur
if [ "$1" = "-u" ]; then
    USERS=$(awk -F: -v u="$2" '$1==u {print $1}' /etc/shadow)
else
    USERS=$(awk -F: '{print $1}' /etc/shadow)
fi

# 3. Création du rapport
echo "===== AUDIT MATHINFO =====" > "$LOG"
echo "Date : $(date)" >> "$LOG"

# 4. Analyse des comptes
for USER in $USERS
do
    HASH=$(awk -F: -v u="$USER" '$1==u {print $2}' /etc/shadow)
    PASSWORD=$(awk -F: -v u="$USER" '$1==u {print $2}' "$REF")
    SHELL_USER=$(getent passwd "$USER" | cut -d: -f7)

    echo >> "$LOG"
    echo "$USER | $SHELL_USER" >> "$LOG"

    if [ -z "$HASH" ]; then
        echo "Statut : CRITIQUE - HASH VIDE" >> "$LOG"
        continue
    elif [[ "$HASH" == !* || "$HASH" == \** ]]; then
        echo "Statut : COMPTE VERROUILLE" >> "$LOG"
        continue
    fi

    # Vérification des règles
    SCORE=0
    PROBLEMS=""

    if [ ${#PASSWORD} -ge 12 ]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Longueur insuffisante;"
    fi

    if [[ "$PASSWORD" =~ [A-Z].*[A-Z] ]]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Deux majuscules requises;"
    fi

    if [[ "$PASSWORD" =~ [0-9] ]]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Chiffre manquant;"
    fi

    if [[ "$PASSWORD" =~ [^a-zA-Z0-9] ]]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Symbole manquant;"
    fi

    if [[ "${PASSWORD,,}" != *"${USER,,}"* ]]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Login présent;"
    fi

    if [[ ! "${PASSWORD,,}" =~ (mathinfo|math|info) ]]; then SCORE=$((SCORE+1))
    else PROBLEMS="$PROBLEMS Nom entreprise présent;"
    fi

    echo "Fiabilité : $((SCORE*100/6))/100" >> "$LOG"

    if [ "$SCORE" -eq 6 ]; then
        echo "Statut : CONFORME" >> "$LOG"
    else
        echo "Statut : CRITIQUE" >> "$LOG"
        echo "Problèmes : $PROBLEMS" >> "$LOG"
        echo "Suggestion : V7!qR2#vLp9@X" >> "$LOG"
    fi

    # Test John
    if [ -x "$JOHN" ] && [ -f "$WORDLIST" ]; then
        TMP=$(mktemp)
        echo "$USER:$HASH" > "$TMP"

        "$JOHN" --format=crypt --wordlist="$WORDLIST" "$TMP" >/dev/null 2>&1
        RESULT=$("$JOHN" --show --format=crypt "$TMP" 2>/dev/null)

        FOUND=$(echo "$RESULT" | awk -F: -v u="$USER" '$1==u {print $2}')

        if [ -n "$FOUND" ]; then
            echo -e "\033[31mJohn : Mot de passe cracké - $FOUND\033[0m" >> "$LOG"
        fi

        rm -f "$TMP"
    fi
done

chmod 600 "$LOG"
echo "Audit terminé : $LOG"
