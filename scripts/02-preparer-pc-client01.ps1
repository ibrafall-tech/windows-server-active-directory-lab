# Partie 1 - Préparation du poste client (à lancer sur le client, en administrateur)
# Le DNS du client pointe vers le futur contrôleur de domaine.

$iface = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name

New-NetIPAddress -InterfaceAlias $iface -IPAddress 192.168.10.20 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias $iface -ServerAddresses 192.168.10.10

Rename-Computer -NewName PC-CLIENT01 -Restart

# Après redémarrage : test de connectivité
# ping 192.168.10.10
