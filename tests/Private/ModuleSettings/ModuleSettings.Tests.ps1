<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky ModuleSettings functions

    .DESCRIPTION
        Pester tests for the Celerium.Inky Export-InkyModuleSettings, Get-InkyModuleSettings,
        Import-InkyModuleSettings, & Remove-InkyModuleSettings functions

        All tests use a temporary folder. The current user's Celerium.Inky configuration is never changed

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ModuleSettings\ModuleSettings.Tests.ps1 -Output Detailed

        Runs a pester test and outputs detailed results

    .INPUTS
        N/A

    .OUTPUTS
        N/A

    .NOTES
        N/A

    .LINK
        https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='5.6.1' }

#Region     [ Parameters ]

#Available in Discovery & Run
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Inky',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

BeforeAll {

    $RootPath = ($PSCommandPath -split '[\\/]tests[\\/]')[0]

    if (-not $Version) { $Version = (Import-PowerShellDataFile -Path (Join-Path -Path $RootPath -ChildPath "$ModuleName/$ModuleName.psd1")).ModuleVersion }

    switch ($BuildTarget) {
        'built'     { $ModulePath = Join-Path -Path $RootPath -ChildPath "build/$ModuleName/$Version" }
        'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath "$ModuleName" }
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    Import-Module -Name (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1") -ErrorAction Stop *> $null

    $ExportPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.Inky.Tests.$([guid]::NewGuid().ToString('N'))"

}

AfterAll {

    if (Test-Path -Path $ExportPath) { Remove-InkyModuleSettings -InkyConfigPath $ExportPath }

    Remove-InkyAPIKey -WarningAction SilentlyContinue
    Remove-InkyBaseURI -WarningAction SilentlyContinue

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform = ($IsWindows -or $PSVersionTable.PSEdition -eq 'Desktop')
}

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] ModuleSettings functions with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "[ Export-InkyModuleSettings ] testing function" {

        BeforeEach {
            Add-InkyBaseURI -DataCenter EU
            Add-InkyAPIKey -ApiKey 'export-key' -PlatformSecret (ConvertTo-SecureString 'export-platform' -AsPlainText -Force)
        }

        It "Should export successfully" {
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -ErrorVariable ModuleSettingsError -WarningAction SilentlyContinue

            $ModuleSettingsError | Should -BeNullOrEmpty
            Join-Path -Path $ExportPath -ChildPath 'config.psd1' | Should -Exist
        }

        It "Configuration directory should be hidden on Windows" -Skip:(-not $IsWindowsPlatform) {
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-Item -Path $ExportPath -Force).Attributes | Should -BeLike '*Hidden*'
        }

        It "Configuration file should contain required values & not the plain text secrets" {
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue

            $ConfigFile = Import-PowerShellDataFile -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1')

            $ConfigFile.InkyModuleBaseUri               | Should -Be 'https://api.eu.inkyphishfence.com'
            $ConfigFile.InkyModuleApiKey                | Should -Not -BeNullOrEmpty
            $ConfigFile.InkyModulePlatformSecret        | Should -Not -BeNullOrEmpty
            $ConfigFile.InkyModuleUserAgent             | Should -Not -BeNullOrEmpty
            $ConfigFile.InkyModuleJSONConversionDepth   | Should -Not -BeNullOrEmpty

            Get-Content -Path (Join-Path -Path $ExportPath -ChildPath 'config.psd1') -Raw | Should -Not -Match 'export-key|export-platform'
        }

        It "Should fail when the API key is not set" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            { Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue } | Should -Throw '*InkyModuleApiKey*'
        }

    }

    Context "[ Get-InkyModuleSettings ] testing function" {

        It "Should return nothing when the configuration file does not exist" {
            Get-InkyModuleSettings -InkyConfigPath (Join-Path -Path $ExportPath -ChildPath 'missing') | Should -BeNullOrEmpty
        }

        It "Should return the saved configuration" {
            Add-InkyBaseURI -DataCenter EU
            Add-InkyAPIKey -ApiKey 'export-key'
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue

            (Get-InkyModuleSettings -InkyConfigPath $ExportPath).InkyModuleBaseUri | Should -Be 'https://api.eu.inkyphishfence.com'
        }

    }

    Context "[ Import-InkyModuleSettings ] testing function" {

        It "Should round trip the saved configuration" {
            Add-InkyBaseURI -DataCenter EU
            Add-InkyAPIKey -ApiKey 'round-trip-key' -PlatformSecret (ConvertTo-SecureString 'round-trip-platform' -AsPlainText -Force)
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-InkyAPIKey -WarningAction SilentlyContinue
            Remove-InkyBaseURI -WarningAction SilentlyContinue

            Import-InkyModuleSettings -InkyConfigPath $ExportPath

            Get-InkyBaseURI | Should -Be 'https://api.eu.inkyphishfence.com'
            $Keys = Get-InkyAPIKey -AsPlainText
            $Keys.ApiKey            | Should -Be 'round-trip-key'
            $Keys.PlatformSecret    | Should -Be 'round-trip-platform'
        }

        It "Should load baseline settings when there is no configuration file" {
            Import-InkyModuleSettings -InkyConfigPath (Join-Path -Path $ExportPath -ChildPath 'missing')

            $InkyModuleUserAgent            | Should -Match '^Celerium\.Inky/'
            $InkyModuleJSONConversionDepth  | Should -BeGreaterThan 0
        }

    }

    Context "[ Remove-InkyModuleSettings ] testing function" {

        It "Should not remove the folder with WhatIf" {
            Add-InkyBaseURI -DataCenter US
            Add-InkyAPIKey -ApiKey 'remove-key'
            Export-InkyModuleSettings -InkyConfigPath $ExportPath -WarningAction SilentlyContinue

            Remove-InkyModuleSettings -InkyConfigPath $ExportPath -WhatIf

            $ExportPath | Should -Exist
        }

        It "Should remove the folder" {
            Remove-InkyModuleSettings -InkyConfigPath $ExportPath

            $ExportPath | Should -Not -Exist
        }

        It "Should warn when the folder does not exist" {
            Remove-InkyModuleSettings -InkyConfigPath $ExportPath -WarningVariable RemoveWarning -WarningAction SilentlyContinue

            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

}
