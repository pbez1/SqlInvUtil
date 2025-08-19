function Get-NewDsiLogBatch {
    [cmdletbinding()]

    Param(
        [Parameter (Mandatory=$true)]
        [string] $LogMessage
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

    # Get the name of the calling function
    $ReportingProc = (Get-PSCallStack)[1].FunctionName
    if ("ScriptBlock>" -eq $ReportingProc) {$ReportingProc = 'Generic Function'}

    try {
        if (0 -gt $LogBatch.BatchNo) {
            if (!$LogBatch.BatchDesc -or '' -eq $LogBatch.BatchDesc) {$LogBatch.BatchDesc = 'Generic Batch'}
        
            # Write a status row to the exec_log.  Create a new batch as specified in the $BatchNo parameter (<0 = new batch; 0 = Do nothing; >0 Use this batch number)
            $sql = "
                declare @batch bigint; 
                exec @batch = dbo.up_exec_log_write @batch = {0}, @reporting_proc = '{1}', @msg = '{2}', @print = {3}, @batch_description = '{4}';
                select @batch batch_no" -f $($LogBatch.BatchNo), $ReportingProc, 'New Batch Number', $($LogBatch.Print), $($LogBatch.BatchDesc)
            (Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql).batch_no
            }
        else {
            Write-Verbose "Missing Parameters: @BatchDesc = ($($LogBatch.Batch_Desc), 'Null' -ne $null)[0]; @Print = ($($LogBatch.Print), 'Null' -ne $null)[0]; @BatchNo = ($($LogBatch.BatchNo), -1 -ne $null)[0]"
            Write-Verbose "No message was written to the log."
            }
        }
    catch {
        throw "Error (Get-NewDsiLogBatch): Unable to create a new log batch. $_"
        }
    }

