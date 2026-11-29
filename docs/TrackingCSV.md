---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version.

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below.

[Tracking CSV](https://github.com/Celerium/Celerium.Inky/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Status|/v1/status|GET|Get-InkyStatus|Invoke-ExampleInkyConnect|Yes|Unauthenticated health check|
|Authentication|/v1/me|GET|Get-InkyMe|Invoke-ExampleInkyConnect|Yes||
|Teams|/v1/teams|GET|Get-InkyTeam|Invoke-ExampleInkyTeam|Yes||
|Teams|/v1/teams/{team_id}|GET|Get-InkyTeam|Invoke-ExampleInkyTeam|Yes||
|Usage|/v1/usage|GET|Get-InkyUsage|Invoke-ExampleInkyUsage|Yes||
|Usage|/v1/usage/history|GET|Get-InkyUsageHistory|Invoke-ExampleInkyUsage|Yes||
|Admins|/beta/admins|GET|Get-InkyAdmin|Invoke-ExampleInkyPolicy|Yes|Beta|
|Admins|/beta/teams/{team_id}/admins|GET|Get-InkyAdmin|Invoke-ExampleInkyPolicy|Yes|Beta|
|Admins|/beta/teams/{team_id}/admins|POST|New-InkyAdmin|Legacy/Invoke-ExampleInkyAdmin|Yes|Beta|
|Admins|/beta/teams/{team_id}/admins/{email}|GET|Get-InkyAdmin|Invoke-ExampleInkyPolicy|Yes|Beta|
|Admins|/beta/teams/{team_id}/admins/{email}|PATCH|Set-InkyAdmin|Legacy/Invoke-ExampleInkyAdmin|Yes|Beta|
|Admins|/beta/teams/{team_id}/admins/{email}|DELETE|Remove-InkyAdmin|Legacy/Invoke-ExampleInkyAdmin|Yes|Beta|
|VIPs|/beta/vips|GET|Get-InkyVip|Invoke-ExampleInkyPolicy|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips|GET|Get-InkyVip|Invoke-ExampleInkyPolicy|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips|POST|New-InkyVip|Legacy/Invoke-ExampleInkyVip|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips:batch|POST|New-InkyVip|Legacy/Invoke-ExampleInkyVip|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips/{entry_id}|GET|Get-InkyVip|Invoke-ExampleInkyPolicy|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips/{entry_id}|PATCH|Set-InkyVip|Legacy/Invoke-ExampleInkyVip|Yes|Beta|
|VIPs|/beta/teams/{team_id}/vips/{entry_id}|DELETE|Remove-InkyVip|Legacy/Invoke-ExampleInkyVip|Yes|Beta|
|AllowList|/beta/allow_list|GET|Get-InkyAllowList|Invoke-ExampleInkyPolicy|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list|GET|Get-InkyAllowList|Invoke-ExampleInkyPolicy|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list|POST|New-InkyAllowList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list:batch|POST|New-InkyAllowList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list/{entry_id}|GET|Get-InkyAllowList|Invoke-ExampleInkyPolicy|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list/{entry_id}|PATCH|Set-InkyAllowList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|AllowList|/beta/teams/{team_id}/allow_list/{entry_id}|DELETE|Remove-InkyAllowList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|BlockList|/beta/block_list|GET|Get-InkyBlockList|Invoke-ExampleInkyPolicy|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list|GET|Get-InkyBlockList|Invoke-ExampleInkyPolicy|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list|POST|New-InkyBlockList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list:batch|POST|New-InkyBlockList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list/{entry_id}|GET|Get-InkyBlockList|Invoke-ExampleInkyPolicy|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list/{entry_id}|PATCH|Set-InkyBlockList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|BlockList|/beta/teams/{team_id}/block_list/{entry_id}|DELETE|Remove-InkyBlockList|Legacy/Invoke-ExampleInkyAllowBlockList|Yes|Beta|
|ReportedMail|/beta/reported_mail|GET|Get-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/reported_mail:remediate|POST|New-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/reported_mail:dismiss|POST|New-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail|GET|Get-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}|GET|Get-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}:remediate|POST|New-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}:remediate|POST|New-InkyReportedMail|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions|GET|Get-InkyReportedMailAction|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions:apply|POST|New-InkyReportedMailAction|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|ReportedMail|/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/reports/{report_id}:review|POST|New-InkyReportedMailReport|Legacy/Invoke-ExampleInkyReportedMail|Yes|Beta|
|Messages|/beta/teams/{team_id}/messages|GET|Get-InkyMessage|Invoke-ExampleInkyMessage|Yes|Beta|
|Statistics|/beta/teams/{team_id}/statistics|GET|Get-InkyStatistic|Invoke-ExampleInkyStatistic|Yes|Beta|
|Statistics|/beta/teams/{team_id}/statistics/reasons|GET|Get-InkyStatistic|Invoke-ExampleInkyStatistic|Yes|Beta|
|Statistics|/beta/teams/{team_id}/statistics/result_categories|GET|Get-InkyStatistic|Invoke-ExampleInkyStatistic|Yes|Beta|
|Reference|/beta/result_types|GET|Get-InkyResultType|Invoke-ExampleInkyPolicy|Yes|Beta|
|Internal||POST|Add-InkyAPIKey|N/A|Yes||
|Internal||POST|Add-InkyBaseURI|N/A|Yes||
|Internal||GET|ConvertTo-InkyQueryString|N/A|Yes||
|Internal||POST|Export-InkyModuleSettings|N/A|Yes||
|Internal||GET|Get-InkyAPIKey|N/A|Yes||
|Internal||GET|Get-InkyBaseURI|N/A|Yes||
|Internal||GET|Get-InkyErrorDetail|N/A|Yes||
|Internal||GET|Get-InkyModuleSettings|N/A|Yes||
|Internal||GET|Get-InkyPlatformSignature|N/A|Yes||
|Internal||GET|Get-InkyRequestHeader|N/A|Yes||
|Internal||GET|Import-InkyModuleSettings|N/A|Yes||
|Internal||GET|Invoke-InkyRequest|N/A|Yes||
|Internal||DELETE|Remove-InkyAPIKey|N/A|Yes||
|Internal||DELETE|Remove-InkyBaseURI|N/A|Yes||
|Internal||DELETE|Remove-InkyModuleSettings|N/A|Yes||
|Internal||GET|Test-InkyAPIKey|N/A|Yes||
