function Get-SqlAgentEmailEnabled {
    [cmdletbinding()]            
    
    param (
        [Parameter (Mandatory=$false)]
        [string] $ServerInstance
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
    
    $sql = "
        declare 
                @sql2                   nvarchar(max),
                @agent_mail_enabled     int
                
            set @sql2 = N'
            declare @ValueOut int; 
            exec master..xp_instance_regread 
                @rootkey=N''HKEY_LOCAL_MACHINE'',
                @key=N''SOFTWARE\Microsoft\MSSQLServer\SQLServerAgent'',
                @value_name=N''UseDatabaseMail'',
                @value=@OutValue OUTPUT'

            exec sp_executesql @sql2, N'@OutValue int OUTPUT', @OutValue = @agent_mail_enabled output
            select isnull(@agent_mail_enabled, -1) agent_email_enabled
            "

    try {
        (Invoke-Sqlcmd @sql_parms -ServerInstance $ServerInstance -Database 'master' -Query $sql).agent_email_enabled
        }
    catch{
        if ($_ -match 'ManagedBatchParser.ParserException') {
            $msg = "(Get-SqlAgentEmailEnabled): Server Connection Failure"
            New-LogEntry @LoggingParms -LogMessage $msg
            'server_connection_failure'
            throw "$msg"
            }
        else {
            $msg = "(Get-SqlAgentEmailEnabled): $_"
            New-LogEntry @LoggingParms -LogMessage $msg
            throw "$msg"
            }
        }
    }
        
