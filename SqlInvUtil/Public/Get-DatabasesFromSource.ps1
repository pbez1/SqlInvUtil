function Get-DatabasesFromSource {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$true)]
        [string] $Server
        )

    # Get the unrecognized test ID from dbo.v_sec_hardening_tests.
    $sql = "
        select name
        from sys.databases
        where 
            name not in ('master', 'model', 'msdb', 'tempdb', 'distribution')"

    try {
        $dbnames = (Invoke-Sqlcmd @sql_parms -ServerInstance $Server -Database 'master' -Query $sql).name
        $dbnames
        }
    catch{
        throw "$_"
        }
    }
                            
