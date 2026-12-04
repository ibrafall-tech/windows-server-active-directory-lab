# Partie 3 - Jonction de PC-CLIENT01 au domaine (sur le client, en administrateur)

# Prérequis : résolution DNS du domaine et heure synchronisée (Kerberos tolère 5 minutes d'écart)
Resolve-DnsName saheltech.local
Test-Connection 192.168.10.10 -Count 2
Start-Service w32time
w32tm /query /status

Add-Computer -DomainName saheltech.local -Credential SAHELTECH\Administrateur -Restart

# Vérifications
# Côté client  : (Get-WmiObject Win32_ComputerSystem).Domain ; whoami
# Côté serveur : Get-ADComputer PC-CLIENT01
