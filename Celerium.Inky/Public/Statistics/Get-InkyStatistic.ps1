function Get-InkyStatistic {
<#
    .SYNOPSIS
        Gets the daily message counts of an Inky team

    .DESCRIPTION
        The Get-InkyStatistic cmdlet gets the daily counts of the inbound mail Inky analysed
        for a single team. Every day of the window has an entry, a zero is a count and not a gap

        Verdict         Daily counts by verdict (neutral, caution and danger)
        Reason          Daily counts by the detections behind the verdicts
        ResultCategory  Daily counts by result category, the finer cut of the verdict

        The window is made of whole UTC days that have closed. It defaults to the last 30 days
        ending yesterday, may span at most 90 days and may reach back at most 179 days.
        The whole window is returned in one response, the statistics are not paginated

        Returns the raw API response

    .PARAMETER TeamId
        The id of the team to get statistics for

        Organization nodes are refused by the API. Read the estate team by team

        Accepts pipeline input by property name (team_id)

    .PARAMETER Since
        First UTC day of the window (inclusive)

        Only the date part is used. Defaults to 29 days before Until

    .PARAMETER Until
        Last UTC day of the window (inclusive)

        Only the date part is used. Defaults to yesterday (UTC), today or later is refused

    .PARAMETER ByReason
        Get the daily counts by reason instead of by verdict

    .PARAMETER Reason
        Narrow the rows to this reason by its message code

        Multiple codes can be defined. An unknown code is rejected by the API

    .PARAMETER ByResultCategory
        Get the daily counts by result category instead of by verdict

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust'

        Gets the daily verdict counts of the last 30 days

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -Since (Get-Date).AddDays(-14) -Until (Get-Date).AddDays(-1)

        Gets the daily verdict counts of the last 14 closed days

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -ByReason -Reason 'reason_one'

        Gets the daily counts of a single detection

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -ByResultCategory

        Gets the daily counts by result category

    .NOTES
        Beta endpoints which may change or be removed without notice

        The endpoints reject any query parameter they do not declare with a 400 VALIDATION_ERROR

        Endpoints:
            GET /beta/teams/{team_id}/statistics
            GET /beta/teams/{team_id}/statistics/reasons
            GET /beta/teams/{team_id}/statistics/result_categories

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Statistics/Get-InkyStatistic.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Verdict')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ResultCategory' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'ResultCategory' )]
        [datetime]$Since,

        [Parameter( Mandatory = $false, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'ResultCategory' )]
        [datetime]$Until,

        [Parameter( Mandatory = $true, ParameterSetName = 'Reason' )]
        [switch]$ByReason,

        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [ValidateNotNullOrEmpty()]
        [string[]]$Reason,

        [Parameter( Mandatory = $true, ParameterSetName = 'ResultCategory' )]
        [switch]$ByResultCategory
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/statistics"

        switch ($PSCmdlet.ParameterSetName) {
            'Verdict'           { $ResourceUri = $TeamPath }
            'Reason'            { $ResourceUri = "$TeamPath/reasons" }
            'ResultCategory'    { $ResourceUri = "$TeamPath/result_categories" }
        }

        #Region     [ Parameter Translation ]

        if ($PSBoundParameters.ContainsKey('Since')) { $UriParameters['since'] = $Since.ToString('yyyy-MM-dd') }
        if ($PSBoundParameters.ContainsKey('Until')) { $UriParameters['until'] = $Until.ToString('yyyy-MM-dd') }

        if ($PSCmdlet.ParameterSetName -eq 'Reason' -and $Reason) { $UriParameters['reason'] = @($Reason) }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
