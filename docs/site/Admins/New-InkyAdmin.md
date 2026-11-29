---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Admins
HelpUri: https://celerium.github.io/Celerium.Inky/site/Admins/New-InkyAdmin.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyAdmin
---

# New-InkyAdmin

## SYNOPSIS

Adds an Inky console admin to a team

## SYNTAX

### Create (Default)

```
New-InkyAdmin -TeamId <string> -Email <string> -Role <string> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyAdmin cmdlet adds an admin to a team (POST)

An admin holds exactly one primary console role on a team.
Whether the API key
may grant a role at a team depends on the scope of the key.
super_admin can only
be granted at teams below the scope root of the key

Use Set-InkyAdmin to change the role of an existing admin

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role analyst
```

Adds jane@cust.com to the team as an analyst

### EXAMPLE 2

```powershell
New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf
```

Shows what would happen without adding the admin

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

The email address of the admin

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

### -Role

The console role to grant

Allowed Values:
    viewer
    analyst
    policy_admin
    super_admin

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

The id of the team to add the admin to

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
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

Endpoints:
    POST  /beta/teams/{team_id}/admins


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Admins/New-InkyAdmin.html)
- [](https://docs.inkyphishfence.com/api)
