function Get-InkyAPIKey {
<#
    .SYNOPSIS
        Gets the Inky API key

    .DESCRIPTION
        The Get-InkyAPIKey cmdlet gets the Inky API key from
        the global variable and returns it as an object

    .PARAMETER AsPlainText
        Decrypt and return the API key & platform secret in plain text

    .EXAMPLE
        Get-InkyAPIKey

        Gets the API key & platform secret and returns them as an object. Both
        values are returned as secure strings

    .EXAMPLE
        Get-InkyAPIKey -AsPlainText

        Gets the API key & platform secret and returns them as an object. Both
        values are returned as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        if (-not $InkyModuleApiKey) {
            Write-Warning 'The Inky API key is not set. Run Add-InkyAPIKey to set the API key'
            return
        }

        if ($AsPlainText) {

            [PSCustomObject]@{
                ApiKey          = [System.Net.NetworkCredential]::new('', $InkyModuleApiKey).Password
                PlatformSecret  = if ($InkyModulePlatformSecret) { [System.Net.NetworkCredential]::new('', $InkyModulePlatformSecret).Password } else { $null }
            }

        }
        else {

            [PSCustomObject]@{
                ApiKey          = $InkyModuleApiKey
                PlatformSecret  = $InkyModulePlatformSecret
            }

        }

    }

    end {}

}
