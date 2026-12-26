\# NOVATECH — Infrastructure Active Directory



\## Présentation



Ce projet consiste à déployer, administrer et sécuriser une infrastructure Active Directory pour une entreprise fictive de 100 employés répartis dans six départements.



L'objectif est de reproduire un environnement informatique d'entreprise dans un laboratoire virtualisé, en mettant en pratique l'administration Windows Server, la gestion centralisée des identités, l'automatisation PowerShell et la sécurité des systèmes.



Le projet couvre également les tests fonctionnels, la journalisation des événements de sécurité et la sauvegarde de l'infrastructure.



\## Architecture



!\[Architecture NOVATECH](Architecture/NOVATECH-AD-Architecture.png)



L'infrastructure repose sur deux machines virtuelles hébergées dans VMware Workstation.



| Machine | Système | Adresse IP | Fonction |

|---|---|---|---|

| DC01 | Windows Server 2022 | 192.168.125.10 | Contrôleur de domaine, DNS, serveur de fichiers |

| CLIENT01 | Windows 11 Pro | 192.168.125.20 | Poste utilisateur intégré au domaine |



\- Domaine : `novatech.local`

\- Nom NetBIOS : `NOVATECH`

\- Réseau : `192.168.125.0/24`

\- Mode réseau : Host-only

\- Virtualisation : VMware Workstation



\## Organisation de l'entreprise



| Département | Effectif |

|---|---:|

| Direction | 5 |

| Informatique | 15 |

| Ressources humaines | 10 |

| Finance | 10 |

| Commercial | 25 |

| Production | 35 |

| \*\*Total\*\* | \*\*100\*\* |



\## Réalisations techniques



\### Administration Active Directory



\- Installation et configuration des services AD DS et DNS.

\- Création d'une forêt et d'un domaine Active Directory.

\- Organisation des ressources à l'aide d'unités organisationnelles.

\- Création et administration des groupes de sécurité.

\- Intégration d'un poste Windows 11 au domaine.

\- Vérification du canal sécurisé et des services du contrôleur de domaine.



\### Automatisation PowerShell



Le provisionnement des utilisateurs repose sur un fichier CSV contenant les informations de 100 employés fictifs.



Plusieurs scripts ont été développés pour automatiser la génération des données, la création des comptes, leur affectation aux groupes et la configuration des permissions.



| Script | Description |

|---|---|

| Generate-Employees.ps1 | Génération des données utilisateurs |

| Import-ADUsers.ps1 | Importation des utilisateurs dans Active Directory |

| Repair-ADUsers.ps1 | Remédiation des comptes partiellement provisionnés |

| Set-FilePermissions.ps1 | Configuration des permissions NTFS |



\### Gestion des accès



Les permissions sont organisées selon le modèle AGDLP :



```text

Accounts

&#x20;   ↓

Global Groups

&#x20;   ↓

Domain Local Groups

&#x20;   ↓

Permissions

```



Chaque département dispose de groupes de sécurité dédiés permettant de distinguer les accès en lecture seule et en modification.



Sept partages réseau ont été configurés : un espace par département et un espace commun.



Les permissions SMB et NTFS permettent de cloisonner les ressources et d'appliquer le principe du moindre privilège.



\### Stratégies de groupe



| GPO | Fonction |

|---|---|

| GPO\_NOVATECH\_Account\_Security | Politique de mot de passe et verrouillage des comptes |

| GPO\_NOVATECH\_Workstation\_Security | Durcissement des postes de travail |

| GPO\_NOVATECH\_User\_Security | Sécurisation des sessions utilisateurs |

| GPO\_NOVATECH\_User\_Restrictions | Restrictions de certaines fonctionnalités Windows |

| GPO\_NOVATECH\_Network\_Drives | Configuration des lecteurs réseau |

| GPO\_NOVATECH\_DC\_Audit | Configuration de l'audit du contrôleur de domaine |



\### Sécurité et investigation



Plusieurs mesures de sécurité ont été mises en place :



\- Longueur minimale des mots de passe de 14 caractères.

\- Historique de 24 mots de passe.

\- Verrouillage après cinq échecs d'authentification.

\- Durée de verrouillage de 15 minutes.

\- Verrouillage automatique des sessions après dix minutes d'inactivité.

\- Configuration du pare-feu Windows et de l'UAC.

\- Désactivation de la lecture automatique.

\- Configuration des stratégies d'audit avancées.



Un scénario d'incident a également été réalisé à partir de tentatives d'authentification incorrectes sur un compte de test.



Ce scénario couvre le verrouillage du compte, la recherche des événements de sécurité et la remédiation.



\### Sauvegarde et continuité d'activité



\- Sauvegarde de l'état du système du contrôleur de domaine.

\- Sauvegarde des objets de stratégie de groupe.

\- Export des configurations Active Directory et DNS.

\- Sauvegarde des permissions NTFS.

\- Export des configurations SMB.

\- Création de snapshots VMware.



\## Tests et validation



Les tests réalisés portent notamment sur :



\- La résolution DNS.

\- L'intégration au domaine.

\- L'application des stratégies de groupe.

\- Les accès autorisés et refusés aux ressources réseau.

\- La création, la modification et la suppression de fichiers.

\- Le verrouillage des comptes.

\- La configuration de l'audit de sécurité.

\- La disponibilité des sauvegardes.



Les résultats détaillés sont disponibles dans le dossier `Tests`.



\## Organisation du dépôt



```text

NOVATECH-Active-Directory/

├── Architecture/

├── Capture-dEcran/

├── Configurations/

│   ├── AD/

│   ├── DNS/

│   ├── GPO/

│   └── SMB/

├── Data/

├── Documentation/

├── Scripts/

├── Tests/

├── .gitignore

└── README.md

```



\## Compétences mobilisées



\- Administration Windows Server

\- Active Directory Domain Services

\- DNS

\- Group Policy Objects

\- PowerShell

\- Gestion des identités et des accès

\- Modèle AGDLP

\- Permissions SMB et NTFS

\- Durcissement des systèmes Windows

\- Analyse des journaux de sécurité

\- Investigation et remédiation

\- Sauvegarde et virtualisation

\- Documentation technique



\## Limites et perspectives d'amélioration



L'infrastructure a été conçue dans le cadre d'un laboratoire disposant de ressources matérielles limitées.



Le contrôleur de domaine héberge également les services DNS et de fichiers. L'environnement ne dispose pas d'un second contrôleur de domaine ni d'une infrastructure de sauvegarde externalisée.



La restauration complète de l'état du système reste à tester. L'application centralisée des stratégies d'audit doit également être validée indépendamment des corrections locales réalisées pendant le dépannage.



Les évolutions envisagées comprennent l'ajout d'un second contrôleur de domaine, la séparation du serveur de fichiers, la centralisation des journaux dans un SIEM et l'amélioration de la stratégie de sauvegarde.



\## Documentation



\- \[Rapport technique](Documentation/rapport-technique.md)

\- \[Incidents et remédiations](Documentation/incidents-et-remediations.md)

\- \[Procédure de sauvegarde](Documentation/procedure-sauvegarde.md)

\- \[Résultats des tests](Tests/resultats-tests.md)



\## Contexte



Projet personnel réalisé dans un environnement de laboratoire afin de développer des compétences pratiques en administration systèmes, automatisation et cybersécurité.



Toutes les données utilisateurs sont fictives.

