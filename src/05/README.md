# 05 — Business Events

*[← all packages](https://github.com/abap2UI5/samples-stack/blob/main/README.md)*

A RAP business object announces what happened, and something else reacts to it.
Packages [`03`](https://github.com/abap2UI5/samples-stack/blob/main/src/03/README.md) and [`04`](https://github.com/abap2UI5/samples-stack/blob/main/src/04/README.md) end at the save — this
one starts there.

The interesting part for abap2UI5 is the decoupling. The app that creates a ticket
knows nothing about the handler. The handler knows nothing about the UI. Both are
plain ABAP, and both are on screen at the same time: one app triggers the events,
the second shows what arrived. RAP does the wiring in between.

## What you need

**Release:** Cloud + Standard ≥ 7.58 (2023) — the release that carries the local
event handler this package logs its events with.

**Branch:** [`05-business-events`](https://github.com/abap2UI5/samples-stack/tree/05-business-events)
— this package alone, without the other thirteen on your system.

ABAP Platform >= 2023 or a BTP ABAP Environment. EML is far older — but this
package needs a release that already carries **RAP business events** (`event` in
the behavior definition, from 7.57 on) and the class that consumes them locally
(`FOR EVENTS OF`, `cl_abap_behavior_event_handler`, from 7.58 on). They are
younger RAP features than EML itself: if `RAISE ENTITY EVENT` does not activate on
your system, this package is simply out of reach for now, and nothing else in this
repository is affected.

The overview app `z2ui5_cl_smps_app_000` lists these two samples like any others and
does not depend on them: it looks every sample up at runtime, so on a release
without business events the two rows are shown with their Open button disabled
instead of taking the overview down.

No service activation, no ICF node. Import, activate, start the app — the ticket
table fills itself as you create tickets.

## The two apps

| Sample | Role |
|---|---|
| [`011`](z2ui5_cl_smps_app_011.clas.abap) | create tickets through the BO — every create and update raises an event |
| [`012`](z2ui5_cl_smps_app_012.clas.abap) | the event log the handler writes, newest first |

Start them with `?app_start=z2ui5_cl_smps_app_011` and
`?app_start=z2ui5_cl_smps_app_012`, or from the overview app
`?app_start=z2ui5_cl_smps_app_000`, whose Open button puts each in its own tab. Open
both in two browser tabs, create a ticket in the first, press refresh in the
second — the log entry the handler wrote is there. Then change a ticket's status
in the first tab's table and press *Update Status*: that is an update, so the
data event `StatusChanged` arrives, with its payload in the log text.

Events are raised in the save sequence and consumed **afterwards**, so the log
entry appears once the transaction is through, not during the roundtrip that
created the ticket. That is what the refresh button is for.

## The two kinds of event

The behavior definition [`z2ui5_r_smps_tck.bdef.asbdef`](01/z2ui5_r_smps_tck.bdef.asbdef)
declares one of each — the distinction is the whole point of the sample:

```abap
" notification event: the key, nothing else
event TicketCreated;

" data event: an enriched payload, typed by an abstract entity
event StatusChanged parameter Z2UI5_R_SMPS_TCK_STAT;
```

A **notification** event says *something happened to this instance* and leaves it to
the consumer to read the current state. A **data** event carries the state along, so
the consumer needs no second read — at the price of shipping data that may already
be stale by the time it is handled. The payload type is an ordinary abstract entity,
[`Z2UI5_R_SMPS_TCK_STAT`](01/z2ui5_r_smps_tck_stat.ddls.asddls).

## Who raises them

The additional save of the behavior pool,
[`Z2UI5_CL_SMPS_BP_TCK`](01/z2ui5_cl_smps_bp_tck.clas.locals_imp.abap) —
`save_modified` sees what the transaction changed and raises accordingly:

```abap
" on create - key only
RAISE ENTITY EVENT z2ui5_r_smps_tck~TicketCreated
  FROM VALUE #( FOR c IN create-ticket ( %key = VALUE #( TicketUUID = c-TicketUUID ) ) ).

" on update - key plus payload in %param
RAISE ENTITY EVENT z2ui5_r_smps_tck~StatusChanged
  FROM VALUE #( FOR t IN lt_current (
                  %key   = VALUE #( TicketUUID = t-TicketUUID )
                  %param = VALUE #( Title = t-Title Status = t-Status … ) ) ).
```

## Who listens

A separate class, [`Z2UI5_CL_SMPS_EVT_TCK`](01/z2ui5_cl_smps_evt_tck.clas.abap),
declared `FOR EVENTS OF` the business object and otherwise empty. The work is in a
[local class](01/z2ui5_cl_smps_evt_tck.clas.locals_imp.abap) of it that inherits from
`CL_ABAP_BEHAVIOR_EVENT_HANDLER`: it subscribes per event, receives the instances as a
table, and writes them into the log:

```abap
" the global class
CLASS z2ui5_cl_smps_evt_tck DEFINITION
  PUBLIC
  FOR EVENTS OF z2ui5_r_smps_tck.
ENDCLASS.

" its local handler class
CLASS lhe_ticket DEFINITION INHERITING FROM cl_abap_behavior_event_handler.
  PRIVATE SECTION.
    METHODS on_ticket_created FOR ENTITY EVENT
      ticketcreated FOR ticket~TicketCreated.

    METHODS on_status_changed FOR ENTITY EVENT
      statuschanged FOR ticket~StatusChanged.
ENDCLASS.
```

`ticket` is the entity's alias from the behavior definition (`alias Ticket`) —
name the entity by it, not by `z2ui5_r_smps_tck`, or the extended check reports
that the alias should be used instead.

Nothing registers this class anywhere — the two declarations, `FOR EVENTS OF` on the
global class and `FOR ENTITY EVENT` on the method, *are* the subscription. Add a
second handler and it runs too; delete this one and the BO still works. That is the
property worth taking away: consumers come and go without the business object changing
a line.

## What is in the package

| Object | Role |
|---|---|
| `Z2UI5_T_SMPS_TCK`, `Z2UI5_D_SMPS_TCK` | the ticket table and its draft table |
| [`Z2UI5_R_SMPS_TCK`](01/z2ui5_r_smps_tck.ddls.asddls) + [`.bdef`](01/z2ui5_r_smps_tck.bdef.asbdef) | the root view entity and the behavior with the two events |
| [`Z2UI5_CL_SMPS_BP_TCK`](01/z2ui5_cl_smps_bp_tck.clas.locals_imp.abap) | behavior pool — determination and the additional save that raises |
| [`Z2UI5_R_SMPS_TCK_STAT`](01/z2ui5_r_smps_tck_stat.ddls.asddls) | the abstract entity typing the data event payload |
| [`Z2UI5_CL_SMPS_EVT_TCK`](01/z2ui5_cl_smps_evt_tck.clas.locals_imp.abap) | the event handler, writes the log |
| `Z2UI5_T_SMPS_LOG` + [`Z2UI5_R_SMPS_LOG`](01/z2ui5_r_smps_log.ddls.asddls) | the log table and its CDS view |
| [`Z2UI5_R_SMPS_TCK_C`](01/z2ui5_r_smps_tck_c.ddls.asddls), `Z2UI5_SD_SMPS_TCK`, `Z2UI5_SB_SMPS_TCK` | projection, service definition and an OData V4 binding |
| [`Z2UI5_CL_SMPS_APP_011`](z2ui5_cl_smps_app_011.clas.abap), [`Z2UI5_CL_SMPS_APP_012`](z2ui5_cl_smps_app_012.clas.abap) | the two abap2UI5 apps |

The projection, service definition and service binding are there on purpose: the
same business object can be published as an OData V4 service and consumed by a
Fiori Elements app, while the abap2UI5 apps sit next to it on the same BO. Use one,
use the other, use both — the business object does not care, and neither does
abap2UI5.

Publishing the binding in ADT regenerates its authorization default values (`SUSH`);
they are not part of the repository, so the first publish creates them fresh.
The sample checks no authorization of its own, neither in the behavior pool nor
with a DCL: whoever may call the service reads and changes every ticket.

## One note on the checks

`CLASS … FOR EVENTS OF` is 7.58 syntax, and abaplint runs below that release here
(7.57 on `main`), so it cannot parse the event handler class. `abaplint.jsonc` lists
the two source files of that class under `noIssues`: a green run says nothing about
them. Everything else in the package is linted.

**On ABAP Cloud, one open question.** The released-API check
(`npm run check:released-api`) reports the two data elements
`Z2UI5_E_SMPS_TCK_UUID` and `Z2UI5_E_SMPS_LOG_UUID`: they take the domain
`SYSUUID_X16`, and the released-object list of ABAP Cloud carries the data element
of that name, not the domain. Nobody has imported the package into a BTP ABAP
Environment yet to see whether that matters. If the two do not activate there,
that is the cause — and everything that types a key with them (both tables, the
CDS entities, the handler) fails after them. Recreate the two data elements in
your system with the predefined type `RAW` length 16, and the rest activates.

## Where to go next

- [`07` AMC/APC](https://github.com/abap2UI5/samples-stack/blob/main/src/07/README.md) — the other half of the story: pushing what
  happened into an open browser tab instead of waiting for a refresh.
