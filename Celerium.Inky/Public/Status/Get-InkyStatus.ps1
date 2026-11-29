function Get-InkyStatus {
<#
    .SYNOPSIS
        Gets the Inky API health status

    .DESCRIPTION
        The Get-InkyStatus cmdlet performs the Inky API health check

        This endpoint is a static health check which does not require
        authentication and reaches no dependencies

    .EXAMPLE
        Get-InkyStatus

        Returns the health status of the Inky API

    .EXAMPLE
        Get-InkyStatus | Select-Object -ExpandProperty status

        Returns only the status value (ok when the API is healthy)

    .NOTES
        Endpoints:
            GET /v1/status

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Status/Get-InkyStatus.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/status'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -NoAuthentication

    }

    end {}

}
