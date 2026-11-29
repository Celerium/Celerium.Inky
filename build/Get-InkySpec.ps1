<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: Get-InkySpec.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-13
        EMAIL:   celerium@Celerium.org
        Updated: 2026-11-22

    TODO:

.SYNOPSIS
    Downloads the latest online INKY OpenAPI spec to the docs folder

.DESCRIPTION
    The Get-InkySpec.ps1 script downloads the public OpenAPI spec of the INKY External API and saves
    it to the docs folder with the following naming convention:

        {product}-v{version}.json

    The product is Inky & the version is the info.version value of the spec formatted as
    <major>.<minor>, the patch number is only added when it is not 0 (1.15.0 = Inky-v1.15.json)

    By default the latest version is read from https://api.inkyphishfence.com/v1/openapi.json and the
    complete spec of that version is then downloaded from the documentation site
    (https://docs.inkyphishfence.com/api/<version>/inky-external-api.json). The spec published by the
    API itself is used when the documentation site does not have that version

    The spec is validated as JSON & saved exactly as it was downloaded

    The script never overwrites a different file without keeping it. When a file with the same
    name already exists & is different, the existing file is copied to build\Archive\<date> first.
    When the existing file is identical nothing is changed

    The Compare-InkySpec.ps1 & Invoke-ModuleBuild.ps1 scripts use the newest spec (highest version)
    in the docs folder. The public functions are hand-written, review them & docs\endpoints.csv after
    a new version is downloaded

    This script replaces the former Get-InkyOpenApiSpec.ps1 script

.PARAMETER Uri
    Url of the online OpenAPI spec

    By default the latest spec is used, see the description

.PARAMETER ReferencePath
    Uses a local JSON spec file instead of downloading one, helpful for testing or offline use

.PARAMETER Product
    The product name used in the file name

    Default value: Inky

.PARAMETER OutputPath
    The folder to save the spec in

    Default value: the docs folder of the repository

.EXAMPLE
    .\Get-InkySpec.ps1

    Downloads the latest online spec & saves it as docs\Inky-v<version>.json

.EXAMPLE
    .\Get-InkySpec.ps1 -ReferencePath .\inky-external-api.json -Verbose

    Saves a local copy of the spec & shows the progress

.EXAMPLE
    .\Get-InkySpec.ps1 -WhatIf

    Shows what would be saved without writing any files

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region     [ Parameters ]

[CmdletBinding(DefaultParameterSetName = 'Online', SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'Online')]
        [ValidateNotNullOrEmpty()]
        [string]$Uri,

        [Parameter(Mandatory = $true, ParameterSetName = 'File')]
        [ValidateNotNullOrEmpty()]
        [string]$ReferencePath,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$Product = 'Inky',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutputPath
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath = Split-Path -Path $PSScriptRoot -Parent
if (-not $OutputPath) { $OutputPath = Join-Path -Path $RootPath -ChildPath 'docs' }

# The API always publishes the latest spec, the documentation site publishes the complete spec of every version
$LatestSpecUri  = 'https://api.inkyphishfence.com/v1/openapi.json'
$DocsSpecUri    = 'https://docs.inkyphishfence.com/api/{0}/inky-external-api.json'

# The progress bar dramatically slows downloads in Windows PowerShell 5.1
$ProgressPreference = 'SilentlyContinue'

# Windows PowerShell does not always negotiate TLS 1.2 by default
if ($PSEdition -eq 'Desktop') {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
}

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function Get-SpecText {
    # The raw bytes are decoded as UTF-8 regardless of the response headers
    param ([byte[]]$Bytes)

    return [System.Text.Encoding]::UTF8.GetString($Bytes).TrimStart([char]0xFEFF)
}

function Get-SpecByte {
    param ([string]$SpecUri)

    try { $Response = Invoke-WebRequest -Uri $SpecUri -Method GET -UseBasicParsing -ErrorAction Stop }
    catch { throw "Unable to download the spec from [ $SpecUri ] - $($_.Exception.Message)" }

    return ,$Response.RawContentStream.ToArray()
}

#EndRegion  [ Helper Functions ]

#Region     [ Download ]

Write-Verbose " - (1/3) - $(Get-Date -Format MM-dd-HH:mm) - Getting the spec"

if ($PSCmdlet.ParameterSetName -eq 'File') {

    if (-not (Test-Path -Path $ReferencePath -PathType Leaf)) { throw "The reference spec was not found at [ $ReferencePath ]" }

    $Source = $ReferencePath
    $Bytes  = [System.IO.File]::ReadAllBytes((Resolve-Path -Path $ReferencePath).ProviderPath)

}
elseif ($Uri) {

    $Source = $Uri
    $Bytes  = Get-SpecByte -SpecUri $Uri

}
else {

    $Source         = $LatestSpecUri
    $Bytes          = Get-SpecByte -SpecUri $LatestSpecUri
    $LatestVersion  = $null

    try { $LatestVersion = (Get-SpecText -Bytes $Bytes | ConvertFrom-Json -ErrorAction Stop).info.version }
    catch { Write-Verbose "Unable to read the version of the latest spec - $($_.Exception.Message)" }

    if ($LatestVersion) {

        $VersionUri = [string]::Format($DocsSpecUri, [System.Uri]::EscapeDataString("$LatestVersion".Trim()))

        try {
            $Bytes  = Get-SpecByte -SpecUri $VersionUri
            $Source = $VersionUri
        }
        catch { Write-Warning "The documentation site does not have the [ $LatestVersion ] spec, the spec published by the API is used - $($_.Exception.Message)" }

    }

}

#EndRegion  [ Download ]

#Region     [ Validate ]

Write-Verbose " - (2/3) - $(Get-Date -Format MM-dd-HH:mm) - Validating the spec"

try { $Spec = Get-SpecText -Bytes $Bytes | ConvertFrom-Json -ErrorAction Stop }
catch { throw "The spec from [ $Source ] is not valid JSON - $($_.Exception.Message)" }

if (-not $Spec.openapi -and -not $Spec.swagger) { throw "The file from [ $Source ] is not an OpenAPI spec, it does not have an openapi or swagger property" }
if (-not $Spec.paths -or @($Spec.paths.PSObject.Properties).Count -eq 0) { throw "The spec from [ $Source ] does not have any paths" }
if (-not $Spec.info.version) { throw "The spec from [ $Source ] does not have an info.version value" }

# 1.15.0 = v1.15 & 1.15.2 = v1.15.2, only characters that are safe in a file name on Windows, Linux, & macOS are kept
$Version        = ("$($Spec.info.version)").Trim() -replace '^v', ''
$ParsedVersion  = $null
if ([System.Version]::TryParse($Version, [ref]$ParsedVersion)) {
    if ($ParsedVersion.Build -gt 0) { $Version = $ParsedVersion.ToString(3) }
    else                            { $Version = $ParsedVersion.ToString(2) }
}
$Version    = 'v' + ($Version -replace '[^A-Za-z0-9._+-]', '_')
$FileName   = "$Product-$Version.json"
$FilePath   = Join-Path -Path $OutputPath -ChildPath $FileName

#EndRegion  [ Validate ]

#Region     [ Save ]

Write-Verbose " - (3/3) - $(Get-Date -Format MM-dd-HH:mm) - Saving [ $FilePath ]"

$Status      = 'Created'
$ArchiveFile = $null

if (Test-Path -Path $FilePath -PathType Leaf) {

    $Existing = [System.IO.File]::ReadAllBytes($FilePath)

    $Sha        = [System.Security.Cryptography.SHA256]::Create()
    $SameFile   = [System.BitConverter]::ToString($Sha.ComputeHash($Existing)) -eq [System.BitConverter]::ToString($Sha.ComputeHash($Bytes))
    $Sha.Dispose()

    $Status = if ($SameFile) { 'Unchanged' } else { 'Replaced' }

}

if ($Status -eq 'Replaced') {

    # The previous file is kept so that nothing is lost
    $ArchiveFolder  = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')
    $ArchiveFile    = Join-Path -Path $ArchiveFolder -ChildPath $FileName

    if ($PSCmdlet.ShouldProcess($FilePath, "Replace with the new spec (the existing file is copied to [ $ArchiveFile ])")) {
        New-Item -Path $ArchiveFolder -ItemType Directory -Force > $null
        Copy-Item -Path $FilePath -Destination $ArchiveFile -Force
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }
    else { $ArchiveFile = $null }

}
elseif ($Status -eq 'Created') {

    if ($PSCmdlet.ShouldProcess($FilePath, 'Save the spec')) {
        if (-not (Test-Path -Path $OutputPath -PathType Container)) { New-Item -Path $OutputPath -ItemType Directory -Force > $null }
        [System.IO.File]::WriteAllBytes($FilePath, $Bytes)
    }

}

#EndRegion  [ Save ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

[PSCustomObject]@{
    Status      = $Status
    Path        = $FilePath
    Product     = $Product
    Version     = $Version
    Title       = "$($Spec.info.title)"
    Endpoints   = @($Spec.paths.PSObject.Properties).Count
    Source      = $Source
    ArchivePath = $ArchiveFile
}
