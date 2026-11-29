function ConvertTo-InkyQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters

    .DESCRIPTION
        The ConvertTo-InkyQueryString cmdlet converts & formats uri query parameters
        from a function which are later used to make the full resource uri for
        an API call

        This is an internal helper function that ties in directly with the
        Invoke-InkyRequest & any public functions that define parameters

        Conversion rules:
            - Null or empty values are skipped
            - Arrays are sent as repeated parameters (reason=a&reason=b)
            - Booleans & switches are sent as lowercase true\false
            - DateTime values are sent as UTC ISO-8601 (yyyy-MM-ddTHH:mm:ssZ)
            - Keys are sorted alphabetically so the output is deterministic

    .PARAMETER UriFilter
        Hashtable of values to combine a functions parameters with
        the ResourceUri parameter

        This allows for the full uri query to occur

    .EXAMPLE
        ConvertTo-InkyQueryString -UriFilter $UriParameters

        Example HashTable:
            $UriParameters = @{
                'limit'     = 50
                'reason'    = 'spam_content','phishing_content'
            }

        Returns:
            ?limit=50&reason=spam_content&reason=phishing_content

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/ConvertTo-InkyQueryString.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Convert')]
    [OutputType([string])]
    Param (
        [Parameter(Mandatory = $false)]
        [hashtable]$UriFilter
    )

    begin {}

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) {
            return ''
        }

        $QueryParts = [System.Collections.Generic.List[string]]::new()

        foreach ($Key in ($UriFilter.Keys | Sort-Object)) {

            foreach ($Item in @($UriFilter[$Key])) {

                if ($null -eq $Item -or ($Item -is [string] -and $Item -eq '')) { continue }

                switch ($Item) {
                    { $_ -is [bool] }       { $Value = $Item.ToString().ToLowerInvariant() }
                    { $_ -is [switch] }     { $Value = ([bool]$Item).ToString().ToLowerInvariant() }
                    { $_ -is [datetime] }   { $Value = $Item.ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [System.Globalization.CultureInfo]::InvariantCulture) }
                    default                 { $Value = [string]$Item }
                }

                $QueryParts.Add( ('{0}={1}' -f [System.Uri]::EscapeDataString($Key), [System.Uri]::EscapeDataString($Value)) ) > $null

            }

        }

        if ($QueryParts.Count -eq 0) { return '' }

        return '?' + ($QueryParts -join '&')

    }

    end {}

}
