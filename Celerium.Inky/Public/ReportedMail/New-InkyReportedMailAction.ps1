function New-InkyReportedMailAction {
<#
    .SYNOPSIS
        Applies an allow-list or block-list action to a reported-mail item

    .DESCRIPTION
        The New-InkyReportedMailAction cmdlet applies one option from the actions listing of a
        reported-mail item, addressed by its action_id

        The server recomputes the current options and matches the id, the request never carries
        match criteria. The matched rule is written to the allow-list or block-list of the team
        of the record and the response carries the id of the created entry

        Valid action ids are returned by Get-InkyReportedMailAction

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER ActionId
        The action_id of one option returned by Get-InkyReportedMailAction

        Maximum length: 64 characters

        Accepts pipeline input by property name (action_id)

    .EXAMPLE
        New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ActionId 'a1b2c3d4e5f60718'

        Applies the option to the allow-list or block-list of the team

    .EXAMPLE
        Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId | Select-Object -ExpandProperty actions | Select-Object -First 1 | New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId

        Applies the first available option returned for the item

    .NOTES
        Beta endpoint which may change or be removed without notice

        Requires reported_mail.execute plus the create permission of the target list
        (allow_list.create or block_list.create). A privileged allow option also requires
        allow_list.execute. A 409 is returned when an equivalent rule is already active

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions:apply

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailAction.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Apply', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [ValidateLength(1, 64)]
        [Alias('action_id')]
        [string]$ActionId
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/actions:apply"

        #Region     [ Data Construction ]

        $Data = @{ action_id = $ActionId }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
