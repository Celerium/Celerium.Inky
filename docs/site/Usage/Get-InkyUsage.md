---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Usage
HelpUri: https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsage.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyUsage
---

# Get-InkyUsage

## SYNOPSIS

Gets the current billable mailbox usage

## SYNTAX

### Index (Default)

```
Get-InkyUsage [[-Cursor] <string>] [[-Limit] <int>] [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyUsage cmdlet gets the most recent billable mailbox usage
snapshot, broken down by team

Returns the raw API response.
The per team usage is found in the teams
property and the aggregate in the summary property

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyUsage
```

Gets the first 50 teams of the current usage snapshot

### EXAMPLE 2

```powershell
Get-InkyUsage -AllResults
```

Gets the usage of every team in scope

## PARAMETERS

### -AllResults

Returns all items from an endpoint by following the pagination cursor

Unless defined, the maximum page size is used to reduce the number of API calls

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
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

### -Cursor

Return items starting from the defined pagination cursor

The cursor is returned in the pagination.next_cursor property of a response

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Limit

Return the first N items

Allowed Value: 1-999

Default value: 50

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

## OUTPUTS

## NOTES

Endpoints:
    GET /v1/usage


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsage.html)
- [](https://docs.inkyphishfence.com/api)
