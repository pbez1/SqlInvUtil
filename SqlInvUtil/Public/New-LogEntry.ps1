<#
.Synopsis
Writes a new entry to the SqlInv execution log.

.Description
This function writes a new entry to an execution log.  Depending on the value
of the $LogBatch.BatchNo, it can optionally create a new batch (BatchNo < 0),
or exit without writing anything to the log (BatchNo = 0).

The execution log is used to log events occuring during the execution of either
a PowerShell processes or T-SQL processes.  Because T-SQL processes use this
log, the code managing the log is maintained within a T-SQL stored procedure
called, "up_exec_log_write".

.Parameter LogMessage
This is the text of the message to log.

.Parameter ServerInstance
This is the name of the SQL Server instance hosting the target database.

.Parameter DbName
This is the name of the database hosting the execution log table (by default
the database is called SqlInv but could be any valid database name).

.Parameter LogBatch
This is a hashtable consisting of the following fields:
    BatchNo 
        This is the batch number.  If it's > 0 this function assumes the batch
        is active and writes the log message using this batch number.  If it's
        < 0, this function creates a new batch.  If it's = 0, this function
        writes nothing to the execution log.
    BatchDesc
        This is a description of the batch and reflects the work being done.
        For example, it might be "Inventory Retrieval" to indicate that the
        work being done is the retrieval of inventory data.
    Print
        This is an integer that describes whether the log message should be
        output to the standard device (usually the display screen but could be
        the process log).

.Example
.
$log_batch = 
New-LogEntry -LogMessage "Function Started", -LogBatch $log_batch

This example will create an array consisting of:
[0] One
[1] Two
[2] Three

.Example
.
# Passing an array
ConvertTo-ArrayFromDelimitedString -DelimitedStr "One", "Two", "Three", -Delimiter "," 

This example will create an array consisting of:
[0] One
[1] Two
[2] Three
#>function New-LogEntry {
    [cmdletbinding()]

    Param(
        [Parameter (Mandatory=$true)]
        [string] $LogMessage
        ,
        [Parameter (Mandatory=$false)]
        [string] $ServerInstance = $SqlInv_Server
        ,
        [Parameter (Mandatory=$false)]
        [string] $DbName = $SqlInv_Database
        ,
        [Parameter (Mandatory=$false)]
        [PSCustomObject] $LogBatch
        )

    if ($LogBatch) {
        try {
            # Get the name of the calling function
            $ReportingProc = (Get-PSCallStack)[1].FunctionName
            if ("ScriptBlock>" -eq $ReportingProc) {$ReportingProc = 'Generic Function'}

            if ($LogBatch.Print -eq 1) {
                Write-Output "`"$ReportingProc`" : $LogMessage"
                }
                
            # If we've retrieved the name of the calling procedure and BatchNo > 0 then log the $LogMessage.
            if ($ReportingProc -and $LogBatch.BatchNo -gt 0) {
                $sql = "exec dbo.up_exec_log_write @batch = $($LogBatch.BatchNo), @reporting_proc = '$ReportingProc', @msg = '$LogMessage', @Print = $($LogBatch.Print)"
                Invoke-Sqlcmd @sql_parms -ServerInstance $ServerInstance -Database $DbName -Query $sql
                }
            else {
                # If BatchNo < 0, then caller is requesting a new batch be created.
                if ($LogBatch.BatchNo -lt 0) {
                    # Create a new batch per caller's request (BatchNo < 0).
                    $LogBatch.BatchNo = Get-NewDsiLogBatch @PSBoundParameters

                    # Call this function recursively.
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
    
