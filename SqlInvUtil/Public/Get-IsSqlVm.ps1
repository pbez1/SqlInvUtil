function Get-IsSqlVm {
    [cmdletbinding()]

    Param(
        [Parameter (Mandatory=$true)]
        [Alias("ServerInstance")]
        [string] $Server
        )

    try {
        $sql = "select dosi.virtual_machine_type is_vm from sys.dm_os_sys_info dosi"

        $is_vm = (Invoke-Sqlcmd @sql_parms -ServerInstance $Server -Database 'master' -Query $sql).is_vm

        if (!$is_vm) {$is_vm = 0}

        $is_vm
        }
    catch {
        $msg = "Error (Get-IsSqlVm): Unable to determine whether the server is a VM or not.  $_"
        New-LogEntry @LoggingParms -LogMessage $msg
        throw $msg
        }
    }

