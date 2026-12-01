# 🐧 TechNova – Infrastructure Linux

Mise en place de l'infrastructure d'une PME fictive, TechNova, sur un serveur **Ubuntu Server 22.04** : stockage redondant, DNS, serveur web en HTTPS, pare-feu, sauvegardes automatisées et supervision.

Projet d'administration Linux réalisé à l'ESGI (2026), présenté en soutenance en novembre 2026.

> Ubuntu 22.04 · mdadm (RAID 1) · bind9 · nginx · OpenSSL · ufw · OpenSSH · Bash · cron · Netdata

---

## 🗺️ Architecture

Tous les services tournent sur une machine virtuelle (UTM), sur le réseau `192.168.64.0/24`.

| Nom DNS | Rôle | Service | Port |
|---|---|---|---|
| `dns.technova.lan` | Serveur DNS de la zone `technova.lan` | bind9 | 53 |
| `web.technova.lan` | Site web en HTTPS | nginx | 80 → 443 |
| `mon.technova.lan` | Supervision | Netdata | 19999 |
| `admin.technova.lan` | Administration à distance | OpenSSH | 22 |

Adresse IP fixe du serveur : `192.168.64.3`, configurée avec netplan.

## ⚙️ Ce qui a été mis en place

### 💾 Stockage redondant – RAID 1
- Volume **RAID 1** (`/dev/md0`) sur deux disques avec `mdadm`, monté sur `/srv/data`
- Montage automatique au démarrage (`/etc/fstab`, option `nofail`)
- **Test de panne :** retrait d'un disque, fonctionnement en mode dégradé, puis reconstruction du RAID

### 🌐 DNS – bind9
- Zone `technova.lan` déclarée en serveur maître
- Enregistrements A pour `dns`, `admin`, `web` et `mon`
- Le serveur utilise son propre DNS (netplan, domaine de recherche `technova.lan`)

### 🔒 Serveur web – nginx en HTTPS
- Certificat SSL auto-signé généré avec OpenSSL (`web.technova.lan`)
- **Redirection automatique** de HTTP vers HTTPS (code 301)
- Page d'accueil affichant la date du serveur grâce aux SSI de nginx

### 🛡️ Sécurité
- Pare-feu **ufw** : tout le trafic entrant est refusé par défaut, seuls les ports 22, 53, 80, 443 et 19999 sont ouverts
- **SSH durci :** connexion directe en root interdite (`PermitRootLogin no`)

### 🔁 Sauvegardes automatisées
- Script Bash `backup.sh` : archive `/etc`, `/home` et `/var/www` en `.tar.gz` daté sur le volume RAID
- Lancé **chaque nuit à 2 h** par cron
- **Rotation :** seules les 5 dernières archives sont conservées
- Journalisation dans `/var/log/backup.log` et dans le journal système (`logger`)

### 📊 Supervision – Netdata
- Suivi en temps réel du processeur, de la mémoire, des disques et du réseau
- Interface accessible sur le port 19999

## 🗂️ Contenu du dépôt

```
├── scripts/
│   └── backup.sh                 Script de sauvegarde
├── config/
│   ├── bind/                     Zone DNS technova.lan
│   ├── nginx/                    Site web.technova.lan (HTTP → HTTPS)
│   ├── ssl/                      Certificat public (la clé privée n'est pas publiée)
│   ├── netplan/                  Adresse IP fixe et DNS
│   ├── raid/                     mdadm.conf et fstab
│   ├── ssh/                      sshd_config
│   ├── ufw/                      Règles du pare-feu
│   ├── cron/                     Planification de la sauvegarde
│   └── netdata/                  Paramètres modifiés de Netdata
└── www/
    └── web.technova.lan/         Page d'accueil du site
```

## 📚 Ce que ce projet m'a appris
- Mettre en place un RAID et vérifier qu'il résiste réellement à une panne de disque
- Configurer un DNS et un serveur web sécurisé de bout en bout
- Appliquer une politique de pare-feu « tout refuser sauf le nécessaire »
- Automatiser et journaliser une tâche d'administration
- Documenter une infrastructure pour qu'une autre personne puisse la reprendre

---
👤 **Amine Aouici** — [CV en ligne](https://amine11171.github.io/cv/) · [GitHub](https://github.com/Amine11171)

## 📸 Captures

| Étape | Capture |
|---|---|
| RAID 1 créé | ![](captures/01-raid-creation.jpg) |
| Panne d'un disque : mode dégradé `[U_]` | ![](captures/02-raid-panne.jpg) |
| Reconstruction : RAID sain `[UU]` | ![](captures/03-raid-reconstruction.jpg) |
| Sauvegarde et rotation des archives | ![](captures/04-sauvegarde-rotation.jpg) |
| Pare-feu ufw | ![](captures/05-pare-feu-ufw.jpg) |
| SSH : connexion root refusée | ![](captures/06-ssh-root-refuse.jpg) |
| DNS : réponses de bind9 | ![](captures/07-dns-dig.jpg) |
| HTTPS testé depuis un autre poste | ![](captures/08-https-curl.jpg) |
| Page web avec la date du serveur | ![](captures/09-page-web.jpg) |
| Supervision Netdata | ![](captures/10-netdata.jpg) |
| Panne DNS puis restauration | ![](captures/11-restauration-dns.jpg) |
