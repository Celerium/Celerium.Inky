function Export-InkyModuleSettings {
<#
    .SYNOPSIS
        Exports the Inky BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-InkyModuleSettings cmdlet exports the Inky BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        The contents of a SecureString are NOT encrypted on Linux & macOS. It is recommended to use a more secure
        & cross-platform storage method on those platforms

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-InkyModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's Inky configuration file located at:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Export-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's Inky configuration file located at:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Export-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose 'Secrets are stored using Windows Data Protection API (DPAPI)'
        }
        else {
            Write-Warning 'DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or macOS. It is recommended to use a more secure & cross-platform storage method'
        }

        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile

        $RequiredVariables = 'InkyModuleBaseUri', 'InkyModuleApiKey', 'InkyModuleUserAgent', 'InkyModuleJSONConversionDepth'
        $MissingVariables  = $RequiredVariables | Where-Object { -not (Get-Variable -Name $_ -Scope Global -ErrorAction SilentlyContinue) }

        if ($MissingVariables) {
            Write-Error "The required module variable(s) [ $($MissingVariables -join ', ') ] are not set. Failed to export Inky Module settings to [ $InkyConfig ]" -ErrorAction Stop
        }

        $ApiKey         = $InkyModuleApiKey | ConvertFrom-SecureString
        $PlatformSecret = if ($InkyModulePlatformSecret) { $InkyModulePlatformSecret | ConvertFrom-SecureString } else { '' }

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $InkyConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor 'Hidden' }
        }
        else{
            New-Item -Path $InkyConfigPath -ItemType Directory -Force > $null
        }

        # Single quotes are doubled so values can never break out of the psd1 string
        $Settings = [ordered]@{
            InkyModuleBaseUri               = $InkyModuleBaseUri
            InkyModuleApiKey                = $ApiKey
            InkyModulePlatformSecret        = $PlatformSecret
            InkyModuleUserAgent             = $InkyModuleUserAgent
            InkyModuleJSONConversionDepth   = $InkyModuleJSONConversionDepth
        }

        $Content = "@{`n"
        foreach ($Key in $Settings.Keys) {
            $Content += "    {0,-31} = '{1}'`n" -f $Key, ([string]$Settings[$Key]).Replace("'", "''")
        }
        $Content += '}'

        $Content | Out-File -FilePath $InkyConfig -Force

    }

    end {}

}
