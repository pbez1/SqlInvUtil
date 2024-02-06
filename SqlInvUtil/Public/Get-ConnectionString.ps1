Function Get-ConnectionString {
    [cmdletbinding()]
    Param(
        [Parameter (Mandatory=$true)]
        [string] $ServerInstance
        , 
        [Parameter (Mandatory=$true)]
        [string] $Database
        , 
        [Parameter (Mandatory=$false)]
        [string] $Username
        , 
        [Parameter (Mandatory=$false)]
        [string] $Password
        , 
        [Parameter (Mandatory=$false)]
        [string] $ConnectionTimeout = 15
        )
    
    if ($Username) {
        "Server={0};Database={1};User ID={2};Password={3};Trusted_Connection=False;Connect Timeout={4}" -f $ServerInstance,$Database,$Username,$Password,$ConnectionTimeout
        }
    else {
        "Server={0};Database={1};Integrated Security=True;Connect Timeout={2}" -f $ServerInstance,$Database,$ConnectionTimeout
        }
    }
      
