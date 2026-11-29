---
Module Name: Celerium.Inky
online version: https://github.com/Celerium/Celerium.Inky
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://www.inkyphishfence.com"><img src="https://raw.githubusercontent.com/Celerium/Celerium.Inky/refs/heads/main/.github/images/PoSHGallery_Celerium.Inky.png" alt="Celerium.Inky" width="200"></a>
  <br>
  Celerium.Inky
  <br>
</h1>

[![GitHub_CI][GitHub_CI-shield]][GitHub_CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://www.inkyphishfence.com">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.Inky/refs/heads/main/.github/images/PoSHGitHub_Celerium.Inky.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.Inky" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Inky/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.Inky/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## About The Project

The [Celerium.Inky](https://www.powershellgallery.com/packages/Celerium.Inky) PowerShell wrapper offers the ability to read, create, and update much of the data within the INKY (Inky Phish Fence) email security platform. That includes teams, usage, console admins, VIPs, allow & block lists, reported mail, message search, and statistics. This module serves to abstract away the details of interacting with Inky's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives system administrators and PowerShell developers a convenient and familiar way of using Inky's API to create automation and integrations.

- :book: **Celerium.Inky** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Inky/)
- :book: Inky's REST API documentation can be found [here](https://docs.inkyphishfence.com/api) & the OpenAPI spec is published at `https://docs.inkyphishfence.com/api/<version>/inky-external-api.json`

Every endpoint in the INKY External API OpenAPI spec ([Inky-v1.15.json](https://github.com/Celerium/Celerium.Inky/blob/main/docs/Inky-v1.15.json)) has a function and every endpoint is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.Inky/blob/main/docs/endpoints.csv) file. The spec is also included in the built module.

:warning: **Any function that is not a read-only `Get-` function can change data.** See [Write functions](#write-functions).

Inky features a REST API that makes use of common HTTP request methods. In order to maintain PowerShell best practices, only approved verbs are used.

- DELETE -> `Remove-`
- GET -> `Get-`
- PATCH -> `Set-`
- POST -> `New-`

Additionally, PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `Inky` in an attempt to prevent naming problems.

For example, one might access the /v1/teams or /beta/teams/{team_id}/admins API endpoints by running the following PowerShell command with the appropriate parameters:

```posh
Get-InkyTeam
or
Get-InkyAdmin -TeamId 'leafcust'
```

> :information_source: Endpoints under `/beta` are not yet stable. They may change shape or be removed without notice, so do not build a production integration against them without testing after every Inky API update.

### Write functions

The `New-`, `Set-`, & `Remove-` functions change data in Inky (console admins, VIPs, allow & block lists, & reported mail verdicts). Use them with care on a production account:

- Every write function supports `-WhatIf`, which shows what would be sent without sending anything
- Every write function has a `ConfirmImpact` of `High`, so PowerShell asks for confirmation before the request is sent unless `-Confirm:$false` is used
- A write request is never retried automatically
- The unit tests, the live tests, & the read-only examples never send a write request

```posh
# Shows the request that would be sent, nothing is sent
New-InkyVip -TeamId 'leafcust' -FirstName 'Jane' -LastName 'Doe' -Email 'jane@cust.com' -WhatIf
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.Inky) with the following command:

```posh
Install-Module -Name Celerium.Inky
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, and macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.Inky/blob/main/.github/workflows/ci.yml).
- :information_source: If you are running an older version of PowerShell, or if PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.Inky* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.Inky** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.Inky/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.Inky`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-InkyAdmin
Get-Help Get-InkyAdmin -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure both the *base URI* & the *API key* that are used to talk with the Inky API.

1. [**optional**] Run `Add-InkyBaseURI -DataCenter {US|EU}`
   - The US data center is used by default.
   - If you have your own API gateway or proxy, you may put in your own custom URI by specifying the `-BaseUri` parameter:
      - `Add-InkyBaseURI -BaseUri http://myapi.gateway.celerium.org`
      <br>

2. Run `Add-InkyAPIKey`
   - It will prompt you to enter your API key as a secure string. You can also use `-ApiKey` or `-ApiKeySecureString`.
   - The API key is sent in the `X-API-Key` header of every request.
   - Partner integration keys *(roles suffixed with `_integration`)* must also sign every read. Supply the shared platform secret with `-PlatformSecret` and requests are signed automatically.
   <br>

3. Run `Test-InkyAPIKey` or `Get-InkyMe`
   - Validates the base URI & API key by calling `/v1/me`.
   <br>

4. [**optional**] Run `Export-InkyModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.Inky` that holds the *base uri* & *API key* information.
   - Next time you run `Import-Module -Name Celerium.Inky`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your API key in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the secret keys are more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:INKY_BASE_URI          = 'https://api.inkyphishfence.com'  # Optional, US data center by default
$env:INKY_API_KEY           = 'your-api-key'
$env:INKY_PLATFORM_SECRET   = 'your-platform-secret'            # Optional, partner integration keys only
Import-Module -Name Celerium.Inky
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API resource is as simple as running `Get-Inky<resourceName>`

- The full list of endpoints & their functions is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.Inky/blob/main/docs/endpoints.csv) file and on [Github Pages](https://celerium.github.io/Celerium.Inky/).
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.Inky/tree/main/examples) folder of this repository. They only use read-only requests, the examples which change data are kept in [examples/Legacy](https://github.com/Celerium/Celerium.Inky/tree/main/examples/Legacy).

### Supported functions

The module has **29** public functions in **12** categories that cover all **48** endpoints in the spec. **14** are read-only `Get-` functions & **15** are write functions.

|Category      |EndpointUri                                                                               |Method|Function                  |
|--------------|------------------------------------------------------------------------------------------|------|--------------------------|
|Status        |/v1/status                                                                                |GET   |Get-InkyStatus            |
|Authentication|/v1/me                                                                                    |GET   |Get-InkyMe                |
|Teams         |/v1/teams                                                                                 |GET   |Get-InkyTeam              |
|Teams         |/v1/teams/{team_id}                                                                       |GET   |Get-InkyTeam              |
|Usage         |/v1/usage                                                                                 |GET   |Get-InkyUsage             |
|Usage         |/v1/usage/history                                                                         |GET   |Get-InkyUsageHistory      |
|Admins        |/beta/admins                                                                              |GET   |Get-InkyAdmin             |
|Admins        |/beta/teams/{team_id}/admins                                                              |GET   |Get-InkyAdmin             |
|Admins        |/beta/teams/{team_id}/admins                                                              |POST  |New-InkyAdmin             |
|Admins        |/beta/teams/{team_id}/admins/{email}                                                      |GET   |Get-InkyAdmin             |
|Admins        |/beta/teams/{team_id}/admins/{email}                                                      |PATCH |Set-InkyAdmin             |
|Admins        |/beta/teams/{team_id}/admins/{email}                                                      |DELETE|Remove-InkyAdmin          |
|VIPs          |/beta/vips                                                                                |GET   |Get-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips                                                                |GET   |Get-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips                                                                |POST  |New-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips:batch                                                          |POST  |New-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips/{entry_id}                                                     |GET   |Get-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips/{entry_id}                                                     |PATCH |Set-InkyVip               |
|VIPs          |/beta/teams/{team_id}/vips/{entry_id}                                                     |DELETE|Remove-InkyVip            |
|AllowList     |/beta/allow_list                                                                          |GET   |Get-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list                                                          |GET   |Get-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list                                                          |POST  |New-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list:batch                                                    |POST  |New-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list/{entry_id}                                               |GET   |Get-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list/{entry_id}                                               |PATCH |Set-InkyAllowList         |
|AllowList     |/beta/teams/{team_id}/allow_list/{entry_id}                                               |DELETE|Remove-InkyAllowList      |
|BlockList     |/beta/block_list                                                                          |GET   |Get-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list                                                          |GET   |Get-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list                                                          |POST  |New-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list:batch                                                    |POST  |New-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list/{entry_id}                                               |GET   |Get-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list/{entry_id}                                               |PATCH |Set-InkyBlockList         |
|BlockList     |/beta/teams/{team_id}/block_list/{entry_id}                                               |DELETE|Remove-InkyBlockList      |
|ReportedMail  |/beta/reported_mail                                                                       |GET   |Get-InkyReportedMail      |
|ReportedMail  |/beta/reported_mail:remediate                                                             |POST  |New-InkyReportedMail      |
|ReportedMail  |/beta/reported_mail:dismiss                                                               |POST  |New-InkyReportedMail      |
|ReportedMail  |/beta/teams/{team_id}/reported_mail                                                       |GET   |Get-InkyReportedMail      |
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}                                           |GET   |Get-InkyReportedMail      |
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}:remediate                                 |POST  |New-InkyReportedMail      |
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}:remediate                 |POST  |New-InkyReportedMail      |
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions                   |GET   |Get-InkyReportedMailAction|
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions:apply             |POST  |New-InkyReportedMailAction|
|ReportedMail  |/beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/reports/{report_id}:review|POST  |New-InkyReportedMailReport|
|Messages      |/beta/teams/{team_id}/messages                                                            |GET   |Get-InkyMessage           |
|Statistics    |/beta/teams/{team_id}/statistics                                                          |GET   |Get-InkyStatistic         |
|Statistics    |/beta/teams/{team_id}/statistics/reasons                                                  |GET   |Get-InkyStatistic         |
|Statistics    |/beta/teams/{team_id}/statistics/result_categories                                        |GET   |Get-InkyStatistic         |
|Reference     |/beta/result_types                                                                        |GET   |Get-InkyResultType        |

