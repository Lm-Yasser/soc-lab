# Comprendre le DNS dans le laboratoire Active Directory

## 1. Le problème résolu par DNS

Les machines communiquent avec des adresses IP, mais les humains et Active Directory utilisent des noms. DNS effectue notamment cette traduction :

```text
dc01.gtrtech.test → 192.168.84.10
```

DNS peut également publier l'emplacement d'un service, par exemple LDAP ou Kerberos sur un contrôleur de domaine.

## 2. Les cinq éléments à ne pas confondre

### 2.1 Le client DNS de la carte réseau

Chaque machine possède une configuration lui indiquant **à quel serveur DNS poser ses questions**.

Sur `DC01` :

```text
Adresse de la machine : 192.168.84.10
Passerelle : 192.168.84.2
DNS préféré : 192.168.84.10
```

Le champ DNS ne contient pas une réponse. Il contient l'adresse du serveur auquel les questions seront envoyées.

### 2.2 Le rôle Serveur DNS

Le rôle DNS est un service installé dans Windows Server. Il écoute les requêtes et tente d'y répondre. `DC01` joue donc deux rôles : contrôleur de domaine et serveur DNS interne.

### 2.3 La zone DNS

Une zone est la partie de l'espace de noms dont un serveur possède officiellement le contenu. Notre zone est :

```text
gtrtech.test
```

`DC01` est **autoritaire** pour cette zone : il possède les données officielles concernant les noms internes de GTRtech. Il n'est pas autoritaire pour `microsoft.com` ou les autres domaines Internet.

### 2.4 Les enregistrements DNS

Un enregistrement A associe un nom IPv4 à une adresse :

```text
dc01.gtrtech.test → 192.168.84.10
```

Un enregistrement SRV indique où se trouve un service :

```text
_ldap._tcp.dc._msdcs.gtrtech.test
→ serveur dc01.gtrtech.test
→ port 389
```

Active Directory publie notamment des enregistrements SRV pour LDAP, Kerberos et le catalogue global. Les clients les utilisent pour trouver automatiquement un contrôleur de domaine.

### 2.5 Le redirecteur DNS

`DC01` connaît officiellement `gtrtech.test`, mais pas toutes les zones Internet. Nous utilisons :

```text
Redirecteur de DC01 : 192.168.84.2
```

Le redirecteur signifie : « si la question ne concerne pas une zone que tu connais, demande à `192.168.84.2` ».

## 3. Résolution d'un nom interne

```text
CLIENT01
    │ 1. « Quelle est l'IP de dc01.gtrtech.test ? »
    ▼
DNS sur DC01 — 192.168.84.10
    │ 2. Consulte sa zone gtrtech.test
    │ 3. Trouve l'enregistrement A
    ▼
Réponse : 192.168.84.10
```

Le redirecteur n'est pas utilisé, car `DC01` connaît lui-même cette zone.

## 4. Résolution d'un nom externe

```text
CLIENT01
    │ 1. Demande microsoft.com au DNS 192.168.84.10
    ▼
DNS sur DC01
    │ 2. Ne possède pas la zone microsoft.com
    │ 3. Transmet la demande au redirecteur
    ▼
DNS VMware — 192.168.84.2
    │ 4. Obtient la réponse Internet
    ▼
DNS sur DC01
    │ 5. Met temporairement la réponse en cache
    ▼
CLIENT01 reçoit la réponse
```

Le client ne contacte pas directement `192.168.84.2`. Il utilise toujours le DNS du domaine.

## 5. Pourquoi ne pas mettre un DNS public sur les clients

Cette configuration serait incorrecte pour un membre du domaine :

```text
DNS préféré : 192.168.84.10
DNS secondaire : 8.8.8.8
```

Un DNS public connaît `microsoft.com`, mais ne connaît pas :

```text
gtrtech.test
_ldap._tcp.dc._msdcs.gtrtech.test
dc01.gtrtech.test
```

Le client pourrait alors ne plus trouver le domaine, appliquer ses GPO ou s'authentifier correctement. La bonne architecture est :

```text
Clients et serveurs membres → DNS Active Directory
DNS Active Directory → redirecteur externe
```

## 6. Pourquoi le DNS a changé pendant le projet

Avant l'installation du rôle DNS, `DC01` utilisait temporairement `192.168.84.2` pour résoudre Internet et télécharger les mises à jour.

Après la promotion, Windows a installé DNS et créé la zone `gtrtech.test`. Windows utilisait alors `127.0.0.1`, l'adresse de boucle locale qui signifie « cette même machine ».

```text
127.0.0.1 → DC01 lui-même
192.168.84.10 → adresse réseau de DC01
```

Les deux atteignaient le service local. Nous avons choisi `192.168.84.10` pour rendre la configuration explicite et identique à celle que les futurs clients utiliseront.

## 7. Cache DNS

DNS conserve temporairement certaines réponses afin d'accélérer les requêtes suivantes. On peut vider les caches pendant un dépannage :

```powershell
Clear-DnsClientCache
Clear-DnsServerCache -Force
```

Le cache n'est pas la zone : vider le cache ne supprime pas les enregistrements officiels de `gtrtech.test`.

## 8. Délégation et domaine parent

Une délégation confie une partie d'un domaine à un autre serveur DNS.

```text
Zone parent : gtrtech.test
Zone enfant : rabat.gtrtech.test
```

Le DNS parent pourrait indiquer quel autre serveur gère `rabat.gtrtech.test`. Dans notre projet, `gtrtech.test` est la racine d'une nouvelle forêt de laboratoire. Aucun DNS parent interne n'existait pour recevoir une délégation ; l'avertissement de l'assistant était donc normal.

## 9. Configuration finale du laboratoire

| Élément | Valeur | Fonction |
|---|---|---|
| IP de `DC01` | `192.168.84.10` | adresse stable du serveur |
| Passerelle | `192.168.84.2` | sortie via le NAT VMware |
| DNS de la carte | `192.168.84.10` | DC01 interroge son propre DNS |
| Zone interne | `gtrtech.test` | noms officiels du domaine AD |
| Enregistrement A | `dc01.gtrtech.test → 192.168.84.10` | localisation IPv4 du DC |
| SRV LDAP | DC01, port 389 | localisation du service d'annuaire |
| Redirecteur | `192.168.84.2` | résolution des noms externes |
| DNS des futurs clients | `192.168.84.10` | découverte fiable d'AD |

## 10. Tests utiles

```powershell
Get-DnsClientServerAddress -AddressFamily IPv4
Get-DnsServerForwarder
nslookup dc01.gtrtech.test
nslookup -type=SRV _ldap._tcp.dc._msdcs.gtrtech.test
nslookup microsoft.com
```

Résultats attendus :

- les requêtes sont envoyées à `192.168.84.10` ;
- `dc01.gtrtech.test` renvoie `192.168.84.10` ;
- LDAP renvoie `dc01.gtrtech.test` sur le port 389 ;
- les noms Internet sont résolus grâce au redirecteur.

## 11. Sécurité

- ne jamais exposer directement DNS interne ou LDAP à Internet ;
- ne pas configurer un DNS public directement sur un membre du domaine ;
- limiter les transferts de zone aux serveurs autorisés ;
- surveiller les modifications d'enregistrements sensibles ;
- maintenir le serveur corrigé ;
- ajouter plus tard un second DNS/DC pour réduire la dépendance à une seule machine.

