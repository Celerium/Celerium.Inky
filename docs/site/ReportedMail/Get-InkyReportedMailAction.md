---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: ReportedMail
HelpUri: https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMailAction.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyReportedMailAction
---

# Get-InkyReportedMailAction

## SYNOPSIS

Gets the actions available for a reported-mail item

## SYNTAX

### Index (Default)

```
Get-InkyReportedMailAction -TeamId <string> -RecordId <string> -ItemId <string>
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyReportedMailAction cmdlet gets the allow-list and block-list options
available for the message of a reported-mail item

Each option carries a stable action_id and the exact criteria the rule would match.
Options whose rule is already active on the team carry already_exists = true.
Use the action_id with New-InkyReportedMailAction to apply an option

Returns the raw API response.
The options are found in the actions property

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -ItemId '8c1d4e60-2a97-4b13-8f52-6e0b93d7a1c4'
```

Gets the allow-list and block-list options for the item

### EXAMPLE 2

```powershell
(Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId).actions | Where-Object { -not $_.already_exists }
```

Gets only the options whose rule does not exist yet on the team

## PARAMETERS

### -ItemId

The id (UUID) of the item on the record, as returned in the items of the record

Accepts pipeline input by property name (item_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- item_id
ParameterSets:
- Name: Index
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
- Name: Index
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
- Name: Index
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

This read requires the reported_mail.execute permission, a key holding only
reported_mail.read receives a 403

Endpoints:
    GET /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMailAction.html)
- [](https://docs.inkyphishfence.com/api)
