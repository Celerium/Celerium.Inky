function Get-InkyMe {
<#
    .SYNOPSIS
        Gets information about the current API key

    .DESCRIPTION
        The Get-InkyMe cmdlet gets metadata about the authenticated API key including
        its scope, permissions, lifecycle state, & expiration

        Useful as an integration health check. A successful response means the key works
        and the status property reports if it will keep working

            active  = normal state
            rotated = the key was replaced in the admin console & stops being accepted
                      at grace_expires_at

    .EXAMPLE
        Get-InkyMe

        Returns the metadata of the API key defined with Add-InkyAPIKey

    .EXAMPLE
        (Get-InkyMe).status

        Returns only the lifecycle status of the API key

    .NOTES
        Endpoints:
            GET /v1/me

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Authentication/Get-InkyMe.html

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

        $ResourceUri = '/v1/me'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri

    }

    end {}

}
