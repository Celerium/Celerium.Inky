function Get-InkyErrorDetail {
<#
    .SYNOPSIS
        Extracts the details of a failed Inky API call

    .DESCRIPTION
        The Get-InkyErrorDetail cmdlet extracts the HTTP status code, Inky error code,
        error message, request id, & retry timing from an ErrorRecord created by a
        failed web request

        Works with the exceptions thrown by both Windows PowerShell 5.1
        (System.Net.WebException) & PowerShell 7+ (HttpResponseException)

        This is an internal helper function used by Invoke-InkyRequest

    .PARAMETER ErrorRecord
        The ErrorRecord ($_) caught from a failed Invoke-RestMethod call

    .EXAMPLE
        Get-InkyErrorDetail -ErrorRecord $_

        Returns an object describing the failed API call

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyErrorDetail.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [OutputType([PSCustomObject])]
    Param (
        [Parameter(Mandatory = $true)]
        $ErrorRecord
    )

    begin {

        # Reads a header from either an HttpHeaders (PowerShell 7+) or WebHeaderCollection (Windows PowerShell)
        function Read-Header {
            param ($Headers, [string]$Name)

            if ($null -eq $Headers) { return $null }

            if ($Headers.PSObject.Methods.Name -contains 'TryGetValues') {
                $Values = $null
                if ($Headers.TryGetValues($Name, [ref]$Values)) { return ($Values | Select-Object -First 1) }
                return $null
            }

            return $Headers[$Name]
        }

    }

    process {

        $Response   = $ErrorRecord.Exception.Response
        $StatusCode = $null
        $Headers    = $null

        if ($Response) {
            if ($null -ne $Response.StatusCode) { $StatusCode = [int]$Response.StatusCode }
            $Headers = $Response.Headers
        }

        $Body = $null
        if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message) {
            $Body = $ErrorRecord.ErrorDetails.Message
        }
        elseif ($Response -and ($Response | Get-Member -Name GetResponseStream -MemberType Method -ErrorAction SilentlyContinue)) {
            try {
                $Reader = [System.IO.StreamReader]::new( $Response.GetResponseStream() )
                $Body   = $Reader.ReadToEnd()
                $Reader.Dispose()
            }
            catch { $Body = $null }
        }

        $ErrorCode  = $null
        $Message    = $ErrorRecord.Exception.Message
        $Details    = $null

        if ($Body) {
            try {
                $Parsed = $Body | ConvertFrom-Json -ErrorAction Stop
                if ($Parsed.error) {
                    $ErrorCode  = $Parsed.error.code
                    $Message    = $Parsed.error.message
                    $Details    = $Parsed.error.details
                }
            }
            catch { Write-Verbose "The error response body was not valid JSON: $Body" }
        }

        # Seconds to wait before retrying, preferring Retry-After then the rate limit reset time
        $RetryAfter = $null
        $RetryAfterHeader = Read-Header -Headers $Headers -Name 'Retry-After'
        $ResetHeader      = Read-Header -Headers $Headers -Name 'X-RateLimit-Reset'

        if ($RetryAfterHeader -and ($RetryAfterHeader -as [double])) {
            $RetryAfter = [int][math]::Ceiling([double]$RetryAfterHeader)
        }
        elseif ($ResetHeader -and ($ResetHeader -as [int64])) {
            $Now        = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            $RetryAfter = [int][math]::Max( ([int64]$ResetHeader - $Now), 1 )
        }

        [PSCustomObject]@{
            StatusCode  = $StatusCode
            ErrorCode   = $ErrorCode
            Message     = $Message
            Details     = $Details
            RequestId   = Read-Header -Headers $Headers -Name 'X-Request-Id'
            RetryAfter  = $RetryAfter
        }

    }

    end {}

}
