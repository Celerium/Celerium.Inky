---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Usage
HelpUri: https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsageHistory.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyUsageHistory
---

# Get-InkyUsageHistory

## SYNOPSIS

Gets the billable mailbox usage history

## SYNTAX

### Days (Default)

```
Get-InkyUsageHistory [-Days <int>] [-Cursor <string>] [-Limit <int>] [-AllResults]
```

### DateRange

```
Get-InkyUsageHistory -StartDate <datetime> -EndDate <datetime> [-Cursor <string>] [-Limit <int>]
 [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyUsageHistory cmdlet gets the per team daily mailbox counts over a
window plus an aggregate daily series across all teams in scope

The window is defined either by the most recent N snapshots (Days) or by an
explicit inclusive date range (StartDate & EndDate).
The two modes are
mutually exclusive

Pagination is over the teams property.
The daily_totals property is always
returned in full

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyUsageHistory
```

Gets the usage of the 30 most recent snapshot days

### EXAMPLE 2

```powershell
Get-InkyUsageHistory -Days 7 -AllResults
```

Gets the usage of the 7 most recent snapshot days for every team

### EXAMPLE 3

```powershell
Get-InkyUsageHistory -StartDate '2026-01-01' -EndDate '2026-01-31'
```

Gets the usage for January 2026

## PARAMETERS

### -AllResults

Returns all teams from an endpoint by following the pagination cursor

Unless defined, the maximum page size is used to reduce the number of API calls

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Days
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Cursor

Return items starting from the defined pagination cursor

The cursor is returned in the pagination.next_cursor property of a response

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Days
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Days

Return the N most recent snapshot days

Allowed Value: 1-90

Default value: 30

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Days
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -EndDate

The last day of an explicit inclusive date range

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Limit

Return the first N teams

Allowed Value: 1-999

Default value: 50

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: Days
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -StartDate

The first day of an explicit inclusive date range

The range can be a maximum of 365 days

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: true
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

## OUTPUTS

## NOTES

Endpoints:
    GET /v1/usage/history


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsageHistory.html)
- [](https://docs.inkyphishfence.com/api)
