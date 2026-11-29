function Remove-InkyBaseURI {
<#
    .SYNOPSIS
        Removes the Inky base URI global variable

    .DESCRIPTION
        The Remove-InkyBaseURI cmdlet removes the Inky base URI from
        the global variable

        Once removed, requests default to the US data center

    .EXAMPLE
        Remove-InkyBaseURI

        Removes the Inky base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('InkyModuleBaseUri')) {
                    Remove-Variable -Name 'InkyModuleBaseUri' -Scope Global -Force
                }
            }
            $false  { Write-Warning 'The Inky base URI variable is not set. Nothing to remove' }

        }

    }

    end {}

}
