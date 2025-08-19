function Get-SysInfo {
    [cmdletbinding()]

    Param(
        [Parameter (Mandatory=$true)]
        [string] $SysInfoParm 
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
            $sql = "
                declare @rslt varchar(max); 
                set @rslt = dbo.uf_get_sysinfo('$SysInfoParm');
                select @rslt"
            (Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql).Column1
            }
        catch {
            New-LogEntry @LoggingParms -LogMessage "Unable to retrieve `"sysinfo`" for parm : $SysInfoParm"
            throw "Error (Get-SysInfo): Unable to find the requested inforamtion.  $_"
        }
    }

