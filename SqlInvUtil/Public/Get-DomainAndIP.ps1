function Get-DomainAndIP {
    [cmdletbinding()]            
    
    param (
        [Parameter (Mandatory=$false)]
        [string] $Server
        )    

    try {
        if ($Server -and $Server -ne ($env:computerName)) {
            # Get remote host.
            $sb = {[System.Net.Dns]::GetHostByName(($env:computerName))}
            $rslt = Invoke-Command -ComputerName $Server -ScriptBlock $sb
            }
        else {
            # Get localhost.
            $rslt = [System.Net.Dns]::GetHostByName(($env:computerName))  
            }

        $domain_name = ($rslt.HostName -split "\.", 2)[-1]

        $OutputObj  = New-Object -Type PSObject
        $OutputObj | Add-Member -MemberType NoteProperty -Name DomainName -Value $domain_name.ToLower()
        $OutputObj | Add-Member -MemberType NoteProperty -Name IPAddress -Value @($rslt.AddressList.IPAddressToString)[0]
        $OutputObj
        }
    catch {
        throw $_
        }
    }

