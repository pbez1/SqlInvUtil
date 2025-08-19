function Clear-PsTableContents {
    [cmdletbinding(SupportsShouldProcess)]

    Param(
        [Parameter (Mandatory=$true)]
        [string] $TableName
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

    # Make sure we have a schema to associate with the table.
    if ($TableName.IndexOf('.') -gt -1) {
        $schema = $TableName.split('.')[0]
        $table_nm = $TableName.split('.')[1]
        }
    else {
        $schema = 'dbo'
        $table_nm = $TableName
        }

    # Delete the contents of the table specifed in the $TableName parameter.
    $sql = "
        declare 
            @msg varchar(max),
            @rowcnt bigint
            
        begin try
            delete from [$schema].[$table_nm]
            set @rowcnt = @@ROWCOUNT
            set @msg = 'Deleted ' + isnull(cast(@rowcnt as varchar(20)), 'Null') + ' rows from `"$TableName`"'
            select @msg message
            end try
        begin catch
            set @msg = 'Unable to delete contents from `"[$schema].[$table_nm]+`".  ' + error_message()
            select @msg message
            end catch"
                
    try {
        if ($PSCmdlet.ShouldProcess($table_nm, "clear table")) {
            $log_msg = (Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql).message
            New-LogEntry -LogMessage $log_msg -LogBatch $LogBatch
            }
        }
    catch {
        New-LogEntry -LogMessage $log_msg -LogBatch $LogBatch
        throw "$log_msg : $_"
        }
    }
    
