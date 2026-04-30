# 📘 Configuration du Service DNS — Documentation SIO 1

> **Auteur :** Reynaud Marlon | **Classe :** SIO 1 SISR  
> Documentation complète de la configuration d'un service DNS sous Windows Server, avec tests Wireshark, création de zones, hôtes, alias et redirecteurs.

---

## 📑 Sommaire

1. [Mission 1 — Préparer le serveur Windows](#mission-1--préparer-le-serveur-windows)
   - [Q1 — Renommer le serveur en `srv-win`](#q1--renommer-le-serveur-en-srv-win)
   - [Q2 — Installer le rôle serveur DNS](#q2--installer-le-rôle-serveur-dns)
   - [Q4 — Ajouter l'option DNS au service DHCP](#q4--ajouter-loption-dns-au-service-dhcp)
   - [Q5 — Renouveler l'adresse IP sur le client Windows 11](#q5--renouveler-ladresse-ip-sur-le-client-windows-11)
2. [Mission 2 — Préparer le serveur Web](#mission-2--préparer-le-serveur-web)
   - [Q1 — Identifier l'adresse IP du serveur Web (DHCP)](#q1--identifier-ladresse-ip-du-serveur-web-dhcp)
   - [Q2 — Configurer l'adresse IP statique du serveur Web](#q2--configurer-ladresse-ip-statique-du-serveur-web)
3. [Mission 3 — Tester le fonctionnement du serveur Web](#mission-3--tester-le-fonctionnement-du-serveur-web)
   - [Q1 — Ping vers le serveur Web](#q1--ping-vers-le-serveur-web)
   - [Q2 — Accès via navigateur (IP)](#q2--accès-via-navigateur-ip)
   - [Q3 — Capture Wireshark port 53](#q3--capture-wireshark-port-53)
4. [Mission 4 — Configurer le service DNS](#mission-4--configurer-le-service-dns)
   - [Q1 — Zone de recherche directe `galcosmetic.fr`](#q1--zone-de-recherche-directe-galcosmeticfr)
   - [Q2 — Zone de recherche inversée `192.168.0`](#q2--zone-de-recherche-inversée-192168-0)
   - [Q3 — Rôles des zones, SOA et NS](#q3--rôles-des-zones-soa-et-ns)
5. [Mission 5 — Créer des hôtes et tester leur fonctionnement](#mission-5--créer-des-hôtes-et-tester-leur-fonctionnement)
   - [Q1 — Créer les hôtes des serveurs Web](#q1--créer-les-hôtes-des-serveurs-web)
   - [Q2 — FQDN et PTR](#q2--fqdn-et-ptr)
   - [Q3 — nslookup côté serveur](#q3--nslookup-côté-serveur)
   - [Q4 — nslookup côté client](#q4--nslookup-côté-client)
   - [Q5 — Capture Wireshark + accès FQDN](#q5--capture-wireshark--accès-fqdn)
   - [Q6 — ping srv-web.galcosmetic.fr](#q6--ping-srv-webgalcosmeticfr)
   - [Q7 — ping -a 192.168.0.3](#q7--ping--a-192168-03)
6. [Mission 6 — Créer des alias (CNAME)](#mission-6--créer-des-alias-cname)
   - [Q1 — Alias `www` et `spike`](#q1--alias-www-et-spike)
   - [Analyse Wireshark des alias](#analyse-wireshark-des-alias)
7. [Mission 7 — Analyser le fichier de configuration DNS](#mission-7--analyser-le-fichier-de-configuration-dns)
8. [Mission 8 — Serveurs racine](#mission-8--serveurs-racine)
9. [Mission 9 — Définir une redirection](#mission-9--définir-une-redirection)
10. [Mission 11 — Louer un nom de domaine](#mission-11--louer-un-nom-de-domaine)
11. [Mission 12 — Identifier les adresses IP de serveurs (Linux)](#mission-12--identifier-les-adresses-ip-de-serveurs-linux)
12. [Annexes — Explications théoriques](#annexes--explications-théoriques)

---

## Schéma réseau du TP

| Machine | Rôle | Adresse IP |
|---|---|---|
| srv-win (Windows Server) | Serveur DNS + DHCP | 192.168.0.1 |
| srv-web (Debian) | Serveur Web (Nginx) | 192.168.0.3 |
| Client | Windows 11 | DHCP (192.168.0.x) |
| Routeur/Box | Passerelle | 172.20.10.1 |

- **Domaine DNS :** `galcosmetic.fr`
- **FQDN serveur web :** `srv-web.galcosmetic.fr`

---

## Mission 1 — Préparer le serveur Windows

### Q1 — Renommer le serveur en `srv-win`

Via le **Gestionnaire de serveur** → Serveur local → clic sur le nom de l'ordinateur → **Modifier** → saisir `srv-win`.

![Page 4 — Renommer le serveur](images/pages/page_04.png)

Vérification dans l'invite de commandes :
```cmd
hostname
```
Résultat attendu : `srv-win`

![Page 5 — Vérification hostname](images/pages/page_05.png)

---

### Q2 — Installer le rôle serveur DNS

**Gestionnaire de serveur** → Gérer → **Ajouter des rôles et des fonctionnalités** → Type : *Installation basée sur un rôle* → Sélectionner le serveur → Cocher **Serveur DNS**.

![Page 6 — Assistant ajout de rôles](images/pages/page_06.png)

![Page 7 — Sélection du rôle DNS](images/pages/page_07.png)

![Page 8 — Ajout des fonctionnalités DNS](images/pages/page_08.png)

Cliquer sur **Redémarrer automatiquement** puis **Installer**.

![Page 9 — Installation en cours](images/pages/page_09.png)

Vérification : le rôle DNS doit apparaître en **vert** dans le tableau de bord.

![Page 10 — Vérification du rôle DNS actif](images/pages/page_10.png)

---

### Q4 — Ajouter l'option DNS au service DHCP

Ouvrir la console **DHCP** → IPv4 → Étendue → **Options d'étendue** → clic droit → Configurer les options…

Ajouter :
- **Option 006 – Serveurs DNS** → saisir `192.168.0.1` (et `8.8.8.8` en secondaire)
- **Option 003 – Routeur** → saisir `172.20.10.1`

![Page 11 — Console DHCP](images/pages/page_11.png)

![Page 12 — Options d'étendue DHCP](images/pages/page_12.png)

![Page 13 — Configuration option 006 Serveurs DNS](images/pages/page_13.png)

![Page 14 — Résultat options DHCP configurées](images/pages/page_14.png)

---

### Q5 — Renouveler l'adresse IP sur le client Windows 11

Sur le client Windows 11, dans une invite de commandes :
```cmd
ipconfig /renew
ipconfig /all
```

![Page 15 — ipconfig /renew et /all](images/pages/page_15.png)

✅ La configuration IP reçue du serveur DHCP doit inclure le serveur DNS `192.168.0.1`.

---

## Mission 2 — Préparer le serveur Web

### Q1 — Identifier l'adresse IP du serveur Web (DHCP)

Sur le serveur Debian, utiliser les commandes suivantes :

```bash
ip a              # Affiche les interfaces réseau et leurs adresses
cat /etc/resolv.conf   # Affiche les serveurs DNS configurés
ip r              # Affiche la table de routage et la passerelle
```

![Page 16 — Commandes ip a, resolv.conf, ip r](images/pages/page_16.png)

L'interface active est **eth1**, avec l'adresse dynamique `192.168.0.11`.

---

### Q2 — Configurer l'adresse IP statique du serveur Web

Via l'interface graphique Debian : Paramètres réseau → eth1 → Engrenage → onglet **IPv4** → passer en **Manuel**.

Saisir :
- **Adresse :** `192.168.0.3`
- **Masque :** `255.255.255.0`
- **Passerelle :** `192.168.0.1`
- **DNS :** `192.168.0.1,8.8.8.8`

![Page 18 — Passage en IP statique (Debian)](images/pages/page_18.png)

![Page 19 — Configuration IP statique appliquée](images/pages/page_19.png)

Vérification avec `ip a` → l'adresse `192.168.0.3` doit s'afficher.

---

## Mission 3 — Tester le fonctionnement du serveur Web

### Q1 — Ping vers le serveur Web

Depuis le client Windows 11 :
```cmd
ping 192.168.0.3
```

![Page 20 — Ping 192.168.0.3 réussi](images/pages/page_20.png)

✅ 4 paquets envoyés, 0 perdus → communication opérationnelle.

---

### Q2 — Accès via navigateur (IP)

Dans un navigateur, saisir : `http://192.168.0.3`

![Page 21 — Page web accessible via IP](images/pages/page_21.png)

> Note : la page d'accueil est personnalisée (Nginx + HTML custom).

---

### Q3 — Capture Wireshark port 53

Ouvrir **Wireshark** → sélectionner l'interface Ethernet → appliquer le filtre `port 53` → lancer la capture.

![Page 21 — Wireshark filtre port 53](images/pages/page_21.png)

#### Partie a — Accès via FQDN

Saisir dans le navigateur : `http://srv-web.galcosmetic.fr`

→ Erreur attendue (la résolution DNS n'est pas encore configurée).

![Page 22 — Erreur DNS FQDN non résolu](images/pages/page_22.png)

#### Partie b — Repérer la 1ère trame DNS query

Dans la liste de trames, identifier la requête `Standard query A srv-web.galcosmetic.fr`.

![Page 23 — Trames DNS dans Wireshark](images/pages/page_23.png)

#### Partie c — Appliquer un filtre sur la Transaction ID

Clic droit sur la trame → *Domain Name System* → *Transaction ID* → **Appliquer comme un filtre > Sélectionné**.

#### Partie d — Observer les trames filtrées

Seules les trames DNS pour `srv-web.galcosmetic.fr` sont visibles.

#### Partie e — Port 53

> Le **port 53** est le port standard du service DNS, utilisé aussi bien côté serveur que côté client (UDP principalement, TCP pour les transferts de zone).

---

## Mission 4 — Configurer le service DNS

### Q1 — Zone de recherche directe `galcosmetic.fr`

**Gestionnaire de serveur** → Outils → **DNS** → clic droit sur *Zones de recherche directes* → Nouvelle zone…

Paramètres :
- **Type :** Zone principale
- **Nom :** `galcosmetic.fr`
- **Fichier :** `galcosmetic.fr.dns` (créer automatiquement)
- **Mise à jour dynamique :** Autoriser les deux (sécurisées et non sécurisées)

![Page 25 — Console DNS, nouvelle zone directe](images/pages/page_25.png)

![Page 26 — Nom de zone galcosmetic.fr](images/pages/page_26.png)

![Page 27 — Fichier zone et mise à jour dynamique](images/pages/page_27.png)

![Page 28 — Résumé et confirmation zone directe](images/pages/page_28.png)

---

### Q2 — Zone de recherche inversée `192.168.0`

Clic droit sur *Zones de recherche inversée* → Nouvelle zone…

Paramètres :
- **Type :** Zone principale
- **Réseau :** `192.168.0`
- **Fichier :** `0.168.192.in-addr.arpa.dns` (créer automatiquement)

![Page 29 — Type de zone inversée IPv4](images/pages/page_29.png)

![Page 30 — ID réseau 192.168.0](images/pages/page_30.png)

![Page 31 — Résumé zone inversée](images/pages/page_31.png)

---

### Q3 — Rôles des zones, SOA et NS

> Voir [Annexes — Explications théoriques](#annexes--explications-théoriques)

---

## Mission 5 — Créer des hôtes et tester leur fonctionnement

### Q1 — Créer les hôtes des serveurs Web

Dans la console DNS → zone `galcosmetic.fr` → clic droit → **Nouvel hôte (A ou AAAA)…**

Saisir :
- **Nom :** `srv-web`
- **FQDN :** `srv-web.galcosmetic.fr`
- **Adresse IP :** `192.168.0.3`
- ✅ *Créer un pointeur d'enregistrement PTR associé*

![Page 33 — Création de l'hôte srv-web](images/pages/page_33.png)

Message de confirmation → `L'enregistrement d'hôte srv-web.galcosmetic.fr a été créé correctement.`

---

### Q2 — FQDN et PTR

> Voir [Annexes — Explications théoriques](#annexes--explications-théoriques)

---

### Q3 — nslookup côté serveur

```cmd
nslookup srv-web.galcosmetic.fr
```

![Page 35 — nslookup côté serveur](images/pages/page_35.png)

---

### Q4 — nslookup côté client

```cmd
nslookup srv-web.galcosmetic.fr
```

Résultat : le serveur DNS `192.168.0.1` résout `srv-web.galcosmetic.fr` → `192.168.0.3`

![Page 36 — nslookup côté client Windows 11](images/pages/page_36.png)

---

### Q5 — Capture Wireshark + accès FQDN

#### Partie a — Démarrer la capture (port 53)

![Page 36 — Wireshark filtre port 53 actif](images/pages/page_36.png)

#### Partie b — Accéder au serveur Web via FQDN

URL : `http://srv-web.galcosmetic.fr` → la page s'affiche correctement.

#### Partie c — Filtrer les trames de la requête

Stopper la capture → clic droit sur la trame → *Appliquer comme un filtre > Sélectionné*.

![Page 37 — Wireshark trame DNS galcosmetic.fr](images/pages/page_37.png)

#### Partie d — Analyse du champ Answers

La trame de réponse indique :
- **Nom :** `srv-web.galcosmetic.fr`
- **Type :** A (Host Address)
- **Classe :** IN (0x0001)
- **Adresse IP :** `192.168.0.3`

![Page 38 — Wireshark champ Answers](images/pages/page_38.png)

---

### Q6 — ping srv-web.galcosmetic.fr

```cmd
ping srv-web.galcosmetic.fr
```

![Page 38 — Ping FQDN résolu](images/pages/page_38.png)

✅ La résolution DNS est valide, communication opérationnelle.

---

### Q7 — ping -a 192.168.0.3

```cmd
ping -a 192.168.0.3
```

![Page 39 — Ping -a résolution inverse](images/pages/page_39.png)

La commande résout l'adresse IP en nom grâce à la **zone inversée** et à l'**enregistrement PTR** créé pour `srv-web.galcosmetic.fr`.

---

## Mission 6 — Créer des alias (CNAME)

### Q1 — Alias `www` et `spike`

Dans la console DNS → zone `galcosmetic.fr` → clic droit → **Nouvel alias (CNAME)…**

Pour **www** :
- Alias : `www`
- FQDN cible : `srv-web.galcosmetic.fr`

Pour **spike** :
- Alias : `spike`
- FQDN cible : `srv-web.galcosmetic.fr`

![Page 39 — Création alias CNAME www](images/pages/page_39.png)

![Page 40 — Alias www créé dans la zone DNS](images/pages/page_40.png)

![Page 40 — Création alias CNAME spike](images/pages/page_40.png)

![Page 41 — Les deux alias www et spike dans la zone](images/pages/page_41.png)

---

### Analyse Wireshark des alias

Accès à `http://www.galcosmetic.fr` → navigateur OK → Wireshark confirme la résolution CNAME.

Champ **Answers** pour `www` :
```
www.galcosmetic.fr: type CNAME, class IN, cname srv-web.galcosmetic.fr
  Name: www.galcosmetic.fr
  Type: CNAME (5) (Canonical NAME for an alias)
  Class: IN (0x0001)
  TTL: 3600 (1 hour)
  CNAME: srv-web.galcosmetic.fr
```

![Page 41 — Wireshark CNAME www](images/pages/page_41.png)

Champ **Answers** pour `spike` :
```
spike.galcosmetic.fr: type CNAME, class IN, cname srv-web.galcosmetic.fr
```

![Page 42 — Wireshark CNAME spike](images/pages/page_42.png)

---

## Mission 7 — Analyser le fichier de configuration DNS

Chemin du fichier : `C:\Windows\System32\dns\galcosmetic.fr.dns`

![Page 43 — Dossier DNS avec galcosmetic.fr.dns](images/pages/page_43.png)

Contenu du fichier et interprétation :

```dns
; Database file galcosmetic.fr.dns for Default zone scope in zone galcosmetic.fr.
;   Zone version: 10

@   IN  SOA  server-win. hostmaster. (
              10        ; serial number
             900        ; refresh
             600        ; retry
           86400        ; expire
            3600 )      ; default TTL

; Zone NS records
@           NS    server-win.

; Zone records
spike       CNAME srv-web.galcosmetic.fr.
srv-web     A     192.168.0.3
www         CNAME srv-web.galcosmetic.fr.
```

| Ligne | Signification |
|---|---|
| `SOA` | Start of Authority — numéro de série, délais de synchronisation |
| `NS` | Name Server — serveur DNS autoritaire du domaine |
| `A` | Enregistrement hôte → associe un nom à une adresse IPv4 |
| `CNAME` | Alias canonique → pointe vers le FQDN d'un hôte existant |

---

## Mission 8 — Serveurs racine

Via la console DNS → clic droit sur le serveur → Propriétés → onglet **Indications de racine**.

On y trouve les 13 serveurs racine (A à M.ROOT-SERVERS.NET) avec leurs adresses IP.

![Page 44 — Indications de racine](images/pages/page_44.png)

> Voir [Annexes — Explications théoriques](#annexes--explications-théoriques) pour l'utilité des serveurs racine.

---

## Mission 9 — Définir une redirection

Dans la console DNS → **Redirecteurs** → double-clic → **Modifier** → saisir l'adresse IP du routeur.

Dans ce TP, l'adresse du routeur est `192.168.0.45` (SRV-MARLON-AD02).

![Page 44 — Accès aux redirecteurs DNS](images/pages/page_44.png)

![Page 45 — Configuration du redirecteur](images/pages/page_45.png)

✅ Lorsque le serveur DNS local ne peut pas résoudre un nom, il transfère la requête vers le redirecteur configuré.

---

## Mission 11 — Louer un nom de domaine

Comparatif entre trois fournisseurs de noms de domaine :

| Fournisseur | Prix | Services | Intérêt |
|---|---|---|---|
| **OVHcloud** | Compétitif (.fr/.com), remises 1re année | DNS inclus, hébergement, mail, SSL au même endroit | Bon rapport qualité/prix pour une PME française |
| **Gandi** | Correct à l'achat, renouvellements parfois élevés | Registrar « pur », DNS complet, hébergement séparé possible | Intéressant techniquement, moins avantageux financièrement |
| **IONOS** | Très fortes promos 1re année, prix en hausse ensuite | Packs domaine + hébergement + e-mail, SSL inclus | Bien pour démarrer à petit prix, attention aux renouvellements |

![Page 46 — Tableau comparatif fournisseurs](images/pages/page_46.png)

---

## Mission 12 — Identifier les adresses IP de serveurs (Linux)

La commande `host` (Linux uniquement) permet d'interroger le DNS.

Syntaxe :
```bash
host -t <type> <nom_à_chercher> [IP_serveur_DNS]
```

### Partie A — Serveurs DNS (enregistrements NS)

```bash
host -t NS openclassrooms.fr
# openclassrooms.fr name server ns-59-b.gandi.net.
# openclassrooms.fr name server ns-93-c.gandi.net.
# openclassrooms.fr name server ns-156-a.gandi.net.

host -t NS mit.edu
# mit.edu name server asia1.akam.net.
# ...
```

![Page 47 — Commandes host -t NS](images/pages/page_47.png)

### Partie B — Adresses IP (enregistrements A)

```bash
host -t A amazon.com
# amazon.com has address 98.82.161.185
# amazon.com has address 98.87.170.74
# amazon.com has address 98.87.170.71

host -t A debian.org
# debian.org has address 151.101.2.132
# ...

host -t A www.galcosmetic.fr
# www.galcosmetic.fr is an alias for srv-web.galcosmetic.fr.
# srv-web.galcosmetic.fr has address 192.168.0.3
```

![Page 47 — Commandes host -t A](images/pages/page_47.png)

![Page 48 — Commandes host -t A (suite)](images/pages/page_48.png)

---

## Annexes — Explications théoriques

### Zone directe et zone inversée

**Zone directe** — traduit un nom de domaine en adresse IP.  
Exemple : `srv-web.galcosmetic.fr` → `192.168.0.3`

**Zone inversée** — fait l'opération inverse : traduit une adresse IP en nom de domaine.  
Exemple : `192.168.0.3` → `srv-web.galcosmetic.fr`  
Elle utilise les enregistrements **PTR** et permet des commandes comme `ping -a 192.168.0.3`.

---

### SOA (Start Of Authority)

L'enregistrement SOA est la carte d'identité d'une zone DNS. Il contient :
- Le serveur DNS principal de la zone
- L'adresse e-mail de l'administrateur (sous forme DNS)
- Le numéro de série (incrémenté à chaque modification)
- Les délais de rafraîchissement, de réessai, d'expiration et le TTL par défaut

Les serveurs DNS secondaires utilisent le SOA pour savoir s'ils doivent se resynchroniser.

---

### NS (Name Server)

L'enregistrement NS liste les serveurs DNS **faisant autorité** pour le domaine. Quand un autre serveur DNS cherche `galcosmetic.fr`, il consulte les NS pour savoir à qui s'adresser.

---

### FQDN (Fully Qualified Domain Name)

Un FQDN est le nom complet et unique d'une machine dans le DNS.  
Exemple : `srv-web.galcosmetic.fr.` (le point final implicite représente la racine)

Il est constitué de : `nom_hôte` + `.` + `domaine` + `.` + `TLD` + `.` (racine)

---

### PTR (Pointer Record)

Un enregistrement PTR est utilisé pour la **recherche inversée** : il associe une adresse IP à un nom de domaine. C'est l'inverse d'un enregistrement A.  
Il réside dans la zone inversée (ex. `0.168.192.in-addr.arpa`).

---

### Serveurs racine

Les serveurs racine sont les 13 serveurs DNS au sommet de la hiérarchie DNS mondiale (A à M.ROOT-SERVERS.NET). Ils indiquent vers quels serveurs TLD (`.com`, `.fr`, etc.) rediriger une requête lorsqu'aucun redirecteur local ne peut la résoudre.

**La racine DNS est représentée par le point `.`** (implicite à la fin de tout FQDN complet).

---

*Documentation réalisée dans le cadre du BTS SIO 1 — Lycée/SISR — Reynaud Marlon*