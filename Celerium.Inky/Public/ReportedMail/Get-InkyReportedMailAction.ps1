function Get-InkyReportedMailAction {
<#
    .SYNOPSIS
        Gets the actions available for a reported-mail item

    .DESCRIPTION
        The Get-InkyReportedMailAction cmdlet gets the allow-list and block-list options
        available for the message of a reported-mail item

        Each option carries a stable action_id and the exact criteria the rule would match.
        Options whose rule is already active on the team carry already_exists = true.
        Use the action_id with New-InkyReportedMailAction to apply an option

        Returns the raw API response. The options are found in the actions property

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record, as returned in the items of the record

        Accepts pipeline input by property name (item_id)

    .EXAMPLE
        Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -ItemId '8c1d4e60-2a97-4b13-8f52-6e0b93d7a1c4'

        Gets the allow-list and block-list options for the item

    .EXAMPLE
        (Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId).actions | Where-Object { -not $_.already_exists }

        Gets only the options whose rule does not exist yet on the team

    .NOTES
        Beta endpoint which may change or be removed without notice

        This read requires the reported_mail.execute permission, a key holding only
        reported_mail.read receives a 403

        Endpoints:
            GET /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMailAction.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/actions"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
