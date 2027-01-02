[![abap version](https://img.shields.io/badge/abap%20version-standard%20%28per%20package%2C%20%E2%89%A5%207.40%20SP08%29-blue)](#setup)
[![namespace](https://img.shields.io/badge/namespace-z2ui5__cl__smps-blue)](abaplint.jsonc)
[![abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5%2Fsamples-stack%2Fbadges%2Fabap2ui5.json)](#what-is-in-here)
[![AI-ready: llms.txt · skills · MCP](https://img.shields.io/badge/AI--ready-llms.txt%20%C2%B7%20skills%20%C2%B7%20MCP-blue)](https://abap2ui5.github.io/docs/get_started/ai.html)
<br>
<br>
[![abap-standard](https://github.com/abap2UI5/samples-stack/actions/workflows/abap-standard.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/abap-standard.yaml)
[![check-abap2UI5](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fabap2UI5%2Fsamples-stack%2Fbadges%2Fcheck-abap2ui5.json)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-abap2UI5.yaml)
[![check-app-rules](https://github.com/abap2UI5/samples-stack/actions/workflows/check-app-rules.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-app-rules.yaml)
<br>
[![check-overview](https://github.com/abap2UI5/samples-stack/actions/workflows/check-overview.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-overview.yaml)
[![check-samples-md](https://github.com/abap2UI5/samples-stack/actions/workflows/check-samples-md.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-samples-md.yaml)
[![check-keywords](https://github.com/abap2UI5/samples-stack/actions/workflows/check-keywords.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-keywords.yaml)
<br>
[![check-abapdoc](https://github.com/abap2UI5/samples-stack/actions/workflows/check-abapdoc.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-abapdoc.yaml)
[![check-prose-names](https://github.com/abap2UI5/samples-stack/actions/workflows/check-prose-names.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-prose-names.yaml)
[![check-catalogue](https://github.com/abap2UI5/samples-stack/actions/workflows/check-catalogue.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/check-catalogue.yaml)
<br>
[![create-package-branches](https://github.com/abap2UI5/samples-stack/actions/workflows/create-package-branches.yaml/badge.svg)](https://github.com/abap2UI5/samples-stack/actions/workflows/create-package-branches.yaml)

# abap2UI5 — samples-stack

**Learn how abap2UI5 plays with your stack — OData, RAP, Smart Controls,
WebSockets, the Fiori Launchpad, language models and more.**

abap2UI5 is more than a standalone framework for building apps. At its core it
is deliberately agnostic: it makes no assumption about where your data comes
from, which model backs your UI, or which stack you have already invested in.
That neutrality is what makes it flexible — whenever it is useful, abap2UI5
plugs into what your system already offers.

This repository shows exactly that. OData, Smart Controls, RAP with and without
draft, RAP business events, stateful sessions and ABAP locks, WebSockets via
AMC/APC, the MIME repository, the Fiori Launchpad, a large language model over
HTTPS — abap2UI5 works alongside each of them, and each one keeps doing what it is good at. Nothing here
replaces an existing technology; everything here complements one. Whether you
use any of it is entirely up to you — *everything is possible, nothing is
required*.

The samples live in their own repository simply because they reach beyond a
plain abap2UI5 installation: they use something the system provides, so the
basic samples in [abap2UI5/samples](https://github.com/abap2UI5/samples) stay
install-and-run.

Every area is self-contained and brings its own README. Pick the one you came
for and try it out — the others can wait until you need them.

> **Looking for one particular sample?**
> **<https://abap2ui5.github.io/samples-site/>** is this catalogue as a
> searchable page — together with the other two sample repositories: search by
> what you came for, filter by UI5 library and by the UI5 release your system
> runs, and read each sample before you install anything. What a sample needs
> from the system beyond that is in the tables below.

Building with an AI coding agent? The
[AI page](https://abap2ui5.github.io/docs/get_started/ai.html) of the
documentation sets up the skills and the
[MCP server](https://github.com/abap2UI5/mcp-server) — whose sample search
covers every sample here:
`claude mcp add abap2ui5 -- npx --yes -p @abap2ui5/mcp-server abap2ui5-mcp`.
The Claude Code plugin is two commands:
`/plugin marketplace add abap2UI5/abap2UI5`, then
`/plugin install abap2ui5@abap2ui5`.

## Which package do I need?

Most readers need exactly one. The fourteen areas are unrelated technologies, and
only `13` builds on another — its import and report samples work on the travels
of `03`. So find the row that says what you came to do, take that package, and
skip the rest:

| You want to … | Package | It needs |
|---|---|---|
| Bind a view straight to an OData V2 service you already run | [`src/01`](src/01/README.md) — OData | an activated OData V2 service |
| Get columns, filters and value help for free from OData metadata — SmartTable, SmartField, SmartFilterBar | [`src/02`](src/02/README.md) — Smart Controls | SAPUI5 + an activated Gateway service |
| Put a screen in front of a RAP business object, in plain ABAP with EML | [`src/03`](src/03/README.md) — RAP | ≥ 2022; the business object ships with the package |
| Add draft handling on top — edit, resume, discard, activate | [`src/04`](src/04/README.md) — RAP with Draft | ≥ 2023; the draft business object ships with the package |
| React to what a business object announces, while it happens | [`src/05`](src/05/README.md) — Business Events | ≥ 2023, the release that carries the local handler for RAP business events |
| Keep session state and an ABAP `ENQUEUE` lock alive between two clicks | [`src/06`](src/06/README.md) — Stateful Sessions / Locks | on-premise; the lock table ships with the package |
| Push messages from ABAP into every open browser tab, without JavaScript | [`src/07`](src/07/README.md) — AMC/APC | on-premise; activate one ICF node in `SICF` |
| Play or serve a file the MIME repository already holds | [`src/08`](src/08/README.md) — MIME Play Audio | on-premise; activate one ICF service in `SICF` |
| Expose your app in the Fiori Launchpad — tile, startup parameters, cross-app navigation | [`src/09`](src/09/README.md) — Launchpad | a launchpad with a tile pointing at abap2UI5 |
| Call a large language model from your app — a chat, or a table summarized by AI | [`src/10`](src/10/README.md) — AI / LLM | an HTTPS destination to an LLM endpoint (SM59 or BTP), or SAP's ABAP AI SDK |
| Upload a file into a RAP business object through an action with a deep parameter | [`src/11`](src/11/README.md) — RAP File Upload | ≥ 2025, the release that carries deep action parameters with `@Semantics.largeObject`; the business object ships with the package |
| Ask a business object what is allowed, call actions with parameters, factory actions and default values, validate on every change before anything is saved | [`src/12`](src/12/README.md) — RAP Actions & Permissions | ≥ 2025; the business object ships with the package |
| Read an uploaded Excel file, import it into a RAP business object, export a table as Excel, send it as a mail attachment | [`src/13`](src/13/README.md) — Excel & E-Mail | ≥ 2023 or ABAP Cloud; outbound mail configured for the mail sample |
| Render Adobe Forms to PDF and download one or several as a ZIP | [`src/14`](src/14/README.md) — Adobe Forms | on-premise; Adobe Document Services configured |

Each package README opens with a **What you need** section that turns the last
column into concrete steps; the table below adds the exact release floors.

## What is in here

| Package | Topic | Plays together with | Runs on |
|---|---|---|---|
| [`src/01`](src/01) | **[OData](src/01/README.md)** — bind a table to an OData V2 model | an activated OData V2 service | Cloud + Standard ≥ 7.40 SP08 |
| [`src/02`](src/02) | **[Smart Controls](src/02/README.md)** — `sap.ui.comp` driven by OData metadata | SAPUI5 + an activated Gateway service | Cloud + Standard ≥ 7.40 SP08 |
| [`src/03`](src/03) | **[RAP](src/03/README.md)** — consume a business object with EML | ABAP Platform >= 2022; the BO ships with this repo | Cloud + Standard ≥ 7.57 (2022) |
| [`src/04`](src/04) | **[RAP with Draft](src/04/README.md)** — use draft handling | ABAP Platform >= 2023; the BO ships with this repo | Cloud + Standard ≥ 7.58 (2023) |
| [`src/05`](src/05) | **[Business Events](src/05/README.md)** — react to RAP events, log them, show them | as above | Cloud + Standard ≥ 7.58 (2023) |
| [`src/06`](src/06) | **[Stateful Sessions / Locks](src/06/README.md)** — sticky session, `ENQUEUE` | ABAP Standard (on-premise), the table `Z2UI5_T_SLK` | Standard only, ≥ 7.40 SP08 |
| [`src/07`](src/07) | **[AMC/APC](src/07/README.md)** — a news feed over WebSocket | on-premise APC/AMC, the ICF node `Z2UI5_APC_SMP_2` | Standard only, ≥ 7.50 |
| [`src/08`](src/08) | **[MIME Play Audio](src/08/README.md)** — play a sound from the MIME repository | the ICF service `/SAP/PUBLIC/BC/ABAP/mime_demo` | Standard only, ≥ 7.50 |
| [`src/09`](src/09) | **[Launchpad](src/09/README.md)** — startup parameters, shell title, cross-app navigation | a Fiori Launchpad with a tile pointing at abap2UI5 | Cloud + Standard ≥ 7.40 SP08 |
| [`src/10`](src/10) | **[AI / LLM](src/10/README.md)** — chat with a language model, summarize a table with AI | an HTTPS destination to an LLM endpoint (SM59 or BTP), or SAP's ABAP AI SDK | Cloud + Standard ≥ 7.40 SP08 |
| [`src/11`](src/11) | **[RAP File Upload](src/11/README.md)** — a file into a business object, as a deep action parameter | ABAP Platform >= 2025; the BO ships with this repo | Cloud + Standard ≥ 8.16 (2025) |
| [`src/12`](src/12) | **[RAP Actions & Permissions](src/12/README.md)** — feature control, parameters, factory actions, defaults, projections | ABAP Platform >= 2025; the BO ships with this repo | Cloud + Standard ≥ 8.16 (2025) |
| [`src/13`](src/13) | **[Excel & E-Mail](src/13/README.md)** — read and write .xlsx with XCO, send it by mail | the XCO XLSX library; outbound mail for the mail sample | Cloud + Standard ≥ 7.58 (2023) |
| [`src/14`](src/14) | **[Adobe Forms](src/14/README.md)** — render forms to PDF, one file or a ZIP | Adobe Document Services (ADS) | Standard only, ≥ 7.50 |

The numbering is a reading order, not a dependency chain: `01` starts where
most systems already are — an activated OData service — and each package from
there reaches a little deeper into the stack. Enter wherever your system is
today.

## The learning path

This repository is step 3 of 3 — the place to connect abap2UI5 with the
technologies you already run. If you are new to abap2UI5, start one step
earlier:

|      | Repository | What you learn | Where to start |
|------|------------|----------------|----------------|
| 1️⃣ | [**samples**](https://github.com/abap2UI5/samples) | **the abap2UI5 basics** — bindings, events, popups, navigation, complete apps | run `Z2UI5_CL_SMP_APP_000` |
| 2️⃣ | [**samples-controls**](https://github.com/abap2UI5/samples-controls) | **how to use every UI5 control** — the UI5 Demo Kit rebuilt with abap2UI5 | run `z2ui5_cl_smpc_app_000` |
| 3️⃣ | **samples-stack** — 📍 *you are here* | **how abap2UI5 plays with your stack** — OData, RAP, WebSockets, the Fiori Launchpad and more | pick your technology in the table above |

### Reading the *Runs on* column

**Cloud** is the ABAP Cloud stack — a BTP ABAP Environment or an on-stack cloud
development tenant. Four packages cannot go there, and it is the technology, not
the sample, that keeps them out: `06` locks through the function modules
`ENQUEUE_E_TABLE` / `ENQUEUE_READ` and holds a stateful ICF session, `07` needs
on-premise APC/AMC, `08` reads the MIME repository over an ICF path, `14` renders
Adobe Forms through the classic `FP_JOB_OPEN` runtime. None of those is a released
ABAP Cloud API.

**Standard** is the on-premise release, given as the `SAP_BASIS` version with the
ABAP Platform name where there is one — `7.57` is 2022, `7.58` is 2023. The number
is the higher of two floors:

- *the ABAP the package is written in.* The branch `702` carries a 7.02
  downport of the packages that have a 7.02 form (not the RAP packages, not
  `07` and not the ABAP Cloud and AI SDK transports of `10`); on `main` and the
  package branches **nothing runs below 7.40 SP08**. This floor is measured, not
  estimated: abaplint checks each package at the release `.github/packages.json`
  declares as its `syntax`, and a statement that release does not have is an
  error.
- *the technology the package plays with.* EML alone would ask for 1909, but the
  business objects these packages ship are written in younger behavior definition
  syntax, and that is what sets the floor: `strict ( 2 )` lifts `03` to 2022,
  `draft action Activate optimized` lifts `04` to 2023, the local handler for RAP
  business events lifts `05` to 2023, a deep action parameter carrying a file
  lifts `11` to 2025, default functions and the RAP context class lift `12` to
  2025, the XCO XLSX library and the ABAP Cloud mail API lift `13` to 2023. These
  floors are read from the ABAP release news, not measured: abaplint parses a
  behavior definition the same way at every release, so no run here can prove
  them. If one of the packages does not activate on your system, it is out of
  reach and nothing else in this repository is affected.
- *the HTTP client of the stack.* `10` calls a language model over HTTPS, and
  the two stacks release different clients for that — `cl_http_client` on an
  SM59 destination on Standard, `cl_web_http_client_manager` on ABAP Cloud. So
  the package carries one small transport class per stack, each activating on
  its own stack only, and the samples pick whichever is there at runtime.

The repository **as a whole** therefore fits no single floor: `11` and `12` ask
for 2025, `06`, `07`, `08` and `14` for an on-premise system, and `10` carries
one transport class per stack. A single package can ask for much less — which is
why every package has a branch of its own, and why that branch is what most
systems should pull.

## Setup

1. Install [abap2UI5](https://github.com/abap2UI5/abap2UI5).
2. Pull this repository with [abapGit](https://abapgit.org) — `main` for all fourteen
   packages, or the branch of the single package you came for (see
   [One package at a time](#one-package-at-a-time)). On `main` the packages your
   system cannot run report activation errors and the rest works — on anything
   below ABAP Platform 2025 that is at least `11` and `12`, and the branch of one
   package avoids it. On 7.02 pull the branch `702`, the packages that have a
   7.02 form.
3. Set up whatever the package you picked builds on — its README says so in one
   short section.
4. Start an app with `?app_start=<class name>`.

Every sample here is called `Z2UI5_CL_SMPS_APP_<no>`, and the tables in the
package READMEs give you the number — so the MIME sample is
`?app_start=z2ui5_cl_smps_app_487`.

**A number on its own does not name a sample.** Numbers are handed out per
repository and the class prefix is what qualifies them: `Z2UI5_CL_SMPS_APP_493`
is the classic FilterBar sample here, while `Z2UI5_CL_SMP_APP_493` in
[abap2UI5/samples](https://github.com/abap2UI5/samples) is Hello World. So are
`489` and `490`. There is no shared number space between the three sample
repositories, and there is not meant to be one — the prefix already says which
repository you are in. Always name a sample by its class.

## The overview app

You do not have to look a number up. `?app_start=z2ui5_cl_smps_app_000` lists
**every sample of this repository**, one collapsible section per package, and
starts each one in a new browser tab — so the overview stays where it is and
several samples can run side by side. Its header button, *Regenerate Demo Data*,
asks first and then deletes the demo data of the three RAP packages that have some (`03`, `04` and
`12`) — every travel, every draft and every request that is not approved, yours included — and creates the demo set
again.

It is also the honest answer to *what does my system actually support*: the
overview looks every sample up at runtime instead of referencing it statically, so
a package your release cannot activate — or one you never installed — is listed
with its Open button disabled and a Status saying so, rather than taking the whole
overview down. Start it first, and the list tells you which of the fourteen packages
this system can run.

## One package at a time

abapGit imports a **whole repository** — there is no way to pull half of one. On
`main` that means a system that came for `01` also gets the four on-premise
packages and the six that need 2022 to 2025, and reports activation
errors for technology it never asked for.

So every package additionally lives on **its own branch**. Each branch carries the
number of the package it holds, so the abapGit branch dropdown lists them in the
same reading order as the table above. Pick one and you import that package, the
overview app and nothing else — except what it shares with others: `03`, `04`,
`11`, `12` and `13` bring the helper package `src/00` along, and `13` also brings
`src/03`:

| Branch | Package | Runs on |
|---|---|---|
| [`01-odata`](../../tree/01-odata) | [`src/01`](src/01) — OData | Cloud + Standard ≥ 7.40 SP08 |
| [`02-smart-controls`](../../tree/02-smart-controls) | [`src/02`](src/02) — Smart Controls | Cloud + Standard ≥ 7.40 SP08 |
| [`03-rap`](../../tree/03-rap) | [`src/03`](src/03) — RAP | Cloud + Standard ≥ 7.57 (2022) |
| [`04-rap-draft`](../../tree/04-rap-draft) | [`src/04`](src/04) — RAP with Draft | Cloud + Standard ≥ 7.58 (2023) |
| [`05-business-events`](../../tree/05-business-events) | [`src/05`](src/05) — Business Events | Cloud + Standard ≥ 7.58 (2023) |
| [`06-stateful-locks`](../../tree/06-stateful-locks) | [`src/06`](src/06) — Stateful Sessions / Locks | Standard only, ≥ 7.40 SP08 |
| [`07-amc-apc`](../../tree/07-amc-apc) | [`src/07`](src/07) — AMC/APC | Standard only, ≥ 7.50 |
| [`08-mime`](../../tree/08-mime) | [`src/08`](src/08) — MIME Play Audio | Standard only, ≥ 7.50 |
| [`09-launchpad`](../../tree/09-launchpad) | [`src/09`](src/09) — Launchpad | Cloud + Standard ≥ 7.40 SP08 |
| [`10-ai-llm`](../../tree/10-ai-llm) | [`src/10`](src/10) — AI / LLM | Cloud + Standard ≥ 7.40 SP08 |
| [`11-rap-file-upload`](../../tree/11-rap-file-upload) | [`src/11`](src/11) — RAP File Upload | Cloud + Standard ≥ 8.16 (2025) |
| [`12-rap-actions`](../../tree/12-rap-actions) | [`src/12`](src/12) — RAP Actions & Permissions | Cloud + Standard ≥ 8.16 (2025) |
| [`13-excel-email`](../../tree/13-excel-email) | [`src/13`](src/13) — Excel & E-Mail | Cloud + Standard ≥ 7.58 (2023) |
| [`14-adobe-forms`](../../tree/14-adobe-forms) | [`src/14`](src/14) — Adobe Forms | Standard only, ≥ 7.50 |

The overview app ships on every branch and keeps listing **every sample in the
repository**, so it stays the catalogue of what the other branches hold — the
ones that are not on your branch simply show up with a disabled Open button.

These branches are **generated**: `create-package-branches` rebuilds and
force-pushes every one of them on every push to `main`, and abaplint checks each
one at the release that package declares before it is pushed. Work on `main` —
issues and pull requests against a generated branch go nowhere, and a commit
pushed to one is gone at the next build.

## Namespace

Every object carries the token **`SMPS`** behind its type token — the scheme the
samples repository uses with its `SMP` token:

```
Z2UI5_CL_SMPS_<object>    classes, including the behavior pools and event handlers
Z2UI5_CX_SMPS_<object>    exception classes
Z2UI5_IF_SMPS_<object>    interfaces
Z2UI5_T_SMPS_<object>     persistent tables (Z2UI5_T_S<xx> where the rename has to take them, below)
Z2UI5_D_SMPS_<object>     draft tables
Z2UI5_E_SMPS_<object>     data elements
Z2UI5_R_SMPS_<object>     CDS entities and their behavior definitions
Z2UI5_C_SMPS_<object>     CDS projections and their behavior definitions
Z2UI5_A_SMPS_<object>     CDS abstract entities - the parameters of actions
Z2UI5_SD_SMPS_<object>    service definitions
Z2UI5_SB_SMPS_<object>    service bindings
```

Runnable samples are `Z2UI5_CL_SMPS_APP_<no>`, so the class name is what you pass to
`?app_start=`.

Class names are capped at **25** characters, tables at **16** - and a table the
namespace rename has to take at **11** (16 minus the 5 a 10-character name adds),
which leaves no room for `SMPS_`: those are `Z2UI5_T_S` and two characters
(`Z2UI5_T_SLK`, `Z2UI5_T_SAI`). Both limits and the
patterns themselves are enforced by the `object_naming` rule in
[`abaplint.jsonc`](abaplint.jsonc); the comment there explains where the numbers come
from. The other object types have no `object_naming` key in abaplint, so for those
the scheme is convention only.

One group sits outside the scheme: the objects abaplint cannot name-check at all —
the AMC channel, the APC push channel with its ICF node, and the two MIME objects.
They carry the older `SMP` token (`Z2UI5_AMC_SMP_2`, `Z2UI5_APC_SMP_2`,
`z2ui5_smp_error.mp3`, `z2ui5_smp_success.mp3`).

## Checks

Locally, every check in one command — with Node 22 or newer, and with the
network, because abaplint clones abap2UI5 and the released SAP API:

```sh
npm ci
npx playwright install chromium   # once - the view check renders in a headless browser
npm run check
```

Individually: `npm run lint` (abaplint), `npm run check:abap2ui5` (the app class
and the view it builds, with a headless render of every view) and `npm run
check:overview`. `npm run fmt:chains` applies the house chain layout.
[`AGENTS.md`](AGENTS.md) has the conventions those checks enforce.

Every `check-*` workflow is a step of `npm run check`, and every step has its
workflow. The last row is a build-and-publish job and runs only in CI — also on
pull requests, where it lints every package alone and at its own release. So a
pull request can still fail there after a green `npm run check`: a package that
uses a statement newer than its release, or an object of another package.

| Workflow | What it does |
|---|---|
| `abap-standard` | `abaplint ./abaplint.jsonc` — syntax `v757`, the on-premise release |
| `check-abap2UI5` | [`abap2ui5lint`](https://github.com/abap2UI5/linter) — the app class and the view it produces, together; also writes the two badges above |
| `check-overview` | the hand-kept indexes: every sample is listed in the overview app, the package table and the branch table match `.github/packages.json`, and the *Which package do I need?* table routes to every package |
| `check-samples-md` | [`SAMPLES.md`](SAMPLES.md) still is what the generator would write — and every app that exists is in an entry |
| `check-keywords` | every app carries `@keywords` and `@summary`, and the overview's detail line still is the class's `@summary` |
| `check-page-titles` | every sample's main page title starts with `abap2UI5 - ` |
| `check-abapdoc` | every `"!` block documents the declaration below it, rather than attaching to nothing |
| `check-atc` | the extended-check (SLIN/ATC) findings a script can decide — a `SELECT` without `WHERE` that does not say so, `sy-subrc` after a dynamic `ASSIGN`, a text symbol passed as a `string` |
| `check-app-rules` | the shared abaplint rule block still matches its source in [abap2UI5](https://github.com/abap2UI5/abap2UI5) |
| `check-prose-names` | every class name written in prose exists — including the sibling repositories' |
| `check-framework-pin` | every abaplint config names the abap2UI5 branch it compiles against, and it is `main` (`702` for the 7.02 downport) — no stale feature branch, no duplicate `"branch"` key, no implicit default |
| `check-released-api` | every package whose *Runs on* says Cloud, linted at Cloud against the released objects — an API ABAP Cloud does not release is an error |
| `check-floor` | a package linted above the release its *Runs on* promises — `src/10`, for the sake of `src/10/02` — linted at that release without the part that needs the newer one |
| `check-catalogue` | [`catalogue.json`](catalogue.json) and `catalogue-derived.json` still are what the generators would write — the same catalogue as data, committed for tooling that fetches one file instead of scanning the tree — and with them every package has a README row that parses, every app sits in a package, and none is missing its `@summary` or `@keywords` |
| `create-package-branches` | rebuilds the fourteen per-package branches, each verified with abaplint at its own release before it is pushed |

`check-overview` exists because the overview app names its samples as strings and
resolves them at runtime — that is what lets it survive a package the system cannot
activate, and it is also what stops the compiler from noticing a renamed or a newly
added sample. The check notices instead, and it compares the *Runs on* column with
the releases [`.github/packages.json`](.github/packages.json) declares, which is
where the generated branches take theirs from. It runs `node
scripts/check-overview.mjs`, needs no dependencies, and skips the
full-tree comparisons on a generated branch. A `src/` that is neither the full
tree nor one of those branches fails.

This repository published its own searchable page until 2026-09-03 (`web/`,
`check-web`, `deploy-web`, `check-family-nav`). It does not any more: one
catalogue over all three sample repositories is published as
[samples-site](https://abap2ui5.github.io/samples-site/), and three pages that each had to explain that the other two existed were the reason for the
shared family-nav block and the check policing its three copies.

What is left is the data. [`catalogue.json`](catalogue.json) is what the tree
holds; [`catalogue-derived.json`](catalogue-derived.json) beside it is what the
linter knows — every control a sample builds, and the minimum UI5 release it
needs — so that a reader filtering all three corpora at once can ask "which
sample shows `sap.m.Table`" of this one too. Both are committed and gated by
`check-catalogue`; `check-web`'s two real assertions were never about the page
and were already in `generate-catalogue.mjs`, which is why removing it loses
nothing.

`create-package-branches` runs on pull requests too, everything except the push —
so a change that would break one of the branches fails while it can still be
fixed. The job that builds and verifies a branch has a read-only token; the
tree it verified goes as an artifact to `publish`, the one job that may push,
which runs no npm and never runs for a pull request. A new package is one entry
in `.github/packages.json`, a row in each of the three tables of this page and a
section in the overview app — `check-overview` names whatever is missing; neither
the workflow nor the checks have to be touched.

`check-702` downports a copy of the tree and lints it at v702, and `publish-702`
pushes the result to the branch `702` - without the packages that have no 7.02
form, which `.github/abaplint/abap_702.jsonc` names (RAP and EML, APC/AMC, the
ABAP Cloud and AI SDK transports of `src/10`). `check-rename` is the namespace
rename (`npm run rename`; `build-rename` pushes `rename_<name>` on request,
`build-namespace` keeps the branches `standard-#z2ui5#` and `702-#z2ui5#` in the
namespace `/Z2UI5/`) - without the packages that are not renamed (RAP, whose
tables are too long for a renamed name and keep their names, and APC/AMC, whose
handler's base class the lint dependency does not know, and MIME, whose objects
abaplint does not rename into a namespace), which `package.json`
`config.renameSkip` names. There is no `abap-cloud` counterpart to `abap-standard`
— several packages here are on-premise by design (`src/06` `ENQUEUE`, `src/07`
APC/AMC), so a cloud syntax check over the whole tree would report expected errors
rather than useful ones. The packages that do run on ABAP Cloud are checked for it
by `check-released-api` and `create-package-branches`.

Two things to know when you read the badges:

- abaplint parses EML and the behavior definitions (`.asbdef`), but it does not
  connect the two: of the names in an EML statement only the business object is
  looked up — a wrong alias, action or field name passes, and so does a wrong
  field name inside a behavior definition. Only an ABAP system finds those.
- The event handler of `src/05`, `Z2UI5_CL_SMPS_EVT_TCK`, is not checked by abaplint:
  `FOR EVENTS OF` and `FOR ENTITY EVENT` are newer than `v757`, the release the tree
  is linted at, so `abaplint.jsonc` leaves its two ABAP files out.

## Troubleshooting

### Pulling over an older checkout

The packages were renumbered once, so a system that pulled this repository before
that has objects sitting in packages the folders no longer point at. abapGit moves
most of them on the next pull, but a MIME object keeps the package it was created
in, and you get a warning naming the package it came from:

```
SMIM 027C66AAA6591EDFA9BB6B42F39E45DD exists but package $..._07_01 is missing
(might have been lost during an upgrade, SAP Note 2478895)
```

Both of them belong to `08` now, the two sounds `Z2UI5_CL_SMPS_APP_487` plays. The
quickest way out is to delete them and let abapGit put them back where the tree
says they go: SE80 → MIME Repository → `SAP/PUBLIC/BC/ABAP/mime_demo`, delete
`z2ui5_smp_error.mp3` and `z2ui5_smp_success.mp3`, then pull again. If the warning
names other objects too, pull the `DEVC` entries alone first — that recreates
every package of the current layout — and pull the rest afterwards.

### The lock and LLM tables were renamed (BREAKING, 2026-11-26)

`Z2UI5_T_SMPS_01` (the lock table of `src/06`) is now `Z2UI5_T_SLK`, and
`Z2UI5_T_SMPS_LLM` (the configuration of `src/10`) is now `Z2UI5_T_SAI` - at 15
and 16 characters they left no room for a namespace rename. The next pull
creates the new tables; abapGit does not delete the old ones, and their data is
not migrated:

- `Z2UI5_T_SMPS_01` is never filled - delete it (SE11 or ADT).
- `Z2UI5_T_SMPS_LLM` holds the configuration row of the settings sample
  `Z2UI5_CL_SMPS_APP_013`, API key included. Save it again in that sample, or
  copy it over once - the columns are the same - with a few lines in a report
  (SE38) or an ADT console class, then delete the old table:

  ```abap
  SELECT * FROM z2ui5_t_smps_llm INTO TABLE @DATA(rows).
  MODIFY z2ui5_t_sai FROM TABLE @rows.
  COMMIT WORK.
  ```

## Where to go from here

Take whichever package matches the technology you already run — an OData service,
a Gateway service, a RAP business object, an APC channel — and put an abap2UI5 app
in front of it. None of these packages is a prerequisite for using abap2UI5 at
all: they are options you can reach for when they help.

If you are not sure which package that is, start at
[Which package do I need?](#which-package-do-i-need) — or look through the
samples themselves at **<https://abap2ui5.github.io/samples-site/>**, one page per
sample with its source.

Something else you would like to see combined with abap2UI5? Open an issue or a
pull request — the collection grows with the scenarios people bring to it.
