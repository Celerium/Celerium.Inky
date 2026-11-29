<#
.NOTES
    Copyright 1990-2025 Celerium

    NAME: Celerium.Inky.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2023-04-1
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Celerium.Inky module manifest file

.DESCRIPTION
    Pester tests for the Celerium.Inky module manifest file

.PARAMETER ModuleName
    The name of the local module to import

    Default value: Celerium.Inky

.PARAMETER Version
    The version of the local module to import

    If the 'buildTarget' is set to 'built' this parameter is also used to find the built module

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\Celerium.Inky.Tests.ps1

    Runs the tests against the manifest file

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

#Region     [ Parameters ]

#Available in Discovery & Run
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Inky',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

#Available in Describe and Context but NOT It
#Can be used in [ It ] with [ -TestCases @{ VariableName = $VariableName } ]
    BeforeDiscovery{
        $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    }

#Available inside It but NOT Describe or Context
    BeforeAll {

        $TestsPath = $PSScriptRoot
        while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
        . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

        $RootPath       = Get-TestRootPath
        $ModulePath     = Get-TestModulePath -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
        $SourcePath     = Join-Path -Path $RootPath -ChildPath $ModuleName

        $ModulePsd1     = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
        $ModulePsm1     = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psm1"

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

        $Module         = Get-Module -Name $ModuleName | Select-Object * -ExcludeProperty Definition
        $ModuleFiles    = Get-ChildItem -Path $ModulePath -File -Recurse

        # Every function in the source folders is expected to be exposed when the module is imported
        $SourceFiles        = @(Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Private'), (Join-Path -Path $SourcePath -ChildPath 'Public') -Filter '*.ps1' -Recurse)
        $SourceFunctions    = foreach ($File in $SourceFiles) {
                                $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
                                $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] } | ForEach-Object { $_.Name }
                            }

    }

    AfterAll{
        Remove-TestModule -ModuleName $ModuleName
    }

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "[ $ModuleName.psd1 ] general manifest data" {

        It "Manifest [ RootModule ] has valid data" {
            $Module.RootModule | Should -Be 'Celerium.Inky.psm1'
        }

        It "Manifest [ ModuleVersion ] has valid data" {
            $Module.Version | Should -BeGreaterOrEqual $Version
        }

        It "Manifest [ GUID ] has valid data" {
            $Module.GUID | Should -Be 'c123060b-6714-42f8-ba52-7ca4eb994b2f'
            $Module.GUID.ToString() | Should -Match '^c12'
        }

        It "Manifest [ Author ] has valid data" {
            $Module.Author | Should -Be 'David Schulte'
        }

        It "Manifest [ CompanyName ] has valid data" {
            $Module.CompanyName | Should -Be 'Celerium'
        }

        It "Manifest [ Copyright ] has valid data" {
            $Module.Copyright | Should -Be 'https://github.com/Celerium/Celerium.Inky/blob/main/LICENSE'
        }

        It "Manifest [ Description ] is not empty" {
            $Module.Description | Should -Not -BeNullOrEmpty
        }

        It "Manifest [ PowerShellVersion ] has valid data" {
            $Module.PowerShellVersion | Should -BeGreaterOrEqual '5.1'
        }

        It "Manifest [ NestedModules ] has valid data" {
            switch ($BuildTarget) {
                'built'     { ($Module.NestedModules.Name | Measure-Object).Count | Should -Be 0 }
                'notBuilt'  { ($Module.NestedModules.Name | Measure-Object).Count | Should -Be $SourceFiles.Count }
            }
        }

        It "Manifest [ FunctionsToExport ] exposes every private & public function" {
            $Module.ExportedFunctions.Count | Should -Be $SourceFunctions.Count
            $Module.ExportedFunctions.Keys | Should -Not -Contain $null
            foreach ($Function in $SourceFunctions) {
                $Module.ExportedFunctions.Keys | Should -Contain $Function
            }
        }

        It "Manifest [ FunctionsToExport ] does not use a wildcard" {
            $Manifest = Import-PowerShellDataFile -Path $ModulePsd1
            $Manifest.FunctionsToExport | Should -Not -Contain '*'
            $Manifest.AliasesToExport | Should -Not -Contain '*'
        }

        It "Manifest [ CmdletsToExport ] is empty" {
            ($Module.ExportedCmdlets).Count |  Should -Be 0
        }

        It "Manifest [ VariablesToExport ] is empty" {
            ($Module.ExportedVariables).Count |  Should -Be 0
        }

        It "Manifest [ NestedModules ] lists every source file" -Skip:($BuildTarget -eq 'built') {
            $Manifest   = Import-PowerShellDataFile -Path $ModulePsd1
            $Listed     = $Manifest.NestedModules | ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_) }

            $SourceFiles.BaseName | Where-Object { $_ -notin $Listed } | Should -BeNullOrEmpty
        }

        It "Manifest [ AliasesToExport ] has valid data" {
            $Module.ExportedAliases.Keys | Should -Contain 'Set-InkyAPIKey'
            $Module.ExportedAliases.Keys | Should -Contain 'Set-InkyBaseURI'
            $Module.ExportedAliases.Keys | Should -Contain 'Get-InkyTeams'
        }

        It "Every alias resolves to an exported function" {
            foreach ($Alias in $Module.ExportedAliases.Values) {
                $Module.ExportedFunctions.Keys | Should -Contain $Alias.ReferencedCommand.Name
            }
        }

        It "Manifest [ Tags ] has valid data" {
            $Module.PrivateData.PSData.Tags | Should -Contain 'Celerium'
            $Module.PrivateData.PSData.Tags | Should -Contain 'Inky'
            ($Module.PrivateData.PSData.Tags).Count | Should -BeGreaterOrEqual 10
        }

        It "Manifest [ LicenseUri ] has valid data" {
            $Module.LicenseUri | Should -Be 'https://github.com/Celerium/Celerium.Inky/blob/main/LICENSE'
        }

        It "Manifest [ ProjectUri ] has valid data" {
            $Module.ProjectUri  | Should -Be 'https://github.com/Celerium/Celerium.Inky'
        }

        It "Manifest [ IconUri ] has valid data" {
            $Module.IconUri  | Should -Be 'https://raw.githubusercontent.com/Celerium/Celerium.Inky/refs/heads/main/.github/images/PoSHGallery_Celerium.Inky.png'
        }

        It "Manifest [ ReleaseNotes ] has valid data" {
            $Module.ReleaseNotes  | Should -Be 'https://github.com/Celerium/Celerium.Inky/blob/main/README.md'
        }

        It "Manifest [ HelpInfoUri ] is empty" {
            $Module.HelpInfoUri | Should -BeNullOrEmpty
        }

    }

    Context "[ $ModuleName.psd1 ] module import test" {

        It "Module contains only PowerShell files & the OpenAPI spec" {
            # The spec is stored in the docs folder & copied into the built module
            $Allowed = switch ($BuildTarget) {
                'built'     { @('.ps1', '.psm1', '.psd1', '.json') }
                'notBuilt'  { @('.ps1', '.psm1', '.psd1') }
            }
            ($ModuleFiles | Group-Object Extension).Name | ForEach-Object { $_ | Should -BeIn $Allowed }
        }

        It "Built module contains the OpenAPI spec" -Skip:($BuildTarget -ne 'built') {
            @($ModuleFiles | Where-Object { $_.Name -like 'Inky-*.json' }).Count | Should -Be 1
        }

        It "Module files exist" {
            $ModulePsd1 | Should -Exist
            $ModulePsm1 | Should -Exist
        }

        It "Should pass Test-ModuleManifest" {
            $ModulePsd1 | Test-ModuleManifest -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleManifest
            [bool]$ErrorModuleManifest | Should -Be $false
        }

        It "Should import successfully" {
            Import-Module $ModulePsd1 -Force -ErrorAction SilentlyContinue -ErrorVariable ErrorModuleImport
            [bool]$ErrorModuleImport | Should -Be $false
        }

    }

    Context "[ $ModuleName ] endpoint coverage" {

        BeforeAll {
            $EndpointData   = Get-TestEndpointData
            $SpecPath       = Get-TestSpecPath
        }

        It "The OpenAPI spec is stored in the docs folder" {
            $SpecPath | Should -Not -BeNullOrEmpty
            Split-Path -Path $SpecPath -Leaf | Should -Match '^Inky-v[\d.]+\.json$'
        }

        It "Every endpoint in the tracking CSV has an exported function" {
            $EndpointData.Rows | Where-Object { $_.Function -and $_.Function -notin $Module.ExportedCommands.Keys } | Should -BeNullOrEmpty
        }

        It "Every private & public function is in the tracking CSV" {
            $SourceFunctions | Where-Object { $_ -notin $EndpointData.Rows.Function } | Should -BeNullOrEmpty
        }

        It "Every category in the tracking CSV uses PascalCase" {
            $EndpointData.Rows.Category | Select-Object -Unique | Where-Object { $_ -notmatch '^[A-Z][A-Za-z0-9]*$' } | Should -BeNullOrEmpty
        }

        It "Every public folder uses PascalCase & matches a tracking CSV category" {
            $Folders = Get-ChildItem -Path (Join-Path -Path $SourcePath -ChildPath 'Public') -Directory
            $Folders.Name | Where-Object { $_ -notmatch '^[A-Z][A-Za-z0-9]*$' } | Should -BeNullOrEmpty
            $Folders.Name | Where-Object { $_ -notin $EndpointData.Rows.Category } | Should -BeNullOrEmpty
        }

        It "Every operation in the OpenAPI spec is in the tracking CSV" {
            $Spec   = Get-Content -Path $SpecPath -Raw | ConvertFrom-Json
            $Csv    = $EndpointData.Rows | Where-Object { $_.EndpointUri } | ForEach-Object { '{0} {1}' -f $_.Method, $_.EndpointUri }

            $Operations = foreach ($Path in $Spec.paths.PSObject.Properties) {
                foreach ($Method in $Path.Value.PSObject.Properties.Name | Where-Object { $_ -in 'get', 'post', 'put', 'patch', 'delete' }) {
                    '{0} {1}' -f $Method.ToUpper(), $Path.Name
                }
            }

            $Operations | Where-Object { $_ -notin $Csv } | Should -BeNullOrEmpty
            $Csv | Where-Object { $_ -notin $Operations } | Should -BeNullOrEmpty
        }

        It "Function names follow the HTTP method of the endpoints they call" {
            $Verbs = @{ GET = 'Get'; POST = 'New'; PATCH = 'Set'; DELETE = 'Remove' }
            $EndpointData.Rows | Where-Object { $_.EndpointUri -and $_.Function -notlike "$($Verbs[$_.Method])-Inky*" } | Should -BeNullOrEmpty
        }

        It "The tracking CSV uses LF line endings" {
            $CsvText = [System.IO.File]::ReadAllText((Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'endpoints.csv'))
            $CsvText | Should -Not -Match "`r"
        }

    }

}
