function Remove-InkyAPIKey {
<#
    .SYNOPSIS
        Removes the API key & platform secret from the global variables

    .DESCRIPTION
        The Remove-InkyAPIKey cmdlet removes the API key & platform secret
        from the global variables

        This only affects the current session. Saved configuration files
        are removed with Remove-InkyModuleSettings

    .EXAMPLE
        Remove-InkyAPIKey

        Removes the API key & platform secret from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleApiKey) {
            $true   {
                if ($PSCmdlet.ShouldProcess('InkyModuleApiKey')) {
                    Remove-Variable -Name 'InkyModuleApiKey' -Scope Global -Force
                }
            }
            $false  { Write-Warning 'The Inky API key is not set. Nothing to remove' }
        }

        if ($InkyModulePlatformSecret) {
            if ($PSCmdlet.ShouldProcess('InkyModulePlatformSecret')) {
                Remove-Variable -Name 'InkyModulePlatformSecret' -Scope Global -Force
            }
        }

    }

    end {}

}
