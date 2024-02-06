function Get-DatabaseListAsInsert {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$false)]
        [string] $SqlInvServer = $SqlInv_Server
        ,
        [Parameter (Mandatory=$true)]
        [int64] $TargetServerID
        )

    # Get the unrecognized test ID from dbo.v_sec_hardening_tests.
    $sql = "
        select
            'insert into #db_list (db_list_id, dbname) values (' + convert(varchar(20), db_list_id) + ', ''' + dbname + ''')' as str
        from
            dbo.db_list dl
        where
            instance_id = $TargetServerID
            and dbname not in ('master', 'model', 'msdb', 'tempdb', 'distribution')"

    try {
        $insert_out = Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database 'DSI' -Query $sql

        [string] $insert_str = ''
        foreach($ins_str in $insert_out) {
            $insert_str += $ins_str.str + "`n"
            }

        $insert_str
        }
    catch{
        throw "$_"
        }
    }
    
