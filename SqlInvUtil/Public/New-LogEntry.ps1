function New-LogEntry {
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

    if ($LogBatch) {
        try {
            # Get the name of the calling function
            $ReportingProc = (Get-PSCallStack)[1].FunctionName
            if ("ScriptBlock>" -eq $ReportingProc) {$ReportingProc = 'Generic Function'}

            if (1 -eq $LogBatch.Print) {
                Write-Output "`"$ReportingProc`" : $LogMessage"
                }
                
            if ($ReportingProc -and 0 -lt $LogBatch.BatchNo) {
                $sql = "exec dbo.up_exec_log_write @batch = $($LogBatch.BatchNo), @reporting_proc = '$ReportingProc', @msg = '$LogMessage', @Print = $($LogBatch.Print)"
                Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql
                }
            else {
                if (0 -gt $LogBatch.BatchNo) {
                    $LogBatch.BatchNo = Get-NewLogBatch @PSBoundParameters

                    # Call this function recursively
                    New-LogEntry @PSBoundParameters
                    }
                else {
                    Write-Verbose "Missing Parameters or BatchNo = 0: @ReportingProc = $(($ReportingProc, 'Null' -ne $null)[0]); @BatchDesc = $(($($LogBatch.BatchDesc), 'Null' -ne $null)[0]); @Print = $(($($LogBatch.Print), 'Null' -ne $null)[0]); @BatchNo = $(($($LogBatch.BatchNo), -1 -ne $null)[0])"
                    Write-Verbose "No message was written to the log."
                    }
                }
            }
        catch {
            Write-Output "Error (New-LogEntry): Failed SQL: $sql"
            throw "Error (New-LogEntry): Unable to write a new log entry.  $_"
            }
        }
    }
    
