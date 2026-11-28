# Étape 1 — Créer la machine virtuelle `DC01`

## Objectif

Créer et installer le futur serveur Active Directory sans encore ajouter le rôle AD DS.

À la fin de cette étape, nous devons avoir un Windows Server propre, nommé `DC01`, connecté au réseau NAT VMware et possédant une adresse IP stable.

## Concept : pourquoi préparer le serveur avant AD DS ?

Un contrôleur de domaine est un composant central. Son nom, son adresse IP, son DNS, son heure et ses mises à jour doivent être corrects **avant** sa promotion. Changer ces éléments sans préparation après la création du domaine rend le dépannage plus difficile.

## Paramètres de la VM

| Paramètre | Valeur |
|---|---|
| Nom | `DC01` |
| Type | Windows Server 64 bits correspondant à l'ISO |
| Processeurs | 1 processeur virtuel, 2 cœurs |
| RAM | 4 Go, soit 4096 Mo |
| Réseau | NAT / VMnet8 |
| Contrôleur disque | valeur recommandée par VMware |
| Taille maximale | 40 Go |
| Allocation | extensible, ne pas préallouer |
| Firmware | UEFI si proposé |
| Emplacement | dossier dédié sur le SSD `C:` |

## A. Relever le réseau NAT avant la création

Dans VMware Workstation :

1. ouvrir **Edit > Virtual Network Editor** ;
2. sélectionner `VMnet8` ;
3. confirmer que son type est **NAT** ;
4. noter les valeurs **Subnet IP** et **Subnet mask** ;
5. ouvrir **NAT Settings** et noter l'adresse de la passerelle ;
6. ouvrir **DHCP Settings** et noter la plage distribuée automatiquement ;
7. ne modifier aucune valeur pour le moment.

Ces informations permettront de choisir une IP fixe située dans le même sous-réseau mais, si possible, en dehors de la plage DHCP.

## B. Créer `DC01`

1. Dans VMware, choisir **Create a New Virtual Machine**.
2. Choisir le mode **Custom/Advanced** s'il est disponible afin de contrôler les paramètres.
3. Conserver la compatibilité matérielle proposée par VMware.
4. Sélectionner l'ISO officielle de Windows Server.
5. Si VMware propose une installation automatique avec mot de passe prérempli, choisir l'installation manuelle lorsque l'option existe. Cela permet de voir et comprendre chaque étape.
6. Sélectionner le système Windows Server 64 bits correspondant à l'ISO.
7. Donner à la VM le nom `DC01`.
8. Choisir un dossier sur le SSD, par exemple `C:\VMs\ActiveDirectory\DC01`.
9. Attribuer 1 processeur et 2 cœurs.
10. Attribuer 4096 Mo de RAM. Cette valeur correspond à la recommandation pratique pour l'installation avec interface graphique tout en laissant assez de mémoire à l'hôte.
11. Sélectionner **NAT** comme connexion réseau.
12. Conserver les types de contrôleur recommandés par VMware.
13. Créer un nouveau disque virtuel extensible de 40 Go. Microsoft indique 32 Go comme minimum absolu pour Windows Server ; 40 Go donnent une marge raisonnable pour l'interface graphique, AD DS et les mises à jour.
14. Ne pas sélectionner l'allocation immédiate de tout l'espace disque.
15. Conserver le disque dans le dossier de la VM.
16. Ouvrir **Customize Hardware** avant de terminer.
17. Vérifier l'ISO, la RAM, le CPU et le réseau NAT.
18. Désactiver les périphériques inutilisés uniquement si leur rôle est compris ; sinon les conserver pour le moment.
19. Terminer la création sans encore prendre d'instantané.

## C. Installer Windows Server

1. Démarrer la VM.
2. Choisir la langue et le clavier adaptés.
3. Choisir l'édition avec **Desktop Experience / Expérience utilisateur** pour disposer de l'interface graphique.
4. Ne pas choisir Server Core pour ce premier apprentissage.
5. Choisir une installation personnalisée sur l'espace non alloué.
6. Laisser l'installateur créer les partitions nécessaires.
7. Définir un mot de passe administrateur **unique au laboratoire**.
8. Ne jamais écrire ce mot de passe dans ce dépôt ou dans une capture d'écran.
9. Ouvrir une première session après le redémarrage.

## D. Préparation après installation

Ne pas installer AD DS immédiatement. Effectuer d'abord :

1. l'installation de VMware Tools ;
2. les mises à jour Windows ;
3. la vérification de la date, de l'heure et du fuseau horaire ;
4. le renommage du serveur en `DC01` ;
5. un redémarrage ;
6. la configuration de l'IP fixe après calcul avec les informations de VMnet8 ;
7. les tests de réseau et de résolution DNS ;
8. le contrôle de l'espace libre sur le SSD hôte ;
9. un instantané intitulé `DC01-avant-ADDS`.

## Point d'arrêt obligatoire

S'arrêter après avoir relevé les informations de `VMnet8` et créé la VM, ou au plus tard après la première ouverture de session Windows Server.

Avant la configuration IP et AD DS, enregistrer les informations suivantes :

```text
Version/édition de Windows Server :
Chemin de la VM sur C: :
VMnet8 Subnet IP :
VMnet8 Subnet mask :
VMnet8 Gateway IP :
VMnet8 DHCP start/end :
Espace libre restant sur C: :
```

## Erreurs à éviter

- choisir le mode réseau Bridged sans raison ;
- installer la VM sur le HDD `E:` ;
- préallouer les 40 Go ;
- donner plus de 4 Go de RAM à `DC01` sur cet hôte ;
- utiliser un mot de passe personnel déjà utilisé ailleurs ;
- installer immédiatement AD DS sans vérifier le réseau ;
- configurer comme DNS permanent un serveur public sur la carte réseau du futur DC ;
- publier une capture contenant un mot de passe ou une clé de produit.

## Critère de réussite

La création ne sera cochée dans `PROGRESSION.md` qu'après vérification des paramètres de la VM. L'installation ne sera cochée qu'après démarrage correct de Windows Server et contrôle de sa configuration.
