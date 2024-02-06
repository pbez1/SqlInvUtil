function Send-DBMail {
    [cmdletbinding()]

    Param(
        [Parameter (Mandatory=$true)]
        [string] $Subject
        ,
        [Parameter (Mandatory=$true)]
        [string] $MailMessage
        ,
        [Parameter (Mandatory=$false)]
        [string] $Recipients
        ,
        [Parameter (Mandatory=$false)]
        [string] $MailProfile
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

    try {
        if ($Recipients) {$mail_to = "N'" + $Recipients + "'"} else {$mail_to = "dbo.uf_get_email('lead_dba')"}
        if ($MailProfile) {$mail_profile = "N'" + $MailProfile + "'"} else {$mail_profile = "dbo.uf_get_sysinfo('sql_mail_profile')"}

        # Get the name of the calling function
        $Subject = "DSI Alert: $Subject"

        $sql_sendmail = "
            declare 
                @mail_profile   nvarchar(255),
                @mail_to        nvarchar(255)

            -- Get the default email information if no email was specified
            select @mail_to = $mail_to
            select @mail_profile = $mail_profile
            
            exec msdb.dbo.sp_send_dbmail
                @profile_name = @mail_profile,
                @recipients = @mail_to,
                @subject = '$Subject',
                @body = N'$MailMessage'
            "

        Invoke-Sqlcmd @sql_parms -ServerInstance $SqlInvServer -Database $SqlInvDatabase -Query $sql_sendmail
        }
    catch {
        throw "Error (Send-DBMail): Unable to send an email message.  $_"
        }
    }
        
