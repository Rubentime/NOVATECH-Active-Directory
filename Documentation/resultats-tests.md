\# Rapport de tests et validation — NOVATECH Active Directory



\## 1. Objectif



Ce document présente les vérifications techniques et fonctionnelles réalisées après le déploiement de l'infrastructure NOVATECH.



Les tests permettent de contrôler le fonctionnement des services, la conformité des configurations, l'application des politiques de sécurité et le respect des autorisations attribuées aux utilisateurs.



\## 2. Environnement de test



| Composant | Configuration |

|---|---|

| Contrôleur de domaine | DC01 |

| Poste client | CLIENT01 |

| Domaine | novatech.local |

| Réseau | 192.168.125.0/24 |

| Compte Finance | fin001 |

| Compte Informatique | it001 |

| Compte de test de sécurité | sec-test01 |

| Virtualisation | VMware Workstation |



\## 3. Critères de validation



Les résultats sont classés selon quatre statuts :



\- \*\*Validé :\*\* résultat conforme aux attentes.

\- \*\*Confirmé :\*\* résultat déclaré conforme lors des manipulations finales.

\- \*\*À vérifier :\*\* validation technique complémentaire nécessaire.

\- \*\*Non testé :\*\* opération non réalisée dans le périmètre actuel.



\## 4. Tests réseau et Active Directory



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T01 | Configuration IP de DC01 | 192.168.125.10/24 | Validé |

| T02 | Configuration IP de CLIENT01 | 192.168.125.20/24 | Validé |

| T03 | Communication client-serveur | Connectivité fonctionnelle | Confirmé |

| T04 | Résolution DNS | Résolution du domaine et de DC01 | Validé |

| T05 | Enregistrements SRV | Enregistrements AD disponibles | Confirmé |

| T06 | Intégration de CLIENT01 | PartOfDomain = True | Validé |

| T07 | Canal sécurisé | True | Validé |

| T08 | Services Active Directory | Services opérationnels | Confirmé |

| T09 | Rôles FSMO | Cinq rôles détenus par DC01 | Confirmé |

| T10 | Diagnostic du domaine | Absence d'erreur critique | Confirmé |



\### Commandes de vérification



```powershell

Get-NetIPConfiguration

Get-ADDomain

Get-ADForest

Test-ComputerSecureChannel -Verbose

netdom query fsmo

dcdiag /q

dcdiag /test:dns

```



\## 5. Tests de gestion des identités



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T11 | Structure des OU | Organisation conforme | Validé |

| T12 | Nombre d'employés | 100 comptes | Validé |

| T13 | Répartition des départements | Six départements | Validé |

| T14 | Activation des comptes | 100 employés activés | Confirmé |

| T15 | Groupes globaux | Six groupes | Validé |

| T16 | Groupes locaux de domaine | Treize groupes | Confirmé |

| T17 | Imbrication AGDLP | Groupes correctement imbriqués | Validé |

| T18 | Appartenances récursives | Effectifs conformes | Confirmé |

| T19 | Accès au groupe Commun | 100 employés | Confirmé |

| T20 | Remédiation des comptes | Comptes réparés et activés | Confirmé |



\### Répartition des employés



| Département | Effectif attendu |

|---|---:|

| Direction | 5 |

| Informatique | 15 |

| Ressources humaines | 10 |

| Finance | 10 |

| Commercial | 25 |

| Production | 35 |

| \*\*Total\*\* | \*\*100\*\* |



Le compte sec-test01 est exclu du décompte des employés, car il est exclusivement destiné aux simulations de sécurité.



\### Commandes de vérification



```powershell

Get-ADOrganizationalUnit -Filter \*

Get-ADUser -Filter \*

Get-ADGroup -Filter \*

Get-ADGroupMember DL\_Finance\_RW

Get-ADGroupMember DL\_Commun\_RW -Recursive

```



\## 6. Tests SMB et NTFS



\### Matrice des autorisations



La matrice suivante représente les permissions attendues par défaut.



| Département | Direction | Informatique | RH | Finance | Commercial | Production | Commun |

|---|---|---|---|---|---|---|---|

| Direction | RW | — | — | — | — | — | RW |

| Informatique | — | RW | — | — | — | — | RW |

| RH | — | — | RW | — | — | — | RW |

| Finance | — | — | — | RW | — | — | RW |

| Commercial | — | — | — | — | RW | — | RW |

| Production | — | — | — | — | — | RW | RW |



Légende :



\- RW : lecture et modification.

