---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: VIPs
HelpUri: https://celerium.github.io/Celerium.Inky/site/VIPs/Set-InkyVip.html
Locale: en-US
Module Name: Celerium.Inky
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-InkyVip
---

# Set-InkyVip

## SYNOPSIS

Changes an Inky VIP (protected name) entry on a team

## SYNTAX

### Modify (Default)

```
Set-InkyVip -TeamId <string> -EntryId <string> [-FirstName <string>] [-LastName <string>]
 [-Email <string>] [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-InkyVip cmdlet changes an existing VIP entry on a team (PATCH)

Only the properties supplied are sent and at least one of FirstName,
LastName or Email is required

Use New-InkyVip to add VIPs to a team

## EXAMPLES

### EXAMPLE 1

```powershell
Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -Email 'jane.d@cust.com'
```

Changes only the email address of an existing VIP entry

### EXAMPLE 2

```powershell
Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -FirstName 'Janet' -LastName 'Doe' -WhatIf
```

Shows what would happen without changing the VIP entry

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
- Name: Modify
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

The id of the VIP entry to change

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

### -FirstName

The protected first name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Modify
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

The protected last name

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Modify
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

The id of the team the VIP is on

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
    PATCH /beta/teams/{team_id}/vips/{entry_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/VIPs/Set-InkyVip.html)
- [](https://docs.inkyphishfence.com/api)
