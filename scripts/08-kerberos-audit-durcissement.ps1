# Partie 7 - Authentification, journaux et durcissement

# --- Sur PC-CLIENT01, session SAHELTECH\awa.ndiaye ---
# net use * /delete /y
# dir \\SRV-DC01\Direction
# klist        # TGT krbtgt/SAHELTECH.LOCAL + ticket de service cifs/SRV-DC01

# --- Sur SRV-DC01 ---
# Requête LDAP
Get-ADUser -LDAPFilter "(name=awa*)" -Properties whenCreated

# Audit des ouvertures de session : activé dans la GPO "Default Domain Controllers Policy"
# (Configuration avancée de la stratégie d'audit > Ouverture/Fermeture de session > Réussite et Échec)
auditpol /get /category:"Ouverture/Fermeture de session"
gpupdate /force

# Dernières ouvertures de session réussies (4624)
Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4624 } -MaxEvents 5

# Contrôle des comptes à haut privilège
Get-ADGroupMember "Admins du domaine" | Select-Object name, objectClass
