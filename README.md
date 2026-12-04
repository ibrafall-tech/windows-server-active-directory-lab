# Windows Server & Active Directory : le domaine SahelTech de A à Z

> Construction d'un domaine **Active Directory** complet sous **Windows Server 2022**, dans un laboratoire VirtualBox isolé : création de la forêt `saheltech.local`, jonction d'un poste client, OU, utilisateurs et groupes, **GPO** de sécurité, partage de fichiers **SMB + NTFS**, observation de **Kerberos**, **audit** des connexions et durcissement du contrôleur de domaine.

Projet réalisé dans le cadre de la formation **Cybersécurité, Orange Digital Center / Sonatel Academy** (Phase 1, volet Systèmes, groupe 3).

> ℹ️ Laboratoire **pédagogique** : l'entreprise SahelTech et ses employés sont fictifs, et les mots de passe ne figurent ni dans les scripts ni sur les captures.

---

## 📄 Les comptes rendus complets

- [Parties 1 à 5 : laboratoire, domaine, jonction, annuaire, GPO](rapports/Compte-rendu_Parties1-5_Active_Directory.pdf)
- [Parties 6 et 7 : partages NTFS, Kerberos, audit et durcissement](rapports/Compte-rendu_Parties6-7_Partages_Kerberos_Audit.pdf)

---

## En une image

