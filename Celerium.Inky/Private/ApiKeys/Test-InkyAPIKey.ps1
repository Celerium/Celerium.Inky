function Test-InkyAPIKey {
<#
    .SYNOPSIS
        Test the Inky API key

    .DESCRIPTION
        The Test-InkyAPIKey cmdlet tests the base URI & API key that are defined
        in the Add-InkyBaseURI & Add-InkyAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        deployment tools

        The Inky /v1/me endpoint is called in this test as it requires a valid
        API key (and a valid signature for partner integration keys)

    .PARAMETER BaseUri
        Define the base URI for the Inky API connection
        using Inky's URI or a custom URI

        By default the value used is the one defined by the
        Add-InkyBaseURI function

    .EXAMPLE
        Test-InkyAPIKey

        Tests the base URI & API key that are defined in the
        Add-InkyBaseURI & Add-InkyAPIKey cmdlets

    .EXAMPLE
        Test-InkyAPIKey -BaseUri https://api.eu.inkyphishfence.com

        Tests the defined base URI & API key that was defined in
        the Add-InkyAPIKey cmdlet

        The full base uri test path in this example is:
            https://api.eu.inkyphishfence.com/v1/me

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Test-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $(if ($InkyModuleBaseUri) { $InkyModuleBaseUri } else { 'https://api.inkyphishfence.com' })
    )

    begin { $ResourceUri = '/v1/me' }

    process {

        $Uri = $BaseUri + $ResourceUri

        Write-Verbose "Testing API key against [ $Uri ]"

        try {

            $Headers = Get-InkyRequestHeader -Method GET -Uri $Uri

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $Uri
                'Headers'           = $Headers
                'UseBasicParsing'   = $true
            }
            if ($InkyModuleUserAgent) { $Parameters['UserAgent'] = $InkyModuleUserAgent }

            $Response = Invoke-WebRequest @Parameters -ErrorAction Stop

            [PSCustomObject]@{
                StatusCode          = [int]$Response.StatusCode
                StatusDescription   = $Response.StatusDescription
                URI                 = $Uri
            }

        }
        catch {

            $Detail = Get-InkyErrorDetail -ErrorRecord $_

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = $Detail.StatusCode
                ErrorCode           = $Detail.ErrorCode
                Message             = $Detail.Message
                URI                 = $Uri
            }

        }
        finally {
            if ($Headers) { $Headers.Clear() }
        }

    }

    end {}

}
