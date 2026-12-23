# Prepared by Nisar Muhammad
# Read-only verification from CM01 after domain and SQL setup.
Resolve-DnsName -Type SRV '_ldap._tcp.dc._msdcs.corp.example.test'
Resolve-DnsName 'CM01.corp.example.test'
Test-NetConnection 'CM01.corp.example.test' -Port 1433
Get-Service -Name 'MSSQLSERVER'
