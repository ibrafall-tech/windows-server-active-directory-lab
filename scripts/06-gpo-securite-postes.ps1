# Partie 5 - GPO "Securite Postes SahelTech" liée à l'OU SahelTech (sur SRV-DC01)

$gpo = "Securite Postes SahelTech"
New-GPO -Name $gpo | New-GPLink -Target "OU=SahelTech,DC=saheltech,DC=local"

$cle = "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\System"

# Bannière affichée avant l'ouverture de session
Set-GPRegistryValue -Name $gpo -Key $cle -ValueName "legalnoticecaption" -Type String `
    -Value "Acces reserve SahelTech"
Set-GPRegistryValue -Name $gpo -Key $cle -ValueName "legalnoticetext" -Type String `
    -Value "Systeme reserve aux utilisateurs autorises de SahelTech."

# Verrouillage automatique après 10 minutes d'inactivité
Set-GPRegistryValue -Name $gpo -Key $cle -ValueName "InactivityTimeoutSecs" -Type DWord -Value 600

# Sur PC-CLIENT01 :
# gpupdate /force
# gpresult /r
