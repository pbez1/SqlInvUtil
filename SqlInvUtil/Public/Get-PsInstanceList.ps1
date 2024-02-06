function Get-PsInstanceList {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$false)]
        [string] $WhereClause 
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
        # Prevent injection at the WHERE clause.
        $WhereClause = $WhereClause.split(';')[0]

        # Get the list of databases we'll be using.
        $sql = "
            select 
                instance_id, instance, env_cd, version, version_txt, server_id, server_name, domain_nm, location_cd, service_acct, agent_acct, ipv4_addr, ipv4_sql_port, alias, 
                is_cname, support_db, retrieve_data, retrieve_backups, retrieve_jobs, retrieve_jobs_failed, retrieve_disk_space, retrieve_db_space, is_static, is_private, 
                create_dt, revision
            from dbo.v_instances
            where
                enabled = 1`n"

        # Add the WHERE clause if it's not null.
        if ($WhereClause) {$sql += "            and $WhereClause"}

        Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql
        }
    catch{
        $msg = "$_"
        New-LogEntry @LoggingParms -LogMessage $msg
        throw $msg
        }
    }
    
