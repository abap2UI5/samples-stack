# 03 — RAP: consume a business object with EML

*[← all packages](https://github.com/abap2UI5/samples-stack/blob/main/README.md)*

RAP and abap2UI5 fit together naturally: the business object keeps the business
logic, abap2UI5 builds the UI on top of it — in plain ABAP, with no OData service
and no annotations in between. If you already have RAP BOs, you can put a screen in
front of them today. There is one runnable sample per EML statement, and the
business object to run them against ships with this package, so you can start right
away.

**Two ways in — pick yours:**

- **You know EML and want the snippet** → [Find the snippet](#find-the-snippet).
  Every class carries its statement in the comment at the very top, so you see it
  the moment you open the file.
- **RAP is new to you** → start with [The business object](#the-business-object).
  It is one page, and it makes every message the samples show readable.

The draft enabled half lives next door in [`04` RAP with Draft](https://github.com/abap2UI5/samples-stack/blob/main/src/04/README.md).

## What you need

**Release:** Cloud + Standard ≥ 7.57 (2022) — EML itself is older, but the
behavior definition of the business object is written in `strict ( 2 )`, and that
is what sets the floor.

**Branch:** [`03-rap`](https://github.com/abap2UI5/samples-stack/tree/03-rap)
— this package alone, without the other thirteen on your system.

ABAP Platform >= 2022 or a BTP ABAP Environment. The business object
`Z2UI5_R_SMPS_TRV` and its table come with this package ([`src/03/01`](01)), so
nothing else has to be installed.

## Start here

Run [`000 overview`](../z2ui5_cl_smps_app_000.clas.abap) —
`?app_start=z2ui5_cl_smps_app_000`. It lists every sample of this repository, the
RAP ones included, and opens each in a new browser tab, so the overview stays open
and several samples can run side by side. *Regenerate Demo Data* in its header
fills all three business objects that have demo data (`03`, `04`, `12`).

Fill the tables before the first run: execute `Z2UI5_CL_SMPS_DATA_TRV` (and
`Z2UI5_CL_SMPS_DATA_TRD` for the draft package) with F9 in ADT, or press
*Regenerate Demo Data* in the overview — *Reset Demo Data* in
`Z2UI5_CL_SMPS_APP_005` does the same for this business object alone. Every one
of them runs `data_reset( )`, which **deletes every travel first**, the ones you
created yourself included, so the demo travels come out as 1, 2, 3 again. If the
business object refuses a delete, it stops there and creates nothing — the message
says how many travels are left. Both classes also offer `data_generate( )` and
`data_delete( )` on their own.

Demo data is created through the business object, not with an `INSERT` — otherwise
the determinations would not run and the rows would be data the BO could never
produce.

## The business object

`Z2UI5_R_SMPS_TRV` manages a **travel**. It is an ordinary managed RAP BO — small on
purpose, but not so small that consuming it is uninteresting.

| Field | |
|---|---|
| `TravelId` | the readable key, 8 digits. **Assigned by the BO**, never by the caller |
| `AgencyId`, `CustomerId` | mandatory — a hint to a UI, not a check: `CustomerId` has a validation, `AgencyId` has none and is saved empty |
| `BeginDate`, `EndDate` | mandatory, and `EndDate` must not be before `BeginDate` |
| `BookingFee`, `CurrencyCode` | what the caller may write |
| `TotalPrice` | **readonly** — the BO derives it |
| `OverallStatus` | **readonly** — `O` open, `A` accepted, `X` rejected |
| `Description` | free text |
| `CreatedBy/At`, `LastChangedBy/At` | **readonly** — filled by the runtime |

What runs, and **when**, is the part worth knowing up front — once it clicks, the
rest of the samples read themselves:

- **Early numbering** hands out `TravelId` while the CREATE is still in the
  transactional buffer. That is why the new key comes back in `MAPPED` under the
  `%cid` you sent, and why you never pass a key on CREATE.
- A **determination** (`setInitialValues`) fills `OverallStatus`, `TotalPrice` and
  the currency right after a create. Those fields are readonly for you precisely
  because the BO owns them. A second one (`calculateTotalPrice`) runs whenever
  `BookingFee` changes, so the total follows a fee that is edited later.
- Two **validations** (`validateCustomer`, `validateDates`) run **on save**, not at
  the `MODIFY`. A `MODIFY` that answered with an empty `FAILED` can still be refused
  at the `COMMIT` — which is why the samples always evaluate both responses.
- Two **actions** (`acceptTravel`, `rejectTravel`) set `OverallStatus`. An action is
  called with `EXECUTE`.

## Find the snippet

Four single statements, then one complete app, then three everyday jobs. The
numbers are the reading order.

| You want to | Statement | Sample |
|---|---|---|
| read an instance | `READ ENTITIES` | [`001`](z2ui5_cl_smps_app_001.clas.abap) |
| create one | `MODIFY … CREATE` → `MAPPED` | [`002`](z2ui5_cl_smps_app_002.clas.abap) |
| change fields | `MODIFY … UPDATE FIELDS` | [`003`](z2ui5_cl_smps_app_003.clas.abap) |
| delete one | `MODIFY … DELETE FROM` | [`004`](z2ui5_cl_smps_app_004.clas.abap) |
| show BO messages in the UI | `message_box_display( )` | [`005`](z2ui5_cl_smps_app_005.clas.abap) |

**The complete app** shows the next step: everything the single statements teach,
now in one screen with popups, message handling and a refresh — roughly three times
the size, and close to what a real app looks like. Best read once the snippets have
made sense:

| | | |
|---|---|---|
| call a BO action, save and catch what failed | `MODIFY … EXECUTE`, `COMMIT ENTITIES RESPONSE OF` | [`005` manage travels](z2ui5_cl_smps_app_005.clas.abap) |

**Everyday jobs** — three apps that each do one thing a real project needs, on the
same business object. Each one is the worked example of a guide in the
[documentation](https://abap2ui5.github.io/docs/everyday/):

| | | |
|---|---|---|
| change many travels at once, preview first, every refusal on its row | `MODIFY … UPDATE` for all rows, answers by key | [`029` mass change](z2ui5_cl_smps_app_029.clas.abap) |
| a worklist of open travels, accept or reject several at once | `MODIFY … EXECUTE … RESULT` | [`030` approval worklist](z2ui5_cl_smps_app_030.clas.abap) |
| edit without a lock while typing, refuse a save over someone else's | `LastChangedAt` checked after the `UPDATE` took the lock | [`032` edit with conflict check](z2ui5_cl_smps_app_032.clas.abap) |

## The snippets

**Read** — no SELECT, no OData.

```abap
READ ENTITIES OF z2ui5_r_smps_trv
  ENTITY travel
    ALL FIELDS WITH VALUE #( ( travelid = travel_id ) )
  RESULT DATA(t_result)
  FAILED DATA(s_failed).
```

A key that does not exist is not an exception — it lands in `FAILED`, and `RESULT`
simply has one row less. The response is what you check, never `sy-subrc`.

**Create** — the `%cid` is yours; the key the BO assigns comes back under it.

```abap
MODIFY ENTITIES OF z2ui5_r_smps_trv
  ENTITY travel
    CREATE FIELDS ( agencyid customerid begindate enddate )
    WITH VALUE #( ( %cid = `CREATE_1` agencyid = '070001' customerid = '000001'
                    begindate = today enddate = today + 14 ) )
  MAPPED DATA(s_mapped)
  FAILED DATA(s_failed)
  REPORTED DATA(s_reported).

DATA(new_id) = s_mapped-travel[ %cid = `CREATE_1` ]-travelid.
```

`MAPPED` has the row only when `FAILED` is empty — check that first, or the last
line dumps. Without the two dates the `CREATE` is fine and the `COMMIT` is refused.

**Update / delete / action** — same shape, only the operation differs.

```abap
UPDATE FIELDS ( description )
  WITH VALUE #( ( travelid = travel_id description = `...` ) )

DELETE FROM VALUE #( ( travelid = travel_id ) )

EXECUTE acceptTravel FROM VALUE #( ( travelid = travel_id ) )
```

**Save** — validations run here, not at the `MODIFY`.

```abap
COMMIT ENTITIES RESPONSE OF z2ui5_r_smps_trv
  FAILED DATA(s_failed)
  REPORTED DATA(s_reported).

IF s_failed IS NOT INITIAL.
  ROLLBACK ENTITIES.
ENDIF.
```

A refused save keeps the changes in the transactional buffer, and so does a `MODIFY`
of several instances that failed for one of them: `ROLLBACK ENTITIES` discards them.

**Messages** — don't loop over `%msg` yourself. Hand the response to the
framework's message box: it recognises a RAP structure by `%MSG`/`%FAIL`, takes a
whole `REPORTED` or `FAILED` response or a single entity table, turns a failure
cause into a text, and types the box by the most severe message. With
`type = 'error'` an error that came back without any text still opens a box, with
a standard text, instead of none.

```abap
client->message_box_display( text = s_reported-travel
                             type = `error` ).
```

An instance that does not exist any more is the case to know: it has no message, so
`REPORTED` is empty and the cause is in `FAILED` alone. Hand over `s_failed-travel`
then, and the box says *Entity not found* instead of the standard text.

Every sample in this package that changes data calls it, and only `029` reads `%msg`
itself, because it puts each text on the row it is about. (`001` only reads: a key
that does not exist lands in `FAILED`, which carries no message, so it says so in a
message box of its own.)

## Where to go next

- [`04` RAP with Draft](https://github.com/abap2UI5/samples-stack/blob/main/src/04/README.md) — the same BO, draft enabled.
- [`05` Business Events](https://github.com/abap2UI5/samples-stack/blob/main/src/05/README.md) — what happens *after* the save.
