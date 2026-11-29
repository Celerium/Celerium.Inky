function Get-InkyPlatformSignature {
<#
    .SYNOPSIS
        Builds the Inky platform signature headers for a request

    .DESCRIPTION
        The Get-InkyPlatformSignature cmdlet builds the X-Inky-Timestamp &
        X-Inky-Signature headers which are required when an API key whose role
        is suffixed with _integration (partner integration keys) reads data

        The signature is a lowercase hex HMAC-SHA256 of the canonical string below
        keyed with the shared platform secret. Fields are joined by a single LF (0x0A)

            v1 <LF> timestamp <LF> METHOD <LF> url-decoded-path[?raw-query] <LF> sha256_hex(raw_body)

        This is an internal helper function used by Get-InkyRequestHeader

    .PARAMETER Method
        The HTTP method of the request

    .PARAMETER Uri
        The full request uri including any query string

    .PARAMETER Body
        The exact body bytes which will be sent with the request

        If not defined an empty body is used

    .PARAMETER PlatformSecret
        The shared platform secret as a SecureString

        By default the value defined by Add-InkyAPIKey is used

    .PARAMETER Timestamp
        Unix time in seconds to sign with

        By default the current time is used

    .EXAMPLE
        Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'

        Returns a hashtable containing the X-Inky-Timestamp & X-Inky-Signature headers

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyPlatformSignature.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [OutputType([hashtable])]
    Param (
        [Parameter(Mandatory = $true)]
        [ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')]
        [string]$Method,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Uri,

        [Parameter(Mandatory = $false)]
        [AllowNull()]
        [byte[]]$Body,

        [Parameter(Mandatory = $false)]
        [securestring]$PlatformSecret = $InkyModulePlatformSecret,

        [Parameter(Mandatory = $false)]
        [int64]$Timestamp = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    )

    begin {}

    process {

        if (-not $PlatformSecret) {
            throw 'The Inky platform secret is not set. Run Add-InkyAPIKey -PlatformSecret to set the platform secret'
        }

        if ($null -eq $Body) { $Body = [byte[]]::new(0) }

        # Everything after scheme + host, kept raw so the query string is not re-encoded
        $SchemeEnd      = $Uri.IndexOf('://') + 3
        $PathStart      = $Uri.IndexOf('/', $SchemeEnd)
        $PathAndQuery   = $Uri.Substring($PathStart)

        $QueryStart = $PathAndQuery.IndexOf('?')
        if ($QueryStart -ge 0) {
            $Path   = [System.Uri]::UnescapeDataString( $PathAndQuery.Substring(0, $QueryStart) )
            $Target = $Path + $PathAndQuery.Substring($QueryStart)
        }
        else {
            $Target = [System.Uri]::UnescapeDataString($PathAndQuery)
        }

        $Sha256 = [System.Security.Cryptography.SHA256]::Create()
        try   { $BodyHash = ( $Sha256.ComputeHash($Body) | ForEach-Object { $_.ToString('x2') } ) -join '' }
        finally { $Sha256.Dispose() }

        $Canonical = (@('v1', $Timestamp, $Method.ToUpperInvariant(), $Target, $BodyHash) -join "`n")

        $Secret = [System.Net.NetworkCredential]::new('', $PlatformSecret).Password
        $Hmac   = [System.Security.Cryptography.HMACSHA256]::new( [System.Text.Encoding]::UTF8.GetBytes($Secret) )
        try   { $Signature = ( $Hmac.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Canonical)) | ForEach-Object { $_.ToString('x2') } ) -join '' }
        finally { $Hmac.Dispose() }

        return @{
            'X-Inky-Timestamp'  = [string]$Timestamp
            'X-Inky-Signature'  = "v1=$Signature"
        }

    }

    end {}

}
