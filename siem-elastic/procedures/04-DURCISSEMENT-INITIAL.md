# Durcissement initial de SIEM01

## Objectif

Réduire la surface d'attaque de `SIEM01` avant d'y installer les services Elastic, tout en conservant un accès d'administration sûr depuis le réseau du laboratoire.

## État initial observé

Le pare-feu UFW était inactif. Les seuls services réseau visibles étaient le résolveur DNS et Chrony sur la boucle locale, ainsi que SSH sur le port `22` de toutes les interfaces.

La configuration SSH effective acceptait les mots de passe, autorisait six essais et activait le transfert X11.

## Pare-feu UFW

Les politiques suivantes ont été appliquées :

- refuser par défaut les connexions entrantes ;
- autoriser par défaut les connexions sortantes ;
- autoriser le port `22/TCP` uniquement depuis `192.168.84.0/24` ;
- conserver la journalisation UFW au niveau faible.

La règle SSH a été créée et vérifiée avant l'activation du pare-feu. Une seconde connexion SSH a ensuite été ouverte sans fermer la première afin d'éviter tout verrouillage accidentel.

Les futurs ports Elastic resteront bloqués tant que leur besoin et leur source autorisée ne seront pas définis.

## Authentification SSH par clé

Une paire Ed25519 a été créée sur le poste Windows de Yasser :

- la clé privée reste exclusivement sur Windows et est protégée par une phrase secrète ;
- seule la clé publique a été copiée dans `/home/yasser/.ssh/authorized_keys` sur `SIEM01` ;
- les permissions du dossier `.ssh` et du fichier `authorized_keys` ont été limitées à leur propriétaire.

Lors d'une connexion, le client signe les données propres à la session avec la clé privée. Le serveur vérifie cette signature avec la clé publique autorisée. La clé privée et sa phrase secrète ne sont jamais transmises au serveur.

## Configuration SSH durcie

Le fichier `/etc/ssh/sshd_config.d/00-pfa-hardening.conf` contient :

```text
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PubkeyAuthentication yes
MaxAuthTries 3
X11Forwarding no
AllowUsers yasser
```

La syntaxe a été validée avec `sshd -t` avant le rechargement du service. La configuration effective a ensuite été contrôlée avec `sshd -T`.

## Tests de validation

- une nouvelle connexion utilisant uniquement la clé publique a réussi ;
- une connexion forçant l'authentification par mot de passe a été refusée ;
- UFW est actif avec une seule autorisation entrante pour SSH depuis `VMnet8` ;
- les paramètres SSH effectifs correspondent au fichier de durcissement.

![Validation du pare-feu UFW et du durcissement SSH](../../captures/siem/2026-07-16_siem_0108_durcissement-ufw-ssh.png)

## Précautions

La clé privée, sa phrase secrète et les fichiers contenant des secrets ne doivent jamais être copiés dans ce dépôt Git, le rapport ou une capture d'écran.

## État

Durcissement initial du pare-feu et de l'administration SSH validé. Les règles UFW propres à Elastic seront ajoutées au moment de l'exposition contrôlée de ses services.
