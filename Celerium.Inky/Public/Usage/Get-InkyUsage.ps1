function Get-InkyUsage {
<#
    .SYNOPSIS
        Gets the current billable mailbox usage

    .DESCRIPTION
        The Get-InkyUsage cmdlet gets the most recent billable mailbox usage
        snapshot, broken down by team

        Returns the raw API response. The per team usage is found in the teams
        property and the aggregate in the summary property

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyUsage

        Gets the first 50 teams of the current usage snapshot

    .EXAMPLE
        Get-InkyUsage -AllResults

        Gets the usage of every team in scope

    .NOTES
        Endpoints:
            GET /v1/usage

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsage.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $false )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/usage'

        $UriParameters = @{}

        #Region     [ Parameter Translation ]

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
