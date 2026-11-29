---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: VIPs
HelpUri: https://celerium.github.io/Celerium.Inky/site/VIPs/New-InkyVip.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyVip
---

# New-InkyVip

## SYNOPSIS

Adds Inky VIP (protected name) entries to a team

## SYNTAX

### Create (Default)

```
New-InkyVip -TeamId <string> -FirstName <string> -LastName <string> -Email <string> [-WhatIf]
 [-Confirm]
```

### Batch

```
New-InkyVip -TeamId <string> -Vip <Object[]> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyVip cmdlet adds a VIP to a team (Create) or adds many VIPs in
a single call (Batch)

The Batch parameter set accepts 1 to 500 VIPs per call.
Each item can be a hashtable
or object with first_name, last_name & email properties (FirstName, LastName & Email
are also accepted).
Batch requests are processed best-effort by the API and the
response reports each entry as created, a conflict, or an error

Use Set-InkyVip to change an existing VIP entry

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyVip -TeamId 'leafcust' -FirstName 'Jane' -LastName 'Doe' -Email 'jane.doe@cust.com'
```

Adds a single VIP to the team

### EXAMPLE 2

```powershell
New-InkyVip -TeamId 'leafcust' -Vip @{ FirstName = 'Jane'; LastName = 'Doe'; Email = 'jane.doe@cust.com' }, @{ first_name = 'John'; last_name = 'Doe'; email = 'john.doe@cust.com' }
```

Adds multiple VIPs to the team in a single call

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

### -Email

The email address expected to accompany the name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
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

The protected first name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -LastName

The protected last name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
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

The id of the team to add the VIP to

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Batch
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: Create
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Vip

An array of 1 to 500 VIPs to add in a single call

Each item needs first_name, last_name & email values
FirstName, LastName & Email are also accepted as property names

```yaml
Type: System.Object[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Batch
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

Endpoints:
    POST  /beta/teams/{team_id}/vips
    POST  /beta/teams/{team_id}/vips:batch


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/VIPs/New-InkyVip.html)
- [](https://docs.inkyphishfence.com/api)