:warning: Each `Get-Inky*` function returns the API response as is. Collection endpoints are cursor paginated and return their data in a property that is unique to the endpoint (`teams`, `admins`, `vips`, `allow_list`, `block_list`, `records`, `messages`, ...) alongside a `pagination` property.

- `-Limit` & `-Cursor` page through results manually. The next cursor is found in `pagination.next_cursor`.
- `-AllResults` follows the cursor for you and returns every item in the collection property of a single response.
- GET requests which are rate limited (429) or unavailable (503) are retried automatically. Write requests are never retried.
- Functions which change data support `-WhatIf` & `-Confirm` and ask for confirmation by default (`ConfirmImpact` High).

```posh
$Teams = Get-InkyTeam -AllResults
$Teams.teams | Select-Object team_id, kind, team_label
```

### Upgrading from 1.x

Version 2.0.0 aligns the module with the other Celerium modules. The function names, parameters, & output are unchanged, but:

- Every write function (`New-`, `Set-`, `Remove-`) now has a `ConfirmImpact` of `High` (several were `Medium`), so PowerShell asks for confirmation by default. Add `-Confirm:$false` to unattended scripts that change data
- Rate limited write requests (POST, PATCH, DELETE) are no longer retried, only GET requests are retried
- The `INKY_BASE_URI`, `INKY_API_KEY`, & `INKY_PLATFORM_SECRET` environment variables are loaded when the module is imported & take precedence over a saved configuration file
- The documentation categories `Allow-List`, `Block-List`, & `Reported-Mail` are now `AllowList`, `BlockList`, & `ReportedMail`, so their GitHub Pages links changed (such as `.../site/AllowList/Get-InkyAllowList.html`)
- The manifest exports an explicit list of functions & aliases & no variables

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.Inky/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.Inky/tree/main/.github/workflows).

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version 2.0.0
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built
./build/Invoke-HelpContent.ps1
```

The public functions are written by hand. To support a newer version of the API, run `./build/Compare-InkySpec.ps1` to see what changed in the online spec compared with the newest spec in `docs`. Run `./build/Get-InkySpec.ps1` to download the online spec as `docs/Inky-v<version>.json` (a different file with the same name is first copied to `build/Archive`), then update the functions & `docs/endpoints.csv`. The unit tests check that every operation in the spec is in `docs/endpoints.csv`.

**Live tests** make about 15 real, read-only GET requests. They are excluded unless the following environment variables are set and the `Live` tag is included:

```posh
$env:INKY_API_KEY   = 'your-api-key'
$env:INKY_BASE_URI  = 'https://api.inkyphishfence.com'  # Optional
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.Inky/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.Inky/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[GitHub_CI-shield]:                 https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.Inky/ci.yml?style=for-the-badge&label=CI
[GitHub_CI-url]:                    https://github.com/Celerium/Celerium.Inky/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.Inky/docs.yml?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.Inky/actions/workflows/docs.yml

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.Inky?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.Inky/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.Inky?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.Inky

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.Inky?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.Inky

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.Inky?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.Inky

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.Inky?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.Inky

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.Inky?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.Inky/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.Inky?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.Inky/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.Inky?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.Inky/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.Inky?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.Inky/issues