\- RO : lecture seule lorsqu'une autorisation spécifique est attribuée.

\- — : accès non autorisé.



Cette matrice décrit la politique d'accès prévue. Les tests fonctionnels détaillés ont principalement porté sur les comptes Finance et Informatique.



\### Résultats des tests fonctionnels



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T21 | Disponibilité des partages | Sept partages | Validé |

| T22 | Access-Based Enumeration | Activée | Validé |

| T23 | Permissions SMB Finance | Conformes | Validé |

| T24 | Permissions NTFS Finance | Conformes | Validé |

| T25 | Accès Finance depuis fin001 | Autorisé | Validé |

| T26 | Création d'un fichier | Autorisée | Validé |

| T27 | Lecture d'un fichier | Autorisée | Validé |

| T28 | Modification d'un fichier | Autorisée | Validé |

| T29 | Suppression d'un fichier | Autorisée | Validé |

| T30 | Accès au partage Commun | Autorisé | Validé |

| T31 | Accès RH depuis Finance | Refusé | Validé |

| T32 | Accès Direction depuis Finance | Refusé | Validé |

| T33 | Accès Informatique depuis Finance | Refusé | Validé |

| T34 | Accès Commercial depuis Finance | Refusé | Validé |

| T35 | Accès Production depuis Finance | Refusé | Validé |

| T36 | Accès départemental Informatique | Autorisé | Confirmé |

| T37 | Accès Finance depuis Informatique sans autorisation | Refusé | Confirmé |

| T38 | Accès temporaire en lecture seule | Lecture autorisée, écriture refusée | Confirmé |



\### Exemple de test fonctionnel



Depuis une session utilisateur Finance :



```powershell

whoami



Set-Content "\\\\DC01\\Finance\\Test-fin001.txt" "Test NOVATECH"



Get-Content "\\\\DC01\\Finance\\Test-fin001.txt"



Add-Content "\\\\DC01\\Finance\\Test-fin001.txt" "Modification autorisée"



Remove-Item "\\\\DC01\\Finance\\Test-fin001.txt"



Get-ChildItem "\\\\DC01\\RH"

```



Les opérations sur le partage Finance sont autorisées, tandis que l'accès au partage RH est refusé.



\## 7. Tests des stratégies de groupe



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T39 | Application des GPO ordinateur | GPO attendues présentes | Validé |

| T40 | Application des GPO utilisateur | GPO attendues présentes | Confirmé |

| T41 | Longueur minimale du mot de passe | 14 caractères | Validé |

| T42 | Complexité du mot de passe | Activée | Validé |

| T43 | Historique des mots de passe | 24 | Validé |

| T44 | Seuil de verrouillage | Cinq échecs | Validé |

| T45 | Durée de verrouillage | 15 minutes | Validé |

| T46 | Pare-feu Windows | Profils activés, Block/Allow | Confirmé |

| T47 | UAC | Activé | Validé |

| T48 | AutoRun et AutoPlay | Désactivés | Confirmé |

| T49 | Sécurité de session | Délai configuré à 600 secondes | Validé |

| T50 | Restriction du panneau de configuration | Accès bloqué pour Finance | Confirmé |

| T51 | Différenciation Informatique | GPO de restrictions non appliquée | Confirmé |

| T52 | Lecteur réseau départemental | S: disponible | Confirmé |

| T53 | Lecteur réseau commun | Z: disponible | Confirmé |



\### Commandes de vérification



```powershell

gpresult /r /scope computer

gpresult /r /scope user

Get-ADDefaultDomainPasswordPolicy

Get-NetFirewallProfile -PolicyStore ActiveStore

net use

```



Les stratégies de groupe ont été vérifiées à partir des paramètres configurés, des résultats PowerShell et des captures réalisées sur CLIENT01.



\## 8. Tests de sécurité et investigation



\### Scénario de simulation



Un compte dédié nommé sec-test01 a été utilisé pour simuler plusieurs échecs d'authentification.



L'objectif était de vérifier le mécanisme de verrouillage des comptes et la capacité à rechercher les événements de sécurité associés.



\### Résultats



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T54 | Création du compte de test | Compte disponible | Validé |

| T55 | Échecs d'authentification | Tentatives refusées | Validé |

| T56 | Verrouillage du compte | LockedOut = True | Validé |

| T57 | Priorité de l'audit avancé | Valeur registre = 1 | Validé |

| T58 | Sous-catégories d'audit | Paramètres actifs | Confirmé |

