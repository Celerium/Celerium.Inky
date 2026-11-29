<#
.SYNOPSIS
    Pester tests for the build\Get-InkySpec.ps1 script

.DESCRIPTION
    Pester tests for the build\Get-InkySpec.ps1 script

    The script is copied to a temporary folder so that the docs folder of the repository is never changed.
    Local reference files are used & every download is mocked, so no network access is needed

.PARAMETER ModuleName
    The name of the local module (not used, accepted so that every test file can be run with the same parameters)

.PARAMETER Version
    The version of the local module (not used)

.PARAMETER BuildTarget
    Which version of the module to run tests against (not used)

.EXAMPLE
    Invoke-Pester -Path .\tests\Build\Get-InkySpec.Tests.ps1 -Output Detailed

    Runs the tests & shows detailed results

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$ModuleName = 'Celerium.Inky',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    $BuildPath = Join-Path -Path (Get-TestRootPath) -ChildPath 'build'

    $RepoPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "Celerium.Inky_GetSpecTest_$([guid]::NewGuid().ToString('N'))"
    New-Item -Path (Join-Path $RepoPath 'build'), (Join-Path $RepoPath 'docs') -ItemType Directory -Force > $null
    Copy-Item -Path (Join-Path $BuildPath 'Get-InkySpec.ps1'), (Join-Path $BuildPath 'Compare-InkySpec.ps1') -Destination (Join-Path $RepoPath 'build')

    $GetScript      = Join-Path -Path (Join-Path $RepoPath 'build') -ChildPath 'Get-InkySpec.ps1'
    $CompareScript  = Join-Path -Path (Join-Path $RepoPath 'build') -ChildPath 'Compare-InkySpec.ps1'
    $DocsPath       = Join-Path -Path $RepoPath -ChildPath 'docs'

    function New-SpecJson {
        param ([string]$SpecVersion = '1.0.0', [string]$Extra = '')
        return '{ "openapi": "3.1.0", "info": { "title": "INKY External API", "version": "' + $SpecVersion + '" }, "paths": { "/v1/teams": { "get": { "summary": "List teams' + $Extra + '" } } } }'
    }

    function New-SpecFile {
        # Creates a small spec file & returns its path
        param ([string]$Name, [string]$SpecVersion = '1.0.0', [string]$Extra = '')

        $Path = Join-Path -Path $RepoPath -ChildPath $Name
        [System.IO.File]::WriteAllText($Path, (New-SpecJson -SpecVersion $SpecVersion -Extra $Extra))
        return $Path
    }

    function New-FakeWebResponse {
        # Mimics the RawContentStream of an Invoke-WebRequest response
        param ([string]$Text)
        $Stream = [System.IO.MemoryStream]::new([System.Text.UTF8Encoding]::new($false).GetBytes($Text))
        return [PSCustomObject]@{ RawContentStream = $Stream; StatusCode = 200 }
    }

}

AfterAll {
    if ($RepoPath -and (Test-Path -Path $RepoPath)) { Remove-Item -Path $RepoPath -Recurse -Force -ErrorAction SilentlyContinue }
}

