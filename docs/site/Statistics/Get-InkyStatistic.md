---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Statistics
HelpUri: https://celerium.github.io/Celerium.Inky/site/Statistics/Get-InkyStatistic.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyStatistic
---

# Get-InkyStatistic

## SYNOPSIS

Gets the daily message counts of an Inky team

## SYNTAX

### Verdict (Default)

```
Get-InkyStatistic -TeamId <string> [-Since <datetime>] [-Until <datetime>]
```

### ResultCategory

```
Get-InkyStatistic -TeamId <string> -ByResultCategory [-Since <datetime>] [-Until <datetime>]
```

### Reason

```
Get-InkyStatistic -TeamId <string> -ByReason [-Since <datetime>] [-Until <datetime>]
 [-Reason <string[]>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyStatistic cmdlet gets the daily counts of the inbound mail Inky analysed
for a single team.
Every day of the window has an entry, a zero is a count and not a gap

Verdict         Daily counts by verdict (neutral, caution and danger)
Reason          Daily counts by the detections behind the verdicts
ResultCategory  Daily counts by result category, the finer cut of the verdict

The window is made of whole UTC days that have closed.
It defaults to the last 30 days
ending yesterday, may span at most 90 days and may reach back at most 179 days.
The whole window is returned in one response, the statistics are not paginated

Returns the raw API response

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyStatistic -TeamId 'leafcust'
```

Gets the daily verdict counts of the last 30 days

### EXAMPLE 2

```powershell
Get-InkyStatistic -TeamId 'leafcust' -Since (Get-Date).AddDays(-14) -Until (Get-Date).AddDays(-1)
```

Gets the daily verdict counts of the last 14 closed days

### EXAMPLE 3

```powershell
Get-InkyStatistic -TeamId 'leafcust' -ByReason -Reason 'reason_one'
```

Gets the daily counts of a single detection

### EXAMPLE 4

```powershell
Get-InkyStatistic -TeamId 'leafcust' -ByResultCategory
```

Gets the daily counts by result category

## PARAMETERS

### -ByReason

Get the daily counts by reason instead of by verdict

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Reason
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ByResultCategory

Get the daily counts by result category instead of by verdict

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ResultCategory
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Reason

Narrow the rows to this reason by its message code

Multiple codes can be defined.
An unknown code is rejected by the API

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Reason
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Since

First UTC day of the window (inclusive)

Only the date part is used.
Defaults to 29 days before Until

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ResultCategory
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Reason
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Verdict
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamId

The id of the team to get statistics for

Organization nodes are refused by the API.
Read the estate team by team

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: ResultCategory
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Reason
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Verdict
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Until

Last UTC day of the window (inclusive)

Only the date part is used.
Defaults to yesterday (UTC), today or later is refused

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ResultCategory
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Reason
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Verdict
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

The endpoints reject any query parameter they do not declare with a 400 VALIDATION_ERROR

Endpoints:
    GET /beta/teams/{team_id}/statistics
    GET /beta/teams/{team_id}/statistics/reasons
    GET /beta/teams/{team_id}/statistics/result_categories


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Statistics/Get-InkyStatistic.html)
- [](https://docs.inkyphishfence.com/api)