| T59 | Journalisation de l'incident | Événements disponibles | Confirmé |

| T60 | Recherche des événements | Identification des événements associés | Confirmé |

| T61 | Déverrouillage du compte | LockedOut = False | Confirmé |

| T62 | Désactivation du compte de test | Enabled = False | Confirmé |

| T63 | Contrôle des groupes privilégiés | Absence de privilèges injustifiés | Confirmé |

| T64 | Application de l'audit exclusivement par GPO | Configuration centralisée démontrée | À vérifier |



\### Événements recherchés



| Event ID | Description |

|---|---|

| 4624 | Ouverture de session réussie |

| 4625 | Échec d'ouverture de session |

| 4740 | Verrouillage d'un compte |

| 4768 | Demande de ticket Kerberos TGT |

| 4769 | Demande de ticket de service Kerberos |

| 4771 | Échec de préauthentification Kerberos |

| 4776 | Validation des informations d'identification |



\### Commandes utilisées



```powershell

auditpol /get /category:\*



Search-ADAccount -LockedOut -UsersOnly



Get-WinEvent -FilterHashtable @{

&#x20;   LogName = "Security"

&#x20;   Id = 4740,4771,4776,4625

} -MaxEvents 20



Get-ADUser sec-test01 -Properties Enabled,LockedOut |

Select-Object Name,Enabled,LockedOut

```



Une anomalie de journalisation a été rencontrée lors de la première simulation. Les sous-catégories d'audit ont été corrigées avant de rejouer le scénario.



Les détails de cette anomalie sont disponibles dans le document consacré aux incidents et remédiations.



\## 9. Tests de sauvegarde



| ID | Test | Résultat attendu | Statut |

|---|---|---|---|

| T65 | Windows Server Backup | Fonctionnalité installée | Confirmé |

| T66 | Volume de sauvegarde | Volume E: disponible | Confirmé |

| T67 | Sauvegarde de l'état du système | Version disponible | Confirmé |

| T68 | Sauvegarde des GPO | Fichiers disponibles | Confirmé |

| T69 | Export des objets AD | Fichiers disponibles | Confirmé |

| T70 | Export DNS | Fichiers disponibles | Confirmé |

| T71 | Sauvegarde des ACL NTFS | Fichier disponible | Confirmé |

| T72 | Copie des données partagées | Données sauvegardées | Confirmé |

| T73 | Export des journaux | Fichiers EVTX disponibles localement | Confirmé |

| T74 | Snapshot DC01 | Disponible | Confirmé |

| T75 | Snapshot CLIENT01 | Disponible | Confirmé |

| T76 | Restauration complète du système | Infrastructure récupérée | Non testé |



\### Commandes de vérification



```powershell

Get-WindowsFeature Windows-Server-Backup

Get-Disk

Get-Volume

wbadmin get versions -backupTarget:E:

Get-ChildItem E:\\

```



\## 10. Synthèse des résultats



| Statut | Nombre de tests |

|---|---:|

| Validé | 34 |

| Confirmé | 40 |

| À vérifier | 1 |

| Non testé | 1 |

| \*\*Total\*\* | \*\*76\*\* |



Les résultats confirmés correspondent aux vérifications déclarées conformes lors des manipulations finales et de la collecte des captures.



Les preuves techniques sont regroupées dans le dossier Capture-dEcran, tandis que les rapports et exports techniques sélectionnés sont disponibles dans les dossiers Configurations et Tests.



\## 11. Points de contrôle complémentaires



Deux opérations restent nécessaires pour renforcer le niveau de validation de l'infrastructure :



\- Démontrer l'application centralisée des paramètres d'audit indépendamment des corrections locales effectuées avec auditpol.

\- Réaliser une restauration complète du contrôleur de domaine dans un environnement isolé.



Une campagne de tests plus exhaustive pourrait également couvrir chaque département, l'ensemble des combinaisons d'autorisations et différents scénarios de défaillance.



\## 12. Conclusion



Les vérifications réalisées montrent que les principaux composants de l'infrastructure NOVATECH sont opérationnels dans le périmètre du laboratoire.



La gestion centralisée des identités, l'intégration au domaine, les permissions réseau, les stratégies de groupe, les mécanismes de sécurité et les sauvegardes ont fait l'objet de contrôles techniques et fonctionnels.



Les anomalies rencontrées pendant le déploiement ont été traitées et documentées.



L'infrastructure constitue une base fonctionnelle pour de futurs projets de supervision, de sécurisation Active Directory et d'investigation d'incidents.

