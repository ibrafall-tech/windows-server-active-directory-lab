# Partie 2 - Installation d'AD DS et création de la forêt saheltech.local (sur SRV-DC01)

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

# Le mot de passe DSRM est demandé à l'exécution : rien n'est écrit dans le script.
$dsrm = Read-Host "Mot de passe DSRM" -AsSecureString

Install-ADDSForest -DomainName "saheltech.local" -DomainNetbiosName "SAHELTECH" `
    -InstallDns -SafeModeAdministratorPassword $dsrm -Force
# Le serveur redémarre automatiquement.

# Vérifications après redémarrage (session SAHELTECH\Administrateur)
# Get-Service NTDS, DNS, Netlogon | Format-Table Name, Status, DisplayName
# Get-ADDomain | Format-List Name, DNSRoot, NetBIOSName, DomainMode
# nslookup saheltech.local
