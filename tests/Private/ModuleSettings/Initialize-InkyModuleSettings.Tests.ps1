<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky Initialize-InkyModuleSettings script

    .DESCRIPTION
        Pester tests which validate the baseline settings that are loaded when the
        Celerium.Inky module is imported

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ModuleSettings\Initialize-InkyModuleSettings.Tests.ps1 -Output Detailed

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

}

AfterAll {
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] module import settings with [ $PesterTestName ]" -Tag @('moduleSettings') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "Baseline settings loaded on import" {

        It "Should define a user agent for the current PowerShell edition" {
            $InkyModuleUserAgent | Should -Match '^Celerium\.Inky/\d+\.\d+\.\d+'
            $InkyModuleUserAgent | Should -Match 'PowerShell'
        }

        It "Should define the JSON conversion depth" {
            $InkyModuleJSONConversionDepth | Should -BeGreaterThan 0
        }

        It "Should not expose private settings through exported variables" {
            (Get-Module -Name $ModuleName).ExportedVariables.Count | Should -Be 0
        }

    }

    Context "Environment variables" {

        BeforeAll {
            $SavedEnvironment = @{}
            foreach ($Name in 'INKY_BASE_URI', 'INKY_API_KEY', 'INKY_PLATFORM_SECRET') { $SavedEnvironment[$Name] = [Environment]::GetEnvironmentVariable($Name) }
            $ConfigPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.Inky.Tests.$([guid]::NewGuid().ToString('N'))"
        }

        AfterAll {
            foreach ($Name in $SavedEnvironment.Keys) { [Environment]::SetEnvironmentVariable($Name, $SavedEnvironment[$Name]) }
            Remove-InkyAPIKey -WarningAction SilentlyContinue
            Remove-InkyBaseURI -WarningAction SilentlyContinue
        }

        It "Should load the INKY_BASE_URI & INKY_API_KEY environment variables" {
            [Environment]::SetEnvironmentVariable('INKY_BASE_URI', 'https://api.eu.inkyphishfence.com/')
            [Environment]::SetEnvironmentVariable('INKY_API_KEY', 'unit-test-environment-key')
            [Environment]::SetEnvironmentVariable('INKY_PLATFORM_SECRET', $null)

            Import-InkyModuleSettings -InkyConfigPath $ConfigPath

            Get-InkyBaseURI | Should -Be 'https://api.eu.inkyphishfence.com'
            [System.Net.NetworkCredential]::new('', $InkyModuleApiKey).Password | Should -Be 'unit-test-environment-key'
        }

        It "Should load the INKY_PLATFORM_SECRET environment variable with the API key" {
            [Environment]::SetEnvironmentVariable('INKY_API_KEY', 'unit-test-environment-key')
            [Environment]::SetEnvironmentVariable('INKY_PLATFORM_SECRET', 'unit-test-environment-secret')

            Import-InkyModuleSettings -InkyConfigPath $ConfigPath

            [System.Net.NetworkCredential]::new('', $InkyModulePlatformSecret).Password | Should -Be 'unit-test-environment-secret'
        }

        It "Should ignore the INKY_PLATFORM_SECRET environment variable without an API key" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue
            [Environment]::SetEnvironmentVariable('INKY_API_KEY', $null)
            [Environment]::SetEnvironmentVariable('INKY_PLATFORM_SECRET', 'unit-test-environment-secret')

            Import-InkyModuleSettings -InkyConfigPath $ConfigPath -WarningVariable EnvironmentWarning -WarningAction SilentlyContinue

            $EnvironmentWarning | Should -Not -BeNullOrEmpty
            Get-Variable -Name InkyModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

    }

}
