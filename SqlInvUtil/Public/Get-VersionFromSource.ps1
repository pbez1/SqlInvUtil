function Get-VersionFromSource {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$false)]
        [string] $SqlInvServer = $SqlInv_Server
        ,
        [Parameter (Mandatory=$true)]
        [string] $TargetServer
        )

    $sql = "select serverproperty('ProductMajorVersion') as version"

    try {
        (Invoke-Sqlcmd @sql_parms -ServerInstance $TargetServer -Database 'master' -Query $sql).version
        }
    catch {
        Write-Output "Error getting instance version: $TargetServer : $_"
        throw "Error getting instance version: $TargetServer : $_"
        }
    }
                
