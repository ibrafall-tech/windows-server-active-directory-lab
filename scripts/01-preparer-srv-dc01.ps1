# Partie 1 - Préparation du futur contrôleur de domaine (à lancer sur le serveur, en administrateur)
# Réseau interne VirtualBox "labo-saheltech" : 192.168.10.0/24

$iface = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).Name

New-NetIPAddress -InterfaceAlias $iface -IPAddress 192.168.10.10 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias $iface -ServerAddresses 127.0.0.1

# Autoriser le ping entrant (ICMPv4 echo request)
New-NetFirewallRule -Name "Allow-Ping" -DisplayName "Autoriser Ping ICMPv4" `
    -Protocol ICMPv4 -IcmpType 8 -Direction Inbound -Action Allow

Rename-Computer -NewName SRV-DC01 -Restart
