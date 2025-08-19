function Get-SearchedDomain {
    [cmdletbinding()]            
    
    param (
        [Parameter (Mandatory=$false)]
        [string] $Server
        ,
        [Parameter (Mandatory=$false)]
        [string] $SqlInvServer = $SqlInv_Server
        ,
        [Parameter (Mandatory=$false)]
        [string] $SqlInvDatabase = $SqlInv_Database
        ,
        [Parameter (Mandatory=$false)]
        [PSCustomObject] $LogBatch
        )            
        
     try {
        $searched_domain = (Get-PsDomainAndIP -Server $Server).DomainName
        $searched_domain
        }
    catch{
        if ($searched_domain -like 'network-related or instance-specific error') {
            New-LogEntry @LoggingParms -LogMessage "server_connection_failure"
            "server_connection_failure"
            }
        else {
            $msg = "$_"
            New-LogEntry @LoggingParms -LogMessage 'Server Connection Failure: $searched_domain'
            throw "$msg"
            }
        }
    }