Describe "Testing the [ Get-InkySpec ] script with [ $PesterTestName ]" -Tag @('build') {

    BeforeAll {
        # Safety net: the tests never download anything
        Mock Invoke-WebRequest { throw "Unexpected HTTP request [ $Uri ]" }
        Mock Invoke-RestMethod { throw "Unexpected HTTP request [ $Uri ]" }
    }

    Context "File name" {

        It "Saves the spec as {product}-v{major.minor}.json in the docs folder" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref1.json' -SpecVersion '1.0.0')
            $Result.Status | Should -Be 'Created'
            $Result.Path | Should -Be (Join-Path -Path $DocsPath -ChildPath 'Inky-v1.0.json')
            $Result.Path | Should -Exist
            $Result.Endpoints | Should -Be 1
        }

        It "Only adds the patch number when it is not 0" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref2.json' -SpecVersion '2.3.1')
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Inky-v2.3.1.json'
        }

        It "Uses a custom product name" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref3.json') -Product 'Example'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Example-v1.0.json'
        }

        It "Replaces characters that are not safe in a file name" {
            $Result = & $GetScript -ReferencePath (New-SpecFile -Name 'ref4.json' -SpecVersion '3.0/beta?') -Product 'Unsafe'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Unsafe-v3.0_beta_.json'
        }

        It "Saves the spec exactly as it was downloaded" {
            $Reference  = New-SpecFile -Name 'ref4b.json' -SpecVersion '4.1.0'
            $Result     = & $GetScript -ReferencePath $Reference
            (Get-FileHash -Path $Result.Path).Hash | Should -Be (Get-FileHash -Path $Reference).Hash
        }

    }

    Context "Existing files" {

        It "Does not change a file that is identical" {
            $Reference = New-SpecFile -Name 'ref5.json' -SpecVersion '5.0.0'
            & $GetScript -ReferencePath $Reference > $null
            $Before = (Get-Item -Path (Join-Path $DocsPath 'Inky-v5.0.json')).LastWriteTimeUtc

            $Result = & $GetScript -ReferencePath $Reference

            $Result.Status | Should -Be 'Unchanged'
            $Result.ArchivePath | Should -BeNullOrEmpty
            (Get-Item -Path $Result.Path).LastWriteTimeUtc | Should -Be $Before
        }

        It "Copies a different file with the same name to the archive before it is replaced" {
            & $GetScript -ReferencePath (New-SpecFile -Name 'ref6a.json' -SpecVersion '6.0.0') > $null
            $Original = (Get-FileHash -Path (Join-Path $DocsPath 'Inky-v6.0.json')).Hash

            $New    = New-SpecFile -Name 'ref6b.json' -SpecVersion '6.0.0' -Extra ' changed'
            $Result = & $GetScript -ReferencePath $New

            $Result.Status | Should -Be 'Replaced'
            (Get-FileHash -Path $Result.Path).Hash | Should -Be (Get-FileHash -Path $New).Hash
            $Result.ArchivePath | Should -Exist
            (Get-FileHash -Path $Result.ArchivePath).Hash | Should -Be $Original
        }

        It "Does not write anything with -WhatIf" {
            $Reference = New-SpecFile -Name 'ref7.json' -SpecVersion '7.0.0'
            & $GetScript -ReferencePath $Reference -WhatIf > $null
            (Join-Path $DocsPath 'Inky-v7.0.json') | Should -Not -Exist
        }

    }

    Context "Validation" {

        It "Throws when the reference file does not exist" {
            { & $GetScript -ReferencePath (Join-Path $RepoPath 'missing.json') } | Should -Throw '*not found*'
        }

        It "Throws when the file is not valid JSON" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'bad.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", ')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*not valid JSON*'
        }

        It "Throws when an HTML page is returned instead of a spec" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'page.html'
            [System.IO.File]::WriteAllText($Path, '<html>not a spec</html>')
            { & $GetScript -ReferencePath $Path } | Should -Throw
        }

        It "Throws when the file is not an OpenAPI spec" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'notspec.json'
            [System.IO.File]::WriteAllText($Path, '{ "hello": "world" }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*not an OpenAPI spec*'
        }

        It "Throws when the spec does not have a version" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'noversion.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "info": { "title": "x" }, "paths": { "/a": { "get": {} } } }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*info.version*'
        }

        It "Throws when the spec does not have paths" {
            $Path = Join-Path -Path $RepoPath -ChildPath 'nopaths.json'
            [System.IO.File]::WriteAllText($Path, '{ "openapi": "3.0.0", "info": { "title": "x", "version": "1.0.0" }, "paths": {} }')
            { & $GetScript -ReferencePath $Path } | Should -Throw '*any paths*'
        }

    }

    Context "Online download" {

        It "Reads the latest version from the API & downloads that version from the documentation site" {
            Mock Invoke-WebRequest -ParameterFilter { $Uri -eq 'https://api.inkyphishfence.com/v1/openapi.json' } { New-FakeWebResponse -Text (New-SpecJson -SpecVersion '8.2.0') }
            Mock Invoke-WebRequest -ParameterFilter { $Uri -eq 'https://docs.inkyphishfence.com/api/8.2.0/inky-external-api.json' } { New-FakeWebResponse -Text (New-SpecJson -SpecVersion '8.2.0' -Extra ' docs') }

            $Result = & $GetScript

            $Result.Source | Should -Be 'https://docs.inkyphishfence.com/api/8.2.0/inky-external-api.json'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Inky-v8.2.json'
            (Get-Content -Path $Result.Path -Raw | ConvertFrom-Json).paths.'/v1/teams'.get.summary | Should -Be 'List teams docs'
            Should -Invoke -CommandName Invoke-WebRequest -Times 2 -Exactly
        }

        It "Uses the spec published by the API when the documentation site does not have the version" {
            Mock Invoke-WebRequest -ParameterFilter { $Uri -eq 'https://api.inkyphishfence.com/v1/openapi.json' } { New-FakeWebResponse -Text (New-SpecJson -SpecVersion '9.0.0') }
            Mock Invoke-WebRequest -ParameterFilter { $Uri -like 'https://docs.inkyphishfence.com/*' } { throw '404 Not Found' }

            $Result = & $GetScript -WarningAction SilentlyContinue

            $Result.Source | Should -Be 'https://api.inkyphishfence.com/v1/openapi.json'
            (Split-Path -Path $Result.Path -Leaf) | Should -Be 'Inky-v9.0.json'
        }

        It "Downloads only the url given with -Uri" {
            Mock Invoke-WebRequest -ParameterFilter { $Uri -eq 'https://example.invalid/spec.json' } { New-FakeWebResponse -Text (New-SpecJson -SpecVersion '10.0.0') }

            $Result = & $GetScript -Uri 'https://example.invalid/spec.json'

            $Result.Source | Should -Be 'https://example.invalid/spec.json'
            Should -Invoke -CommandName Invoke-WebRequest -Times 1 -Exactly
        }

    }

    Context "Newest spec" {

        It "Is used by Compare-InkySpec.ps1 when more than one spec is in the docs folder" {
            # The docs folder now has several Inky-v<version>.json files, v10.0 is the newest
            $Result = & $CompareScript -ReferencePath (Join-Path $DocsPath 'Inky-v10.0.json')
            (Split-Path -Path $Result.LocalPath -Leaf) | Should -Be 'Inky-v10.0.json'
            $Result.Identical | Should -BeTrue
        }

    }

}
