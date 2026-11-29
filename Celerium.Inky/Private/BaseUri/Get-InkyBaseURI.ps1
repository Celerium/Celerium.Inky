function Get-InkyBaseURI {
<#
    .SYNOPSIS
        Shows the Inky base URI

    .DESCRIPTION
        The Get-InkyBaseURI cmdlet shows the Inky base URI from
        the global variable

    .EXAMPLE
        Get-InkyBaseURI

        Shows the Inky base URI value defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleBaseUri) {
            $true   { $InkyModuleBaseUri }
            $false  { Write-Warning 'The Inky base URI is not set. Run Add-InkyBaseURI to set the base URI. Requests default to https://api.inkyphishfence.com' }
        }

    }

    end {}

}
