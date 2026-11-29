---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: ReportedMail
HelpUri: https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailAction.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyReportedMailAction
---

# New-InkyReportedMailAction

## SYNOPSIS

Applies an allow-list or block-list action to a reported-mail item

## SYNTAX

### Apply (Default)

```
New-InkyReportedMailAction -TeamId <string> -RecordId <string> -ItemId <string> -ActionId <string>
 [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyReportedMailAction cmdlet applies one option from the actions listing of a
reported-mail item, addressed by its action_id

The server recomputes the current options and matches the id, the request never carries
match criteria.
The matched rule is written to the allow-list or block-list of the team
of the record and the response carries the id of the created entry

Valid action ids are returned by Get-InkyReportedMailAction

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ActionId 'a1b2c3d4e5f60718'
```

Applies the option to the allow-list or block-list of the team

### EXAMPLE 2

```powershell
Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId | Select-Object -ExpandProperty actions | Select-Object -First 1 | New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId
```

Applies the first available option returned for the item

## PARAMETERS

### -ActionId

The action_id of one option returned by Get-InkyReportedMailAction

Maximum length: 64 characters

Accepts pipeline input by property name (action_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- action_id
ParameterSets:
- Name: Apply
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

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
- Name: Apply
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
- Name: Apply
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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
- Name: Apply
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

Beta endpoint which may change or be removed without notice

Requires reported_mail.execute plus the create permission of the target list
(allow_list.create or block_list.create).
A privileged allow option also requires
allow_list.execute.
A 409 is returned when an equivalent rule is already active

Endpoints:
    POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions:apply


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailAction.html)
- [](https://docs.inkyphishfence.com/api)
