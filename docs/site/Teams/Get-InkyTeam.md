---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Teams
HelpUri: https://celerium.github.io/Celerium.Inky/site/Teams/Get-InkyTeam.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyTeam
---

# Get-InkyTeam

## SYNOPSIS

Gets Inky teams

## SYNTAX

### Index (Default)

```
Get-InkyTeam [-Cursor <string>] [-Limit <int>] [-AllResults]
```

### Id

```
Get-InkyTeam -TeamId <string>
```

## ALIASES

This cmdlet has the following aliases,
  - Get-InkyTeams

## DESCRIPTION

The Get-InkyTeam cmdlet gets the teams (customers & organization nodes) which
are visible to the API key, or the details of a specific team

Returns the raw API response.
The teams are found in the teams property
when listing and the team details are returned directly when a TeamId is defined

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyTeam
```

Gets the first 50 teams visible to the API key

### EXAMPLE 2

```powershell
Get-InkyTeam -AllResults
```

Gets every team visible to the API key

### EXAMPLE 3

```powershell
Get-InkyTeam -TeamId 'leafcust'
```

Gets the details of a specific team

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
- Name: Index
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
- Name: Index
  Position: Named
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
- Name: Index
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

The id of the team to get

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Id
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

Endpoints:
    GET /v1/teams
    GET /v1/teams/{team_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Teams/Get-InkyTeam.html)
- [](https://docs.inkyphishfence.com/api)
