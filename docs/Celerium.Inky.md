---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c123060b-6714-42f8-ba52-7ca4eb994b2f
Module Name: Celerium.Inky
PlatyPS schema version: 2024-05-01
title: Celerium.Inky Module
parent: Home
---

# Celerium.Inky Module

## Description

This module provides a PowerShell wrapper for the Inky (INKY Phish Fence) REST API. The Inky API provides programmatic access to team metadata, billable usage, console admins, VIPs, allow & block lists, reported mail, message search, & statistics.

## Celerium.Inky

### [Add-InkyAPIKey](site/Internal/Add-InkyAPIKey.md)

Sets your API key used to authenticate all API calls

### [Add-InkyBaseURI](site/Internal/Add-InkyBaseURI.md)

Sets the base URI for the Inky API connection

### [ConvertTo-InkyQueryString](site/Internal/ConvertTo-InkyQueryString.md)

Converts uri filter parameters

### [Export-InkyModuleSettings](site/Internal/Export-InkyModuleSettings.md)

Exports the Inky BaseURI, API, & JSON configuration information to file

### [Get-InkyAdmin](site/Admins/Get-InkyAdmin.md)

Gets Inky console admins

### [Get-InkyAllowList](site/AllowList/Get-InkyAllowList.md)

Gets Inky allow-list entries

### [Get-InkyAPIKey](site/Internal/Get-InkyAPIKey.md)

Gets the Inky API key

### [Get-InkyBaseURI](site/Internal/Get-InkyBaseURI.md)

Shows the Inky base URI

### [Get-InkyBlockList](site/BlockList/Get-InkyBlockList.md)

Gets Inky block-list entries

### [Get-InkyErrorDetail](site/Internal/Get-InkyErrorDetail.md)

Extracts the details of a failed Inky API call

### [Get-InkyMe](site/Authentication/Get-InkyMe.md)

Gets information about the current API key

### [Get-InkyMessage](site/Messages/Get-InkyMessage.md)

Searches the messages Inky processed for a team

### [Get-InkyModuleSettings](site/Internal/Get-InkyModuleSettings.md)

Gets the saved Inky configuration settings

### [Get-InkyPlatformSignature](site/Internal/Get-InkyPlatformSignature.md)

Builds the Inky platform signature headers for a request

### [Get-InkyReportedMail](site/ReportedMail/Get-InkyReportedMail.md)

Gets Inky reported mail

### [Get-InkyReportedMailAction](site/ReportedMail/Get-InkyReportedMailAction.md)

Gets the actions available for a reported-mail item

### [Get-InkyRequestHeader](site/Internal/Get-InkyRequestHeader.md)

Builds the request headers used to authenticate an Inky API call

### [Get-InkyResultType](site/Reference/Get-InkyResultType.md)

Gets the Inky verdict types

### [Get-InkyStatistic](site/Statistics/Get-InkyStatistic.md)

Gets the daily message counts of an Inky team

### [Get-InkyStatus](site/Status/Get-InkyStatus.md)

Gets the Inky API health status

### [Get-InkyTeam](site/Teams/Get-InkyTeam.md)

Gets Inky teams

### [Get-InkyUsage](site/Usage/Get-InkyUsage.md)

Gets the current billable mailbox usage

### [Get-InkyUsageHistory](site/Usage/Get-InkyUsageHistory.md)

Gets the billable mailbox usage history

### [Get-InkyVip](site/VIPs/Get-InkyVip.md)

Gets Inky VIP (protected name) entries

### [Import-InkyModuleSettings](site/Internal/Import-InkyModuleSettings.md)

Imports the Inky BaseURI, API, & JSON configuration information to the current session

### [Invoke-InkyRequest](site/Internal/Invoke-InkyRequest.md)

Makes an API request to Inky

### [New-InkyAdmin](site/Admins/New-InkyAdmin.md)

Adds an Inky console admin to a team

### [New-InkyAllowList](site/AllowList/New-InkyAllowList.md)

Adds Inky allow-list entries to a team

### [New-InkyBlockList](site/BlockList/New-InkyBlockList.md)

Adds Inky block-list entries to a team

### [New-InkyReportedMail](site/ReportedMail/New-InkyReportedMail.md)

Remediates or dismisses Inky reported mail

### [New-InkyReportedMailAction](site/ReportedMail/New-InkyReportedMailAction.md)

Applies an allow-list or block-list action to a reported-mail item

### [New-InkyReportedMailReport](site/ReportedMail/New-InkyReportedMailReport.md)

Reviews a user report on a reported-mail item

### [New-InkyVip](site/VIPs/New-InkyVip.md)

Adds Inky VIP (protected name) entries to a team

### [Remove-InkyAdmin](site/Admins/Remove-InkyAdmin.md)

Removes an Inky console admin from a team

### [Remove-InkyAllowList](site/AllowList/Remove-InkyAllowList.md)

Removes an Inky allow-list entry from a team

### [Remove-InkyAPIKey](site/Internal/Remove-InkyAPIKey.md)

Removes the API key & platform secret from the global variables

### [Remove-InkyBaseURI](site/Internal/Remove-InkyBaseURI.md)

Removes the Inky base URI global variable

### [Remove-InkyBlockList](site/BlockList/Remove-InkyBlockList.md)

Removes an Inky block-list entry from a team

### [Remove-InkyModuleSettings](site/Internal/Remove-InkyModuleSettings.md)

Removes the stored Inky configuration folder

### [Remove-InkyVip](site/VIPs/Remove-InkyVip.md)

Removes an Inky VIP (protected name) entry from a team

### [Set-InkyAdmin](site/Admins/Set-InkyAdmin.md)

Changes the role of an Inky console admin on a team

### [Set-InkyAllowList](site/AllowList/Set-InkyAllowList.md)

Changes an Inky allow-list entry on a team

### [Set-InkyBlockList](site/BlockList/Set-InkyBlockList.md)

Changes an Inky block-list entry on a team

### [Set-InkyVip](site/VIPs/Set-InkyVip.md)

Changes an Inky VIP (protected name) entry on a team

### [Test-InkyAPIKey](site/Internal/Test-InkyAPIKey.md)

Test the Inky API key
