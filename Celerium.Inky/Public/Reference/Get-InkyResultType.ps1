function Get-InkyResultType {
<#
    .SYNOPSIS
        Gets the Inky verdict types

    .DESCRIPTION
        The Get-InkyResultType cmdlet gets every result_type the allow-list and block-list
        can return, with the name the Inky console shows for it, what it means, which criterion
        fields an allow-list verdict takes and where a rule carrying it can be authored

        The code is the identifier, the label is not. Two codes can resolve to the same label,
        so key on code. Labels and descriptions are EN-US

        The response is not paginated and the endpoint takes no parameters. The vocabulary is
        small and static, so the result is safe to cache

        Returns the raw API response

    .EXAMPLE
        Get-InkyResultType

        Gets every verdict type

    .EXAMPLE
        $ResultTypes = Get-InkyResultType

        Stores the vocabulary so it can be reused without calling the API again

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            GET /beta/result_types

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Reference/Get-InkyResultType.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $ResourceUri = '/beta/result_types'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
