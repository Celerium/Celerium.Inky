---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: AllowList
HelpUri: https://celerium.github.io/Celerium.Inky/site/AllowList/New-InkyAllowList.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: New-InkyAllowList
---

# New-InkyAllowList

## SYNOPSIS

Adds Inky allow-list entries to a team

## SYNTAX

### Create (Default)

```
New-InkyAllowList -TeamId <string> -ResultType <string> [-Sender <string>] [-Domain <string>]
 [-ObservedDomain <string>] [-ConfusedWithDomain <string>] [-TargetDomain <string>]
 [-VisibleDomain <string>] [-ReplytoDomain <string>] [-SenderDomain <string>]
 [-DisplayName <string>] [-EmailAddress <string>] [-IncludeSubdomains <bool>]
 [-IfAuthenticated <bool>] [-UserEmail <string>] [-Enabled <bool>] [-FullUrl <string>]
 [-UrlDomain <string>] [-TopLevelDomain <string>] [-ReplytoEmail <string>] [-SenderAddress <string>]
 [-FirstFromAddress <string>] [-SecondFromAddress <string>] [-Sha256Hash <string>]
 [-FileName <string>] [-FromEmail <string>] [-SenderIp <string>] [-WhatIf] [-Confirm]
```

### Batch

```
New-InkyAllowList -TeamId <string> -Entry <Object[]> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The New-InkyAllowList cmdlet adds an allow-list rule to a team (Create) or adds many
rules in a single call (Batch)

An allow-list rule suppresses a verdict (ResultType) for matching mail.
Supply
exactly the criteria parameters the ResultType takes, for example Sender for a
sender-shaped verdict, Domain for newly_registered_domain, or the verdict's own
named fields for a structured one

GET /beta/result_types (Get-InkyResultType) lists which criteria fields each
verdict takes

The verdicts brand_impersonation, brand_impersonation_site & unauthenticated_known_external_sender
cannot be created here as they are DETECTION_DERIVED.
A ResultType of * suppresses every verdict
for the sender and requires the allow_list.execute permission

The Batch parameter set accepts 1 to 500 entries per call and is processed best-effort
by the API, the response reports each entry as created, a conflict, or an error.
Each
entry is a hashtable or object using the API's snake_case body field names (result_type,
sender, include_subdomains, ...).
The PascalCase parameter names (ResultType, Sender,
IncludeSubdomains, ...) are also accepted

Only the properties supplied are sent to the API, null values are never sent

Use Set-InkyAllowList to change an existing rule

## EXAMPLES

### EXAMPLE 1

```powershell
New-InkyAllowList -TeamId 'leafcust' -ResultType spam_content -Sender 'partner.com' -IncludeSubdomains $true
```

Allows spam_content verdicts from partner.com and its subdomains

### EXAMPLE 2

```powershell
New-InkyAllowList -TeamId 'leafcust' -Entry @{ result_type = 'graymail'; sender = 'news@partner.com' }, @{ result_type = 'newly_registered_domain'; domain = 'partner.org' }
```

Adds multiple allow-list rules to the team in a single call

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

### -ConfusedWithDomain

For confusable_domain or potential_conversation_hijack, the legitimate domain it was confused with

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

### -DisplayName

For the display name verdicts (confusable_display_name, internal_name_match_alt, suspicious_sender, possible_spoofed_VIP), the display name to match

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

### -Domain

For newly_registered_domain or blackhost_domain, the bare domain to allow

For blocked_tld or spammy_tld, the domain of the URL that used the flagged top-level domain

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

### -EmailAddress

For the display name verdicts, the email address the display name appeared with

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

An array of 1 to 500 allow-list rules to add in a single call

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

### -FileName

For bad_attachment_alt, the attachment filename exactly as the sender named it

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

### -FirstFromAddress

For invalid_from_header, the first value in the From header as it arrived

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

For spoofed_internal_sender and spoofed_internal_sender_recognized, the sender address to match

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

### -FullUrl

For the *_URL_alt and qr_code_alt verdicts, the whole URL to allow

When supplied, UrlDomain must be its host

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

### -IfAuthenticated

When true, the rule only applies to mail that passed sender authentication (SPF/DKIM/DMARC)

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

### -IncludeSubdomains

When true and the criterion is a domain, the rule also matches subdomains of that domain

The API default is false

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

### -ObservedDomain

For confusable_domain or potential_conversation_hijack, the domain observed in the mail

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

### -ReplytoDomain

For misleading_replyto, the Reply-To domain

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

### -ReplytoEmail

For misleading_replyto_alt, the Reply-To address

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

### -ResultType

The verdict this rule suppresses for matching mail

Use * to suppress every verdict for the sender (requires the allow_list.execute permission)

Immutable once created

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

### -SecondFromAddress

For invalid_from_header, the second value in the From header as it arrived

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

### -Sender

For a sender-shaped ResultType, the sender to allow

An email address (ceo@partner.com) or a domain (partner.com)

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

### -SenderAddress

For misleading_replyto_alt, the From (sender) address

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

### -SenderDomain

For misleading_replyto, the From (sender) domain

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

### -SenderIp

For spoofed_internal_sender and spoofed_internal_sender_recognized, the sending IP address to match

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

### -Sha256Hash

For bad_attachment_alt, the attachment's SHA-256 checksum (64 hexadecimal characters)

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

### -TargetDomain

For misleading_link, the actual link target domain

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

The id of the team to add the allow-list entry to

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

### -TopLevelDomain

For blocked_tld or spammy_tld, the flagged top-level domain without a leading dot (xyz or co.uk)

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

### -UrlDomain

For the *_URL_alt and qr_code_alt verdicts, the URL's host exactly as it appears in the URL

* is refused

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

### -VisibleDomain

For misleading_link, the domain shown to the recipient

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
    POST  /beta/teams/{team_id}/allow_list
    POST  /beta/teams/{team_id}/allow_list:batch


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/AllowList/New-InkyAllowList.html)
- [](https://docs.inkyphishfence.com/api)
