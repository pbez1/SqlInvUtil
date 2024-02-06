<#
.Synopsis
Writes data only to SQL Server tables.

.Description
Writes data only to SQL Server tables. However, the data source is not limited to SQL Server; any data source can be used, as long as the data can be loaded to a DataTable instance or read with a IDataReader instance.

.Inputs
None
    You cannot pipe objects to Write-DataTable

.Outputs
None
    Produces no output

.Example
$dt = Invoke-Sqlcmd2 -ServerInstance "Z003\R2" -Database pubs "select *  from authors"
Write-DataTable -ServerInstance "Z003\R2" -Database pubscopy -TableName authors -Data $dt
This example loads a variable dt of type DataTable from query and write the datatable to another database

.Notes
Write-DataTable uses the SqlBulkCopy class see links for additional information on this class.

.LINK
http://msdn.microsoft.com/en-us/library/30c3y597%28v=VS.90%29.aspx
#>
function Write-SQLBulkCopy {
    [CmdletBinding()]

    param(
        [Parameter(Mandatory=$true)] 
        [string]$TableName
        ,
        [Parameter(Mandatory=$true)] 
        $Data
        ,
        [Parameter(Mandatory=$false)] 
        [string]$Username
        ,
        [Parameter( Mandatory=$false)] 
        [string] $Password
        ,
        [Parameter (Mandatory=$false)]
        [string] $SqlInvServer = $SqlInv_Server
        ,
        [Parameter (Mandatory=$false)]
        [string] $SqlInvDatabase = $SqlInv_Database
        ,
        [Parameter (Mandatory=$false)]
        [PSCustomObject] $LogBatch
        ,
        [Parameter(Mandatory=$false)] 
        [Int32]$BatchSize = 50000
        ,
        [Parameter(Mandatory=$false)] 
        [Int32]$QueryTimeout = 0
        ,
        [Parameter(Mandatory=$false)] 
        [Int32]$ConnectionTimeout=15
        )
    
    $ConnectionString =  = Get-ConnectionString -ServerInstance DSIServer -Database $SqlInvDatabase

    $conn=new-object System.Data.SqlClient.SQLConnection
    $conn.ConnectionString=$ConnectionString

    try {
        $conn.Open()
        $bulkCopy = new-object ("Data.SqlClient.SqlBulkCopy") $connectionString
        $bulkCopy.DestinationTableName = $tableName
        $bulkCopy.BatchSize = $BatchSize
        $bulkCopy.BulkCopyTimeout = $QueryTimeOut
        $bulkCopy.WriteToServer($Data)
        $conn.Close()
        }
    catch {
        $ex = $_.Exception
        Write-Error "$ex.Message"
        continue
        }
    }

