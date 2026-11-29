function Get-InkyModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Inky configuration settings

    .DESCRIPTION
        The Get-InkyModuleSettings cmdlet gets the saved Inky configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Inky configuration file

    .EXAMPLE
        Get-InkyModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-InkyModuleSettings

        The default location of the Inky configuration file is:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Get-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the Inky configuration file in this example is:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1',

        [Parameter()]
        [switch]$OpenConfigFile
    )

    begin {
        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile
    }

    process {

        if (Test-Path -Path $InkyConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $InkyConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $InkyConfigPath -FileName $InkyConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $InkyConfig ]"
        }

    }

    end {}

}