![Arborescence de l'annuaire SahelTech](captures/04-01-arborescence-ou-groupes.png)

L'OU `SahelTech`, ses quatre sous-OU par service et les groupes de sécurité globaux `GG_*`. Ici, `GG_Direction` contient Awa Ndiaye.

## Architecture

Réseau interne VirtualBox `labo-saheltech` (192.168.10.0/24), sans accès extérieur.

| Machine | Système | IP | DNS | Rôle |
|---|---|---|---|---|
| SRV-DC01 | Windows Server 2022 | 192.168.10.10 | 127.0.0.1 | Contrôleur de domaine, DNS intégré |
| PC-CLIENT01 | Windows 10 (22H2) | 192.168.10.20 | 192.168.10.10 | Poste membre du domaine |

Domaine `saheltech.local`, nom NetBIOS `SAHELTECH`, niveau fonctionnel Windows Server 2016.

## Ce qui est démontré

| Étape | Résultat |
|---|---|
| **1. Laboratoire** | IP fixes, règle pare-feu ICMP, ping client → serveur sans perte |
| **2. Forêt** `saheltech.local` | AD DS installé et serveur promu ; NTDS, DNS et Netlogon en *Running* |
| **3. Jonction** de PC-CLIENT01 | Objet ordinateur créé dans `CN=Computers`, ouverture de session de domaine |
| **4. Annuaire** | 1 OU racine, 4 OU par service, 3 utilisateurs, 4 groupes globaux |
| **5. GPO** `Securite Postes SahelTech` | Bannière légale avant connexion et verrouillage après 10 min d'inactivité |
| **6. Partage** `\\SRV-DC01\Direction` | Accès accordé à `GG_Direction`, refusé à un membre de `GG_RH` |
| **7. Kerberos et audit** | TGT `krbtgt` et ticket `cifs/SRV-DC01` visibles, événements 4624 journalisés |
| **Durcissement** | « Admins du domaine » limité au seul compte Administrateur |

---

## 1. Le laboratoire

Deux VM sur un réseau interne isolé, adressage fixe et DNS du client pointé vers le serveur : sans cela, le client ne trouve pas le contrôleur de domaine (enregistrements SRV).

![Configuration de SRV-DC01 dans VirtualBox](captures/01-01-vm-srv-dc01-virtualbox.jpg)

| Serveur : `ipconfig /all` | Client : `ipconfig /all` |
|---|---|
| ![ipconfig SRV-DC01](captures/01-03-ipconfig-srv-dc01.png) | ![ipconfig PC-CLIENT01](captures/01-04-ipconfig-pc-client01.png) |

| Règle pare-feu ICMPv4 | Ping client → serveur |
|---|---|
| ![Règle pare-feu](captures/01-02-regle-pare-feu-icmp.png) | ![Ping](captures/01-05-ping-client-vers-dc.png) |

## 2. Création de la forêt `saheltech.local`

`Install-WindowsFeature AD-Domain-Services` installe seulement les binaires ; c'est `Install-ADDSForest` qui promeut le serveur : base `ntds.dit`, dossier SYSVOL, zones DNS et forêt.

| Services de l'annuaire | `Get-ADDomain` |
|---|---|
| ![Services](captures/02-01-services-ntds-dns-netlogon.png) | ![Get-ADDomain](captures/02-02-get-addomain.png) |

| Console « Utilisateurs et ordinateurs AD » | `nslookup` depuis le client |
|---|---|
| ![ADUC](captures/02-03-console-aduc.png) | ![nslookup](captures/02-04-nslookup-depuis-client.png) |

## 3. Jonction du poste client

Vérification du DNS et de l'heure (Kerberos refuse un écart de plus de 5 minutes), puis `Add-Computer`.

| Résolution DNS et connectivité | Écran de connexion au domaine |
|---|---|
| ![Resolve-DnsName](captures/03-01-resolve-dnsname-test-connection.png) | ![Connexion](captures/03-02-ecran-connexion-domaine.jpg) |

| Côté client : appartenance au domaine | Côté serveur : `Get-ADComputer` |
|---|---|
| ![Domaine client](captures/03-03-verification-domaine-client.png) | ![Get-ADComputer](captures/03-04-get-adcomputer.png) |

## 4. Utilisateurs, groupes et unités d'organisation

Une OU par service pour cibler les GPO et déléguer l'administration ; des droits donnés aux **groupes**, jamais aux personnes (principe AGDLP).

| Membres de `GG_Direction` | Connexion d'Awa Ndiaye sur PC-CLIENT01 |
|---|---|
| ![Get-ADGroupMember](captures/04-02-membres-gg-direction.png) | ![whoami](captures/04-03-whoami-awa-ndiaye.png) |

Un compte créé une seule fois sur le contrôleur ouvre une session sur n'importe quel poste du domaine : c'est l'authentification centralisée.

## 5. Stratégies de groupe (GPO)

GPO `Securite Postes SahelTech` liée à l'OU `SahelTech` (et non au domaine entier, pour ne pas toucher les contrôleurs de domaine).

| GPO liée dans la console GPMC | Bannière affichée avant la connexion |
|---|---|
| ![GPMC](captures/05-01-gpmc-gpo-liee-ou.png) | ![Bannière](captures/05-02-banniere-ouverture-session.png) |

| `gpupdate /force` | `gpresult /r` : GPO appliquée |
|---|---|
| ![gpupdate](captures/05-03-gpupdate-force.png) | ![gpresult](captures/05-04-gpresult.png) |

## 6. Partage de fichiers, SMB et NTFS

Accès large au niveau du partage, filtrage fin par NTFS : c'est la permission la plus restrictive qui s'applique. L'héritage est coupé et seuls `Admins du domaine` (contrôle total) et `GG_Direction` (modification) gardent des droits.

![icacls](captures/06-01-icacls-permissions-ntfs.png)

| `awa.ndiaye` (Direction) : accès autorisé | `fatou.diop` (RH) : accès refusé |
|---|---|
| ![Accès autorisé](captures/06-02-acces-autorise-awa-ndiaye.png) | ![Accès refusé](captures/06-03-acces-refuse-fatou-diop.png) |

![Services LanmanServer, DNS, NTDS](captures/06-04-services-lanmanserver-dns-ntds.png)

## 7. Kerberos, audit et durcissement

| Mécanisme | Rôle | Port |
|---|---|---|
| Kerberos | Authentification par tickets dans le domaine (par défaut) | 88 TCP/UDP |
| NTLM | Mécanisme hérité, utilisé lors d'un accès par adresse IP ; à restreindre | via SMB/RPC |
| LDAP | Lecture de l'annuaire (utilisé par les cmdlets `Get-AD*`) | 389 TCP (636 en LDAPS) |

| `klist` : TGT et ticket de service `cifs/SRV-DC01` | Requête LDAP `Get-ADUser` |
|---|---|
| ![klist](captures/07-01-klist-tickets-kerberos.png) | ![LDAP](captures/07-02-requete-ldap-get-aduser.png) |

| `auditpol` : audit des ouvertures de session | Journal Security : événements 4624 |
|---|---|
| ![auditpol](captures/07-03-auditpol-ouverture-session.png) | ![4624](captures/07-04-evenements-4624.png) |

Événements à connaître : **4624** (session ouverte), **4625** (échec), **4768** (demande de TGT), **4769** (demande de ticket de service).

![Admins du domaine](captures/07-05-admins-du-domaine.png)

Le groupe « Admins du domaine » ne contient que le compte Administrateur : chaque membre en plus agrandit la surface d'attaque (Pass-the-Hash, Golden Ticket).

## Un instantané par étape

![Instantanés VirtualBox](captures/08-01-instantanes-virtualbox.png)

Chaque partie se termine par un instantané VirtualBox, ce qui permet de revenir à n'importe quelle étape.

---

## Contenu du dépôt

```
windows-server-active-directory-lab/
├── README.md
├── captures/        30 captures d'écran, numérotées par partie
├── rapports/        les deux comptes rendus en PDF
└── scripts/         les commandes PowerShell de chaque partie
    ├── 01-preparer-srv-dc01.ps1
    ├── 02-preparer-pc-client01.ps1
    ├── 03-creer-foret-saheltech.ps1
    ├── 04-joindre-pc-client01.ps1
    ├── 05-peupler-annuaire.ps1
    ├── 06-gpo-securite-postes.ps1
    ├── 07-partage-direction-ntfs.ps1
    └── 08-kerberos-audit-durcissement.ps1
```

Les scripts reprennent les commandes des comptes rendus. Les mots de passe (DSRM, comptes) sont demandés à l'exécution avec `Read-Host -AsSecureString`.

## Compétences mobilisées

Windows Server 2022 · AD DS · DNS · PowerShell (module ActiveDirectory, GroupPolicy) · GPO · SMB / NTFS · Kerberos · NTLM · LDAP · audit Windows (auditpol, journal Security) · moindre privilège · VirtualBox

## Auteur

**Ibrahima FALL**, ingénieur réseaux et systèmes · [Portfolio](https://ibrahima-fall-portfolio.vercel.app/) · [LinkedIn](https://www.linkedin.com/in/ibrahimafall-srt)
