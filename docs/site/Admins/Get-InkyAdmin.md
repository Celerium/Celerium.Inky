---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Admins
HelpUri: https://celerium.github.io/Celerium.Inky/site/Admins/Get-InkyAdmin.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyAdmin
---

# Get-InkyAdmin

## SYNOPSIS

Gets Inky console admins

## SYNTAX

### Index (Default)

```
Get-InkyAdmin [-Email <string>] [-Cursor <string>] [-Limit <int>] [-AllResults]
```

### TeamEntry

```
Get-InkyAdmin -TeamId <string> -Email <string> [-Inherited <bool>]
```

### TeamList

```
Get-InkyAdmin -TeamId <string> [-Inherited <bool>] [-Cursor <string>] [-Limit <int>] [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyAdmin cmdlet gets who holds console roles across the estate,
on a specific team, or the role of a single admin on a team

Returns the raw API response.
The admins are found in the admins property

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyAdmin
```

Gets the first 50 admins across the estate

### EXAMPLE 2

```powershell
Get-InkyAdmin -Email 'jane@cust.com' -AllResults
```

Gets every role held by the defined email address across the estate

### EXAMPLE 3

```powershell
Get-InkyAdmin -TeamId 'leafcust'
```

Gets the admins of a team including those inherited from parent nodes

### EXAMPLE 4

```powershell
Get-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Inherited $false
```

Gets a single admin on a team ignoring inherited roles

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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -Email

The email address of the admin

When used with a TeamId the single admin on that team is returned,
otherwise the estate wide list is filtered to the email address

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
- Name: TeamEntry
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Inherited

Include admins inherited from parent organization nodes

The API default is true

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamEntry
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
- Name: TeamList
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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

The id of the team to get admins for

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: TeamEntry
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: TeamList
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

Beta endpoints which may change or be removed without notice

Endpoints:
    GET /beta/admins
    GET /beta/teams/{team_id}/admins
    GET /beta/teams/{team_id}/admins/{email}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Admins/Get-InkyAdmin.html)
- [](https://docs.inkyphishfence.com/api)
