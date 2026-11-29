function New-InkyReportedMailReport {
<#
    .SYNOPSIS
        Reviews a user report on a reported-mail item

    .DESCRIPTION
        The New-InkyReportedMailReport cmdlet records the review outcome of one user report
        under an item of a reported-mail record: confirm the judgment of the reporter or reject it

        The report is addressed through its record and item. A report which is not on the item,
        or an item which is not on the record, returns a 404

        Returns the full record

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER ReportId
        The id of the user report, as carried on each report inside the record detail

        Accepts pipeline input by property name (report_id)

    .PARAMETER Status
        The review outcome

        Allowed Values:
            confirmed
            rejected

    .EXAMPLE
        New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status confirmed

        Confirms the judgment of the reporter

    .EXAMPLE
        New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status rejected

        Rejects the judgment of the reporter

    .NOTES
        Beta endpoint which may change or be removed without notice

        Requires the reported_mail.execute permission

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/reports/{report_id}:review

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailReport.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Review', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [Alias('report_id')]
        [int]$ReportId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Review' )]
        [ValidateSet('confirmed', 'rejected')]
        [string]$Status
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/reports/$ReportId`:review"

        #Region     [ Data Construction ]

        $Data = @{ status = $Status }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
