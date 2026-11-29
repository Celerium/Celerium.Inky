function New-InkyReportedMail {
<#
    .SYNOPSIS
        Remediates or dismisses Inky reported mail

    .DESCRIPTION
        The New-InkyReportedMail cmdlet applies a verdict to reported mail (POST) or clears it
        from the reported-mail collection without a verdict

        Record      Applies a verdict to every open item of a single record
        Item        Applies a verdict to a single message copy of a record
        BulkRemediate   Applies one verdict to many records, or selected items within them
        BulkDismiss     Clears many records, or selected items within them, without a verdict.
                        The user reports are left untouched and the record closes with a no_action resolution

        User reports matching the verdict are confirmed and the rest are rejected

        Each target of a bulk call is applied independently and the API returns 200 whenever the
        request itself was valid, read the summary and results properties of the response to see
        what actually landed. A single target is a normal call, send a one-element array

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER Verdict
        The verdict to apply

        Allowed Values:
            safe
            spam
            phish

    .PARAMETER Target
        The records, or specific items within them, to act on

        Each target is a hashtable or object with a record_id (RecordId is also accepted) and an
        optional item_ids (ItemIds is also accepted) list. When item_ids is omitted every open
        item of the record is used

        A maximum of 200 targets is allowed per request and a record may only appear once

    .PARAMETER Dismiss
        Dismiss the targets without rendering a verdict

    .EXAMPLE
        New-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -Verdict phish

        Closes the record as phish, a 409 is returned when the record already has a resolution

    .EXAMPLE
        New-InkyReportedMail -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -Verdict safe

        Resolves a single message copy of the record as safe

    .EXAMPLE
        New-InkyReportedMail -Target @{ record_id = $RecordId; item_ids = @($ItemId) } -Verdict spam

        Remediates the selected item of one record as spam using the bulk endpoint

    .EXAMPLE
        New-InkyReportedMail -Target @( @{ record_id = $RecordIdOne }, @{ record_id = $RecordIdTwo } ) -Dismiss

        Dismisses two records without a verdict

    .NOTES
        Beta endpoints which may change or be removed without notice

        The cmdlet uses a ConfirmImpact of High because remediation can affect many mailboxes.
        Use -Confirm:$false to suppress the prompt in automation

        Requires the reported_mail.execute permission

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}:remediate
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}:remediate
            POST /beta/reported_mail:remediate
            POST /beta/reported_mail:dismiss

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMail.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Record', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'Item' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'BulkRemediate' )]
        [ValidateSet('safe', 'spam', 'phish')]
        [string]$Verdict,

        [Parameter( Mandatory = $true, ParameterSetName = 'BulkRemediate' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'BulkDismiss' )]
        [ValidateNotNullOrEmpty()]
        [object[]]$Target,

        [Parameter( Mandatory = $true, ParameterSetName = 'BulkDismiss' )]
        [switch]$Dismiss
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method = 'POST'

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -in 'BulkRemediate', 'BulkDismiss') {

            if (@($Target).Count -gt 200) {
                $ErrorRecord = [System.Management.Automation.ErrorRecord]::new(
                    [System.ArgumentException]::new("A maximum of 200 targets is allowed per request, [ $(@($Target).Count) ] were supplied"),
                    'TooManyTargets',
                    [System.Management.Automation.ErrorCategory]::InvalidArgument,
                    $Target
                )
                $PSCmdlet.ThrowTerminatingError($ErrorRecord)
            }

            $Targets = [System.Collections.Generic.List[object]]::new()

            foreach ($Entry in @($Target)) {

                $RecordValue = $null
                $ItemValue   = $null

                if ($Entry -is [System.Collections.IDictionary]) {
                    foreach ($Key in $Entry.Keys) {
                        if ($Key -in 'record_id', 'RecordId') { $RecordValue = $Entry[$Key] }
                        if ($Key -in 'item_ids', 'ItemIds')   { $ItemValue   = $Entry[$Key] }
                    }
                }
                else {
                    foreach ($Property in $Entry.PSObject.Properties) {
                        if ($Property.Name -in 'record_id', 'RecordId') { $RecordValue = $Property.Value }
                        if ($Property.Name -in 'item_ids', 'ItemIds')   { $ItemValue   = $Property.Value }
                    }
                }

                if ([string]::IsNullOrWhiteSpace([string]$RecordValue)) {
                    $ErrorRecord = [System.Management.Automation.ErrorRecord]::new(
                        [System.ArgumentException]::new('Each target requires a record_id (or RecordId) value'),
                        'TargetMissingRecordId',
                        [System.Management.Automation.ErrorCategory]::InvalidArgument,
                        $Entry
                    )
                    $PSCmdlet.ThrowTerminatingError($ErrorRecord)
                }

                $TargetData = [ordered]@{ record_id = [string]$RecordValue }

                $ItemList = @($ItemValue | Where-Object { $null -ne $_ -and "$_" -ne '' } | ForEach-Object { [string]$_ })
                if ($ItemList.Count -gt 0) { $TargetData['item_ids'] = $ItemList }

                $Targets.Add($TargetData)

            }

        }

        #EndRegion  [ Parameter Translation ]

        #Region     [ Data Construction ]

        switch ($PSCmdlet.ParameterSetName) {

            'Record' {
                $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId)):remediate"
                $Data           = @{ verdict = $Verdict }
            }

            'Item' {
                $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId)):remediate"
                $Data           = @{ verdict = $Verdict }
            }

            'BulkRemediate' {
                $ResourceUri    = '/beta/reported_mail:remediate'
                $Data           = [ordered]@{ targets = @($Targets); verdict = $Verdict }
            }

            'BulkDismiss' {
                $ResourceUri    = '/beta/reported_mail:dismiss'
                $Data           = @{ targets = @($Targets) }
            }

        }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
