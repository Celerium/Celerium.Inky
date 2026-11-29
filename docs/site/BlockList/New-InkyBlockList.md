---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: BlockList
HelpUri: https://celerium.github.io/Celerium.Inky/site/BlockList/New-InkyBlockList.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyBlockList
---

# New-InkyBlockList

## SYNOPSIS

Adds Inky block-list entries to a team

## SYNTAX

### Create (Default)

```
New-InkyBlockList -TeamId <string> -ResultType <string> [-FromEmail <string>] [-FromDomain <string>]
 [-SenderIp <string>] [-IfUnauthenticated <bool>] [-UserEmail <string>] [-Enabled <bool>] [-WhatIf]
 [-Confirm]
```

### Batch

```
New-InkyBlockList -TeamId <string> -Entry <Object[]> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyBlockList cmdlet adds a block-list rule to a team (Create) or adds many
rules in a single call (Batch)

A block-list rule forces a verdict (ResultType) for matching mail.
A new rule needs at
least one of FromEmail, FromDomain or SenderIp

Subdomain coverage is automatic for a FromDomain on a registered domain, there is no flag for it

The Batch parameter set accepts 1 to 500 entries per call.
Each entry is a hashtable or object
using the API's snake_case body field names (result_type, from_email, from_domain, sender_ip,
if_unauthenticated, user_email, enabled).
The PascalCase parameter names are also accepted.
A row which fails API validation causes the whole call to be rejected with a 400

Only the properties supplied are sent to the API, null values are never sent

Use Set-InkyBlockList to change an existing rule

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyBlockList -TeamId 'leafcust' -ResultType phishing_content -FromDomain 'evil.com'
```

Blocks mail from evil.com and its subdomains with a phishing_content verdict

### EXAMPLE 2

```powershell
New-InkyBlockList -TeamId 'leafcust' -Entry @{ result_type = 'spam_content'; from_email = 'bad@evil.com' }, @{ result_type = 'blocked_sender'; sender_ip = '203.0.113.10' }
```

Adds multiple block-list rules to the team in a single call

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
Use $false to create or change a rule to the off position

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Entry

An array of 1 to 500 block-list rules to add in a single call

Each item is a hashtable or object using the API's snake_case body field names
and requires a result_type value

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

### -FromDomain

The sender domain to match

A registered domain (evil.com) also matches all of its subdomains

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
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
- Name: Create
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
- Name: Create
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResultType

The verdict this rule forces for matching mail

Immutable once created

Allowed Values:
    blocked_sender
    spam_content
    graymail
    phishing_content
    potential_sender_risk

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

### -SenderIp

The sending IP address to match

A single IP address, not a CIDR block

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Create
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

The id of the team to add the block-list entry to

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
- Name: Create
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

Beta endpoints which may change or be removed without notice

Endpoints:
    POST  /beta/teams/{team_id}/block_list
    POST  /beta/teams/{team_id}/block_list:batch


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/BlockList/New-InkyBlockList.html)
- [](https://docs.inkyphishfence.com/api)
