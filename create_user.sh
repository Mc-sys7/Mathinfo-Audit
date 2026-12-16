#!/bin/bash

# ==========================================
# MATHINFO - CREATION DES UTILISATEURS
# Projet 2.6 - Audit des mots de passe
# ==========================================

LOG="/logs/user_creation.log"

# Vérification des privilèges
if [[ $EUID -ne 0 ]]; then
    echo "ERREUR : exécution avec sudo obligatoire."
    exit 1
fi

mkdir -p /logs
touch "$LOG"
chmod 640 "$LOG"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG"
}

# 15 mots de passe conformes
strong_passwords=(
    "Violet!72Nuage"
    "Cactus#84Lune"
    "Orage@39Bleu"
    "Soleil!62Vert"
    "Dragon#51Rose"
    "Nuage@83Blanc"
    "Fraise!47Noire"
    "Planete#29Mars"
    "Clavier@64Libre"
    "Reseau!85Secure"
    "Serveur#73Linux"
    "Phoenix@42Cyber"
    "Etoile!96Comete"
    "Quartz#58Cristal"
    "Bureau@31Digital"
)

# 15 mots de passe volontairement faibles
weak_passwords=(
    "Bonjour"
    "1234"
    "welcome"
    "password"
    "Bonjour123!"
    "Welcome2026!"
    "Mathinfo2026!"
    "Audit16!"
    "Azerty123"
    "Admin123"
    "Password1!"
    "Info2026!"
    "12345678"
    "Qwerty123!"
    "Mathinfo"
)

# Fichier de référence protégé
REF="/root/mathinfo_passwords.txt"
: > "$REF"

for i in $(seq -w 1 30); do
    if (( 10#$i <= 15 )); then
        password="${strong_passwords[$((10#$i - 1))]}"
    else
        password="${weak_passwords[$((10#$i - 16))]}"
    fi

    echo "audit${i}:$password" >> "$REF"
done

chmod 600 "$REF"

log "========== DEBUT CREATION =========="

# Création des 30 comptes
for i in $(seq -w 1 30); do

    user="audit${i}"

    # Choix du mot de passe
    if (( 10#$i <= 15 )); then
        password="${strong_passwords[$((10#$i - 1))]}"
        category="CONFORME"
    else
        password="${weak_passwords[$((10#$i - 16))]}"
        category="NON_CONFORME"
    fi

    # Ne pas modifier un compte existant
    if id "$user" &>/dev/null; then
        log "IGNORÉ : $user existe déjà."
        continue
    fi

    # Création du compte
    if useradd -m -s /bin/bash "$user"; then

        # Attribution du mot de passe
        if printf '%s:%s\n' "$user" "$password" | chpasswd; then
            log "SUCCÈS : $user créé | Catégorie : $category"
        else
            log "ERREUR : attribution du mot de passe pour $user"
        fi

    else
        log "ERREUR : création impossible pour $user"
    fi

done

# Verrouillage d'un compte pour tester le contrôle !
if id "audit30" &>/dev/null; then
    passwd -l audit30 >/dev/null
    log "TEST : audit30 verrouillé volontairement."
fi

log "========== FIN CREATION =========="
