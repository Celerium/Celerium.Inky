function Add-InkyBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Inky API connection

    .DESCRIPTION
        The Add-InkyBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        The API stability prefix (/v1 or /beta) is part of each endpoint
        and is not part of the base URI

    .PARAMETER BaseUri
        Sets the base URI for the Inky API connection. Helpful
        if using a custom API gateway

    .PARAMETER DataCenter
        Defines the data center (region) to use which in turn defines which
        base API URL is used

        Allowed values:
        'US', 'EU'

            'US'    = 'https://api.inkyphishfence.com'
            'EU'    = 'https://api.eu.inkyphishfence.com'

        Default value: US

    .EXAMPLE
        Add-InkyBaseURI

        The base URI will use https://api.inkyphishfence.com

    .EXAMPLE
        Add-InkyBaseURI -DataCenter EU

        The base URI will use https://api.eu.inkyphishfence.com

    .EXAMPLE
        Add-InkyBaseURI -BaseUri 'https://gateway.celerium.org'

        The base URI will use https://gateway.celerium.org

    .EXAMPLE
        'https://gateway.celerium.org' | Add-InkyBaseURI

        The base URI will use https://gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'PreDefinedUri')]
    [Alias('Set-InkyBaseURI')]
    Param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri,

        [Parameter(Mandatory = $false, ParameterSetName = 'PreDefinedUri')]
        [ValidateSet('US', 'EU')]
        [Alias('Region')]
        [string]$DataCenter = 'US'
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {
            'PreDefinedUri' {
                switch ($DataCenter) {
                    'US'    { $BaseUri = 'https://api.inkyphishfence.com'    }
                    'EU'    { $BaseUri = 'https://api.eu.inkyphishfence.com' }
                }
            }
            'CustomUri'     { $BaseUri = $BaseUri.TrimEnd('/', '\') }
        }

        Set-Variable -Name 'InkyModuleBaseUri' -Value $BaseUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
