---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Admins
HelpUri: https://celerium.github.io/Celerium.Inky/site/Admins/Set-InkyAdmin.html
Locale: en-US
Module Name: Celerium.Inky
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-InkyAdmin
---

# Set-InkyAdmin

## SYNOPSIS

Changes the role of an Inky console admin on a team

## SYNTAX

### Modify (Default)

```
Set-InkyAdmin -TeamId <string> -Email <string> -Role <string> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-InkyAdmin cmdlet changes the role of an existing admin on a team (PATCH)

An admin holds exactly one primary console role on a team.
The new role replaces
the current role.
Whether the API key may grant a role at a team depends on the
scope of the key.
super_admin can only be granted at teams below the scope root
of the key

Use New-InkyAdmin to add an admin to a team

## EXAMPLES

### EXAMPLE 1

```powershell
Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role policy_admin
```

Changes the role of the existing admin to policy_admin

### EXAMPLE 2

```powershell
Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf
```

Shows what would happen without changing the role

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
- Name: Modify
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
- Name: Modify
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

The id of the team the admin is on

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Modify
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
    PATCH /beta/teams/{team_id}/admins/{email}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Admins/Set-InkyAdmin.html)
- [](https://docs.inkyphishfence.com/api)
