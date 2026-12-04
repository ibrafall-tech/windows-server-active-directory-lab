# Partie 6 - Partage "Direction" : SMB + NTFS, principe du moindre privilège (sur SRV-DC01)

New-Item -Path C:\Partages\Direction -ItemType Directory

# Partage réseau réservé au groupe GG_Direction
New-SmbShare -Name "Direction" -Path C:\Partages\Direction -ChangeAccess "SAHELTECH\GG_Direction"

# NTFS : suppression de l'héritage, puis droits explicites
icacls C:\Partages\Direction /inheritance:r
icacls C:\Partages\Direction /grant "SAHELTECH\Admins du domaine:(OI)(CI)F"
icacls C:\Partages\Direction /grant "SAHELTECH\GG_Direction:(OI)(CI)M"
icacls C:\Partages\Direction

# Services indispensables à l'annuaire et au partage
Get-Service LanmanServer, DNS, NTDS

# Test depuis PC-CLIENT01 :
#   awa.ndiaye (GG_Direction) -> \\SRV-DC01\Direction : accès autorisé
#   fatou.diop (GG_RH)        -> \\SRV-DC01\Direction : accès refusé
