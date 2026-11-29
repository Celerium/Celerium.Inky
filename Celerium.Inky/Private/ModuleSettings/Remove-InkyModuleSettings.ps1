function Remove-InkyModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Inky configuration folder

    .DESCRIPTION
        The Remove-InkyModuleSettings cmdlet removes the Inky folder and its files
        This cmdlet also has the option to remove sensitive Inky variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.Inky

        This cmdlet only removes the defined configuration folder. Use -WhatIf to preview the change

    .PARAMETER InkyConfigPath
        Define the location of the Inky configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER AndVariables
        Define if sensitive Inky variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-InkyModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the Inky configuration folder is:
            $env:USERPROFILE\Celerium.Inky

    .EXAMPLE
        Remove-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive Inky variables exist then they are removed as well

        The location of the Inky configuration folder in this example is:
            C:\Celerium.Inky

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $InkyConfigPath)  {

            if ($PSCmdlet.ShouldProcess($InkyConfigPath, 'Remove Celerium.Inky configuration folder')) {

                Remove-Item -Path $InkyConfigPath -Recurse -Force

                if (!(Test-Path $InkyConfigPath)) {
                    Write-Verbose "The Celerium.Inky configuration folder has been removed successfully from [ $InkyConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.Inky configuration folder could not be removed from [ $InkyConfigPath ]"
                }

            }

            If ($AndVariables) {
                Remove-InkyAPIKey -WhatIf:$WhatIfPreference
                Remove-InkyBaseURI -WhatIf:$WhatIfPreference
            }

        }
        else {
            Write-Warning "No configuration folder found at [ $InkyConfigPath ]"
        }

    }

    end {}

}
