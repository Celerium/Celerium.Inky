function Import-InkyModuleSettings {
<#
    .SYNOPSIS
        Imports the Inky BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-InkyModuleSettings cmdlet imports the Inky BaseURI, API, & JSON configuration
        information stored in the Inky configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

        If no configuration file exists baseline settings are loaded (US data center,
        user agent, & JSON depth)

        The INKY_BASE_URI, INKY_API_KEY, & INKY_PLATFORM_SECRET environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-InkyModuleSettings

        Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the Inky configuration file is:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Import-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the Inky configuration file in this example is:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Import-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1'
    )

    begin {
        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile

        # The module version is not always populated while the module is still loading (Windows PowerShell) so the manifest is used as a fallback
        $ModuleVersion = $null
        if ($MyInvocation.MyCommand.Module) { $ModuleVersion = $MyInvocation.MyCommand.Module.Version }

        if (-not $ModuleVersion -or $ModuleVersion -eq [version]'0.0') {
            $ManifestFolder = $PSScriptRoot
            while ($ManifestFolder -and -not (Test-Path -Path (Join-Path -Path $ManifestFolder -ChildPath 'Celerium.Inky.psd1'))) {
                $ManifestFolder = Split-Path -Path $ManifestFolder -Parent
            }

            if ($ManifestFolder) { $ModuleVersion = (Import-PowerShellDataFile -Path (Join-Path -Path $ManifestFolder -ChildPath 'Celerium.Inky.psd1')).ModuleVersion }
            else                 { $ModuleVersion = '0.0.0' }
        }

        $ModuleVersion = $ModuleVersion.ToString()

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.Inky/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.Inky/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.Inky/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

        # Windows PowerShell does not negotiate TLS 1.2 by default
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }
    }

    process {

        # Baseline settings are always refreshed so the user agent matches the loaded module version
        Set-Variable -Name 'InkyModuleUserAgent' -Value $UserAgent -Scope Global -Force
        Set-Variable -Name 'InkyModuleJSONConversionDepth' -Value 100 -Scope Global -Force

        if (Test-Path -Path $InkyConfig) {

            $TempConfig = Import-LocalizedData -BaseDirectory $InkyConfigPath -FileName $InkyConfigFile

            Set-Variable -Name 'InkyModuleBaseUri' -Value $TempConfig.InkyModuleBaseUri -Option ReadOnly -Scope Global -Force

            if ($TempConfig.InkyModuleApiKey) {
                $ApiKey = ConvertTo-SecureString $TempConfig.InkyModuleApiKey
                Set-Variable -Name 'InkyModuleApiKey' -Value $ApiKey -Option ReadOnly -Scope Global -Force
            }

            if ($TempConfig.InkyModulePlatformSecret) {
                $PlatformSecret = ConvertTo-SecureString $TempConfig.InkyModulePlatformSecret
                Set-Variable -Name 'InkyModulePlatformSecret' -Value $PlatformSecret -Option ReadOnly -Scope Global -Force
            }

            if ($TempConfig.InkyModuleJSONConversionDepth) {
                Set-Variable -Name 'InkyModuleJSONConversionDepth' -Value ([int]$TempConfig.InkyModuleJSONConversionDepth) -Scope Global -Force
            }

            Write-Verbose "Celerium.Inky Module configuration loaded successfully from [ $InkyConfig ]"

            Remove-Variable -Name 'TempConfig'

        }
        else {
            Write-Verbose "No configuration file found at [ $InkyConfig ] run Add-InkyAPIKey & Add-InkyBaseUri to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:INKY_BASE_URI) {
            try { Add-InkyBaseURI -BaseUri $env:INKY_BASE_URI }
            catch { Write-Warning "The INKY_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:INKY_API_KEY) {
            $EnvironmentApiKey = @{ ApiKey = $env:INKY_API_KEY }
            if ($env:INKY_PLATFORM_SECRET) { $EnvironmentApiKey['PlatformSecret'] = ConvertTo-SecureString -String $env:INKY_PLATFORM_SECRET -AsPlainText -Force }
            Add-InkyAPIKey @EnvironmentApiKey
            Remove-Variable -Name 'EnvironmentApiKey' -ErrorAction SilentlyContinue
        }
        elseif ($env:INKY_PLATFORM_SECRET) {
            Write-Warning 'The INKY_PLATFORM_SECRET environment variable requires the INKY_API_KEY environment variable, the platform secret was not loaded from the environment'
        }

    }

    end {}

}
