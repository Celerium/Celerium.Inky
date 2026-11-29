---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: BlockList
HelpUri: https://celerium.github.io/Celerium.Inky/site/BlockList/Set-InkyBlockList.html
Locale: en-US
Module Name: Celerium.Inky
parent: PATCH
PlatyPS schema version: 2024-05-01
title: Set-InkyBlockList
---

# Set-InkyBlockList

## SYNOPSIS

Changes an Inky block-list entry on a team

## SYNTAX

### Modify (Default)

```
Set-InkyBlockList -TeamId <string> -EntryId <string> [-FromEmail <string>] [-FromDomain <string>]
 [-SenderIp <string>] [-IfUnauthenticated <bool>] [-UserEmail <string>] [-Enabled <bool>] [-WhatIf]
 [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Set-InkyBlockList cmdlet changes an existing block-list rule on a team (PATCH)

Only the properties supplied are sent and at least one is required.
Null values
are never sent.
ResultType is immutable, delete the entry and create a new one
with New-InkyBlockList to change the verdict

## EXAMPLES

### EXAMPLE 1

```powershell
Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -Enabled $false
```

Disables an existing block-list rule without deleting it

### EXAMPLE 2

```powershell
Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -FromDomain 'evil.org' -WhatIf
```

Shows what would happen without changing the rule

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

### -Enabled

Whether the rule affects mail

The API default for a new rule is true.
Use $false to change a rule to the off position

```yaml
Type: System.Boolean
DefaultValue: False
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

The id of the block-list entry to change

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

### -FromDomain

The sender domain to match

A registered domain (evil.com) also matches all of its subdomains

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

### -FromEmail

The sender email address to match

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

### -IfUnauthenticated

When true, the rule only applies to mail that failed sender authentication (SPF/DKIM/DMARC)

```yaml
Type: System.Boolean
DefaultValue: False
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

### -SenderIp

The sending IP address to match

A single IP address, not a CIDR block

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

The id of the team the block-list entry is on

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

### -UserEmail

The mailbox to scope this rule to

Omit for a team-wide rule.
A per-user rule is rejected at organization nodes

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
    PATCH /beta/teams/{team_id}/block_list/{entry_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/BlockList/Set-InkyBlockList.html)
- [](https://docs.inkyphishfence.com/api)
