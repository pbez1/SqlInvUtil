<#
.Synopsis
Constructs a database connection string from the provided parameters.

.Description
Constructs a database connection string from the provided parameters.

This function is provided to make the task of creating a connection
string easier.

.Parameter ServerInstance
This is the name of the server to connect to.

.Parameter Delimiter
This is the name of the database to connect to.

.Parameter Username
This is the name of the user account if using a SQL Server authenticated
account (not an active directory account).  (This parameter may not be used
with the IntegratedSecurity parameter.)

.Parameter Password
This is the password for the SQL Server user account to connect as.  (This
parameter may not be used with the IntegratedSecurity parameter.)

.Parameter IntegratedSecurity
Include this parameter if you wish the connection string to connect with
Active Directory accunts.  (This parameter may not be used with the Username
and Password parameters.)

.Parameter ConnectionTimeout
Include this parameter if you wish to specify a ConnectionTimeout other than
15 seconds.

.Parameter Port
Supply this parameter if the SQL Server listens on a non-standard port.

.Parameter TrustedConnection
Include this parameter if you wish to make a trusted connection.

.Example
.
Get-ConnectionString `
    -ServerInstance sdc-sqldbadb `
    -Database "DSI" `
    -TrustedConnection `
    -Username 'Paul' `
    -Password 'Jiminy' 
    -Port 5123

This example will create a connection string that makes a trusted connection
to the DSI database on sdf-sqldbadb (listening on port 5123) with user name
Paul and password "Jiminy"

.Example
.
Get-ConnectionString `
    -ServerInstance sdc-sqldbadb `
    -Database "DSI" `
    -TrustedConnection `
    -IntegratedSecurity

This example will create a connection string that makes a trusted connection
to the DSI database on sdf-sqldbadb (listening on port 5123) using the
credentials of the individual logging in.

#>
Function Get-ConnectionString {
    [cmdletbinding()]
    Param(
        [Parameter (Mandatory=$true, ParameterSetName="UserName")]
        [Parameter (Mandatory=$true, ParameterSetName="NoUserName")]
        [Parameter (Mandatory=$true, ParameterSetName="IntegratedSecurity")]
        [string] $ServerInstance
        , 
        [Parameter (Mandatory=$true, ParameterSetName="UserName")]
        [Parameter (Mandatory=$true, ParameterSetName="NoUserName")]
        [Parameter (Mandatory=$true, ParameterSetName="IntegratedSecurity")]
        [string] $Database
        , 
        [Parameter (Mandatory=$true, ParameterSetName="UserName")]
        [string] $Username
        , 
        [Parameter (Mandatory=$true, ParameterSetName="UserName")]
        [String] $Password
        , 
        [Parameter (Mandatory=$true, ParameterSetName="IntegratedSecurity")]
        [switch] $IntegratedSecurity
        , 
        [Parameter (Mandatory=$false)]
        [string] $ConnectionTimeout = 15
        , 
        [Parameter (Mandatory=$false)]
        [string] $Port
        , 
        [Parameter (Mandatory=$false)]
        [switch] $TrustedConnection
        )

    if ($ServerInstance.IndexOf(" ") -gt 0) {
        $ServerInstance = "`"$ServerInstance`""
        }
        
    if ($Database.IndexOf(" ") -gt 0) {
        $Database = "`"$Database`""
        }

    # Assign the server name.
    # $conn_str = "Provider=MSOLEDBSQL; "
    $comm_str = "Server={0}" -f $ServerInstance
    
    # If there is a port number specification, add it here.
    if ($Port) {
        $conn_str = "$conn_str,$Port"
        }

    # Add the Database name.
    $conn_str = "$conn_str; Database={0}" -f $Database
    
    # If the user has passed a user name and password, it should be added here.
    if ($PSCmdlet.ParameterSetName -eq 'Username') {
        if ($Username.IndexOf(" ") -gt 0) {
            $Username = "`"$Username`""
            }

        # if ($Password.IndexOf(" ") -gt 0) {
        #     $Password = "`"$Password`""
        #     }

        $conn_str = "$conn_str; User ID={0}; Password={1}" -f $Username, $Password
        }
    else {
        if ($PSCmdlet.ParameterSetName -eq 'IntegratedSecurity') {
        $conn_str = "$conn_str; Integrated Security = true"
            }
        }

    if ($ConnectionTimeout) {
        $conn_str = "$conn_str; Connect Timeout={0}" -f $ConnectionTimeout
        }

    if ($TrustedConnection) {
        $conn_str = "$conn_str; Trusted_Connection=YES"
        }

    $conn_str
    }
      
