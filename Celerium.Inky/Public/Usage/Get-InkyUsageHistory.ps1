function Get-InkyUsageHistory {
<#
    .SYNOPSIS
        Gets the billable mailbox usage history

    .DESCRIPTION
        The Get-InkyUsageHistory cmdlet gets the per team daily mailbox counts over a
        window plus an aggregate daily series across all teams in scope

        The window is defined either by the most recent N snapshots (Days) or by an
        explicit inclusive date range (StartDate & EndDate). The two modes are
        mutually exclusive

        Pagination is over the teams property. The daily_totals property is always
        returned in full

    .PARAMETER Days
        Return the N most recent snapshot days

        Allowed Value: 1-90

        Default value: 30

    .PARAMETER StartDate
        The first day of an explicit inclusive date range

        The range can be a maximum of 365 days

    .PARAMETER EndDate
        The last day of an explicit inclusive date range

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N teams

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all teams from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyUsageHistory

        Gets the usage of the 30 most recent snapshot days

    .EXAMPLE
        Get-InkyUsageHistory -Days 7 -AllResults

        Gets the usage of the 7 most recent snapshot days for every team

    .EXAMPLE
        Get-InkyUsageHistory -StartDate '2026-01-01' -EndDate '2026-01-31'

        Gets the usage for January 2026

    .NOTES
        Endpoints:
            GET /v1/usage/history

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsageHistory.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Days')]
    Param (
        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [ValidateRange(1, 90)]
        [int]$Days,

        [Parameter( Mandatory = $true, ParameterSetName = 'DateRange' )]
        [datetime]$StartDate,

        [Parameter( Mandatory = $true, ParameterSetName = 'DateRange' )]
        [datetime]$EndDate,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/usage/history'

        $UriParameters = @{}

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Days' -and $Days) { $UriParameters['days'] = $Days }

        if ($PSCmdlet.ParameterSetName -eq 'DateRange') {
            $UriParameters['start_date']    = $StartDate.ToString('yyyy-MM-dd')
            $UriParameters['end_date']      = $EndDate.ToString('yyyy-MM-dd')
        }

        if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
        if ($Limit)     { $UriParameters['limit']   = $Limit }
        elseif ($AllResults) { $UriParameters['limit'] = 999 }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'teams'

    }

    end {}

}
