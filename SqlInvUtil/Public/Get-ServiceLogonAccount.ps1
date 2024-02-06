function Get-ServiceLogonAccount {
    [cmdletbinding()]            
    
    param (
        [Parameter (Mandatory=$false)]
        [string] $ServiceDesc
        ,
        [Parameter (Mandatory=$true)]
        [string] $Server
        ,
        [Parameter (Mandatory=$false)]
        [string] $InstanceName = "MSSQLSERVER"
        )

    if ('MSSQLSERVER' -ne $InstanceName.ToUpper()) {
        # Named instance.  When Get-CimInstance is used, $service_name is of the format: 'MSSQL$' + $InstanceName.ToUpper().  No Query string necessary.
        if ('SQLSERVER' -eq $ServiceDesc.ToUpper()) {$service_name = "Select StartName from Win32_Service where name = '" + 'MSSQL$' + $InstanceName.ToUpper() + "'"}
        else {$service_name = "Select StartName from Win32_Service where name = '" + 'SQLAgent$' + $InstanceName.ToUpper() + "'"}
        }
    else {
        # Default instance
        if ('SQLSERVER' -eq $ServiceDesc.ToUpper()) {$service_name = "Select StartName from Win32_Service where name = 'MSSQLSERVER'"}
        else {$service_name = "Select StartName from Win32_Service where name = 'SQLSERVERAGENT'"}
        }

    try {
        # (Get-CimInstance -ClassName Win32_Service -ComputerName $TargetServer -Filter "Name like '$service_name'").StartName
        # Modified to include backward compatibility for PowerShell versions < 3.0.
        Get-WmiObject -ComputerName $Server -Namespace root\cimv2 -Query $service_name -ErrorAction:Stop `
        }
    catch {
        throw 'server_connection_failure'
        }

    # $display_nm = $ServiceName.Trim() + ' (' + $InstanceName + ')'

    # if($logonAccount) {
    #     Get-WmiObject -Class Win32_Service -ComputerName $TargetServer | `
    #     Where-Object { $_.StartName -match $LogonAccount } | Select-Object DisplayName, StartName, State, Name
    #     } 
    # else {
    #     if($ServiceName) {     
    #         (Get-CimInstance -ClassName Win32_Service -ComputerName 'sage' -Filter "Name like '$ServiceName'").StartName

    #         # Get-WmiObject -Class Win32_Service -ComputerName $TargetServer | `
    #         # Where-Object { $_.DisplayName -like $display_nm } | Select-Object DisplayName, StartName, State, Name
    #         }
    #     else {
    #         Get-WmiObject -Class Win32_Service -ComputerName $TargetServer | `
    #         Select-Object DisplayName, StartName, State, Name
    #         }
    #     }
    }

