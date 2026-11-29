---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: VIPs
HelpUri: https://celerium.github.io/Celerium.Inky/site/VIPs/Get-InkyVip.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyVip
---

# Get-InkyVip

## SYNOPSIS

Gets Inky VIP (protected name) entries

## SYNTAX

### Index (Default)

```
Get-InkyVip [-Email <string>] [-FirstName <string>] [-LastName <string>] [-Cursor <string>]
 [-Limit <int>] [-AllResults]
```

### TeamEntry

```
Get-InkyVip -TeamId <string> -EntryId <string>
```

### TeamList

```
Get-InkyVip -TeamId <string> [-Email <string>] [-FirstName <string>] [-LastName <string>]
 [-Cursor <string>] [-Limit <int>] [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyVip cmdlet gets the protected names (VIPs) across the estate,
for a specific team, or a single VIP entry on a team

Returns the raw API response.
The VIPs are found in the vips property

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyVip
```

Gets the first 50 VIPs across the estate

### EXAMPLE 2

```powershell
Get-InkyVip -LastName 'Doe' -AllResults
```

Gets every VIP across the estate with the last name Doe

### EXAMPLE 3

```powershell
Get-InkyVip -TeamId 'leafcust' -Email 'jane.doe@cust.com'
```

Gets the VIPs of a team filtered to an email address

### EXAMPLE 4

```powershell
Get-InkyVip -TeamId 'leafcust' -EntryId 'abc123'
```

Gets a single VIP entry from a team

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

Filter VIPs by the email address expected to accompany the name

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

### -EntryId

The id of the VIP entry to get

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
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

### -FirstName

Filter VIPs by the protected first name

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

### -LastName

Filter VIPs by the protected last name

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

The id of the team to get VIPs for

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
    GET /beta/vips
    GET /beta/teams/{team_id}/vips
    GET /beta/teams/{team_id}/vips/{entry_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/VIPs/Get-InkyVip.html)
- [](https://docs.inkyphishfence.com/api)
