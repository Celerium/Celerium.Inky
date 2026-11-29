---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: ReportedMail
HelpUri: https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailReport.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyReportedMailReport
---

# New-InkyReportedMailReport

## SYNOPSIS

Reviews a user report on a reported-mail item

## SYNTAX

### Review (Default)

```
New-InkyReportedMailReport -TeamId <string> -RecordId <string> -ItemId <string> -ReportId <int>
 -Status <string> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyReportedMailReport cmdlet records the review outcome of one user report
under an item of a reported-mail record: confirm the judgment of the reporter or reject it

The report is addressed through its record and item.
A report which is not on the item,
or an item which is not on the record, returns a 404

Returns the full record

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status confirmed
```

Confirms the judgment of the reporter

### EXAMPLE 2

```powershell
New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status rejected
```

Rejects the judgment of the reporter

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
- Name: Review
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
- Name: Review
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ReportId

The id of the user report, as carried on each report inside the record detail

Accepts pipeline input by property name (report_id)

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases:
- report_id
ParameterSets:
- Name: Review
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Status

The review outcome

Allowed Values:
    confirmed
    rejected

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Review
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
- Name: Review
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

### System.Int32

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Beta endpoint which may change or be removed without notice

Requires the reported_mail.execute permission

Endpoints:
    POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/reports/{report_id}:review


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailReport.html)
- [](https://docs.inkyphishfence.com/api)
