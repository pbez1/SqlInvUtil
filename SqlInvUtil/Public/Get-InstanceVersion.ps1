function Get-InstanceVersion {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$true)]
        [int64] $TargetServerID
        ,
        [Parameter (Mandatory=$false)]
        [string] $SqlInvServer = $SqlInv_Server
        )

    $sql = "
        select dbo.uf_version_major(ih.version) as version
        from instances i inner join dbo.instance_history ih on ih.instance_id = i.instance_id
        where ih.is_current = 1 and i.instance_id = $TargetServerID"

    try {
        (Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database 'DSI' -Query $sql).version
        }
    catch {
        throw "$_"
        }
    }
            
