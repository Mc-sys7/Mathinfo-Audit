# Projet Audit des mots de passe

## Présentation

Projet Bash d'auditer les mots de passe des comptes locaux.

## Fonctionnalités

- Vérification des droits administrateur.
- Analyse des comptes utilisateurs.
- Détection des hashes vides et des comptes verrouillés.
- Vérification de six règles de sécurité.
- Calcul d'un score sur 100.
- Test des hashes avec John the Ripper Jumbo.
- Génération d'un rapport d'audit.

## Installation

Cloner le dépôt puis lancer :

```bash
sudo bash install.sh
```

## Préparation des comptes de test

```bash
sudo bash /opt/mathinfo-audit/create_user.sh
```

## Lancer un audit

Pour un utilisateur :

```bash
sudo /opt/mathinfo-audit/pw_audit.sh audit25
```

Pour tous les utilisateurs :

```bash
sudo /opt/mathinfo-audit/pw_audit.sh
```

## Rapport

Le rapport est généré dans :

`/logs/pw_audit.log`

## Environnement

- Linux Debian
- Bash
- John the Ripper Jumbo
- Dictionnaire rockyou_small.txt
