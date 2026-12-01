if ((Get-Service DnsService).Status -ne 'Running') { Start-Service DnsService }
