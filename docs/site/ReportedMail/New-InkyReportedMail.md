---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: ReportedMail
HelpUri: https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMail.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyReportedMail
---

# New-InkyReportedMail

## SYNOPSIS

Remediates or dismisses Inky reported mail

## SYNTAX

### Record (Default)

```
New-InkyReportedMail -TeamId <string> -RecordId <string> -Verdict <string> [-WhatIf] [-Confirm]
```

### Item

```
New-InkyReportedMail -TeamId <string> -RecordId <string> -ItemId <string> -Verdict <string>
 [-WhatIf] [-Confirm]
```

### BulkRemediate

```
New-InkyReportedMail -Verdict <string> -Target <Object[]> [-WhatIf] [-Confirm]
```

### BulkDismiss

```
New-InkyReportedMail -Target <Object[]> -Dismiss [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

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
what actually landed.
A single target is a normal call, send a one-element array

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -Verdict phish
```

Closes the record as phish, a 409 is returned when the record already has a resolution

### EXAMPLE 2

```powershell
New-InkyReportedMail -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -Verdict safe
```

Resolves a single message copy of the record as safe

### EXAMPLE 3

```powershell
New-InkyReportedMail -Target @{ record_id = $RecordId; item_ids = @($ItemId) } -Verdict spam
```

Remediates the selected item of one record as spam using the bulk endpoint

### EXAMPLE 4

```powershell
New-InkyReportedMail -Target @( @{ record_id = $RecordIdOne }, @{ record_id = $RecordIdTwo } ) -Dismiss
```

Dismisses two records without a verdict

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Dismiss

Dismiss the targets without rendering a verdict

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDismiss
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ItemId

The id (UUID) of the item on the record

Accepts pipeline input by property name (item_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- item_id
ParameterSets:
- Name: Item
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -RecordId

The id (UUID) of the reported-mail record

Accepts pipeline input by property name (record_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- record_id
ParameterSets:
- Name: Item
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Record
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Target

The records, or specific items within them, to act on

Each target is a hashtable or object with a record_id (RecordId is also accepted) and an
optional item_ids (ItemIds is also accepted) list.
When item_ids is omitted every open
item of the record is used

A maximum of 200 targets is allowed per request and a record may only appear once

```yaml
Type: System.Object[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkDismiss
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: BulkRemediate
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamId

The id of the team the reported mail belongs to

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Item
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Record
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Verdict

The verdict to apply

Allowed Values:
    safe
    spam
    phish

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: BulkRemediate
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Item
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Record
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Beta endpoints which may change or be removed without notice

The cmdlet uses a ConfirmImpact of High because remediation can affect many mailboxes.
Use -Confirm:$false to suppress the prompt in automation

Requires the reported_mail.execute permission

Endpoints:
    POST /beta/teams/{team_id}/reported_mail/{record_id}:remediate
    POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}:remediate
    POST /beta/reported_mail:remediate
    POST /beta/reported_mail:dismiss


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMail.html)
- [](https://docs.inkyphishfence.com/api)
