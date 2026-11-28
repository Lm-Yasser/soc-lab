# Cinq risques identifiés et leurs protections

Contrairement à une liste générique de bonnes pratiques, les cinq risques ci-dessous ont tous été **réellement rencontrés ou testés** au cours de ce laboratoire. C'est volontaire : un risque observé concrètement, avec sa preuve et sa correction, vaut mieux qu'une liste théorique recopiée.

## 1. Modification accidentelle d'une GPO par défaut

**Ce qui s'est passé** : en configurant la politique d'audit (section 7), les 3 premiers réglages ont été faits par erreur directement dans `Default Domain Controllers Policy` au lieu d'une GPO dédiée.

**Pourquoi c'est un risque** : `Default Domain Controllers Policy` et `Default Domain Policy` doivent rester un état de référence stable, documenté par Microsoft. Les modifier directement rend impossible de savoir plus tard ce qui a été changé par rapport à l'état d'origine, complique tout dépannage futur, et peut affecter l'ensemble des contrôleurs de domaine sans qu'on s'en rende compte.

**Protection appliquée** : les réglages ont été annulés dans la GPO par défaut, puis recréés dans une GPO séparée et dédiée (`GPO-Audit-Securite-DC`). Règle retenue pour la suite du projet : ne jamais éditer une GPO par défaut, toujours créer un objet GPO séparé pour toute personnalisation.

## 2. Absence de politique de verrouillage de compte

**Ce qui s'est passé** : lors du test de la politique d'audit, plusieurs tentatives de connexion avec un mauvais mot de passe sur `imane.tazi` ont été possibles sans qu'aucun mécanisme ne bloque le compte, ni ne ralentisse les essais suivants.

**Pourquoi c'est un risque** : sans limite sur le nombre d'échecs de connexion, un attaquant (ou un script) peut tenter un nombre illimité de mots de passe sur un compte (attaque par force brute), sans autre conséquence que des lignes dans le journal de sécurité.

**Protection à appliquer** : configurer une stratégie de verrouillage de compte (`Seuil de verrouillage du compte`, `Durée de verrouillage`) dans la politique de mots de passe du domaine — **non encore fait dans ce lab**, identifié ici comme point ouvert pour une itération future.

## 3. Compte administrateur utilisé comme compte de connexion quotidien

**Pourquoi c'est un risque** : si le compte utilisé pour naviguer, lire des e-mails ou ouvrir des documents est aussi celui qui a tous les droits sur le domaine, la moindre compromission (phishing, malware) donne immédiatement un accès total à l'attaquant — c'est l'un des scénarios de compromission de domaine les plus fréquents en entreprise réelle.

**Protection appliquée** : séparation stricte dès la conception du lab entre les comptes standards (`prenom.nom`) et le compte administratif (`adm.youssef.idrissi`), ce dernier réservé aux seules tâches d'administration (jonction de machines, gestion de groupes privilégiés). Vérifié à nouveau dans ce lab : seuls `Administrateur` et `adm.youssef.idrissi` sont membres de `Admins du domaine` et `Administrateurs de l'entreprise`.

## 4. Mot de passe en clair dans un fichier ou un script

**Pourquoi c'est un risque** : un mot de passe écrit dans un script, un CSV ou une documentation reste ensuite accessible à quiconque a accès au fichier (dépôt Git, sauvegarde, partage) — bien après que le besoin initial soit passé, et souvent oublié par son auteur.

**Protection appliquée** : le script de création en masse (`Import-Utilisateurs.ps1`) génère un mot de passe temporaire aléatoire **en mémoire**, jamais écrit sur le disque ; le CSV source ne contient aucune colonne mot de passe ; chaque compte créé est forcé à changer son mot de passe à la première connexion. Une recherche par motif sur l'ensemble du dépôt Git a confirmé l'absence de tout secret.

## 5. Paramètres de sécurité « tatoués » donnant un faux sentiment de contrôle

**Ce qui s'est passé** : après désactivation du lien d'une GPO de verrouillage de session et un redémarrage complet de `CLIENT01`, le paramètre est resté actif malgré tout.

**Pourquoi c'est un risque** : les paramètres de la catégorie « Options de sécurité » restent gravés dans la base de sécurité locale même quand la GPO qui les a définis ne s'applique plus. Un administrateur qui croit avoir retiré un paramètre (parce que la GPO est désactivée) peut avoir une fausse impression de l'état réel de la machine — dans un sens comme dans l'autre : un paramètre de sécurité qu'on croit encore actif peut en réalité avoir disparu, ou l'inverse.

**Protection appliquée** : documentation explicite de ce comportement (voir `docs/04-strategies-groupe/01-METHODE-RETOUR-ARRIERE.md`) et réflexe systématique de vérifier l'état réel en local via `secpol.msc` après toute modification d'une GPO touchant les Options de sécurité, plutôt que de se fier uniquement à l'état du lien GPO.
