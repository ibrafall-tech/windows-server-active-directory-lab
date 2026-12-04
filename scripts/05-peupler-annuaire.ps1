# Partie 4 - OU, utilisateurs et groupes de sécurité (sur SRV-DC01)

$racine = "DC=saheltech,DC=local"
New-ADOrganizationalUnit -Name "SahelTech" -Path $racine
$ouSahel = "OU=SahelTech,$racine"

foreach ($service in "Direction", "Informatique", "RH", "Commercial") {
    New-ADOrganizationalUnit -Name $service -Path $ouSahel
    New-ADGroup -Name "GG_$service" -GroupScope Global -GroupCategory Security -Path $ouSahel
}

# Comptes de test fictifs. Le mot de passe est demandé à l'exécution.
$mdp = Read-Host "Mot de passe initial des comptes" -AsSecureString
$comptes = @(
    @{ Sam = "awa.ndiaye";  Prenom = "Awa";   Nom = "Ndiaye"; Service = "Direction" },
    @{ Sam = "modou.fall";  Prenom = "Modou"; Nom = "Fall";   Service = "Informatique" },
    @{ Sam = "fatou.diop";  Prenom = "Fatou"; Nom = "Diop";   Service = "RH" }
)
foreach ($c in $comptes) {
    New-ADUser -Name "$($c.Prenom) $($c.Nom)" -GivenName $c.Prenom -Surname $c.Nom `
        -SamAccountName $c.Sam -UserPrincipalName "$($c.Sam)@saheltech.local" `
        -Path "OU=$($c.Service),$ouSahel" -AccountPassword $mdp -Enabled $true
    Add-ADGroupMember -Identity "GG_$($c.Service)" -Members $c.Sam
}

# Vérification
Get-ADGroupMember -Identity "GG_Direction"
