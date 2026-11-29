---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Admins
HelpUri: https://celerium.github.io/Celerium.Inky/site/Admins/Remove-InkyAdmin.html
Locale: en-US
Module Name: Celerium.Inky
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-InkyAdmin
---

# Remove-InkyAdmin

## SYNOPSIS

Removes an Inky console admin from a team

## SYNTAX

### Delete (Default)

```
Remove-InkyAdmin [-TeamId] <string> [-Email] <string> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-InkyAdmin cmdlet removes an admin from a team

The API returns no content when the admin is removed successfully

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com'
```

Removes jane@cust.com from the team

### EXAMPLE 2

```powershell
Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -WhatIf
```

Shows what would happen without removing the admin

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

The email address of the admin to remove

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamId

The id of the team to remove the admin from

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: (All)
  Position: 0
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
    DELETE /beta/teams/{team_id}/admins/{email}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Admins/Remove-InkyAdmin.html)
- [](https://docs.inkyphishfence.com/api)
