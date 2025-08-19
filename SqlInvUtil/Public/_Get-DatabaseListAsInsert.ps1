<#
.Synopsis
Creates a T-SQL script to insert a SQL Server's database list into
a table.

.Description
Creates a T-SQL script to insert a SQL Server's database list into
a table.

It operates in two modes:
1: Returns a T-SQL insert script to the display.  This occurs if the
    user does not include -CreateTable parameter.
2: Creates a table in the specified database and inserts the list of
    databases into that table.  This occurs if the user has included
    the -CreateTable parameter.

.Parameter ServerInstance
This is the name of the server whose database will be listed.

.Parameter CreateTable
This parameter signals that the user wants to create a table and insert
the list into that table.  If this parameter is supplied the OutServer,
OutDatabase, and OutTable parameters must also be supplied.

.Parameter OutServer
This is the name of the server containing the table to insert the database
list into.  It is only used if the -CreateTable parameter is supplied.

.Parameter OutDatabase
This is the name of the database containing the table to insert the database
list into.  It is only used if the -CreateTable parameter is supplied.

.Parameter OutTable
This is the name of the table to insert the database list into.  It is only
used if the -CreateTable parameter is supplied.

.Parameter Force
If this parameter is supplied, and a table exists in the -OutDatabase with
the same name as the table name supplied in the $OutTable parameter, it will
be overwritten with the new table in the -OutDatabase.

If this paramter is not supplied and a table exists in the -OutDatabase
with the same name as is passed in the $OutTable parameter, an error
will be thrown.

.Example
.
Get-DatabaseListAsInsert `
    -Server 'Sage\Webdb'

This example will create a T-SQL insert statement that will insert the list
of databases on the Sage\Webdb server into a temporary table.  All that is
returned is the script.  The script must be executed manually to insert the
list into table.  (The table must be created separately.)

.Example
.
Get-DatabaseListAsInsert `
    -Server 'Sage\Webdb' `
    #-CreateTable `
    -OutServer 'sdc-sqldbadb' `
    -OutDatabase 'SqlInv' `
    -OutTable 'pb_Test' `
    -Force

This example will create a table called pb_Test in the SqlInv database on the
sdc-sqldbadb server.  No script is returned to the display.  (The table is
created automatically.)
#>
function Get-DatabaseListAsInsert {
    [cmdletbinding()]

    param(
        [Parameter (Mandatory=$true, ParameterSetName='Server')]
        [Parameter (Mandatory=$true, ParameterSetName='OutTable')]
        [string] $ServerInstance
        ,
        [Parameter (Mandatory=$true, ParameterSetName='OutTable')]
        [switch] $CreateTable
        ,
        [Parameter (Mandatory=$false, ParameterSetName='OutTable')]
        [string] $OutServer
        ,
        [Parameter (Mandatory=$true, ParameterSetName='OutTable')]
        [string] $OutDatabase
        ,
        [Parameter (Mandatory=$true, ParameterSetName='OutTable')]
        [string] $OutTable
        ,
        [Parameter (Mandatory=$false, ParameterSetName='OutTable')]
        [switch] $Force
         )

    try {
        $db_list = Get-PsDatabaseList -ServerList $ServerInstance | Select-Object -Property server, database_id, name | Sort-Object -Property server, database_id, name -Unique

        if ($CreateTable) {
            # Default $OutServer to $Server if it is blank.
            if (!$OutServer) {
                $OutServer = $ServerInstance
                }

            # Make sure we don't overwrite an existing table.
            $sql = "if exists (select 1 from $OutDatabase.sys.tables where name = '$OutTable') select 1 value_out else select 0 value_out"
            $rslt = (Invoke-Sqlcmd @sql_parms -ServerInstance $OutServer -Database $OutDatabase -Query $sql).value_out
            if ($rslt -eq 1) {
                # Table exists
                if ($force) {
                    # Drop the table
                    $sql = "drop table [$OutTable]"
                    Invoke-Sqlcmd @sql_parms -ServerInstance $OutServer -Database $OutDatabase -Query $sql        
                    }
                else {
                    # Abort and notify user that a table already exists.
                    throw "There is already a table by the name of: $OutTable.  Please choose a different name and try again."
                    }
                }

            # Create the Insert string.
            $insert_out = "insert into [$OutTable] values"
            foreach ($db in $db_list) {
                $insert_out = "$insert_out`n('$($db.server)', $($db.database_id), '$($db.name)'),"
                }
            $insert_out = $insert_out.substring(0,$insert_out.length-1)  # Remove the trailing comma.
    
             # Create the table and insert the list of databases.
            $sql = "create table [$OutTable] (server nvarchar(128), db_id bigint, db_name nvarchar(128))"
            Invoke-Sqlcmd @sql_parms -ServerInstance $OutServer -Database $OutDatabase -Query $sql
            Invoke-Sqlcmd @sql_parms -ServerInstance $OutServer -Database $OutDatabase -Query $insert_out
            }
        else {
            $insert_out = "insert into #db_list values"
            foreach ($db in $db_list) {
                $insert_out = "$insert_out`n($($db.database_id), '$($db.name)'),"
                }
            $insert_out = $insert_out.substring(0,$insert_out.length-1)
    
            $insert_out
            }
        }
    catch{
        throw "$_"
        }
    }
    
