# Hunar: Software Requirements Specification (SRS)

**Version 2.0 (draft). DRAFT: not approved. Awaiting owner review.**

## Contents

1. [Document control and revision history](#1-document-control-and-revision-history)
2. [Introduction](#2-introduction)
3. [Purpose and scope](#3-purpose-and-scope)
4. [Product vision](#4-product-vision)
5. [Definitions](#5-definitions)
6. [Stakeholders and user classes](#6-stakeholders-and-user-classes)
7. [Overall product description](#7-overall-product-description)
8. [System context](#8-system-context)
9. [Functional requirements](#9-functional-requirements)
10. [Use cases and actors](#10-use-cases-and-actors)
11. [User workflows](#11-user-workflows)
12. [Business rules](#12-business-rules)
13. [Data requirements and conceptual entities](#13-data-requirements-and-conceptual-entities)
14. [External interfaces](#14-external-interfaces)
15. [Security and privacy requirements](#15-security-and-privacy-requirements)
16. [Non-functional requirements](#16-non-functional-requirements)
17. [Constraints and assumptions](#17-constraints-and-assumptions)
18. [Dependencies](#18-dependencies)
19. [Acceptance criteria](#19-acceptance-criteria)
20. [Requirement traceability matrix](#20-requirement-traceability-matrix)
21. [Release priorities and roadmap](#21-release-priorities-and-roadmap)
22. [Open decisions](#22-open-decisions)

---

## 1. Document control and revision history

| Item | Detail |
|---|---|
| Product | Hunar local services marketplace (Flutter application with Firebase) |
| Version | 2.0-draft |
| Date | 25 December 2026 |
| Status | **Draft for owner review. Version 1.1 remains the approved baseline until the owner approves this document.** |
| Baseline | `docs/SRS_HUNAR_CURRENT.md`, version 1.1, approved 14 December 2026 |
| Code reviewed | `main` at commit `bdec5e7` (17 December 2026) |
| Related documents | `docs/SRS_CHANGELOG.md`, `docs/SRS_GAP_ANALYSIS.md` |

### Revision history

| Version | Date | Description | Approval |
|---|---|---|---|
| 1.0 | 14 Dec 2026 | First complete SRS | Superseded |
| 1.1 | 14 Dec 2026 | Condensed version; pilot dispositions added in `HUNAR_SPARK_PILOT_SCOPE.md` | Approved by owner |
| 2.0-draft | 25 Dec 2026 | Guided requests, job record, trade verification, configurable fee, dispute outcomes, location privacy, accurate booking states | **Pending** |

### Approval

| Role | Name | Decision | Date |
|---|---|---|---|
| Project owner | | Pending | |
| Technical lead | | Pending | |
| Quality assurance lead | | Pending | |

## 2. Introduction

This document states what the next version of Hunar must do. It is written for developers, testers, supervisors and stakeholders. It does not prescribe architecture; `docs/SDA_HUNAR.md` remains the design document and will need its own update once this SRS is approved.

### 2.1 How to read a requirement

"Shall" marks a mandatory requirement and "may" an optional one. Each functional requirement has these attributes:

| Attribute | Values |
|---|---|
| **Priority** | **P0**: needed for a safe, usable pilot. **P1**: important improvement soon after. **P2**: future enhancement. **P3**: long-term. |
| **Type** | **Existing**: already in the code; keep it working. **Fix**: present but incomplete or defective. **New**: new for the pilot or shortly after. **Future**: not for the first release. |
| **Status** | **Implemented**, **Partial**, **Defect**, **Not implemented**, or **Needs verification**. |
| **Basis** (Section 20) | **v1.1**: carried from the approved SRS. **Confirmed decision**: stated by the owner for this version. **Proposed**: added by the author to complete a workflow; needs specific approval. |

**Status is based on reading the code, not on running the app.** "Implemented" means the behaviour is present in the code reviewed. It does not mean tested, deployed or proven on a device. Evidence is in `SRS_GAP_ANALYSIS.md`.

### 2.2 Identifiers

`FR-CUS` customer, `FR-PRO` professional, `FR-ADM` administrator, `FR-SYS` system and shared, `NFR` quality, `BR` business rule, `UC` use case, `WF` workflow, `AT` acceptance test, `OD` open decision. Version 1.1 identifiers for BR, NFR, UC and OD keep their numbers. Version 1.1 functional requirements are mapped in Section 20.2.

## 3. Purpose and scope

### 3.1 Purpose

To define a pilot-ready marketplace in which customers in Islamabad and Rawalpindi can obtain a local service from a suitable, verified professional, with a clear price and a record of the work.

### 3.2 In scope

- Customer, professional and administrator functions in Section 9.
- Physical local services: plumbing and leaks, electrical, air conditioning, geysers and appliances, carpentry and furniture, painting and renovation, cleaning, gardening, general home maintenance, and other lawful local services activated by an administrator. The launch selection is an open decision (OD-24).
- Direct payment from customer to professional by cash or Raast during the pilot.
- Commission and, if enabled, a registration fee paid by professionals.

### 3.3 Out of scope for the first release

Digital or remote services; holding, escrowing or refunding customer payments; withdrawals or payouts (OD-01); phone or SMS verification; in-app voice or video calls (OD-20); live location tracking; automated diagnosis; subscriptions, landlord accounts and maintenance plans. Items planned for later are listed in Section 21.

## 4. Product vision

Hunar is a marketplace for getting local work done, not a directory of phone numbers.

> **Every job on Hunar should have transparency, accountability and a record of the work performed.**

| Differentiator | What the customer receives | Requirements |
|---|---|---|
| **Proof for every job** | Itemised quotation, approval of every extra charge, start confirmation, parts and completion photos, final invoice, work history | FR-PRO-015, 023 to 026; FR-CUS-027 to 031, 040; FR-SYS-025, 026 |
| **Verification by trade** | Approval for painting never implies approval for electrical work | FR-PRO-004, 008, 010; FR-ADM-005 to 009; BR-030 |
| **Rule-based matching** | Suitable professionals first, using clear rules and no machine learning | FR-SYS-007, 008, 041; BR-042 |
| **Home maintenance history** | A lasting record per home and appliance (future phase) | FR-CUS-042, 043 |

## 5. Definitions

| Term | Meaning |
|---|---|
| Request | A customer's description of work needed |
| Guided request | A request that starts from a free-text or voice description rather than a chosen category |
| Triage | Staff review of a request whose category the customer could not identify |
| Quotation | A professional's itemised offer (called "bid" or "offer" in version 1.1 and the code) |
| Standby quotation | A valid quotation held while the selected professional decides |
| Booking | The agreement created when a customer selects a quotation; confirmed only when the professional accepts |
| Start code | A 4-digit code shown to the customer and entered by the professional on arrival |
| Additional charge | A cost proposed after booking, valid only if the customer approves it |
| Job record | The combined request, quotation, approvals, evidence, invoice and outcome of one booking |
| Commissionable amount | The part of the final invoice on which commission is calculated (BR-015, OD-05) |
| Wallet | A professional's prepaid balance for Hunar commission and fees. It is not earnings and holds no customer money |
| Trade approval | Permission to work in one category |
| Matched professional | A professional who meets all conditions in BR-005 for a given request |
| Approximate location | Area name and rounded position, never the house, street number or exact pin |
| Payment declaration | A user's statement that direct payment was made; not proof of payment |
| Raast | Pakistan's instant bank transfer system |
| CNIC | Pakistan's national identity card |
| Roman Urdu | Urdu written in Latin letters |

## 6. Stakeholders and user classes

| Stakeholder or user | Interest and characteristics |
|---|---|
| Customer | Needs a trustworthy professional quickly. May not know the trade needed, may prefer Urdu, Roman Urdu or voice, and may use a low-cost Android phone |
| Professional | Needs relevant paid work with little wasted travel. Often on mobile data, with limited time to type |
| Verification officer | Checks identity and trade competence; handles sensitive documents |
| Operations and support staff | Triage requests, follow up stalled jobs, answer tickets |
| Dispute officer | Reviews evidence and records decisions |
| Finance administrator | Verifies top-ups and reviews commission and fees |
| Super administrator | Manages staff, roles and business configuration |
| Project owner | Approves business rules, rates, policies and releases |
| Developers and testers | Build and verify against this document |
| Regulators and law enforcement | Lawful requests for data, handled under a policy still to be approved (OD-09) |

One person may hold several administrator roles in the pilot. Nobody may decide a case in which they are a party.

## 7. Overall product description

### 7.1 Current product

The existing Flutter application contains customer, professional and administrator areas backed by Firebase Authentication and Cloud Firestore. It already supports email accounts, categories, requests, competing quotations with counteroffers, booking progress, chat, a commission wallet, reviews, disputes and administrator queues. It also has defects that make it unsuitable for a public pilot as it stands, notably early release of the exact address, one approval covering all trades, requests that stay "booked" for ever, and no recovery after a decline.

### 7.2 Summary of this version

| Priority | Requirements | Of which existing | Fix | New | Future |
|---|---:|---:|---:|---:|---:|
| P0 | 119 | 32 | 48 | 39 | 0 |
| P1 | 36 | 10 | 10 | 16 | 0 |
| P2 | 7 | 0 | 0 | 0 | 7 |
| P3 | 5 | 0 | 0 | 0 | 5 |
| **Total** | **167** | 42 | 58 | 55 | 12 |

P0 contains 87 items that need work. That is a substantial release, so Section 21.2 divides it into four increments that can be built and tested separately.

### 7.3 Operating environment

Android is the first pilot platform. iOS remains a supported target but shall not be offered to users until it has been configured, signed and tested. The administrator functions run in the same application with restricted access.

## 8. System context

```mermaid
flowchart LR
    C[Customer] --> H((Hunar))
    P[Professional] --> H
    A[Administrators] --> H
    H --> AU[Firebase Authentication]
    H --> DB[Cloud Firestore]
    H --> FS[Private file storage<br/>production]
    H --> N[Push notification service]
    H --> M[Map and address provider]
    H --> E[Account email provider]
    A --> BK[Bank account records]
    C -. pays directly: cash or Raast .-> P
    P -. tops up commission balance .-> BK
```

The dotted lines are money movements outside Hunar. Hunar records a declaration of the customer's payment but never receives it. File storage for production and push sending do not exist today.

## 9. Functional requirements

Column meanings are in Section 2.1. Source, workflow, rules and tests for each requirement are in Section 20.1.

### 9.1 Customer requirements

| ID | Requirement | Acceptance criteria | Priority | Type | Status |
|---|---|---|---|---|---|
| FR-CUS-001 | **Register customer account.** A guest shall create a customer account with name, unique email and a password meeting policy. A mobile number may be collected as contact data and shall not be a verification method. | A new email creates exactly one unverified account; a duplicate email creates none; protected actions are refused until the email is verified. | P0 | Existing | Implemented |
| FR-CUS-002 | **Manage profile.** The customer shall view and edit display name, photo and contact number. | Changes persist after sign-out and sign-in; editing another user's profile is refused. | P1 | Existing | Implemented |
| FR-CUS-003 | **Manage saved addresses.** The customer shall add, view, edit, delete and reuse service addresses, which remain private to the customer until FR-SYS-010 applies. | A saved address can be selected in a request; no other user can read it. | P1 | Existing | Implemented |
| FR-CUS-004 | **Manage favourite professionals.** The customer shall add, view and remove favourite professionals. Suspended or unapproved favourites shall show as unavailable. | A suspended favourite cannot be sent a request or booked. | P1 | Existing | Implemented |
| FR-CUS-005 | **Browse categories and services.** The customer shall browse active categories in administrator order and the services or common problems within each. | A newly activated category appears, and a deactivated one disappears, without an app update. | P0 | Existing | Implemented |
| FR-CUS-006 | **Find professionals.** The customer shall search and filter approved professionals by trade, area, availability and rating, in list and map views that show approximate locations only. | Only professionals approved for the chosen trade appear. An approved, available professional whose service area covers the location is never omitted. | P1 | Fix | Defect |
| FR-CUS-007 | **View professional profile.** The customer shall view experience, services, ratings, completed-job count, service area and, for each approved trade, which checks were completed and when. Identity documents, exact base location and private contact details shall never be shown. | For a professional approved in one trade, only that trade shows as verified, with check type and date. | P0 | Fix | Partial |
| FR-CUS-008 | **Choose request method.** The customer shall be offered two entry points: select a service, or describe a problem. Both shall create the same request record and follow the same later workflow. | Requests created by each method have identical required fields, statuses and quotation behaviour. | P0 | New | Partial |
| FR-CUS-009 | **Manual service request.** The customer shall select a category and a service or problem, and describe the issue in 5 to 3,000 characters. | Submission without a category or description is blocked with a field-level message and creates no record. | P0 | Fix | Defect |
| FR-CUS-010 | **Guided problem description.** The customer shall describe the problem in free text in English, Urdu script or Roman Urdu without first choosing a category. | Text in each of the three forms is stored and displayed unchanged, including right-to-left Urdu. | P0 | New | Not implemented |
| FR-CUS-011 | **Suggested category with confirmation.** The system shall suggest up to three categories for a guided description using administrator-managed keywords. The customer shall confirm, correct or choose "Not sure" before submission. | No guided request is published without a customer-confirmed category or a "Not sure" choice. No external AI service is needed. | P0 | New | Not implemented |
| FR-CUS-012 | **"Not sure" requests.** A customer who cannot identify the trade shall be able to submit the request for administrator triage. After an administrator proposes a category, the customer shall confirm it before professionals are matched. | A "Not sure" request reaches no professional until a category is confirmed; the customer sees its triage status. | P0 | New | Not implemented |
| FR-CUS-013 | **Location and schedule.** The customer shall set the service location by map pin, search, current location or saved address, and choose "as soon as possible" or a future date and time window. Manual selection shall work when location permission is denied. | A request without a location, or with a past time, is blocked. Denied permission still allows a manual pin. | P0 | Existing | Implemented |
| FR-CUS-014 | **Request photos.** The customer shall attach, preview and remove up to 5 photos per request. | Matched professionals can view the photos; other users are refused. A failed upload is shown as failed and can be retried. | P0 | New | Not implemented |
| FR-CUS-015 | **Voice note on a request.** The customer shall attach one voice note of up to 60 seconds as supporting media. | A matched professional can play the note; it is subject to the same access rules as photos. | P1 | New | Not implemented |
| FR-CUS-016 | **Speech-to-text assistance.** The system may convert Urdu or English speech to text for the customer to review and edit before submission. | Converted text is never submitted without customer confirmation; the original note stays available. | P2 | Future | Not implemented |
| FR-CUS-017 | **Optional budget and price guidance.** The customer may state a budget or leave it blank. Administrator-configured guidance for the service shall be shown as indicative; if none is configured, none shall be shown. | A request can be published without a price. Guidance shown equals the configured value for that service. | P0 | Fix | Defect |
| FR-CUS-018 | **Review and publish.** Before publishing, the customer shall review the request and be told that matched professionals will see only an approximate area. | Publishing records server time and the closing time. Failure shows an error, keeps the input and exposes nothing. | P0 | Fix | Partial |
| FR-CUS-019 | **Edit, withdraw or extend a request.** Before selecting a professional, the customer shall be able to edit the description, schedule and budget, withdraw the request, and extend the quotation period once by 24 hours. | Quoting professionals are told of a material edit or withdrawal. A second extension is refused. | P0 | Existing | Implemented |
| FR-CUS-020 | **View requests with accurate status.** The customer shall see each own request once under its true state: needs review, open, awaiting professional, action needed, booked, completed, cancelled, expired or disputed. | After completion, cancellation, decline or dispute, list status, detail status and stored status agree. | P0 | Fix | Defect |
| FR-CUS-021 | **Compare quotations.** The customer shall compare quotations by itemised cost, inclusions, exclusions, arrival time, verified trade, rating, completed jobs, reliability indicator and approximate distance. Price shall not be the only or default emphasis. | Each valid quotation appears once with all listed attributes; the customer can sort by total cost, rating or arrival time. | P0 | Fix | Partial |
| FR-CUS-022 | **Counteroffer or reject a quotation.** The customer shall be able to counter a quotation with a different amount and message, or reject it. | A counteroffer has no effect until the professional accepts it. A rejected quotation cannot be selected. | P1 | Existing | Implemented |
| FR-CUS-023 | **Select a professional.** The customer shall select one valid quotation, creating a booking that awaits the professional's acceptance. | Two simultaneous selections produce one booking. Selection works with 1, 5 and 20 competing quotations. | P0 | Existing | Needs verification |
| FR-CUS-024 | **Withdraw a selection.** Until the professional accepts, the customer shall be able to withdraw the selection and return to the remaining quotations. | No commission is reserved, and standby quotations become selectable again. | P0 | New | Partial |
| FR-CUS-025 | **Recover after a decline.** When the selected professional declines, the customer shall be able to choose another standby quotation, reopen the request for new quotations, or cancel it, without re-entering details. | All three options appear with the decline notice. Reopening keeps the description, photos, location and schedule. | P0 | Fix | Defect |
| FR-CUS-026 | **Track the booking.** The customer shall see current status, time of each change, next step, the professional's name, photo and contact option, agreed price and schedule. | Displayed status equals stored status. Unauthorised booking identifiers reveal nothing. | P0 | Fix | Partial |
| FR-CUS-027 | **Confirm job start.** The customer shall confirm that the professional has arrived and work may start by giving a 4-digit start code shown in the customer's app. | The job cannot enter "In progress" without the correct code or a logged administrator override. | P0 | New | Not implemented |
| FR-CUS-028 | **Approve or reject additional charges.** The customer shall approve or reject each proposed additional charge after seeing item, reason, amount and new total. | Only approved charges enter the invoice. A rejected charge leaves the total unchanged. | P0 | New | Not implemented |
| FR-CUS-029 | **Confirm completion.** After the professional submits completion, the customer shall review photos and the final invoice, then confirm completion or report a problem. | Confirmation sets the booking to Completed. Reporting a problem opens a complaint and prevents completion. | P0 | New | Not implemented |
| FR-CUS-030 | **Report work finished.** If the professional has not submitted completion, the customer shall be able to report that the work is finished. The professional is asked to submit, and an administrator can resolve the case. | A job left "In progress" can always be closed without the professional's co-operation. | P1 | New | Not implemented |
| FR-CUS-031 | **View the final invoice.** The customer shall view and share an invoice listing labour, materials, visit charge, approved additions, discounts and total. | The total equals the approved quotation plus approved additions, less discounts, to the rupee. | P0 | New | Not implemented |
| FR-CUS-032 | **Record direct payment.** The customer shall record that the professional was paid directly, by cash or Raast, and the amount. The record shall be labelled as a declaration, not a Hunar receipt. | The declaration changes no wallet balance. A mismatch with the invoice is flagged to administrators. | P0 | New | Not implemented |
| FR-CUS-033 | **Reschedule.** The customer shall be able to propose a new future time before work starts; it takes effect only if the professional accepts. | The original time stays valid until acceptance. Both parties see the outcome. | P1 | Existing | Implemented |
| FR-CUS-034 | **Cancel a booking.** The customer shall be able to cancel before work starts by choosing a reason. After work starts, the complaint process applies. | Actor, time, previous status and reason are stored. No fee is charged under the current policy. | P0 | Fix | Partial |
| FR-CUS-035 | **Report a no-show.** The customer shall be able to report that the professional did not arrive, once the configured grace period after the agreed time has passed. | A confirmed no-show incurs no commission and offers reassignment or rebooking. | P0 | New | Not implemented |
| FR-CUS-036 | **Submit a complaint or dispute.** The customer shall submit a dispute with type, description and up to 5 photos, either during an active job or within the dispute window after completion. | A dispute inside the window is accepted with evidence. After the window, no case is created and the customer is directed to support. | P0 | Fix | Partial |
| FR-CUS-037 | **Track a dispute.** The customer shall see dispute status, information requests, decision, reason, agreed remedy and remedy progress, and shall be able to add information or withdraw the case. | Every status change is visible with its time. Internal administrator notes are never visible. | P0 | New | Partial |
| FR-CUS-038 | **Submit a review.** The customer shall submit one 1 to 5 star rating with optional text for each eligible booking. No rating shall be preselected. | A second review is refused. A booking completed after a resolved dispute can be reviewed. | P0 | Fix | Defect |
| FR-CUS-039 | **Book again.** From a completed job, the customer shall be able to send a new request to the same professional with service and address prefilled. | The professional receives it only if still approved for that trade and available; otherwise the customer is offered open matching. | P1 | New | Not implemented |
| FR-CUS-040 | **View service history.** The customer shall view past bookings with professional, date, service, invoice, job photos and dispute outcome. | Each completed job opens its full job record (FR-SYS-026). | P0 | Fix | Partial |
| FR-CUS-041 | **Manage notification preferences.** The customer shall control optional notification types. Booking, safety and dispute notices shall remain mandatory. | A disabled optional type is not sent; mandatory types are always sent. | P1 | New | Not implemented |
| FR-CUS-042 | **Home maintenance record.** The customer may keep a record per home and appliance, filled from completed jobs, with service dates, invoices and warranties. | Completed jobs appear against the chosen home or appliance without re-entry. | P2 | Future | Not implemented |
| FR-CUS-043 | **Maintenance reminders.** The customer may set reminders for recurring service. | A reminder is delivered on the due date and opens a prefilled request. | P2 | Future | Not implemented |
| FR-CUS-044 | **Property and landlord accounts.** A landlord or manager may manage several properties, occupants and invoices in one account. | To be defined before scheduling. | P3 | Future | Not implemented |

### 9.2 Professional requirements

| ID | Requirement | Acceptance criteria | Priority | Type | Status |
|---|---|---|---|---|---|
| FR-PRO-001 | **Register professional account.** A guest shall create a professional account with name, unique email and password. The account shall not be discoverable or able to quote before approval. | A new professional appears in no search and is refused when attempting to quote. | P0 | Existing | Implemented |
| FR-PRO-002 | **Create profile.** The professional shall save a draft profile with name, photo, experience and biography across several sessions. | Draft data persists; missing items are listed before submission. | P0 | Existing | Implemented |
| FR-PRO-003 | **Set base location and service area.** The professional shall set a private base point and a service radius or list of areas. Both are required before submission. | Submission without a base point is blocked. Other users see only an approximate area. | P0 | Fix | Defect |
| FR-PRO-004 | **Select trades.** The professional shall select one or more trades from active administrator categories. Each selection creates a separate trade application. | Selecting two trades creates two applications with independent status. | P0 | Fix | Partial |
| FR-PRO-005 | **Define services and indicative charges.** For each trade, the professional shall list services offered and an optional indicative visit charge. | Later changes do not alter submitted quotations or bookings. | P1 | Fix | Partial |
| FR-PRO-006 | **Upload portfolio.** The professional shall upload up to 10 captioned work photos, visible after approval. | A valid photo can be added and deleted; unsupported or oversized files are refused with a clear message. | P1 | New | Not implemented |
| FR-PRO-007 | **Submit identity evidence.** The professional shall provide CNIC evidence through private storage or, in the pilot, for in-person inspection by an administrator who records the result. | No CNIC image is held in a location readable by other users. Approval is blocked until an identity result is recorded. | P0 | New | Not implemented |
| FR-PRO-008 | **Submit trade evidence.** For each trade, the professional shall provide the evidence set for its risk level, such as references, certificate or assessment. | Missing evidence is listed per trade, and that trade cannot be approved without it or a logged exception. | P0 | New | Not implemented |
| FR-PRO-009 | **Submit for review and track status.** The professional shall submit a complete application and see the status of identity and of each trade, with reasons for any rejection, and shall be able to correct and resubmit. | An incomplete application is blocked with a list of missing items. A resubmission keeps earlier decisions in its history. | P0 | Fix | Partial |
| FR-PRO-010 | **Apply for an additional trade.** An approved professional shall apply for a further trade without affecting existing approvals. | Until approved, the new trade gives no visibility, matching or right to quote. | P0 | Fix | Defect |
| FR-PRO-011 | **Set availability.** The professional shall switch availability on or off. When off, no new requests are received and existing bookings are unaffected. | An unavailable professional receives no new request; bookings remain active. | P0 | Existing | Implemented |
| FR-PRO-012 | **Set working hours.** The professional shall set working days and hours, used in matching. | A request scheduled outside the hours is not matched unless the professional accepts out-of-hours work. | P1 | New | Not implemented |
| FR-PRO-013 | **Receive relevant requests.** The professional shall see open requests matching an approved trade, service area and availability, with category, description, media, approximate area, schedule, time left and number of quotations. | A request never appears to a professional who is not approved for its trade. The exact address is absent from the data received. | P0 | Fix | Defect |
| FR-PRO-014 | **Dismiss a request.** The professional shall be able to dismiss a request without penalty, so that it no longer appears. | Dismissal is not counted as a cancellation or decline. | P1 | Existing | Implemented |
| FR-PRO-015 | **Submit an itemised quotation.** The professional shall submit one active quotation per request with labour, estimated materials, visit charge, other charges, inclusions, exclusions, arrival time and any workmanship warranty offered. | The total equals the sum of items. Labour is always stated separately. A second active quotation is refused. | P0 | Fix | Partial |
| FR-PRO-016 | **Quote for inspection first.** Where the fault needs diagnosis, the professional shall be able to quote a visit charge only, followed by a full quotation after inspection. | Repair work cannot start until the customer approves the later quotation. If it is refused, only the visit charge is due. | P0 | New | Not implemented |
| FR-PRO-017 | **Edit or withdraw a quotation.** Before selection, the professional shall be able to edit or withdraw a quotation. | The customer sees the edited values. A withdrawn quotation cannot be selected. | P0 | Existing | Implemented |
| FR-PRO-018 | **Respond to a counteroffer.** The professional shall accept, reject or answer a counteroffer with a revised quotation. | Acceptance sets the agreed amount; rejection leaves the original quotation selectable. | P1 | Existing | Implemented |
| FR-PRO-019 | **Accept a booking.** The selected professional shall accept the booking after seeing the expected commission. Acceptance reserves commission and confirms the booking in one operation. | Success changes both booking and wallet; failure changes neither. A shortfall shows the exact amount and how to top up. | P0 | Existing | Implemented |
| FR-PRO-020 | **Decline a booking.** The selected professional shall be able to decline before acceptance by choosing a reason. | The booking becomes Declined, no commission is reserved, and the customer receives the recovery options at once. | P0 | Fix | Partial |
| FR-PRO-021 | **View exact address and directions.** After the booking is confirmed, the selected professional shall see the exact address, landmark and pin and shall be able to open them in an external map application. | Before confirmation the data is refused by the database, not merely hidden on screen. | P0 | Fix | Partial |
| FR-PRO-022 | **Update progress.** The assigned professional shall move the booking from Confirmed to On the way. | Only the assigned professional can do so; each change is time-stamped and notified. | P0 | Existing | Implemented |
| FR-PRO-023 | **Start the job.** On arrival, the professional shall enter the customer's start code and, where the category requires it, add at least one before-work photo. | A wrong code is refused; after 5 wrong attempts, entry is locked until an administrator or the customer resets it. | P0 | New | Not implemented |
| FR-PRO-024 | **Propose additional charges.** During the job, the professional shall propose additional labour or materials with item, amount, reason and optional photo. | The proposal does not change the total until the customer approves it. | P0 | New | Not implemented |
| FR-PRO-025 | **Record parts and materials.** For each part charged, the professional shall record name, quantity, cost and a photo of the part or receipt, and state whether the old part was returned to the customer or taken away with consent. | A material line above the configured threshold cannot be submitted without a photo. | P0 | New | Not implemented |
| FR-PRO-026 | **Submit completion.** The professional shall submit completion with at least one completion photo, a short work summary and the final invoice. | Submission sets "Completion submitted" and notifies the customer. It does not itself deduct commission. | P0 | Fix | Partial |
| FR-PRO-027 | **Reschedule or cancel.** The professional shall be able to propose a new time, or cancel before work starts with a reason. | A cancellation releases commission, offers the customer recovery options and counts in reliability. | P0 | Fix | Partial |
| FR-PRO-028 | **Respond to a dispute.** The professional shall be notified of a dispute and shall submit a response with evidence within the configured response period. | The response is visible to the administrator and customer. Lack of response does not block a decision. | P0 | New | Not implemented |
| FR-PRO-029 | **View earnings.** The professional shall view completed jobs, invoice totals, commission and net earnings by period. | Totals equal the underlying completed jobs. A loading failure is never shown as zero. | P0 | Fix | Partial |
| FR-PRO-030 | **View wallet and ledger.** The professional shall view available and reserved commission balances and every ledger entry. The wallet shall be described as prepaid commission, not earnings. | Balances reconcile to the ledger; no other professional's wallet can be read. | P0 | Existing | Implemented |
| FR-PRO-031 | **Top up by bank transfer.** The professional shall submit amount, transfer reference, sender name and optional proof for administrator verification. | A valid submission is pending and changes no balance; a duplicate reference is refused. | P0 | Existing | Implemented |
| FR-PRO-032 | **View and pay the registration fee.** The professional shall see whether a fee applies, its amount, whether it is mandatory, any waiver, and payment status and receipt. | The amount shown equals the terms recorded for that professional (FR-SYS-028). A waived professional is never asked to pay. | P0 | New | Partial |
| FR-PRO-033 | **View ratings and feedback.** The professional shall view reviews, average rating and reliability measures with their definitions. | Displayed values equal the public profile. | P1 | Fix | Partial |
| FR-PRO-034 | **Respond to a review.** The professional may post one public response per review. | One response only; it never alters the rating. | P2 | Future | Not implemented |
| FR-PRO-035 | **View job and customer history.** The professional shall view past jobs grouped by outcome, with the job record. Customer contact details and exact address shall not remain accessible after the retention period. | Completed, cancelled, declined and disputed jobs are correctly grouped. | P1 | Fix | Partial |
| FR-PRO-036 | **Professional dashboard.** The professional shall see verification status, availability, new requests, active jobs, balance and unread items on one screen. | Every count equals the corresponding list. | P0 | Existing | Implemented |
| FR-PRO-037 | **Business tools.** The professional may use premium tools such as customer notes and growth analytics. | To be defined before scheduling; core features shall not be moved behind a charge. | P3 | Future | Not implemented |

### 9.3 Administrator requirements

| ID | Requirement | Acceptance criteria | Priority | Type | Status |
|---|---|---|---|---|---|
| FR-ADM-001 | **Administrator sign-in.** An administrator shall sign in with individual credentials. A second factor shall be required before production use (see OD-27). | A non-administrator account cannot open any administrator function. In production, a password alone grants no access. | P0 | Fix | Partial |
| FR-ADM-002 | **Dashboard.** The administrator shall see counts of pending verifications, triage requests, unanswered requests, active bookings, open disputes, top-ups and tickets, each linking to its queue. | Each count equals its queue, including above 500 records. | P0 | Fix | Partial |
| FR-ADM-003 | **Manage customers.** The administrator shall search customers, view activity, and suspend or reinstate with a reason. | A suspended customer is refused at the next protected action, even in an existing session. | P0 | Existing | Implemented |
| FR-ADM-004 | **Manage professionals.** The administrator shall search professionals, view trades, jobs, ratings, reliability and disputes, and suspend or reinstate a professional or a single trade with a reason. | A suspended professional disappears from discovery and is refused when quoting. Suspending one trade leaves the others active. | P0 | Fix | Partial |
| FR-ADM-005 | **Verification queue.** The administrator shall see identity and trade applications separately, with evidence, completeness and waiting time. | Each trade application appears as its own item and leaves the queue when decided. | P0 | Fix | Partial |
| FR-ADM-006 | **Decide identity verification.** The administrator shall approve or reject identity with method, date, result and reason, and shall not decide their own case. | The decision, reviewer and time are recorded. Rejection requires a reason shown to the professional. | P0 | Fix | Partial |
| FR-ADM-007 | **Decide each trade.** The administrator shall approve, reject or suspend each trade separately, recording checks completed, assessor, date and any expiry. | Approving "Painter" gives no right to quote for "Electrician". The database refuses such a quotation. | P0 | New | Not implemented |
| FR-ADM-008 | **Configure verification requirements.** The administrator shall set a risk level and the required checks for each category. | A changed requirement applies to new applications and flags existing approvals for review without silently revoking them. | P1 | New | Not implemented |
| FR-ADM-009 | **Verification expiry and re-check.** The administrator shall be warned before a time-limited check expires. | An expired mandatory check removes the related trade from matching until renewed. | P1 | New | Not implemented |
| FR-ADM-010 | **Manage categories and services.** The administrator shall create, edit, order, activate and deactivate categories and the services or problems within them. | Changes appear without an app update. Past bookings remain readable after deactivation. | P0 | Existing | Implemented |
| FR-ADM-011 | **Restrict to legitimate local services.** Only lawful, physical, locally delivered services shall be activated. | No digital or remote service category is active. "Tutor" is inactive unless the owner approves it. | P0 | Fix | Partial |
| FR-ADM-012 | **Manage price guidance.** The administrator shall set, change or remove an indicative price range and unit for each service, with an effective date. | The customer app shows the active range or nothing. Changes are audited. | P0 | New | Not implemented |
| FR-ADM-013 | **Manage suggestion keywords.** The administrator shall maintain English, Urdu and Roman Urdu keywords for each category. | Adding a keyword changes suggestions without an app update. | P1 | New | Not implemented |
| FR-ADM-014 | **Triage "Not sure" requests.** The administrator shall review an uncategorised request, ask the customer for more information, and propose a category. | The request is not matched until the customer confirms. Waiting time is visible. | P0 | New | Not implemented |
| FR-ADM-015 | **Unanswered request queue.** Requests with no quotation after the configured alert time shall appear in a queue so that staff can contact matched professionals. | A request with no quotation after the alert time appears in the queue within one minute of a refresh. | P0 | New | Not implemented |
| FR-ADM-016 | **Monitor requests and bookings.** The administrator shall search requests and bookings, view the full timeline and evidence, and cancel or complete a booking with a reason. | Every intervention needs permission and a reason, notifies both parties and is audited. | P0 | Existing | Implemented |
| FR-ADM-017 | **Assist reassignment.** After a decline, cancellation or no-show, the administrator shall be able to reopen the request for the customer or invite eligible professionals. | Only professionals approved for the trade can be invited, and the customer still makes the selection. | P1 | New | Not implemented |
| FR-ADM-018 | **Configure the registration fee.** The administrator shall set fee amount, enabled or disabled, mandatory or optional, applicable categories, pilot waiver and effective date. | Each setting can be changed without an app update. A disabled fee is not shown or charged. No amount is held in application code. | P0 | New | Partial |
| FR-ADM-019 | **Fee history and individual waivers.** The administrator shall view every fee version and shall be able to waive or adjust the fee for one professional with a reason. | History shows old value, new value, author, reason and time. Existing professionals change only through an explicit, logged action. | P0 | New | Not implemented |
| FR-ADM-020 | **Configure commission.** An authorised administrator shall set the commission percentage with an effective time and reason. The change shall require owner approval evidence. | A new rate applies only to bookings accepted after the effective time. The existing rate stays on earlier bookings. | P0 | Fix | Partial |
| FR-ADM-021 | **View financial records.** The administrator shall view commission reserved, deducted, released and adjusted, registration fees, top-ups and declared payments, reconciled to the ledger. | Report totals equal the ledger totals for the same period. | P0 | Fix | Partial |
| FR-ADM-022 | **Verify top-ups.** The administrator shall approve a bank transfer after checking the bank record, or reject it with a reason. | Approval credits once, even if two administrators act together. Rejection credits nothing. | P0 | Existing | Implemented |
| FR-ADM-023 | **Adjust a wallet.** An authorised administrator shall make an exceptional adjustment as a new ledger entry with reason and reference. | No earlier entry is altered. The adjustment shows author, reason and linked case. | P1 | New | Not implemented |
| FR-ADM-024 | **Investigate disputes.** The administrator shall view quotation, approvals, timeline, photos, invoice, authorised chat, statements and history in one place, and shall be able to request information and add internal notes. | All evidence is available from the case. Internal notes are refused to both parties. | P0 | Fix | Partial |
| FR-ADM-025 | **Decide a dispute.** The administrator shall record outcome, reason, remedy, due date and any financial adjustment, using the outcomes in Section 12.3. | A decision cannot be saved without an outcome and reason. Both parties are notified. Administrators cannot decide a case they are party to. | P0 | Fix | Partial |
| FR-ADM-026 | **Track the remedy.** The administrator shall track a remedy to completion and close the case only when it is fulfilled, refused by the customer or recorded as failed. | Overdue remedies are listed. The booking reaches its correct final status on closure. | P0 | New | Not implemented |
| FR-ADM-027 | **Record a financial adjustment.** Where an approved outcome allows it, the administrator shall release or credit commission through a linked ledger entry. | A confirmed no-show results in zero commission. The screen never states that Hunar refunds money it did not receive. | P0 | New | Not implemented |
| FR-ADM-028 | **Manage support tickets.** The administrator shall assign, reply to, resolve and close tickets, with history. | Each action is attributed and time-stamped, and the user is notified. | P0 | Existing | Implemented |
| FR-ADM-029 | **Moderate content and users.** The administrator shall act on reported users, chats and reviews, and hide or restore a review with a reason. | A hidden review stops affecting the average and count immediately. | P1 | Existing | Implemented |
| FR-ADM-030 | **Send announcements.** The administrator shall send announcements to customers, professionals or both. | Every member of the audience receives it, including above 500 users. | P1 | Fix | Partial |
| FR-ADM-031 | **Manage notifications.** The administrator shall edit notification wording and view failed or undelivered critical notifications. | A failed critical notification is visible with recipient and reason. | P1 | New | Not implemented |
| FR-ADM-032 | **Configure business rules.** The administrator shall manage the parameters in Section 12.5 within owner-approved limits. | A value outside its limits is refused. Each change records old value, new value, author, reason and time. | P0 | Fix | Partial |
| FR-ADM-033 | **Maintenance mode.** An authorised administrator shall enable maintenance with a message, blocking new requests, quotations, bookings and messages for other users. | The database refuses blocked writes; administrators keep access. | P1 | Existing | Implemented |
| FR-ADM-034 | **Manage branding, areas and help.** The administrator shall manage app name, logo, service areas, support contact and help content. | Pilot areas in Islamabad and Rawalpindi can be added without an app update. | P1 | Fix | Partial |
| FR-ADM-035 | **Manage administrators and roles.** A super administrator shall add, limit, disable and review administrator accounts by module. | An operation outside the granted module is refused. The last super administrator cannot be removed. | P0 | Fix | Partial |
| FR-ADM-036 | **Audit log.** Every sensitive action shall create an unchangeable record that a super administrator can search by person, action, target and date. | No user, including an administrator, can edit or delete an entry. | P0 | Fix | Partial |
| FR-ADM-037 | **Reports and analytics.** The administrator shall view requests, quotations, acceptance, completion, cancellation reasons, no-shows, disputes, repeat bookings and active professionals by period, category and area. | Figures reconcile with source records above and below 500 items. | P1 | Fix | Partial |
| FR-ADM-038 | **Export reports.** The administrator shall export a filtered report to CSV with minimum personal data. | Exported totals equal the screen, and the export is audited. | P1 | Fix | Partial |
| FR-ADM-039 | **Stalled booking queue.** Bookings that stay too long in Awaiting acceptance, Confirmed after the agreed time, Work in progress or Completion submitted shall appear in a queue for follow-up by staff. | A booking past its configured limit appears in the queue with the time elapsed. The system does not complete it automatically. | P0 | New | Not implemented |

### 9.4 System and shared requirements

| ID | Requirement | Acceptance criteria | Priority | Type | Status |
|---|---|---|---|---|---|
| FR-SYS-001 | **Verify email.** The system shall verify email by a single-use, time-limited link before any transaction, and allow a resend after a cooldown. | An expired or reused link fails. A client cannot mark itself verified. | P0 | Existing | Implemented |
| FR-SYS-002 | **Sign in, sign out and restore sessions.** The system shall sign users in by email and password, restore a valid session to the correct role, and end access on sign-out. | After sign-out, protected screens and data are unavailable. A restart restores the correct home screen. | P0 | Existing | Implemented |
| FR-SYS-003 | **Reset or change password.** The system shall support password reset by email and password change after re-authentication. | An unknown email receives the same response as a known one. After a change, the old password fails. | P0 | Fix | Partial |
| FR-SYS-004 | **Delete account.** A user shall be able to request account deletion in the app and from a public web page. Required financial and dispute records shall be kept in restricted or anonymised form. | A deleted user cannot sign in or be found. An account with an active booking is directed to support. | P1 | Fix | Partial |
| FR-SYS-005 | **Prevent self-dealing.** The system shall refuse any attempt by one account to quote on, accept, dispute or review its own request. | Every such attempt is refused by the database. | P0 | Existing | Implemented |
| FR-SYS-006 | **Show failures honestly.** A failed operation shall be shown as failed with a retry option. Sample data shall never replace live data. | With the network off, no action reports success. | P0 | Existing | Implemented |
| FR-SYS-007 | **Match professionals by rules.** The system shall match a request to professionals who are approved for its category, not suspended, available, within the service area, and working at the requested time. | For a test set of 20 professionals, the matched list equals the expected list exactly. | P0 | Fix | Partial |
| FR-SYS-008 | **Rank matches.** Matched professionals and quotations shall be ordered by a documented rule using reliability, rating, completed jobs, experience and distance. | The same inputs always give the same order. New professionals are not placed last solely for having no rating. | P1 | New | Partial |
| FR-SYS-009 | **Limit location before booking.** Before booking confirmation, matched professionals shall receive only area name, a rounded position and approximate distance. All other professionals shall receive nothing. | Reading the stored request as a matched professional returns no exact address, landmark or pin. An unmatched professional is refused. | P0 | Fix | Defect |
| FR-SYS-010 | **Release and withdraw exact address.** The exact address shall become readable to the selected professional when the booking is confirmed, and shall cease to be readable after the configured period following closure. | Access tests pass before confirmation, during the job and after the period. | P0 | Fix | Defect |
| FR-SYS-011 | **Request location permission.** The app shall explain why location is needed before asking, use it only on user action, and never track in the background. | Denied permission leaves every task possible by manual entry. | P0 | Existing | Implemented |
| FR-SYS-012 | **Close expired requests.** When the quotation period ends without a selection, the request shall be treated as expired and refuse new quotations and selection. | A quotation one minute after closing is refused, using server time. | P0 | Existing | Implemented |
| FR-SYS-013 | **Restrict quotation visibility.** A quotation shall be visible only to the request owner, its author and authorised administrators. Other professionals shall see only the number of quotations. | Another professional's attempt to read the quotation is refused. | P0 | Existing | Implemented |
| FR-SYS-014 | **Create one active booking.** Selection shall create one booking awaiting acceptance. A request shall have at most one active booking; earlier declined or cancelled attempts are kept. | Simultaneous selections never create two active bookings. A second attempt after a decline keeps the first record. | P0 | Fix | Partial |
| FR-SYS-015 | **Hold and close other quotations.** On selection, other valid quotations shall move to standby. They shall close as "Not selected" when the booking is confirmed, and return to selectable if it is declined or withdrawn. | No standby quotation can be selected while a booking awaits acceptance. Each professional is told the final result. | P0 | Fix | Defect |
| FR-SYS-016 | **Reopen a request.** A reopened request shall keep its content, receive a new quotation period and be matched again, excluding the professional who declined. | The customer re-enters nothing. The declining professional is not invited again. | P0 | New | Not implemented |
| FR-SYS-017 | **Enforce booking states.** Only the transitions in Section 11.17 shall be accepted, by the listed actor, using server time. | Every transition not in the table is refused by the database. | P0 | Fix | Partial |
| FR-SYS-018 | **Keep request and booking status consistent.** Each booking change shall update what the customer and professional see for the related request. | No combination of steps leaves a request shown as booked when its booking is completed, cancelled, declined or disputed. | P0 | Fix | Defect |
| FR-SYS-019 | **Calculate commission.** Commission shall equal the rate fixed at acceptance multiplied by the commissionable labour amount, excluding materials approved by the customer, rounded half-up to the paisa. | Labour Rs 10,000 plus materials Rs 4,000 at 5% gives Rs 500.00. | P0 | Fix | Defect |
| FR-SYS-020 | **Reserve commission.** On acceptance, the system shall move the commission from available to reserved in the same operation. | Repeating the request reserves once. A refused reserve leaves the booking unaccepted. | P0 | Existing | Implemented |
| FR-SYS-021 | **Deduct commission.** Commission shall be deducted once, when the booking becomes Completed, using the final commissionable amount. | Duplicate completion events deduct once. No deduction occurs at "Completion submitted". | P0 | Fix | Partial |
| FR-SYS-022 | **Release commission.** Commission shall be released once on cancellation or a confirmed no-show. | The available balance rises by exactly the reserved amount. | P0 | Existing | Implemented |
| FR-SYS-023 | **Protect commission during a dispute.** While a dispute is open, reserved commission shall stay reserved and deducted commission shall stay deducted. Any change shall follow the decision. | Opening a dispute changes no balance. | P0 | Existing | Implemented |
| FR-SYS-024 | **Credit a payment once.** Each verified top-up shall credit the wallet exactly once. | Ten repeated approvals of one transfer credit once. | P0 | Existing | Implemented |
| FR-SYS-025 | **Generate the invoice.** The system shall generate a numbered invoice from the approved quotation and approved additions. It shall state that payment is made directly to the professional. | An unapproved item can never appear. The invoice is locked at completion; a correction creates a new version. | P0 | New | Not implemented |
| FR-SYS-026 | **Maintain the job record.** For each booking, the system shall keep the request, quotation, approvals, status times, photos, parts, invoice, payment declaration, review and dispute result together. | Both parties can open it, and neither can alter it after completion. | P0 | New | Partial |
| FR-SYS-027 | **Control access to evidence.** Request media, job photos and dispute evidence shall be readable only by the parties entitled to them and authorised administrators. | A signed-in third party with the exact file address is refused. | P0 | New | Not implemented |
| FR-SYS-028 | **Record fee terms per professional.** The registration fee terms in force when a professional first submits shall be recorded for that professional and shall not change automatically. | After an increase, earlier applicants keep their recorded amount. | P0 | New | Not implemented |
| FR-SYS-029 | **Apply the mandatory fee gate.** When a fee is mandatory and unpaid, the professional shall not become available for work. Review of the application shall not be blocked. An optional fee shall never restrict work. | Paying, waiving or disabling the fee removes the restriction at once. | P0 | New | Partial |
| FR-SYS-030 | **Chat after a quotation.** A private chat shall open when a professional quotes, continue into the booking, and close for professionals not selected. | Chat is refused before a quotation and to third parties. | P0 | Existing | Implemented |
| FR-SYS-031 | **Chat media.** Participants shall exchange photos and voice notes within configured limits. | A file over the limit is refused before upload. Media is unavailable to non-participants. | P1 | Existing | Implemented |
| FR-SYS-032 | **Read and presence indicators.** Chats may show delivered, read, typing and online states, only where accurate. | Read appears only after the message is opened. | P2 | Future | Implemented |
| FR-SYS-033 | **Block and report.** A user shall be able to block another user and to report a user, chat or review with a reason. | A blocked user's message is refused by the database. The reported user is not told who reported. | P1 | Fix | Partial |
| FR-SYS-034 | **Share contact details after confirmation.** On confirmation, the customer and professional shall see each other's name and contact number until the post-job period ends. | Neither number is readable before confirmation. | P0 | New | Not implemented |
| FR-SYS-035 | **Post-job conversation.** If the owner approves it (OD-28), the booking chat shall stay open for a configured period after completion and while a dispute is open. Until then, chat closes at completion. | With the setting on, messages are accepted within the period and refused after it. With the setting off, current behaviour is unchanged. | P1 | New | Not implemented |
| FR-SYS-036 | **In-app notifications.** The system shall notify the right party of every quotation, booking, start, charge, completion, dispute, verification, fee and wallet event, and open the related screen when tapped. | Each event creates one notification for each correct recipient and none for others. | P0 | Fix | Partial |
| FR-SYS-037 | **Push notifications.** The system shall deliver push notifications for critical events when the app is closed. Sign-out shall stop delivery to that device. | See NFR-NOT-001. A notification never changes the screen without a tap. | P0 | New | Not implemented |
| FR-SYS-038 | **Protect review integrity.** Reviews shall be accepted only from the customer of an eligible booking. Averages shall be calculated from visible reviews only. | Ratings 5, 4 and 4 show 4.3 from 3 reviews. An invented review is refused. | P0 | Existing | Implemented |
| FR-SYS-039 | **Support tickets.** A user shall create a ticket, optionally linked to a booking, view replies and answer until it is closed. | Only the owner and support staff can read the ticket. | P0 | Fix | Partial |
| FR-SYS-040 | **Protect identity documents.** Identity evidence shall be readable only by its owner and authorised verification staff, through time-limited access that is logged. | A customer or another professional is refused by every route. Each staff view is logged. | P0 | New | Not implemented |
| FR-SYS-041 | **Calculate reliability.** The system shall calculate acceptance, on-time arrival, cancellation, no-show and upheld-dispute rates from recorded events. | Measures match a hand calculation and appear only after the configured minimum number of jobs. | P1 | New | Not implemented |
| FR-SYS-042 | **Customer reassurance on warranty.** Any workmanship warranty offered in a quotation shall be recorded on the invoice as the professional's commitment, unless Hunar approves its own warranty policy. | No screen states or implies a Hunar-funded warranty. | P1 | New | Not implemented |
| FR-SYS-043 | **Card top-up through a payment provider.** A professional may top up by card through Safepay hosted checkout, with server-verified, once-only credit, failure handling, reconciliation and controlled correction. | No credit is made from a client message. Forged, repeated or mismatched notices credit nothing. | P2 | Future | Partial |
| FR-SYS-044 | **Integrated customer payments.** A future version may collect customer payments through a licensed provider, with refund and settlement rules. | Not to be built until provider, licensing, refund policy and tax treatment are approved. | P2 | Future | Not implemented |
| FR-SYS-045 | **Live tracking.** A future version may share the professional's position during travel, with consent, visible indication and automatic stop. | Not to be built for the pilot. | P3 | Future | Not implemented |
| FR-SYS-046 | **Maintenance plans.** A future version may offer recurring maintenance plans. | To be defined before scheduling. | P3 | Future | Not implemented |
| FR-SYS-047 | **Urgent service.** A future version may offer urgent booking, with any extra fee approved by the owner. Gas, fire or electrical danger shall always be directed to emergency services first. | To be defined before scheduling. | P3 | Future | Not implemented |

## 10. Use cases and actors

UC-01 to UC-14 keep their version 1.1 numbers. UC-15 onward are new.

| ID | Use case | Main actor | Precondition | Successful result | Main alternative or failure | Workflow |
|---|---|---|---|---|---|---|
| UC-01 | Register customer and verify email | Customer | Email not registered | Verified customer account | Expired link: resend | WF-01 |
| UC-02 | Register as professional | Professional | Email not registered | Verified account with draft profile | Missing items listed | WF-14 |
| UC-03 | Verify a professional | Verification officer | Complete application | Identity and each trade decided separately | Rejected with reason; resubmission | WF-14 |
| UC-04 | Create a manual request | Customer | Verified email | Request open to matched professionals | Missing field; no matching professional | WF-02 |
| UC-05 | Submit a quotation | Professional | Trade approved and matched | Itemised quotation visible to customer | Request closed or trade not approved | WF-05 |
| UC-06 | Select a professional | Customer | Valid quotation | Booking awaits acceptance | Quotation withdrawn or expired | WF-06 |
| UC-07 | Chat about a job | Customer, professional | Quotation submitted | Private conversation | Blocked or closed chat | WF-05 |
| UC-08 | Top up the wallet | Professional | Approved account | Pending transfer awaits checking | Duplicate reference | WF-10 |
| UC-09 | Verify a bank transfer | Finance administrator | Pending top-up | Wallet credited once | Not found in bank record: rejected | WF-10 |
| UC-10 | Accept or decline a booking | Professional | Selected by customer | Booking confirmed and commission reserved | Low balance; decline starts UC-17 | WF-06 |
| UC-11 | Carry out and complete a job | Professional, customer | Booking confirmed | Confirmed completion with invoice | Customer reports a problem | WF-07, WF-09 |
| UC-12 | Raise a dispute | Customer | Active job, or within the dispute window | Case opened with evidence | Outside window: support | WF-13 |
| UC-13 | Resolve a dispute | Dispute officer | Open case | Decision, remedy and correct final status | More information requested | WF-13 |
| UC-14 | Change commission | Super administrator | Owner approval | New rate for later acceptances | Value outside limits refused | WF-15 |
| UC-15 | Create a guided request | Customer | Verified email | Request with confirmed category | "Not sure" starts UC-16 | WF-03 |
| UC-16 | Triage a "Not sure" request | Support staff, customer | Request awaiting review | Customer confirms proposed category | Customer withdraws | WF-03 |
| UC-17 | Recover from a decline, cancellation or no-show | Customer | Booking ended before work was done | New professional selected or request reopened | Customer cancels request | WF-12 |
| UC-18 | Approve an additional charge | Professional, customer | Job in progress | Approved item added to total | Rejected; total unchanged | WF-08 |
| UC-19 | Record direct payment | Customer, professional | Final invoice issued | Payment declaration stored | Amounts differ: flagged | WF-10 |
| UC-20 | Review and book again | Customer | Completed job | One review; new prefilled request | Professional unavailable | WF-11 |
| UC-21 | Apply for another trade | Professional | Approved account | New trade decided on its own | Rejected; existing trades unaffected | WF-14 |
| UC-22 | Configure the registration fee | Super administrator | Permission | New fee version with history | Conflicting dates refused | WF-15 |
| UC-23 | Handle a support ticket | User, support staff | Signed in | Reply and resolution recorded | Escalated to dispute | WF-15 |

## 11. User workflows

Values marked "configurable" are listed in Section 12.5.

### 11.1 WF-01: Customer registration

1. The guest enters name, email and password.
2. The system creates an unverified account and sends a verification link.
3. The customer opens the link and signs in.
4. The customer reaches the home screen and may add an address.

**Exceptions:** duplicate email, weak password, expired link, or no email received (resend after a cooldown).

### 11.2 WF-02: Manual service request

1. The customer chooses "Select a service", then a category and a service or problem.
2. The customer describes the issue and may add photos.
3. The customer sets location, then "as soon as possible" or a future time.
4. The customer may enter a budget. Configured price guidance appears if it exists.
5. The customer reviews the request, sees what professionals will be able to view, and publishes.
6. Matching starts (WF-04).

**Exceptions:** permission denied (place the pin manually), upload failure (retry or continue without), network failure (input kept, nothing shown as sent).

### 11.3 WF-03: Guided problem submission

1. The customer chooses "Describe a problem" and writes in English, Urdu or Roman Urdu, or records a voice note.
2. The system compares the text with administrator-managed keywords and suggests up to three categories, with "Something else" and "Not sure".
3. **The customer confirms or changes the category.** Nothing is published before this step.
4. The customer completes location, schedule, photos and review as in WF-02.
5. If "Not sure" was chosen, the request goes to staff as **Needs review**. Staff may ask a question, then propose a category. The customer confirms, and matching starts.

A voice note without text also goes to staff review until speech-to-text (FR-CUS-016) is proven. If a description mentions a gas smell, fire, sparking or electric shock, the app shall advise the customer to move to safety and contact emergency services before continuing.

### 11.4 WF-04: Relevant professional matching

1. The system selects professionals who meet BR-005: approved for this trade, not suspended, available, within area and working at that time.
2. It orders them under BR-042 and notifies them.
3. Each sees the request with approximate location only.
4. If no professional matches, the customer is told immediately and staff are alerted.
5. If there is no quotation within the alert time (configurable), the request enters the staff queue.

### 11.5 WF-05: Quotations and counteroffers

1. The professional submits labour, materials, visit charge, other charges, inclusions, exclusions and arrival time, or a visit-only quotation where diagnosis is needed.
2. Chat opens between that professional and the customer.
3. The customer compares quotations and may counter or reject.
4. The professional accepts, rejects or revises after a counteroffer.
5. The quotation period ends at the published closing time. The customer may extend it once.

### 11.6 WF-06: Booking confirmation

1. The customer selects one quotation. The booking becomes **Awaiting acceptance**, and other quotations go on standby.
2. The professional sees the price, schedule, approximate area and expected commission.
3. On acceptance, commission is reserved, the booking becomes **Confirmed**, the exact address and contact details are released, and standby quotations close.
4. If the professional does not respond, the booking enters the staff queue after the configured limit, and the customer may withdraw the selection at any time.

### 11.7 WF-07: Job commencement

1. The professional sets **On the way**.
2. On arrival, the customer checks the name and photo and gives the start code.
3. The professional adds a before-work photo where the category requires it and enters the code.
4. The booking becomes **In progress**.

**Exceptions:** the person does not match the profile (the customer withholds the code and reports it), wrong code, customer absent (the professional contacts the customer, then support).

### 11.8 WF-08: Additional work approval

1. The professional proposes an item with amount, reason and photo.
2. The customer sees the current total, the addition and the new total.
3. The customer approves or rejects. No reply means **not approved**.
4. Approved items join the invoice. Rejected items stay in the record but not in the invoice.

### 11.9 WF-09: Job completion

1. The professional adds completion photos, parts details and a summary, and submits the final invoice. The booking becomes **Completion submitted**.
2. The customer checks the work and confirms, or reports a problem (WF-13).
3. On confirmation, the booking becomes **Completed**, commission is deducted, and the dispute window starts.
4. If the customer does not respond, reminders are sent and the booking then enters the staff queue. **It is not completed automatically** unless the owner approves a rule (OD-23).

### 11.10 WF-10: Payment and commission recording

1. The customer pays the professional directly by cash or Raast.
2. The customer records method and amount; the professional confirms or disagrees. A difference is flagged to staff.
3. Hunar deducts commission from the prepaid wallet, once, on the commissionable amount.
4. The job record is locked and available to both parties.

### 11.11 WF-11: Review submission

1. After completion, the customer is invited to rate the job. No star is preselected.
2. One review is stored and the average is updated.
3. While a dispute is open the review waits. It becomes available if the booking returns to Completed.

### 11.12 WF-12: Cancellation, decline and reassignment

**When a professional declines:**

1. The booking is kept as **Declined** with the reason. No commission is reserved.
2. The customer is notified and the request becomes **Action needed**.
3. The customer chooses one option:
   - **Choose another professional** from standby quotations that are still valid. A new booking attempt is created.
   - **Reopen the request**. It keeps all details, receives a new quotation period and excludes the professional who declined.
   - **Cancel the request**.

**When a confirmed booking is cancelled before work starts:** a reason is recorded and commission is released. If the professional cancelled, the customer receives the options to reopen or cancel. Earlier quotations have closed, so new ones are invited.

**When the professional does not arrive:** after the grace period, the customer reports a no-show. The booking becomes **Cancelled** with the reason "No-show reported", commission is released, and the customer may reopen at once. The professional may contest the reliability record, but this does not delay the customer.

**When work has already started:** neither party can cancel directly. The complaint process applies.

### 11.13 WF-13: Dispute resolution

1. The customer opens a case, choosing a type and adding a description and photos. The booking becomes **Disputed**, and its previous status is stored.
2. The professional is notified and responds with evidence within the response period.
3. The dispute officer reviews quotation, approvals, timeline, photos, invoice and permitted chat, and may ask either party for information.
4. The officer records outcome, reason, remedy, due date and any commission adjustment (Section 12.3).
5. Both parties are notified. Staff track the remedy.
6. When the remedy is finished, the booking moves to its correct final status. All steps remain in the audit history.

### 11.14 WF-14: Professional registration and verification

1. The professional registers, verifies email, and completes profile, base location, service area and trades.
2. The professional provides identity evidence and the evidence required for each trade.
3. The verification officer decides identity first, then each trade separately, with reasons.
4. If a mandatory fee applies, it must be paid or waived before the professional becomes available for work.
5. The professional receives requests only for approved trades. A further trade follows steps 2 and 3 again.

### 11.15 WF-15: Administrator configuration of business rules

1. An authorised administrator opens a setting and sees the current value, limits and history.
2. The administrator enters the new value, effective date and reason. Commission and fee changes also need a reference to the owner's approval.
3. The system refuses values outside limits.
4. The change takes effect at the stated time, for later events only, and is written to the audit log.

### 11.16 Request statuses

| Status | Meaning | May move to |
|---|---|---|
| Needs review | "Not sure" request awaiting a confirmed category | Open, Cancelled |
| Open | Accepting quotations | Awaiting professional, Cancelled, Expired |
| Awaiting professional | A quotation is selected and awaiting acceptance | Booked, Action needed, Cancelled |
| Action needed | The booking was declined, withdrawn or cancelled, and the customer must choose the next step | Awaiting professional, Open, Cancelled, Expired |
| Booked | A confirmed booking is active | Completed, Action needed, Disputed, Cancelled |
| Disputed | The related booking is in dispute | Booked, Completed, Action needed, Cancelled |
| Completed | The related booking is completed | Disputed (within the window) |
| Cancelled | Ended by the customer or an administrator | None |
| Expired | Closed without a selection | None; "Send again" creates a new prefilled request |

### 11.17 Booking statuses and permitted transitions

Names in brackets are the values used in the current code.

| Status | Meaning | New? |
|---|---|---|
| Awaiting acceptance (`awaiting_acceptance`) | Selected; professional has not answered | No |
| Confirmed (`booked`) | Accepted; commission reserved | No |
| On the way (`on_the_way`) | Professional travelling | No |
| In progress (`in_progress`) | Start code accepted | No |
| Completion submitted | Professional has finished; customer has not confirmed | **Yes** |
| Completed (`completed`) | Customer or administrator confirmed; commission deducted | Meaning changed |
| Disputed (`disputed`) | Case under review; previous status stored | No longer a dead end |
| Cancelled (`cancelled`) | Ended before completion, with reason | No |
| Declined (`declined`) | Professional refused before acceptance | No |

| From | To | Who | Condition | Commission |
|---|---|---|---|---|
| None | Awaiting acceptance | Customer | Valid quotation; no other active booking | None |
| Awaiting acceptance | Confirmed | Professional | Sufficient wallet balance or approved limit | Reserve |
| Awaiting acceptance | Declined | Professional | Reason | None |
| Awaiting acceptance | Cancelled | Customer | Selection withdrawn | None |
| Confirmed | On the way | Professional | None | None |
| Confirmed, On the way | Cancelled | Either party | Reason, or no-show after the grace period | Release |
| On the way | In progress | Professional | Correct start code; before-work photo if required | None |
| In progress | Completion submitted | Professional | Photo, summary and invoice; no charge awaiting a reply | None |
| Completion submitted | Completed | Customer | Confirms completion | Deduct final amount |
| Completion submitted | In progress | Professional | Withdraws submission to continue work | None |
| In progress, Completion submitted | Disputed | Customer | Case submitted | Stay reserved |
| Completed | Disputed | Customer | Within the dispute window | Stay deducted |
| Disputed | In progress | Administrator | Revisit ordered | Unchanged |
| Disputed | Completed | Administrator, or customer withdrawing a case raised after completion | Case closed; work accepted or complaint not supported | Deduct if not already deducted; adjust if decided |
| Disputed | Previous status | Customer | Withdraws a case raised before completion | Unchanged |
| Disputed | Cancelled | Administrator | Work not performed or not completed | Release or credit back |
| Any active status before Completed | Cancelled or Completed | Administrator | Permission, reason, both parties notified, audited | Release or deduct accordingly |

Every other transition shall be refused. Declined and Cancelled are final. A customer's next attempt creates a new booking linked to the same request.

```mermaid
stateDiagram-v2
    [*] --> AwaitingAcceptance
    AwaitingAcceptance --> Confirmed: accept
    AwaitingAcceptance --> Declined: decline
    AwaitingAcceptance --> Cancelled: withdraw
    Confirmed --> OnTheWay
    Confirmed --> Cancelled
    OnTheWay --> InProgress: start code
    OnTheWay --> Cancelled
    InProgress --> CompletionSubmitted
    CompletionSubmitted --> InProgress: more work
    CompletionSubmitted --> Completed: customer confirms
    InProgress --> Disputed
    CompletionSubmitted --> Disputed
    Completed --> Disputed: within window
    Disputed --> InProgress: revisit
    Disputed --> CompletionSubmitted: case withdrawn
    Disputed --> Completed: resolved
    Disputed --> Cancelled: work not done
```

The diagram omits administrator intervention, which the table covers.

## 12. Business rules

Rules BR-001 to BR-028 keep their version 1.1 numbers. BR-029 onward are new. All become effective only when this SRS is approved.

### 12.1 Rules carried from version 1.1

| ID | Rule | Change from v1.1 |
|---|---|---|
| BR-001 | **Physical services only.** Only physical, real-world services in admin-managed categories; no digital/online freelancing categories created, listed, searched, or bid upon. | Unchanged |
| BR-002 | **Email verification only.** Customers and professionals verify email; no SMS/phone verification required; phone, if collected, is optional contact only. | Unchanged |
| BR-003 | **Registration is not approval.** Eligibility only after admin approval of profile and CNIC/identity documents; pending/rejected/suspended professionals get/win no customer work. | Unchanged |
| BR-004 | **Identity privacy.** CNIC/identity documents are private verification records, never public profile content. | Unchanged |
| BR-005 | **Eligible professionals.** A professional may see a request in detail and quote only if verified by email, not suspended, **approved for that trade**, available, within the service area, and working at the requested time where hours are set. | Amended: approval by trade |
| BR-006 | **One winner at a time.** A request has at most one active booking. Selection is atomic, and no other quotation can be selected while a booking awaits acceptance or is active. After a decline, withdrawal or cancellation, a new selection may be made. | Amended |
| BR-007 | **Quotation visibility.** A quotation is visible only to the owning customer, its author and authorised administrators. Other professionals may see the number of quotations but not their content. | Amended: narrower |
| BR-008 | **Bid duration.** Admin manages duration presets (create/deactivate); default 24 hours; countdown starts when request is published and visible to eligible professionals. | Unchanged |
| BR-009 | **One extension.** Each quotation period may be extended once by 24 hours. A reopened request starts a new period. | Clarified |
| BR-010 | **Counteroffer consent.** Counteroffer price is agreed only when the professional explicitly accepts; customer cannot accept their own counteroffer for the professional. | Unchanged |
| BR-011 | **Selection then acceptance.** Selection creates a booking awaiting acceptance. It is confirmed only when the selected professional accepts under BR-013. | Unchanged in meaning |
| BR-012 | **Chat after bid.** Customer–professional chat for a request opens after that professional bids; no bid relationship, no chat access. | Unchanged |
| BR-013 | **Wallet gate and reserve.** On booking acceptance, check wallet balance and reserve commission; insufficient available balance blocks acceptance. | Unchanged |
| BR-014 | **Direct service payment.** Customer pays professional directly; Hunar does not collect, hold, escrow, or guarantee service payment; in-app records are declarations, not custody. | Unchanged |
| BR-015 | **One global commission.** There is one platform-wide commission rate. The approved rate remains **5%**. Changes apply only to bookings accepted later. The base is the agreed service charge and excludes materials approved by the customer, travel and tips. | Unchanged; base restated from v1.1 FR-COMM-002 |
| BR-016 | **Commission lifecycle.** Commission is reserved at acceptance and deducted when the booking becomes Completed. It is released on cancellation or no-show. **No commission is charged for a job that was not completed.** During a dispute it stays as it was until a decision. | Amended |
| BR-017 | **Wallet funding only.** Top-ups only via Safepay card payment or admin-verified bank transfer; no other gateway approved; wallet funding is not service payment. | Unchanged |
| BR-018 | **Exactly-once credit.** Each verified top-up credits the wallet exactly once despite duplicate callbacks, retries, or admin double-action. | Unchanged |
| BR-019 | **Withdrawals unresolved.** No withdrawal/payout promise, provider, fee, or timeline approved in this version; balances exist for commission obligations until a separate approved policy. | Unchanged |
| BR-020 | **Confirmed completion.** The professional submits completion with evidence; the booking becomes Completed when the customer confirms or an authorised administrator decides. There is no automatic completion. | **Replaced.** v1.1 made completion immediate on the professional's action |
| BR-021 | **Dispute window.** A customer may raise a dispute during an active job and for **12 hours** after the booking becomes Completed. Late complaints go to support with no automatic right to a remedy. | Amended: also allowed during the job; length unchanged |
| BR-022 | **Review eligibility.** One review per Completed booking, by its customer only. A booking that returns to Completed after a dispute is eligible. | Amended |
| BR-023 | **Location privacy.** Before confirmation, only matched professionals receive an approximate location. The exact address goes only to the selected professional after confirmation, for a limited time. Unrelated professionals receive nothing. | Strengthened by confirmed decision |
| BR-024 | **No silent demo success.** Demo data never presented as live request, bid, booking, message, payment, or approval; live failure shown as failure. | Unchanged |
| BR-025 | **Administrator authority.** Sensitive decisions need an authenticated, authorised administrator, a reason and an audit record. A second factor is required before production use, subject to OD-27. | Amended: see OD-27 |
| BR-026 | **Suspension effect.** A suspended customer or professional cannot make or accept requests, quotations or bookings, or appear in search. Suspending one trade affects only that trade. Financial, dispute and audit records are kept. | Clarified; trade-level suspension added |
| BR-027 | **Maintenance mode honesty.** If enabled, maintenance mode actually restricts defined actions with a clear message; a no-op setting is not presented as a control. | Unchanged |
| BR-028 | **Self-dealing prohibition.** No creating a request and bidding on, winning, completing, disputing, or reviewing it through any account/role combination controlled by the same person, where detectable under approved identity rules. | Unchanged |

### 12.2 New rules

| ID | Rule |
|---|---|
| BR-029 | **Category confirmation.** The customer always confirms the category. A system or staff suggestion is never applied on its own. A customer is never required to know which trade is needed. |
| BR-030 | **Approval by trade.** Approval in one trade gives no right in another. Each trade needs the checks set for its risk level and an administrator decision. |
| BR-031 | **Recovery after a decline or cancellation.** The customer can select a valid standby quotation, reopen the request or cancel it. Nothing is re-entered, and earlier attempts are kept. |
| BR-032 | **Verified start.** Work begins in Hunar only when the professional enters the customer's start code, or an administrator records an override. |
| BR-033 | **No unapproved charge.** The amount due is the accepted quotation plus additions approved by the customer. No reply is not approval. |
| BR-034 | **Job record.** Every completed job keeps its quotation, approvals, times, photos, parts, invoice and outcome. After completion, a correction creates a new version. |
| BR-035 | **Indicative guidance.** Price guidance is set by administrators, labelled as indicative and never invented by the app. |
| BR-036 | **Accurate status.** Request and booking statuses follow Sections 11.16 and 11.17 only. All screens and reports show the same status. |
| BR-037 | **Rescheduling and cancellation.** A new time needs both parties. Either party may cancel before work starts, with a reason. No cancellation charge applies unless the owner approves one (OD-02). |
| BR-038 | **Fair dispute process.** Both parties may give evidence before a decision, unless one fails to respond in time. Every decision has a reason and an outcome from Section 12.3. |
| BR-039 | **Essential notifications.** Booking, charge approval, dispute, safety and account notices cannot be switched off. Marketing notices can. |
| BR-040 | **New charges need approval.** Subscriptions, urgent-service fees, maintenance plans, advertising and any other new charge need written owner approval before release. |
| BR-041 | **Registration fee.** The fee is governed by administrator settings. Terms are fixed for a professional at first submission. A change is never retroactive without an explicit, logged administrator decision. |
| BR-042 | **Fair matching.** Matching uses category, approved trade, area, availability, reliability, ratings, completed jobs and experience. Payment never buys a higher position without a visible label and owner approval. |
| BR-043 | **Controlled configuration.** Commercial rules are settings, not code. Each change has limits, an author, a reason, an effective time and history. |

### 12.3 Dispute outcomes and remedies

| Situation | Permitted outcomes | Commission | Effect on professional |
|---|---|---|---|
| **No-show** | Reassign, reopen or rebook | None. Reserve released | Counted in reliability; repeated cases reviewed |
| **Incomplete work** | Revisit by the same professional, or reassignment of the remaining work | Kept in reserve until resolved; none if the job is cancelled as not completed | Recorded if upheld |
| **Poor workmanship** | Investigate; professional corrects the work, or agrees compensation directly with the customer | Unchanged unless the decision states an adjustment (OD-03) | Recorded if upheld; trade approval reviewed if serious |
| **Parts or material dispute** | Compare quotation, customer approvals and evidence; correct the invoice | Recalculated only if the commissionable amount changes | Unapproved charges are removed from the invoice |
| **Fraud or misconduct** | Investigate; suspend when justified; advise the customer of outside options such as the police | Decided case by case, with reason | Temporary suspension during a serious investigation; permanent removal needs a reasoned decision |
| **Unsupported complaint** | Close, recording what was investigated and why | Unchanged | None |

**What Hunar can and cannot do in the pilot.** Customers pay professionals directly, so Hunar holds no customer money.

- Hunar **can** arrange a revisit or replacement, correct the invoice, release or credit its own commission, record an agreed repayment, suspend an account, and give both parties a copy of the job record.
- Hunar **cannot** refund the customer's direct payment. No screen, message or policy shall say or imply that it can.
- If a professional agrees to repay a customer, Hunar records the promise and whether both parties confirm it. Failure to repay may lead to suspension.

**With future integrated payments (FR-SYS-044)**, separate rules will be needed for holding money, refund authority, time limits, partial refunds, provider fees, chargebacks and licensing. None are approved here.

### 12.4 Business model

| Source of income | Release | Position |
|---|---|---|
| Commission on completed jobs | Pilot, subject to OD-22 | Approved rate is 5%. **This SRS proposes no new rate** |
| Registration fee | Pilot, if enabled | Fully configurable. No amount approved here |
| Integrated customer payments | P2 | Needs a licensed provider and approved refund policy |
| Property and landlord accounts | P3 | Not designed or priced |
| Maintenance plans | P3 | Not designed or priced |
| Urgent-service fee | P3 | Not designed or priced |

Every rate, fee, limit and waiver is a setting that needs approval by the owner or an authorised administrator.

**Commission example.** Labour Rs 10,000, materials approved by the customer Rs 4,000, total Rs 14,000. At 5%, commission is Rs 500, not Rs 700.

### 12.5 Configurable parameters

"Proposed" values are suggestions for review, not approved rules.

| Parameter | Value in this draft | Basis | Decision |
|---|---|---|---|
| Commission rate | 5% | Approved in v1.1; unchanged | OD-22 |
| Commission limits | To be set by the owner | The code currently accepts 0% to 50% | OD-22 |
| Quotation period | 24 hours | Approved in v1.1 | — |
| Quotation extension | 24 hours, once | Approved in v1.1 | — |
| Dispute window | 12 hours | Approved in v1.1 | OD-30 |
| Registration fee amount | None set in this SRS | Code shows Rs 500 as a default; not approved by v1.1 | OD-18 |
| Registration fee: enabled, mandatory, categories, waiver, effective date | To be set by the owner | Confirmed as configurable | OD-18 |
| Wallet credit limit | To be decided | v1.1 allows none; the code allows minus Rs 250 | OD-25 |
| Acceptance follow-up limit | 30 minutes (urgent), 4 hours (scheduled) | Proposed | OD-17 |
| No-quotation alert | 30 minutes | Proposed | OD-13 |
| No-show grace period | 60 minutes after the agreed time | Proposed | OD-02 |
| Completion follow-up limit | 24 hours, then staff queue | Proposed | OD-23 |
| Professional's dispute response period | 24 hours | Proposed | OD-13 |
| Dispute decision target | 48 hours after both parties respond | Proposed | OD-13 |
| Address access after closure | 7 days | Proposed | OD-09 |
| Material line requiring a photo | Above Rs 1,000 | Proposed | OD-05 |
| Photos per request, stage or dispute | 5 | Proposed | OD-07 |
| Voice note length | 60 seconds | Proposed | OD-07 |
| Service radius limits | To be set for the pilot; current search limit is 10 km | Existing value; not in v1.1 | OD-04 |
| Minimum jobs before reliability is shown | 5 | Proposed | — |

## 13. Data requirements and conceptual entities

This is a conceptual model. It does not define collections, indexes or keys, which belong in the design document.

| Entity | Main content | State |
|---|---|---|
| User | Email, verification state, role, account status | Existing |
| Customer profile | Name, photo, contact number, preferences | Existing |
| Saved address | Label, exact address, landmark, pin (private) | Existing |
| Professional profile | Public: name, photo, experience, approximate area, ratings. Private: base location, contact, working hours | Existing; must be separated |
| Trade approval | Professional, category, status, risk level, checks, assessor, dates | **New** |
| Verification evidence | Type, result, method, reviewer, expiry; private file only if approved | **New** |
| Category and service | Names, order, active flag, risk level, keywords, price guidance | Existing; extended |
| Service request | Method, description, confirmed category, schedule, budget, status, quotation period | Existing; extended |
| Private request location | Exact address, landmark and pin, kept apart from the shared request | **New** |
| Media item | Type, stage, owner, linked record, access rule | **New** |
| Quotation and quotation item | Labour, materials, visit charge, inclusions, exclusions, arrival time, status | Existing as one price; extended |
| Counteroffer | Amount, message, response | Existing |
| Booking | Request, quotation, attempt number, status, times, agreed schedule | Existing; must allow several attempts per request |
| Status event | Booking, old and new status, actor, time, reason | **New** or extended |
| Additional charge | Item, reason, amount, response, time | **New** |
| Part record | Name, quantity, cost, photo, old-part note | **New** |
| Invoice | Number, version, items, total, commissionable amount | **New** |
| Payment declaration | Method, amount, who declared, confirmed or contested | **New** |
| Wallet and ledger entry | Available, reserved, append-only entries | Existing |
| Commission record | Rate, base, amount, state, linked booking | Existing; base extended |
| Top-up record | Amount, reference, proof, reviewer, decision | Existing |
| Registration fee version and assignment | Terms with effective date; terms recorded per professional; waiver | **New** |
| Dispute and dispute event | Type, statements, evidence, notes, decision, remedy, adjustment | Existing; extended |
| Review | Rating, text, visibility | Existing |
| Chat and message | Participants, content, media, read state | Existing |
| Notification | Type, recipient, link, delivery state | Existing; extended |
| Support ticket and reply | Subject, status, thread | Existing; extended |
| Report | Reporter, target, reason, outcome | Existing for chats |
| Announcement | Audience, text, period | Existing |
| Configuration version | Key, value, limits, effective date, author, reason | Existing in part |
| Audit entry | Administrator, action, target, old and new values, reason | Existing |
| Home and appliance | Property, appliance, linked jobs, reminders | Future |

### 13.1 Main relationships

```mermaid
erDiagram
    CUSTOMER ||--o{ REQUEST : creates
    REQUEST ||--|| PRIVATE_LOCATION : protects
    REQUEST ||--o{ QUOTATION : receives
    PROFESSIONAL ||--o{ TRADE_APPROVAL : holds
    CATEGORY ||--o{ TRADE_APPROVAL : governs
    PROFESSIONAL ||--o{ QUOTATION : submits
    QUOTATION ||--|{ QUOTATION_ITEM : contains
    REQUEST ||--o{ BOOKING : "attempts"
    QUOTATION ||--o| BOOKING : "selected as"
    BOOKING ||--o{ STATUS_EVENT : records
    BOOKING ||--o{ ADDITIONAL_CHARGE : proposes
    BOOKING ||--o{ MEDIA_ITEM : evidences
    BOOKING ||--o{ INVOICE : "issues versions"
    BOOKING ||--o| COMMISSION_RECORD : charges
    BOOKING ||--o{ DISPUTE : "one open at a time"
    BOOKING ||--o| REVIEW : earns
    PROFESSIONAL ||--|| WALLET : owns
    WALLET ||--o{ LEDGER_ENTRY : contains
```

### 13.2 Data rules

1. Money is stored in whole paisa.
2. Exact location is stored apart from any record that several professionals can read.
3. A quotation, invoice or decision that has been relied on is never overwritten; a new version is added.
4. Migration of existing records shall be planned before release: existing approved professionals need trade approvals reviewed, and existing requests need their exact address moved out of the shared record.
5. Retention periods await OD-09.

## 14. External interfaces

### 14.1 User interfaces

Phone-first screens for customers and professionals, and a restricted administrator area. Each shall meet Sections 15 and 16. Main journeys shall use short sentences, icons with labels, and one main action per screen.

### 14.2 System interfaces

IDs EI-01 to EI-11 follow version 1.1.

| ID | Interface | Requirement | Pilot |
|---|---|---|---|
| EI-01 | Mobile application | Android first; iOS after configuration and testing | Yes |
| EI-02 | Administrator interface | Role-based access; second factor subject to OD-27 | Yes |
| EI-03 | Authentication | Firebase Authentication with email and password | Yes |
| EI-04 | Data and business logic | Cloud Firestore with Security Rules; trusted server functions in production where a rule cannot protect the operation | Yes |
| EI-05 | File storage | Private, access-controlled storage for photos, voice notes and any approved documents | Production |
| EI-06 | Maps and addresses | Pin selection, address lookup, opening an external map application. Provider terms must allow production use | Yes |
| EI-07 | Safepay | Card top-up of professional wallets only | P2 |
| EI-08 | Bank transfer | Staff compare the reference with the bank record | Yes |
| EI-09 | Email | Verification and reset messages; delivery checked with common Pakistani mailboxes | Yes |
| EI-10 | Push notifications | Firebase Cloud Messaging with a trusted sender | Production |
| EI-11 | Support contact | Phone or WhatsApp number set by an administrator, never a personal number in code | Yes |
| EI-12 | Speech-to-text | Only if FR-CUS-016 is approved; cost and Urdu accuracy to be tested | P2 |
| EI-13 | Customer payment provider | Only if FR-SYS-044 is approved | P2 |

### 14.3 Infrastructure by stage

The confirmed decision is to stay on the Firebase free (Spark) plan during development and testing, then move to a suitable paid (Blaze) plan when preparing for production. **No paid subscription is required for development.** The free-plan limits below come from the December 2026 technical assessment and shall be rechecked before relying on them.

| Need | Development and testing: free plan | Production: paid plan |
|---|---|---|
| Database | 50,000 reads, 20,000 writes and 20,000 deletes a day; 1 GiB stored | Pay by use, with a budget alert |
| Photos and voice notes | Small compressed samples with test data only, under the 1 MiB record limit | Private file storage with access rules |
| Identity documents | **Never stored.** Use invented samples, or inspection in person | Private storage only if approved in OD-29 |
| Business operations | Database transactions protected by Security Rules, tested in the local emulator | Trusted server functions for push sending, scheduled work and sensitive financial steps |
| Scheduled work | Checked when a user opens the record; staff queues | Scheduled jobs with monitoring |
| Push notifications | In-app messages; test pushes sent manually | Automatic sending with delivery record |
| Backup | Manual export of test data if needed | Daily backup and tested restore |
| Project | Separate development project | Separate production project under the owner's account |

These requirements work only in limited form on the free plan and need production infrastructure for real use: FR-CUS-014, FR-CUS-015, FR-CUS-036, FR-PRO-006, FR-PRO-007, FR-PRO-008, FR-PRO-023, FR-PRO-025, FR-PRO-026, FR-PRO-028, FR-ADM-009, FR-ADM-031, FR-SYS-026, FR-SYS-027, FR-SYS-031, FR-SYS-037, FR-SYS-040.

Moving to production shall need a checklist: owner-controlled account, billing with budget alerts, reviewed rules deployed, backups and restore proven, release signing, monitoring, and a cost estimate based on measured use. The architecture for this belongs in an updated SDA. Whether a pilot with real customers counts as production is OD-21.

## 15. Security and privacy requirements

Measurable controls are in Section 16 (`NFR-SEC`, `NFR-PRI`). This section states who may access what.

### 15.1 Access to location

| Information | Unrelated professional | Matched professional, before booking | Selected professional, awaiting acceptance | Selected professional, after confirmation | Administrator |
|---|---|---|---|---|---|
| Request exists | No | Yes | Yes | Yes | With permission |
| Area name, rounded position, distance | No | Yes | Yes | Yes | With permission |
| House, street, landmark, exact pin | **No** | **No** | **No** | Yes, until the retention period ends | With permission; logged |
| Customer's contact number | No | No | No | Yes, until the retention period ends | With permission; logged |

1. These limits shall be enforced by the database. Hiding a field on the screen is not enough.
2. If a booking is declined or cancelled, access to the exact address ends immediately.
3. Phone location is requested only when the user taps an action that needs it. The app shall not ask for background location.
4. Customers shall be warned not to type a full address into the description. Staff may edit a description that contains one.

### 15.2 Access to other sensitive information

| Information | Who may read it |
|---|---|
| Identity evidence and check results | The professional, and staff with verification permission |
| Trade approval, check types and dates | Public |
| Quotation content | Its author, the request owner, authorised staff |
| Chat | Participants; authorised staff for a stated reason |
| Request and job photos | Matched professionals (request photos only), booking parties, authorised staff |
| Dispute statements and evidence | Booking parties, dispute staff |
| Internal dispute notes | Dispute staff only |
| Wallet and ledger | The owner, finance staff |
| Audit log | Super administrators, read only |

### 15.3 Threats that must be tested

Reading another customer's address; quoting without trade approval; self-approval; changing price, commission or ratings from a modified app; two simultaneous selections; crediting a top-up twice; reading identity evidence; using the app after suspension; and an administrator acting outside their role.

### 15.4 Verification by risk level

The levels below are **proposed** for approval under OD-24. Every level includes administrator approval.

| Level | Example trades | Required before approval |
|---|---|---|
| High | Electrician, AC technician, geyser and gas appliances | Identity, address, police certificate where lawful, practical assessment, relevant certificate or assessor sign-off, two references, supervised first jobs |
| Medium | Plumber, appliance repair, carpenter | Identity, address, police certificate where lawful, practical assessment, two references |
| Standard | Painter, cleaner, gardener | Identity, address, police certificate where lawful, two references, trial job |
| Not open | Childcare, medical care, security guards and other regulated work | Not offered without separate approval and legal review |

The public profile shall state exactly which checks were done. "Verified" shall not be used as a general guarantee of safety or quality.

## 16. Non-functional requirements

Targets marked "proposed" and all targets without earlier approval are confirmed when this SRS is approved. Version 1.1 identifiers keep their numbers.

### 16.1 Security

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-SEC-001 | All network traffic shall use TLS. | No clear-text request in a traffic capture of the main journeys | P0 | v1.1 |
| NFR-SEC-002 | Passwords, tokens and card data shall never be stored or logged by Hunar. | Zero findings in log and database inspection | P0 | v1.1 |
| NFR-SEC-003 | Verification and reset links shall be single-use and time-limited, and requests rate-limited. Any code used by Hunar shall expire within 10 minutes and allow at most 5 attempts. The start code is limited to 5 attempts and expires when work starts. | Reuse, expiry and sixth-attempt tests are refused | P0 | v1.1 |
| NFR-SEC-004 | Administrator access shall need a second factor enforced by the server and fail closed (subject to OD-27). | A correct password alone gives no administrator access in production | P0 | v1.1 |
| NFR-SEC-005 | Sensitive administrator actions shall be authorised by role on the server and logged. | Every action in the sensitive list has one log entry | P0 | v1.1 |
| NFR-SEC-006 | Every read and write shall be authorised by Firestore Security Rules or a trusted server function. Hiding a screen is not access control. | Each collection has allow and deny tests, including direct database access | P0 | v1.1 |
| NFR-SEC-007 | Registration, sign-in, requests, quotations, chat, tickets and disputes shall have abuse limits. | Documented limit per action; excess is refused | P1 | v1.1 |
| NFR-SEC-008 | Release builds shall be signed with owner-controlled keys. Debug signing blocks release. | Build check fails without the release key | P0 | v1.1 |
| NFR-SEC-009 | Dependencies shall be reviewed for known vulnerabilities before each release and monthly. | No unaccepted Critical or High finding at release | P1 | v1.1 |
| NFR-SEC-010 | An authorisation test suite shall cover cross-user access, role escalation, suspension, unapproved trades and location privacy. | 100% pass before every rules deployment | P0 | v1.1 |
| NFR-SEC-011 | The rules in production shall match a reviewed version in the repository. | Deployed and repository versions are identical at each release | P0 | New |
| NFR-SEC-012 | Requests from unrecognised app copies shall be rejected in production using app attestation. | A call without a valid attestation is refused | P1 | New |

### 16.2 Privacy

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-PRI-001 | Identity documents shall be private, encrypted in transit and at rest, and opened only by the owner and authorised staff through access that expires. | No public or guessable address; every staff view logged | P0 | v1.1 |
| NFR-PRI-002 | Exact addresses shall follow FR-SYS-009 and FR-SYS-010. | AT-10 passes at database level | P0 | v1.1 |
| NFR-PRI-003 | A professional's exact base location shall not be readable by other users. | Public data contains only an area or rounded position | P0 | v1.1 |
| NFR-PRI-004 | Any future live tracking shall need consent, a visible indicator and automatic stop. | Verified before release of FR-SYS-045 | P3 | v1.1 |
| NFR-PRI-005 | Chat and evidence shall be visible only to participants and to authorised staff for safety, dispute or legal reasons. | Third-party access refused; staff access logged | P0 | v1.1 |
| NFR-PRI-006 | A plain privacy notice shall state what is collected, why, who sees it and for how long. | Notice matches actual behaviour; available before registration | P0 | v1.1 |
| NFR-PRI-007 | Logs and analytics shall exclude passwords, codes, CNIC data, exact addresses and chat content. | Zero findings in a sample inspection | P0 | v1.1 |
| NFR-PRI-008 | Approximate locations shall be rounded so that they cannot identify a house. | Shared position is accurate to no better than about 500 metres (proposed) | P0 | New |
| NFR-PRI-009 | Personal data shall be deleted or anonymised after its retention period. | Schedule approved (OD-09) and checked quarterly | P1 | New |

### 16.3 Data and financial integrity

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-DATA-001 | Booking and financial records shall not be silently edited. Corrections are new entries. | Update and delete of ledger entries refused | P0 | v1.1 |
| NFR-DATA-002 | Sensitive records shall carry actor, time, old state, new state and reason. | 100% of sampled records complete | P0 | v1.1 |
| NFR-DATA-003 | Production data shall be backed up daily, encrypted and restore-tested. | RPO 24 hours; RTO 8 hours; restore test before launch and quarterly | P0 | v1.1 |
| NFR-DATA-004 | Ratings shall equal the average of eligible visible reviews. | Weekly check finds zero differences | P0 | v1.1 |
| NFR-DATA-005 | Time-based rules shall use server time. | Changing the device clock has no effect | P0 | v1.1 |
| NFR-FIN-001 | Money shall be stored as whole paisa and never as floating-point values. | Invoice, commission and ledger agree to the paisa in 1,000 generated cases | P0 | New |
| NFR-FIN-002 | Wallet balances shall equal the sum of ledger entries. | Daily check in production; any difference raises an alert | P0 | New |
| NFR-FIN-003 | No financial record shall depend only on values calculated by a client. | Altered amounts are refused by rules or server functions | P0 | New |

### 16.4 Performance and scalability

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-PERF-001 | Home, search, requests, bookings and chat list shall load quickly on a mid-range Android phone. | 95% within 3 seconds on 4G and 8 seconds on slow 3G; loading state within 1 second | P0 | v1.1 |
| NFR-PERF-002 | Quotation, selection, acceptance, completion and dispute actions shall finish or show a clear error. | 95% within 5 seconds on 4G; repeated taps create one record | P0 | v1.1 |
| NFR-PERF-003 | Lists that can grow shall load in pages. | No unlimited query in the application | P0 | v1.1 |
| NFR-PERF-004 | Photos shall be compressed before upload, with progress and retry. | Target 500 KB or less per photo; retry succeeds after a dropped connection | P0 | v1.1 |
| NFR-PERF-005 | Future live tracking shall limit battery use. | Defined before FR-SYS-045 is scheduled | P3 | v1.1 |
| NFR-SCA-001 | The pilot shall operate within planned database use. | Reads and writes per completed job measured; alert at 70% of the daily limit or budget | P0 | New |
| NFR-REL-004 | The system shall support growth without redesign. | Load test for 10,000 users, 1,000 professionals and 500 concurrent sessions before any wider launch | P1 | v1.1 |

### 16.5 Availability and reliability

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-REL-001 | Selection, acceptance, commission and credits shall be atomic and safe to repeat. | 100 repeated or simultaneous attempts create one result | P0 | v1.1 |
| NFR-REL-002 | Failed actions shall be shown as failed. | Every main action tested offline and with a refused write | P0 | v1.1 |
| NFR-REL-003 | Core journeys shall be available, excluding announced maintenance. | 99.5% a month in production | P1 | v1.1 |
| NFR-REL-005 | Scheduled jobs shall be safe to repeat, monitored and alert on failure. | A failed job alerts staff within 15 minutes (production) | P1 | v1.1 |
| NFR-REL-006 | Interrupted connections shall not lose typed input or create duplicates. | Request form survives loss of connection and app restart | P0 | v1.1 |
| NFR-REL-007 | Selection shall work with the largest permitted number of quotations. | Tested with 1, 5 and 20 quotations against deployed rules | P0 | New |

### 16.6 Notifications, logging and errors

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-NOT-001 | Critical push notifications shall be timely. | 95% accepted by the provider within 60 seconds; delivery checked on at least 5 common phone models | P0 | New |
| NFR-NOT-002 | A failed critical notification shall be retried and shown to staff. The in-app message shall exist regardless. | 3 attempts, then a visible failure | P1 | New |
| NFR-AUD-001 | Audit entries shall be searchable and kept for the approved period. | Found by administrator, action, target and date | P0 | v1.1 |
| NFR-AUD-002 | Data problems shall be detected. | Daily check for duplicate credits, unexpected negative balances, two active bookings and ineligible reviews | P1 | v1.1 |
| NFR-LOG-001 | Crashes and critical failures shall be reported to the team without personal data. | Crash-free sessions at least 99.5% in the pilot | P0 | New |
| NFR-ERR-001 | Errors shall say what happened and what to do, in plain words. | No code or technical trace shown to users | P0 | New |

### 16.7 Usability, accessibility and localisation

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-USE-001 | A first-time customer shall be able to publish a request without help. | At least 8 of 10 test users succeed within 3 minutes, including at least 5 with low technical confidence | P0 | v1.1 |
| NFR-USE-002 | Every data screen shall have loading, empty, error and retry states. | Checked for each screen | P0 | v1.1 |
| NFR-USE-003 | The same terms shall be used across all areas of the app. | Terms match Section 5 | P1 | v1.1 |
| NFR-ACC-001 | Screens shall remain usable at 200% text size, with touch targets of at least 44 by 44 logical pixels. | No essential action hidden on main journeys | P1 | v1.1 |
| NFR-ACC-002 | Colour shall never be the only signal, and contrast shall meet WCAG 2.1 AA. | Audit of main journeys passes | P1 | v1.1 |
| NFR-ACC-003 | Interactive elements shall have screen-reader labels. | Main journeys completed with TalkBack | P1 | v1.1 |
| NFR-LOC-001 | Users shall be able to enter and read English, Urdu script and Roman Urdu in all free-text fields. | Text stored and shown unchanged; mixed-direction text is readable | P0 | New |
| NFR-LOC-002 | The interface shall be available in English and Urdu, with text held outside the code. Order and date of release depend on OD-14. | 100% of strings translated and reviewed by a fluent speaker | P1 | New |
| NFR-LOC-003 | Guided suggestions shall be measured in each language form. | Correct trade in the top three for at least 80% of 150 real descriptions, 50 in each form (proposed) | P0 | New |

### 16.8 Compatibility and maintainability

| ID | Requirement | Measure | Priority | Source |
|---|---|---|---|---|
| NFR-COMP-001 | The app shall be tested on the approved Android range, including low-cost phones. iOS is not claimed until built, signed and tested. | Main journeys pass on at least 5 device models | P0 | v1.1 |
| NFR-COMP-002 | Layouts shall suit small and large phones and the open keyboard. | No hidden essential action at 360 pixels wide | P0 | v1.1 |
| NFR-MAIN-001 | Business rules shall be implemented once or in shared, tested modules. | Status and commission rules in app and database agree in tests | P1 | v1.1 |
| NFR-MAIN-002 | Analysis, tests and rules tests shall run automatically before merging and before any published build. | A failing test blocks the build | P0 | v1.1 |
| NFR-MAIN-003 | Development and production shall use separate Firebase projects and settings. | No production data in development; no secret in the repository | P0 | v1.1 |
| NFR-MAIN-004 | Unused legacy code shall be removed or archived through an approved clean-up. | No unused backend or prototype in the release build | P2 | v1.1 |

## 17. Constraints and assumptions

### 17.1 Constraints

| ID | Constraint |
|---|---|
| CON-01 | The current Flutter and Firebase application is the base. It is improved, not rebuilt. |
| CON-02 | Development and testing use the free plan, which has no file storage, server functions, scheduled jobs or managed backups. |
| CON-03 | On the free plan, Security Rules are the only server-side control. They limit how many records one operation can check, which affects selection with many quotations. |
| CON-04 | Hunar does not receive customers' payments in the pilot. |
| CON-05 | A small team operates the pilot, so staff queues are used instead of complex automation. |
| CON-06 | Many users have mid-range or low-cost Android phones, prepaid data, unstable connections and limited experience with forms. |
| CON-07 | Building and testing for iOS requires macOS and an Apple developer account. |

### 17.2 Assumptions

ASM-01 to ASM-07 and ASM-09 continue from version 1.1, with these changes.

| ID | Assumption | Status |
|---|---|---|
| ASM-01 | Users have an email address they can open | Must be tested; many professionals may rely on phone numbers and WhatsApp |
| ASM-02 | Professionals can provide identity evidence | Continues; method under OD-29 |
| ASM-03 | The owner controls backend, email, map, bank, store and signing accounts | Continues |
| ASM-04 | Safepay will be available for top-ups | Deferred with FR-SYS-043 |
| ASM-05 | Bank transfers go to an owner-controlled account | Continues |
| ASM-06 | Map services may lawfully be used at pilot scale | To be confirmed |
| ASM-07 | Staff are available for verification, triage, top-ups and disputes | Hours under OD-13 |
| ASM-08 | Service geography | Now Islamabad and Rawalpindi; exact areas under OD-04 |
| ASM-09 | The current application is the implementation base | Continues |
| ASM-10 | Demo data is separate and labelled | Continues |
| ASM-11 | Customers will give a start code and confirm completion | New; to be measured in the pilot |
| ASM-12 | Keyword suggestions are accurate enough to help | New; measured by NFR-LOC-003 |

## 18. Dependencies

| ID | Dependency | Needed for | Owner |
|---|---|---|---|
| DEP-01 | Decisions marked "Pilot" in Section 22 | Finalising P0 | Project owner |
| DEP-02 | Updated SDA after this SRS is approved | Data changes, rules and server functions | Technical lead |
| DEP-03 | Owner-controlled Firebase projects | Development and production | Project owner |
| DEP-04 | Paid plan | File storage, push sending, schedules, backups | Project owner |
| DEP-05 | Android signing key and store account | Any public release | Project owner |
| DEP-06 | Trade assessors and verification staff | Trade approval | Operations |
| DEP-07 | Legal review of privacy, CNIC handling, police checks, disputes and invoices | Pilot and production | Project owner |
| DEP-08 | Urdu and Roman Urdu keywords and reviewers | Guided requests | Operations |
| DEP-09 | Map and address provider terms | Location features | Technical lead |
| DEP-10 | Firestore emulator and Flutter test environment in automated checks | Quality gate | Technical lead |
| DEP-11 | Gas-safety training and legal advice | Any gas or geyser service | Operations |

## 19. Acceptance criteria

Each functional requirement has its own criteria in Section 9. The tests below check complete journeys.

| ID | Test | Given | When | Then |
|---|---|---|---|---|
| AT-01 | Registration and email verification | A guest with a new email, | registers as a customer or professional and follows the emailed link, | one account is created, protected actions work only after verification, and a reused link fails. |
| AT-02 | Session, password, profile and deletion | A verified user, | signs out and in, edits the profile, resets the password and requests deletion, | the session restores to the correct role, changes persist, the old password fails, and the deleted account cannot sign in. |
| AT-03 | Categories | An administrator with the category permission, | activates one category and deactivates another, | the customer app reflects both without an update, and past bookings stay readable. |
| AT-04 | Manual request | A verified customer, | selects Plumbing, then "Leaking pipe", and completes the request, | one open request is created with all required fields, and a missing category or past time is refused. |
| AT-05 | Guided request | A customer enters "bathroom ke neeche se pani leak ho raha hai", the Urdu-script equivalent, and an English equivalent, | the system suggests categories, | no request is published until the customer confirms or corrects the category; "Not sure" goes to triage and reaches no professional. |
| AT-06 | Trade verification display | A professional approved as Painter with an Electrician application pending, | a customer opens the profile, | only Painter is shown as verified, with check types and dates. |
| AT-07 | Access to media | A photo attached to a request, a chat and a dispute, | each is opened by an entitled user and by an unrelated signed-in user with the exact address, | entitled users can view it; the unrelated user is refused. |
| AT-08 | Price guidance | Guidance set for Plumbing and none for Carpentry, | a customer creates a request in each, leaving the budget blank, | Plumbing shows the configured range, Carpentry shows none, and both can be published. |
| AT-09 | Edit, extension and expiry | An open request, | the customer edits it, extends it once, tries again, and the period ends, | quoting professionals are told of the edit, the second extension is refused, and a later quotation is refused on server time. |
| AT-10 | Location privacy | One matched, one unmatched and one selected professional, | each reads the stored request before and after booking confirmation, | matched sees only the approximate area, unmatched is refused, and selected sees the exact address only after confirmation and until the retention period ends. |
| AT-11 | Matching | A test set of 20 professionals with varied trades, areas, hours, status and missing pins, | a request is published, | the matched list equals the expected list, the order is repeatable, and an unanswered request reaches the staff queue. |
| AT-12 | Itemised quotations | Three professionals quote on one request, | the customer compares and another professional tries to read a competitor's quotation, | totals equal their items, all comparison fields appear, and the competitor is refused. |
| AT-13 | Edit, withdraw and counteroffer | An active quotation, | the professional edits it, the customer counters, and the professional accepts, | the agreed amount changes only on acceptance, and a withdrawn quotation cannot be selected. |
| AT-14 | Selection and acceptance | A request with 1, 5 and 20 quotations, | the customer selects twice at the same moment and the professional accepts, | one booking exists, commission is reserved once, and a wallet shortfall leaves the booking unaccepted. |
| AT-15 | Decline and recovery | Three quotations with the first selected, | the professional declines, | the customer can select another, reopen or cancel without re-entering details; the first booking record is kept as Declined with no commission. |
| AT-16 | Start of work | A confirmed booking, | the professional sets On the way, enters a wrong code, then the right one, | the job starts only with the right code, times are recorded, and five wrong attempts lock entry. |
| AT-17 | Additional charges and parts | A job in progress quoted at Rs 5,000, | the professional proposes Rs 1,500 for a part and the customer rejects it, then approves a Rs 1,000 option, | the total becomes Rs 6,000 and the rejected item appears nowhere on the invoice. |
| AT-18 | Completion | A job in progress, | the professional submits completion without a photo, then with one; the customer confirms, | the first attempt is refused, commission is deducted only after confirmation, and an unconfirmed job reaches the staff queue. |
| AT-19 | Invoice, payment and job record | A completed job, | the customer opens the invoice, records payment, and later opens the history, | the total matches approved items, the payment is labelled a declaration, no wallet changes, and the full record opens. |
| AT-20 | Status accuracy | Bookings ended by completion, cancellation, decline and dispute, | each party opens list, detail and history, | all views show the same correct status, and every transition absent from Section 11.17 is refused. |
| AT-21 | Reschedule and cancel | A confirmed booking, | one party proposes a new time and the other accepts; later one cancels with a reason, | the time changes only on acceptance, the reserve is released once, and reason and actor are stored. |
| AT-22 | No-show | A confirmed booking whose agreed time and grace period have passed, | the customer reports a no-show, | commission charged is zero, the customer can reopen the request at once, and the professional can contest the reliability record. |
| AT-23 | Dispute | A completed job within the dispute window and one outside it, | the customer disputes each with photos, | the first opens a case with professional response, decision, reason, remedy and correct final status; the second is refused and directed to support. |
| AT-24 | Reviews | A completed booking and a booking completed after a dispute, | the customer reviews each twice, | one review per booking is accepted, no star is preselected, and the average is correct. |
| AT-25 | Book again | A completed job, | the customer taps Book again, | service and address are prefilled, and an unavailable or suspended professional cannot receive the request. |
| AT-26 | Notifications and failures | Critical events with the app open, closed and offline, | each event occurs, | the right person receives one notification, a tap opens the right screen, nothing changes screen without a tap, and failures never show success. |
| AT-27 | Professional profile | A professional in draft, | saves over two sessions and uploads portfolio photos, | data persists, missing items are listed, and invalid files are refused. |
| AT-28 | Verification by trade | A professional approved as Painter, | applies for Electrician and tries to quote on an electrical request at database level, | the quotation is refused until that trade is approved, and each decision shows reviewer, checks and reason. |
| AT-29 | Wallet and earnings | A professional with top-ups, reserves and deductions, | two administrators approve the same transfer together, | the wallet is credited once, balances equal the ledger, and earnings equal completed invoices. |
| AT-30 | Registration fee | Fee settings changed from disabled to Rs X for one category with a future effective date and a pilot waiver, | professionals register before and after that date, | each keeps the terms in force at submission, waived professionals are not charged, and history shows every change. |
| AT-31 | Commission and configuration | A booking accepted at 5% with labour Rs 10,000 and materials Rs 4,000, | the rate is changed, then the job completes, | commission is Rs 500.00 for that booking; the new rate applies only to later acceptances; out-of-limit values are refused. |
| AT-32 | Administrator access and audit | Two administrators with different modules, | each attempts allowed and forbidden actions, then tries to edit the audit log, | forbidden actions and log edits are refused, and allowed actions are logged with reason. |
| AT-33 | Chat, reports and support | A customer, a quoting professional and an outsider, | they use chat before and after the quotation, block, report and open a ticket, | chat follows BR-012, the outsider is refused, a blocked user cannot send, and ticket replies are visible to the owner. |
| AT-34 | Reports | 600 requests in the test database, | an administrator opens and exports the report, | counts equal the source records and the export equals the screen. |
| AT-35 | Suspension | A signed-in professional with one suspended trade, then a fully suspended account, | each tries to quote, | the suspended trade is refused while others work; full suspension blocks all transactions and keeps financial records. |
| AT-36 | Self-dealing | One account holding a request, | tries to quote on, accept or review it, | every attempt is refused by the database. |

### 19.1 Release acceptance for the pilot

The P0 release is accepted only when:

1. Every P0 functional requirement passes its criteria, or the owner has approved a written exception.
2. AT-01 to AT-36 pass, except parts that cover only P1 to P3 functions.
3. Every P0 item in Section 16 has been measured.
4. Security Rules tests pass against the exact version to be deployed.
5. The complete journey passes on at least five physical Android phones, one on a slow connection.
6. Every decision marked "Pilot" in Section 22 is recorded.
7. No Critical or High defect is open.

## 20. Requirement traceability matrix

### 20.1 Requirements to source, workflow, rule and test

| Requirement | Priority | Basis | Version 1.1 source | Workflow | Business rules | Test |
|---|---|---|---|---|---|---|
| FR-CUS-001 | P0 | v1.1 | FR-AUTH-001 | WF-01 | BR-002 | AT-01 |
| FR-CUS-002 | P1 | v1.1 | FR-CUST-001 | WF-01 | BR-023 | AT-02 |
| FR-CUS-003 | P1 | v1.1 | FR-CUST-002 | WF-02 | BR-023 | AT-10 |
| FR-CUS-004 | P1 | v1.1 | FR-CUST-003 | WF-02 | BR-026 | AT-35 |
| FR-CUS-005 | P0 | v1.1 | FR-CAT-003 | WF-02 | BR-001 | AT-03 |
| FR-CUS-006 | P1 | v1.1 | FR-CUST-004, FR-CUST-005, FR-MAP-003, FR-MAP-004 | WF-04 | BR-005 | AT-11 |
| FR-CUS-007 | P0 | Confirmed decision | FR-CUST-006 | WF-05 | BR-030 | AT-06 |
| FR-CUS-008 | P0 | Confirmed decision | — | WF-02, WF-03 | BR-029 | AT-04 |
| FR-CUS-009 | P0 | Confirmed decision | FR-REQ-001 | WF-02 | BR-029 | AT-04 |
| FR-CUS-010 | P0 | Confirmed decision | — | WF-03 | BR-029 | AT-05 |
| FR-CUS-011 | P0 | Confirmed decision | — | WF-03 | BR-029 | AT-05 |
| FR-CUS-012 | P0 | Confirmed decision | — | WF-03 | BR-029 | AT-05 |
| FR-CUS-013 | P0 | v1.1 | FR-REQ-002, FR-MAP-002 | WF-02 | BR-023 | AT-04 |
| FR-CUS-014 | P0 | Confirmed decision | FR-REQ-003 | WF-02 | BR-034 | AT-07 |
| FR-CUS-015 | P1 | Confirmed decision | — | WF-03 | BR-034 | AT-07 |
| FR-CUS-016 | P2 | Confirmed decision | — | WF-03 | BR-029 | AT-05 |
| FR-CUS-017 | P0 | Proposed | FR-CAT-006 | WF-02 | BR-035 | AT-08 |
| FR-CUS-018 | P0 | Confirmed decision | FR-REQ-004 | WF-02 | BR-008, BR-023 | AT-10 |
| FR-CUS-019 | P0 | v1.1 | FR-REQ-005, FR-BID-010 | WF-05 | BR-009 | AT-09 |
| FR-CUS-020 | P0 | v1.1 | FR-REQ-007, FR-CUST-007, FR-BOOK-008 | WF-12 | BR-036 | AT-20 |
| FR-CUS-021 | P0 | Confirmed decision | FR-BID-005 | WF-05 | BR-007 | AT-12 |
| FR-CUS-022 | P1 | v1.1 | FR-BID-006 | WF-05 | BR-010 | AT-13 |
| FR-CUS-023 | P0 | v1.1 | FR-BID-008 | WF-06 | BR-006, BR-011 | AT-14 |
| FR-CUS-024 | P0 | Proposed | — | WF-06 | BR-031 | AT-15 |
| FR-CUS-025 | P0 | Confirmed decision | FR-BOOK-003 | WF-12 | BR-031 | AT-15 |
| FR-CUS-026 | P0 | v1.1 | FR-BOOK-004, FR-BOOK-006 | WF-06 | BR-036 | AT-16 |
| FR-CUS-027 | P0 | Confirmed decision | — | WF-07 | BR-032 | AT-16 |
| FR-CUS-028 | P0 | Confirmed decision | — | WF-08 | BR-033 | AT-17 |
| FR-CUS-029 | P0 | Confirmed decision | FR-DISP-002 | WF-09 | BR-020 | AT-18 |
| FR-CUS-030 | P1 | Proposed | — | WF-09 | BR-020 | AT-18 |
| FR-CUS-031 | P0 | Confirmed decision | — | WF-10 | BR-033 | AT-19 |
| FR-CUS-032 | P0 | Confirmed decision | FR-DISP-002 | WF-10 | BR-014 | AT-19 |
| FR-CUS-033 | P1 | v1.1 | — | WF-12 | BR-037 | AT-21 |
| FR-CUS-034 | P0 | v1.1 | FR-BOOK-007 | WF-12 | BR-037 | AT-21 |
| FR-CUS-035 | P0 | Confirmed decision | — | WF-12, WF-13 | BR-038 | AT-22 |
| FR-CUS-036 | P0 | Confirmed decision | FR-DISP-003, FR-DISP-007 | WF-13 | BR-021, BR-038 | AT-23 |
| FR-CUS-037 | P0 | Confirmed decision | — | WF-13 | BR-038 | AT-23 |
| FR-CUS-038 | P0 | v1.1 | FR-REV-002 | WF-11 | BR-022 | AT-24 |
| FR-CUS-039 | P1 | Confirmed decision | — | WF-02 | BR-029 | AT-25 |
| FR-CUS-040 | P0 | Confirmed decision | FR-CUST-007, FR-BOOK-008 | WF-10 | BR-034 | AT-19 |
| FR-CUS-041 | P1 | v1.1 | FR-CUST-008, FR-NOTIF-005 | WF-15 | BR-039 | AT-26 |
| FR-CUS-042 | P2 | Confirmed decision | — | — | BR-034 | To be defined when scheduled |
| FR-CUS-043 | P2 | Confirmed decision | — | — | BR-039 | To be defined when scheduled |
| FR-CUS-044 | P3 | Confirmed decision | — | — | BR-040 | To be defined when scheduled |
| FR-PRO-001 | P0 | v1.1 | FR-AUTH-002 | WF-14 | BR-003 | AT-01 |
| FR-PRO-002 | P0 | v1.1 | FR-PROF-001, FR-PROF-004 | WF-14 | BR-003 | AT-27 |
| FR-PRO-003 | P0 | Confirmed decision | FR-PROF-001, FR-MAP-004 | WF-14 | BR-023 | AT-11 |
| FR-PRO-004 | P0 | Confirmed decision | FR-PROF-002, FR-CAT-004 | WF-14 | BR-030 | AT-28 |
| FR-PRO-005 | P1 | v1.1 | FR-PROF-003 | WF-14 | BR-035 | AT-27 |
| FR-PRO-006 | P1 | v1.1 | FR-PROF-004 | WF-14 | BR-034 | AT-27 |
| FR-PRO-007 | P0 | v1.1 | FR-VERIF-001 | WF-14 | BR-003, BR-004 | AT-28 |
| FR-PRO-008 | P0 | Confirmed decision | — | WF-14 | BR-030 | AT-28 |
| FR-PRO-009 | P0 | v1.1 | FR-VERIF-003, FR-VERIF-006 | WF-14 | BR-003, BR-030 | AT-28 |
| FR-PRO-010 | P0 | Confirmed decision | — | WF-14 | BR-030 | AT-28 |
| FR-PRO-011 | P0 | v1.1 | FR-PROF-005 | WF-04 | BR-005 | AT-11 |
| FR-PRO-012 | P1 | Confirmed decision | FR-PROF-005 | WF-04 | BR-005 | AT-11 |
| FR-PRO-013 | P0 | Confirmed decision | FR-PROF-006, FR-BID-001 | WF-04 | BR-005, BR-023 | AT-10 |
| FR-PRO-014 | P1 | v1.1 | — | WF-04 | BR-005 | AT-11 |
| FR-PRO-015 | P0 | Confirmed decision | FR-BID-002 | WF-05 | BR-033 | AT-12 |
| FR-PRO-016 | P0 | Proposed | — | WF-05, WF-08 | BR-033 | AT-17 |
| FR-PRO-017 | P0 | v1.1 | FR-BID-003 | WF-05 | BR-005 | AT-13 |
| FR-PRO-018 | P1 | v1.1 | FR-BID-007 | WF-05 | BR-010 | AT-13 |
| FR-PRO-019 | P0 | v1.1 | FR-BOOK-002, FR-COMM-004, FR-WALLET-006 | WF-06 | BR-011, BR-013 | AT-14 |
| FR-PRO-020 | P0 | Confirmed decision | FR-BOOK-003 | WF-12 | BR-031 | AT-15 |
| FR-PRO-021 | P0 | Confirmed decision | FR-MAP-005, FR-MAP-008 | WF-06 | BR-023 | AT-10 |
| FR-PRO-022 | P0 | v1.1 | FR-BOOK-005, FR-PROF-007 | WF-07 | BR-036 | AT-16 |
| FR-PRO-023 | P0 | Confirmed decision | — | WF-07 | BR-032 | AT-16 |
| FR-PRO-024 | P0 | Confirmed decision | — | WF-08 | BR-033 | AT-17 |
| FR-PRO-025 | P0 | Confirmed decision | — | WF-08 | BR-034 | AT-17 |
| FR-PRO-026 | P0 | Confirmed decision | FR-DISP-001 | WF-09 | BR-020 | AT-18 |
| FR-PRO-027 | P0 | v1.1 | FR-BOOK-007 | WF-12 | BR-037 | AT-21 |
| FR-PRO-028 | P0 | Confirmed decision | — | WF-13 | BR-038 | AT-23 |
| FR-PRO-029 | P0 | v1.1 | FR-PROF-008 | WF-10 | BR-014 | AT-29 |
| FR-PRO-030 | P0 | v1.1 | FR-WALLET-001, FR-WALLET-002 | WF-10 | BR-018 | AT-29 |
| FR-PRO-031 | P0 | v1.1 | FR-WALLET-003, FR-WALLET-006 | WF-10 | BR-017, BR-018 | AT-29 |
| FR-PRO-032 | P0 | Confirmed decision | — | WF-14 | BR-041 | AT-30 |
| FR-PRO-033 | P1 | v1.1 | FR-REV-003 | WF-11 | BR-022 | AT-24 |
| FR-PRO-034 | P2 | v1.1 | FR-REV-004 | WF-11 | BR-022 | To be defined when scheduled |
| FR-PRO-035 | P1 | v1.1 | FR-PROF-007 | WF-10 | BR-023 | AT-20 |
| FR-PRO-036 | P0 | v1.1 | — | WF-04 | BR-003 | AT-29 |
| FR-PRO-037 | P3 | Proposed | — | — | BR-040 | To be defined when scheduled |
| FR-ADM-001 | P0 | v1.1 | FR-ADMIN-001 | WF-15 | BR-025 | AT-32 |
| FR-ADM-002 | P0 | v1.1 | FR-ADMIN-002 | WF-15 | BR-025 | AT-34 |
| FR-ADM-003 | P0 | v1.1 | FR-ADMIN-003 | WF-15 | BR-026 | AT-35 |
| FR-ADM-004 | P0 | Confirmed decision | FR-ADMIN-004, FR-VERIF-007 | WF-15 | BR-026, BR-030 | AT-35 |
| FR-ADM-005 | P0 | Confirmed decision | FR-VERIF-004, FR-ADMIN-005 | WF-14 | BR-030 | AT-28 |
| FR-ADM-006 | P0 | v1.1 | FR-VERIF-005, FR-VERIF-006 | WF-14 | BR-003, BR-025 | AT-28 |
| FR-ADM-007 | P0 | Confirmed decision | FR-VERIF-005 | WF-14 | BR-030 | AT-28 |
| FR-ADM-008 | P1 | Confirmed decision | — | WF-15 | BR-030 | AT-28 |
| FR-ADM-009 | P1 | Proposed | — | WF-14 | BR-030 | AT-28 |
| FR-ADM-010 | P0 | v1.1 | FR-CAT-001, FR-CAT-002, FR-CAT-006 | WF-15 | BR-001 | AT-03 |
| FR-ADM-011 | P0 | v1.1 | FR-CAT-005 | WF-15 | BR-001 | AT-03 |
| FR-ADM-012 | P0 | Confirmed decision | FR-CAT-006 | WF-15 | BR-035 | AT-08 |
| FR-ADM-013 | P1 | Confirmed decision | — | WF-15 | BR-029 | AT-05 |
| FR-ADM-014 | P0 | Confirmed decision | — | WF-03 | BR-029 | AT-05 |
| FR-ADM-015 | P0 | Proposed | — | WF-04 | BR-042 | AT-11 |
| FR-ADM-016 | P0 | v1.1 | FR-ADMIN-006 | WF-12 | BR-025 | AT-32 |
| FR-ADM-017 | P1 | Confirmed decision | — | WF-12 | BR-031 | AT-15 |
| FR-ADM-018 | P0 | Confirmed decision | — | WF-15 | BR-041 | AT-30 |
| FR-ADM-019 | P0 | Confirmed decision | — | WF-15 | BR-041 | AT-30 |
| FR-ADM-020 | P0 | v1.1 | FR-COMM-001, FR-CONFIG-002 | WF-15 | BR-015, BR-043 | AT-31 |
| FR-ADM-021 | P0 | v1.1 | FR-COMM-007, FR-REPORT-003 | WF-10 | BR-016, BR-018 | AT-29 |
| FR-ADM-022 | P0 | v1.1 | FR-WALLET-004 | WF-10 | BR-017, BR-018 | AT-29 |
| FR-ADM-023 | P1 | v1.1 | FR-WALLET-007 | WF-13 | BR-018 | AT-29 |
| FR-ADM-024 | P0 | Confirmed decision | FR-DISP-005, FR-ADMIN-007 | WF-13 | BR-025, BR-038 | AT-23 |
| FR-ADM-025 | P0 | Confirmed decision | FR-DISP-006, FR-ADMIN-007 | WF-13 | BR-038 | AT-23 |
| FR-ADM-026 | P0 | Confirmed decision | — | WF-13 | BR-038 | AT-23 |
| FR-ADM-027 | P0 | Confirmed decision | — | WF-13 | BR-014, BR-038 | AT-22 |
| FR-ADM-028 | P0 | v1.1 | FR-SUPPORT-003 | WF-15 | BR-025 | AT-33 |
| FR-ADM-029 | P1 | v1.1 | FR-ADMIN-008, FR-SUPPORT-005, FR-REV-005 | WF-15 | BR-022, BR-025 | AT-33 |
| FR-ADM-030 | P1 | v1.1 | FR-CONFIG-004, FR-NOTIF-004 | WF-15 | BR-039 | AT-26 |
| FR-ADM-031 | P1 | Confirmed decision | — | WF-15 | BR-039 | AT-26 |
| FR-ADM-032 | P0 | Confirmed decision | FR-CONFIG-001, FR-CONFIG-006 | WF-15 | BR-043 | AT-31 |
| FR-ADM-033 | P1 | v1.1 | FR-CONFIG-003 | WF-15 | BR-027 | AT-32 |
| FR-ADM-034 | P1 | v1.1 | FR-CONFIG-005, FR-SUPPORT-006 | WF-15 | BR-043 | AT-31 |
| FR-ADM-035 | P0 | v1.1 | FR-ADMIN-009 | WF-15 | BR-025 | AT-32 |
| FR-ADM-036 | P0 | v1.1 | FR-ADMIN-010 | WF-15 | BR-025 | AT-32 |
| FR-ADM-037 | P1 | v1.1 | FR-REPORT-001, FR-REPORT-002, FR-REPORT-004, FR-REPORT-006 | WF-15 | BR-036 | AT-34 |
| FR-ADM-038 | P1 | v1.1 | FR-REPORT-005 | WF-15 | BR-025 | AT-34 |
| FR-ADM-039 | P0 | Proposed | — | WF-06, WF-09 | BR-020, BR-031 | AT-18 |
| FR-SYS-001 | P0 | v1.1 | FR-AUTH-003, FR-AUTH-004 | WF-01 | BR-002 | AT-01 |
| FR-SYS-002 | P0 | v1.1 | FR-AUTH-005, FR-AUTH-006, FR-AUTH-008 | WF-01 | BR-026 | AT-02 |
| FR-SYS-003 | P0 | v1.1 | FR-AUTH-007, FR-AUTH-009 | WF-01 | BR-002 | AT-02 |
| FR-SYS-004 | P1 | v1.1 | FR-AUTH-010 | WF-01 | BR-026 | AT-02 |
| FR-SYS-005 | P0 | v1.1 | — | WF-05 | BR-028 | AT-36 |
| FR-SYS-006 | P0 | v1.1 | FR-CHAT-007 | WF-02 | BR-024 | AT-26 |
| FR-SYS-007 | P0 | Confirmed decision | FR-BID-001, FR-MAP-004 | WF-04 | BR-005, BR-042 | AT-11 |
| FR-SYS-008 | P1 | Confirmed decision | — | WF-04 | BR-042 | AT-11 |
| FR-SYS-009 | P0 | Confirmed decision | FR-REQ-008, FR-MAP-005 | WF-04 | BR-023 | AT-10 |
| FR-SYS-010 | P0 | Confirmed decision | FR-MAP-005 | WF-06 | BR-023 | AT-10 |
| FR-SYS-011 | P0 | v1.1 | FR-MAP-001 | WF-02 | BR-023 | AT-10 |
| FR-SYS-012 | P0 | v1.1 | FR-REQ-006, FR-BID-010 | WF-05 | BR-008 | AT-09 |
| FR-SYS-013 | P0 | v1.1 | FR-BID-004 | WF-05 | BR-007 | AT-12 |
| FR-SYS-014 | P0 | v1.1 | FR-BID-008, FR-BOOK-001 | WF-06 | BR-006, BR-031 | AT-14 |
| FR-SYS-015 | P0 | Confirmed decision | FR-BID-009 | WF-06 | BR-031 | AT-15 |
| FR-SYS-016 | P0 | Confirmed decision | — | WF-12 | BR-031 | AT-15 |
| FR-SYS-017 | P0 | Confirmed decision | FR-BOOK-005, FR-BOOK-008 | WF-06 | BR-036 | AT-20 |
| FR-SYS-018 | P0 | Confirmed decision | FR-BOOK-008 | WF-12 | BR-036 | AT-20 |
| FR-SYS-019 | P0 | v1.1 | FR-COMM-002 | WF-10 | BR-015 | AT-31 |
| FR-SYS-020 | P0 | v1.1 | FR-COMM-003 | WF-06 | BR-013 | AT-14 |
| FR-SYS-021 | P0 | v1.1 | FR-COMM-005 | WF-10 | BR-016 | AT-31 |
| FR-SYS-022 | P0 | v1.1 | FR-COMM-006 | WF-12 | BR-016 | AT-22 |
| FR-SYS-023 | P0 | v1.1 | FR-DISP-004 | WF-13 | BR-016 | AT-23 |
| FR-SYS-024 | P0 | v1.1 | FR-WALLET-005 | WF-10 | BR-018 | AT-29 |
| FR-SYS-025 | P0 | Confirmed decision | — | WF-10 | BR-033 | AT-19 |
| FR-SYS-026 | P0 | Confirmed decision | — | WF-10 | BR-034 | AT-19 |
| FR-SYS-027 | P0 | Confirmed decision | FR-CHAT-006 | WF-13 | BR-034 | AT-07 |
| FR-SYS-028 | P0 | Confirmed decision | — | WF-14 | BR-041 | AT-30 |
| FR-SYS-029 | P0 | Confirmed decision | — | WF-14 | BR-041 | AT-30 |
| FR-SYS-030 | P0 | v1.1 | FR-CHAT-001, FR-CHAT-002 | WF-05 | BR-012 | AT-33 |
| FR-SYS-031 | P1 | v1.1 | FR-CHAT-003, FR-CHAT-006 | WF-05 | BR-034 | AT-07 |
| FR-SYS-032 | P2 | v1.1 | FR-CHAT-004 | WF-05 | BR-012 | To be defined when scheduled |
| FR-SYS-033 | P1 | v1.1 | FR-CHAT-005, FR-SUPPORT-004 | WF-15 | BR-025 | AT-33 |
| FR-SYS-034 | P0 | Proposed | — | WF-06 | BR-023 | AT-10 |
| FR-SYS-035 | P1 | Proposed | — | WF-13 | BR-012 | AT-33 |
| FR-SYS-036 | P0 | v1.1 | FR-NOTIF-001, FR-NOTIF-003, FR-NOTIF-006 | WF-04 | BR-039 | AT-26 |
| FR-SYS-037 | P0 | v1.1 | FR-NOTIF-002, FR-NOTIF-003 | WF-04 | BR-039 | AT-26 |
| FR-SYS-038 | P0 | v1.1 | FR-REV-001, FR-REV-003, FR-REV-006 | WF-11 | BR-022 | AT-24 |
| FR-SYS-039 | P0 | v1.1 | FR-SUPPORT-001, FR-SUPPORT-002 | WF-15 | BR-025 | AT-33 |
| FR-SYS-040 | P0 | v1.1 | FR-VERIF-002 | WF-14 | BR-004 | AT-28 |
| FR-SYS-041 | P1 | Confirmed decision | — | WF-04 | BR-042 | AT-11 |
| FR-SYS-042 | P1 | Confirmed decision | — | WF-10 | BR-034 | AT-19 |
| FR-SYS-043 | P2 | v1.1 | FR-SAFEPAY-001, FR-SAFEPAY-002, FR-SAFEPAY-003, FR-SAFEPAY-004, FR-SAFEPAY-005, FR-SAFEPAY-006 | WF-10 | BR-017, BR-018 | To be defined when scheduled |
| FR-SYS-044 | P2 | Confirmed decision | — | WF-10 | BR-014 | To be defined when scheduled |
| FR-SYS-045 | P3 | v1.1 | FR-MAP-006, FR-MAP-007 | — | BR-023 | To be defined when scheduled |
| FR-SYS-046 | P3 | Confirmed decision | — | — | BR-040 | To be defined when scheduled |
| FR-SYS-047 | P3 | Confirmed decision | — | — | BR-040 | To be defined when scheduled |

### 20.2 Version 1.1 functional requirements to this version

All 147 version 1.1 requirements appear here. **None has been removed.** "Carried" keeps the meaning. "Changed" means a confirmed decision alters or extends it. "Combined" means several requirements became one. "Deferred" means planned after the first release.

| Version 1.1 | Title | This version | Treatment |
|---|---|---|---|
| FR-AUTH-001 | Register Customer Account | FR-CUS-001 | Carried |
| FR-AUTH-002 | Register Professional Account | FR-PRO-001 | Carried |
| FR-AUTH-003 | Verify Email Address (Link or Code, Server-Validated) | FR-SYS-001 | Combined |
| FR-AUTH-004 | Resend Email Verification | FR-SYS-001 | Combined |
| FR-AUTH-005 | Log In | FR-SYS-002 | Combined |
| FR-AUTH-006 | Log Out | FR-SYS-002 | Combined |
| FR-AUTH-007 | Reset Forgotten Password | FR-SYS-003 | Combined |
| FR-AUTH-008 | Session Persistence, Restore and Suspended-Account Gate | FR-SYS-002 | Combined |
| FR-AUTH-009 | Change Password While Signed In | FR-SYS-003 | Combined |
| FR-AUTH-010 | Account Deletion / Deactivation and Data Handling | FR-SYS-004 | Carried |
| FR-CUST-001 | View and Edit Customer Profile | FR-CUS-002 | Carried |
| FR-CUST-002 | Manage Saved Addresses | FR-CUS-003 | Carried |
| FR-CUST-003 | Manage Favourite Professionals | FR-CUS-004 | Carried |
| FR-CUST-004 | Browse Approved Professionals | FR-CUS-006 | Combined |
| FR-CUST-005 | Search and Filter Physical Service Categories and Professionals | FR-CUS-006 | Combined |
| FR-CUST-006 | View Professional Profile | FR-CUS-007 | Changed |
| FR-CUST-007 | View Booking and Request History (Including Done) | FR-CUS-020, FR-CUS-040 | Changed |
| FR-CUST-008 | Notification Preferences and Account Settings | FR-CUS-041 | Combined |
| FR-PROF-001 | Create Professional Profile | FR-PRO-002, FR-PRO-003 | Changed |
| FR-PROF-002 | Select Physical Skills / Categories (Multiple) | FR-PRO-004 | Changed |
| FR-PROF-003 | Define Services and Prices | FR-PRO-005 | Carried |
| FR-PROF-004 | Experience, Biography and Portfolio | FR-PRO-002, FR-PRO-006 | Combined |
| FR-PROF-005 | Availability and Working Hours | FR-PRO-011, FR-PRO-012 | Changed |
| FR-PROF-006 | View Eligible Service Requests | FR-PRO-013 | Changed |
| FR-PROF-007 | Manage Bookings and Jobs | FR-PRO-022, FR-PRO-035 | Combined |
| FR-PROF-008 | Earnings Summary | FR-PRO-029 | Carried |
| FR-VERIF-001 | Submit CNIC / Identity Documents | FR-PRO-007 | Carried |
| FR-VERIF-002 | Identity Document Privacy and Access Control | FR-SYS-040 | Carried |
| FR-VERIF-003 | Submit Profile and Documents for Review | FR-PRO-009 | Combined |
| FR-VERIF-004 | Administrator Review Queue | FR-ADM-005 | Changed |
| FR-VERIF-005 | Approve Professional | FR-ADM-006, FR-ADM-007 | Changed |
| FR-VERIF-006 | Reject Professional with Reason and Allow Resubmission | FR-PRO-009, FR-ADM-006 | Combined |
| FR-VERIF-007 | Suspend / Reinstate Professional and Enforce Eligibility | FR-ADM-004 | Changed |
| FR-CAT-001 | Administrator Creates Physical Service Category | FR-ADM-010 | Combined |
| FR-CAT-002 | Administrator Edits, Deactivates and Reorders Categories | FR-ADM-010 | Combined |
| FR-CAT-003 | Customer Browses Service Categories | FR-CUS-005 | Carried |
| FR-CAT-004 | Professional Selects from Live Administrator Categories | FR-PRO-004 | Changed |
| FR-CAT-005 | Physical-Services-Only Enforcement | FR-ADM-011 | Carried |
| FR-CAT-006 | Category Icons, Descriptions and Guide Prices | FR-CUS-017, FR-ADM-010, FR-ADM-012 | Changed |
| FR-REQ-001 | Create Request: Category and Description | FR-CUS-009 | Changed |
| FR-REQ-002 | Create Request: Location and Schedule Details | FR-CUS-013 | Combined |
| FR-REQ-003 | Request Photos and Attachments | FR-CUS-014 | Changed |
| FR-REQ-004 | Publish Request and Professional Visibility | FR-CUS-018 | Changed |
| FR-REQ-005 | Edit or Cancel Request Before Winner Selection | FR-CUS-019 | Combined |
| FR-REQ-006 | Request Expiry Handling | FR-SYS-012 | Combined |
| FR-REQ-007 | View Own Requests and Status | FR-CUS-020 | Combined |
| FR-REQ-008 | Request Detail and Privacy | FR-SYS-009 | Changed |
| FR-BID-001 | Eligible Professional Views Open Requests | FR-PRO-013, FR-SYS-007 | Changed |
| FR-BID-002 | Submit Bid | FR-PRO-015 | Changed |
| FR-BID-003 | Edit or Withdraw Bid Before Close | FR-PRO-017 | Carried |
| FR-BID-004 | Bid Visibility Rules | FR-SYS-013 | Carried |
| FR-BID-005 | Customer Compares Bids | FR-CUS-021 | Changed |
| FR-BID-006 | Counteroffer by Customer | FR-CUS-022 | Carried |
| FR-BID-007 | Professional Responds to Counteroffer | FR-PRO-018 | Carried |
| FR-BID-008 | Select One Winner Atomically | FR-CUS-023, FR-SYS-014 | Combined |
| FR-BID-009 | Reject or Expire Losing Bids | FR-SYS-015 | Changed |
| FR-BID-010 | Bid Duration Presets, Countdown, and One Extension | FR-CUS-019, FR-SYS-012 | Combined |
| FR-BOOK-001 | Booking Created Awaiting Professional Acceptance | FR-SYS-014 | Combined |
| FR-BOOK-002 | Professional Accepts Booking with Wallet/Commission-Reserve Check | FR-PRO-019 | Combined |
| FR-BOOK-003 | Professional Declines Booking | FR-CUS-025, FR-PRO-020 | Changed |
| FR-BOOK-004 | Confirmed Booking Detail | FR-CUS-026 | Combined |
| FR-BOOK-005 | Professional Updates Progress | FR-PRO-022, FR-SYS-017 | Changed |
| FR-BOOK-006 | Customer Tracks Booking Journey | FR-CUS-026 | Combined |
| FR-BOOK-007 | Cancellation Request Handling | FR-CUS-034, FR-PRO-027 | Carried |
| FR-BOOK-008 | Booking History and Status Mirroring | FR-CUS-020, FR-CUS-040, FR-SYS-017, FR-SYS-018 | Changed |
| FR-CHAT-001 | Chat Opens After Bid | FR-SYS-030 | Combined |
| FR-CHAT-002 | Send and Receive Text Messages in Real Time | FR-SYS-030 | Combined |
| FR-CHAT-003 | Media Attachments in Chat | FR-SYS-031 | Combined |
| FR-CHAT-004 | Read, Typing, and Presence Indicators | FR-SYS-032 | Deferred |
| FR-CHAT-005 | Block and Report in Chat | FR-SYS-033 | Combined |
| FR-CHAT-006 | Chat Access Control and Media Privacy | FR-SYS-027, FR-SYS-031 | Changed |
| FR-CHAT-007 | Chat Error Handling; No Demo Substitution | FR-SYS-006 | Carried |
| FR-MAP-001 | Location Permission and Privacy Consent | FR-SYS-011 | Carried |
| FR-MAP-002 | Customer Service-Location Selection | FR-CUS-013 | Combined |
| FR-MAP-003 | Map-Based Professional Discovery | FR-CUS-006 | Combined |
| FR-MAP-004 | Distance and Radius Filtering | FR-CUS-006, FR-PRO-003, FR-SYS-007 | Changed |
| FR-MAP-005 | Exact-Address Disclosure Rules | FR-PRO-021, FR-SYS-009, FR-SYS-010 | Changed |
| FR-MAP-006 | Live Tracking Start During Active Service | FR-SYS-045 | Deferred |
| FR-MAP-007 | Live Tracking Stop and Retention | FR-SYS-045 | Deferred |
| FR-MAP-008 | Route Guidance | FR-PRO-021 | Changed |
| FR-WALLET-001 | Professional Wallet Account and Balance View | FR-PRO-030 | Combined |
| FR-WALLET-002 | Transaction History and Auditable Ledger | FR-PRO-030 | Combined |
| FR-WALLET-003 | Bank-Transfer Top-Up Submission with Proof | FR-PRO-031 | Combined |
| FR-WALLET-004 | Administrator Verifies or Rejects Bank-Transfer Top-Up | FR-ADM-022 | Carried |
| FR-WALLET-005 | Balance Credit Exactly Once (Idempotency) | FR-SYS-024 | Carried |
| FR-WALLET-006 | Insufficient-Balance Handling | FR-PRO-019, FR-PRO-031 | Combined |
| FR-WALLET-007 | Administrator Wallet Inspection and Audited Adjustment | FR-ADM-023 | Carried |
| FR-SAFEPAY-001 | Initiate Card Top-Up | FR-SYS-043 | Combined, deferred |
| FR-SAFEPAY-002 | Hosted Checkout Redirect and Return | FR-SYS-043 | Combined, deferred |
| FR-SAFEPAY-003 | Webhook Verification and Idempotent Credit | FR-SYS-043 | Combined, deferred |
| FR-SAFEPAY-004 | Payment Failure, Cancellation, and Expiry Handling | FR-SYS-043 | Combined, deferred |
| FR-SAFEPAY-005 | Reconciliation and Administrator Verification View | FR-SYS-043 | Combined, deferred |
| FR-SAFEPAY-006 | Refund/Correction of Top-Up Errors (Open, Controlled Process) | FR-SYS-043 | Combined, deferred |
| FR-COMM-001 | Global Commission Rate Configuration (Initial 5%) | FR-ADM-020 | Combined |
| FR-COMM-002 | Commission Calculation Base (Agreed Service Charge) | FR-SYS-019 | Carried |
| FR-COMM-003 | Reserve Commission on Booking Acceptance | FR-SYS-020 | Carried |
| FR-COMM-004 | Block Acceptance on Insufficient Balance | FR-PRO-019 | Combined |
| FR-COMM-005 | Deduct Commission on Completion | FR-SYS-021 | Carried |
| FR-COMM-006 | Release Reserve on Valid Cancellation or Decline | FR-SYS-022 | Carried |
| FR-COMM-007 | Commission Records and Administrator Reporting | FR-ADM-021 | Combined |
| FR-DISP-001 | Professional Marks Completed (Immediate COMPLETED) | FR-PRO-026 | Changed |
| FR-DISP-002 | Customer Acknowledgement of Completion | FR-CUS-029, FR-CUS-032 | Changed |
| FR-DISP-003 | Raise Dispute Within 12-Hour Window, With Evidence | FR-CUS-036 | Changed |
| FR-DISP-004 | Commission Frozen (Stays Deducted) During Dispute | FR-SYS-023 | Carried |
| FR-DISP-005 | Administrator Reviews Dispute Evidence | FR-ADM-024 | Changed |
| FR-DISP-006 | Administrator Decides Dispute Outcome | FR-ADM-025 | Changed |
| FR-DISP-007 | Late Dispute Exception Handling (Open Decision) | FR-CUS-036 | Changed |
| FR-REV-001 | Review Eligibility Check | FR-SYS-038 | Combined |
| FR-REV-002 | Submit Rating and Review (Once per Booking) | FR-CUS-038 | Carried |
| FR-REV-003 | Display Reviews and Aggregate Rating | FR-PRO-033, FR-SYS-038 | Combined |
| FR-REV-004 | Professional Response to a Review | FR-PRO-034 | Deferred |
| FR-REV-005 | Review Moderation (Hide/Remove) | FR-ADM-029 | Combined |
| FR-REV-006 | Anti-Fraud Review Integrity | FR-SYS-038 | Combined |
| FR-NOTIF-001 | In-App Notification Centre | FR-SYS-036 | Combined |
| FR-NOTIF-002 | Push Notification Registration and Delivery | FR-SYS-037 | Combined |
| FR-NOTIF-003 | Event Notifications (Bid, Booking, Chat, Dispute, Wallet) | FR-SYS-036, FR-SYS-037 | Combined |
| FR-NOTIF-004 | Administrator Announcements | FR-ADM-030 | Combined |
| FR-NOTIF-005 | Notification Preferences Enforcement | FR-CUS-041 | Combined |
| FR-NOTIF-006 | Deep Links and Mark-Read Behaviour | FR-SYS-036 | Combined |
| FR-ADMIN-001 | Administrator Sign-In with Fail-Closed Second Factor | FR-ADM-001 | Carried |
| FR-ADMIN-002 | Dashboard Overview | FR-ADM-002 | Carried |
| FR-ADMIN-003 | Customer Management (Suspend / Reactivate) | FR-ADM-003 | Carried |
| FR-ADMIN-004 | Professional Management | FR-ADM-004 | Changed |
| FR-ADMIN-005 | CNIC Verification Queue and Actions | FR-ADM-005 | Changed |
| FR-ADMIN-006 | Request and Booking Oversight and Intervention | FR-ADM-016 | Carried |
| FR-ADMIN-007 | Dispute Queue Access and Resolution Entry | FR-ADM-024, FR-ADM-025 | Changed |
| FR-ADMIN-008 | Review and Report Moderation Actions (Console) | FR-ADM-029 | Combined |
| FR-ADMIN-009 | Administrator Account and Role Management | FR-ADM-035 | Carried |
| FR-ADMIN-010 | Audit Log Viewing | FR-ADM-036 | Carried |
| FR-REPORT-001 | Operational KPI Reporting | FR-ADM-037 | Combined |
| FR-REPORT-002 | Booking and Request Analytics | FR-ADM-037 | Combined |
| FR-REPORT-003 | Commission and Wallet Financial Reports | FR-ADM-021 | Combined |
| FR-REPORT-004 | User and Professional Growth Reporting | FR-ADM-037 | Combined |
| FR-REPORT-005 | Report Export | FR-ADM-038 | Carried |
| FR-REPORT-006 | Data Accuracy and Pagination Beyond Caps | FR-ADM-037 | Combined |
| FR-SUPPORT-001 | User Creates Support Ticket | FR-SYS-039 | Combined |
| FR-SUPPORT-002 | User Views and Replies to Ticket | FR-SYS-039 | Combined |
| FR-SUPPORT-003 | Administrator Triages, Responds to, and Closes Tickets | FR-ADM-028 | Carried |
| FR-SUPPORT-004 | Report User, Chat, or Review | FR-SYS-033 | Combined |
| FR-SUPPORT-005 | Moderation Actions (Block / Suspend / Hide) | FR-ADM-029 | Combined |
| FR-SUPPORT-006 | Help and FAQ Content Management | FR-ADM-034 | Combined |
| FR-CONFIG-001 | Bid-Duration Preset Management | FR-ADM-032 | Changed |
| FR-CONFIG-002 | Global Commission Setting | FR-ADM-020 | Combined |
| FR-CONFIG-003 | Maintenance Mode Enforcement | FR-ADM-033 | Carried |
| FR-CONFIG-004 | Announcements Management | FR-ADM-030 | Combined |
| FR-CONFIG-005 | Branding and Platform Settings | FR-ADM-034 | Combined |
| FR-CONFIG-006 | Security Settings, Session, and Step-Up Policy | FR-ADM-032 | Changed |

The detailed version 1.1 criteria for Safepay (FR-SAFEPAY-001 to 006) and live tracking (FR-MAP-006 and 007) remain the reference until those features are scheduled.

## 21. Release priorities and roadmap

### 21.1 Priorities

| Priority | Purpose | Main content |
|---|---|---|
| **P0** | Safe, usable pilot | Privacy and status fixes, trade approval, both request methods, itemised quotations, recovery after a decline, job record, disputes, configurable fee |
| **P1** | Improvements soon after | Voice notes, working hours, portfolio, reliability scores, ranking, repeat booking, preferences, Urdu interface, full reports |
| **P2** | Enhancements | Speech-to-text, home maintenance record, reminders, card top-up, integrated payments, public replies to reviews |
| **P3** | Long-term | Live tracking, landlord accounts, maintenance plans, urgent-service fee, professional business tools |

### 21.2 Suggested order for P0

Each increment can be tested on its own. No dates are given because the team's capacity is not known.

| Increment | Goal | Main requirements | Exit check |
|---|---|---|---|
| **1. Make it safe** | Remove defects that could harm users | FR-SYS-007, 009, 010, 014 to 018, 040; FR-PRO-003, 004, 007 to 010, 013, 020, 021, 027; FR-ADM-001, 004 to 007, 011, 035, 036; FR-CUS-007, 009, 017, 018, 020, 023 to 025, 034, 038; automated tests | AT-06, 10, 14, 15, 20, 24, 28, 32, 36 |
| **2. Create a job record** | Clear price and evidence | FR-PRO-015, 016, 023 to 026, 029; FR-CUS-021, 026 to 029, 031, 032, 040; FR-SYS-019, 021, 025 to 027 | AT-12, 16 to 19, 31 |
| **3. Help every customer** | Guided requests and fair resolution | FR-CUS-008, 010 to 012, 014, 035 to 037; FR-ADM-014, 024 to 027; FR-PRO-028 | AT-05, 07, 22, 23 |
| **4. Run the pilot** | Operations and production readiness | FR-ADM-002, 012, 015, 018 to 021, 032, 039; FR-PRO-032; FR-SYS-003, 028, 029, 034, 036, 037, 039; Section 14.3 checklist | AT-08, 11, 26, 30, and Section 19.1 |

P0 requirements not listed above are already present in the code and need testing, not building.

### 21.3 Deliberately excluded from the first release

Machine-learning matching or diagnosis, live location, escrow or integrated payment, automatic refunds, subscriptions, and complex automation. Staff handle triage, unanswered requests and stalled jobs during the pilot.

## 22. Open decisions

The "Position in this draft" column shows what developers may assume. It is not an approval.

| ID | Decision needed | Position in this draft | Needed by | State |
|---|---|---|---|---|
| OD-01 | Withdrawals or payouts | Not offered | Before any payout feature | Open |
| OD-02 | Charges for cancellation, no-show, lateness or wasted visits, including compensation to a professional when the customer is absent | No charge. Reasons are recorded. Commission is not taken for an uncompleted job | Pilot | Partly resolved |
| OD-03 | Exact commission adjustment and any compensation after a dispute | Release or credit commission if work was not completed; other cases decided individually. Hunar pays no compensation without approval | Pilot | Partly resolved |
| OD-04 | Pilot societies or sectors, and maximum service radius | Islamabad and Rawalpindi confirmed as cities; exact areas not chosen | Pilot | Partly resolved |
| OD-05 | Whether visit charges, inspection-only jobs, additional labour and materials supplied by the professional count towards commission | v1.1 rule kept: service charge only, excluding approved materials, travel and tips. Approved additional labour is included | Pilot | Partly resolved |
| OD-06 | Tax treatment and wording of invoices; who sets price guidance | Itemised invoice confirmed. It makes no tax claim. Professional advice is needed | Before production | Partly resolved |
| OD-07 | Limits and retention for photos and voice notes | Limits in Section 12.5 | Pilot | Proposed |
| OD-08 | Live tracking details | Not in the pilot | Before FR-SYS-045 | Deferred |
| OD-09 | Retention periods, deletion schedule and handling of legal requests | Keep the minimum; needs legal review | Before production | Open |
| OD-10 | Administrator roles and approval limits | Existing modules; least privilege | Pilot | Open |
| OD-11 | Safepay production account and crediting | Bank transfer only in the pilot | Before FR-SYS-043 | Deferred |
| OD-12 | Backend choice | **Resolved:** Firebase, free plan in development and testing, paid plan for production | — | Resolved |
| OD-13 | Support hours, response times and dispute targets | Values in Section 12.5; publish only what can be staffed | Pilot | Proposed |
| OD-14 | Interface languages at launch | Input in three forms is confirmed. Interface: English first, Urdu as P1 | Pilot | Partly resolved |
| OD-15 | App-store accounts, signing keys, minimum Android version and iOS timing | Android first | Before production | Open |
| OD-16 | May one person be both customer and professional, and how linked accounts are detected | Separate accounts, as now; same-account self-dealing blocked | Pilot | Open |
| OD-17 | Time allowed for a professional to accept, and what follows | Decline recovery is confirmed. Reminder and staff queue at the proposed limits; no automatic decline | Pilot | Partly resolved |
| OD-18 | Registration fee: initial amount, enabled or not, mandatory or not, waiver, refund, and what an unpaid mandatory fee blocks | Configurable fee confirmed. This SRS assumes an unpaid mandatory fee blocks availability but not review | Pilot | Partly resolved |
| OD-19 | What a guest can see before registering | Categories and public profile data only | Pilot | Open |
| OD-20 | In-app calls | Out of scope | — | Deferred |
| OD-21 | Whether a pilot with real customers runs on the free or paid plan | Recommendation: paid plan with a budget alert, because private file storage, push sending, scheduled jobs and backups need it | Before pilot | New |
| OD-22 | Commission rate at launch, its limits, and whether it is waived for the pilot | **5% remains.** The earlier pilot scope deferred wallet and commission, while the code charges it | Pilot | New |
| OD-23 | What happens if the customer never confirms completion | Reminder, then staff decision. No automatic completion | Pilot | New |
| OD-24 | Launch trades, their risk levels and required checks (Section 15.4) | Electrician, plumber and AC recommended. Gas and geyser work only after safety and legal review | Pilot | New |
| OD-25 | Wallet credit limit | v1.1 allows no negative balance; the code allows minus Rs 250 | Pilot | New |
| OD-26 | Any workmanship warranty, and who funds it | None promised by Hunar; a professional may offer one | Before advertising a warranty | New |
| OD-27 | Administrator second factor | v1.1 requires it. A code comment records an owner decision on 15 Dec 2026 to use password only. This SRS keeps v1.1 for production | Pilot | New |
| OD-28 | Whether chat stays open after completion | The rule of 16 Dec 2026 closes it. A short open period would help with follow-up | Pilot | New |
| OD-29 | How identity and police checks are carried out, who may lawfully request them, and whether CNIC images are stored | Inspection in person, recording only the result, for the pilot | Pilot | New |
| OD-30 | Length of the dispute window | 12 hours kept from v1.1, now counted from confirmed completion. Many faults appear later, so a longer period should be considered | Pilot | New |
| OD-COMM-01 | Who may authorise reversal or credit of commission | Only an administrator with the finance permission, with a linked case and reason | Pilot | Carried |
| OD-DISP-01 | Exceptions for complaints made after the dispute window | No automatic right; directed to support. Any exception needs owner approval | Pilot | Carried |
| OD-DISP-04 | List of dispute outcomes | **Resolved** by the confirmed dispute decision; see Section 12.3 | — | Resolved |
| OD-NOTIF-02 | Which notifications are mandatory | BR-039 | Pilot | Carried |
| OD-REV-01 | Time limit for submitting a review | No time limit; reviews cannot be edited | P1 | Carried |
| OD-REV-03 | Professional's public reply | P2 | P2 | Carried |
| OD-REV-04 | Whether reviews may be permanently deleted | Hide only; no deletion | Pilot | Carried |

### 22.1 Approval requested

Approval of this document would confirm the requirements in Sections 9 to 16, including those marked "Proposed" in Section 20.1. It would **not** approve a new commission rate, a registration fee amount, a warranty or any paid subscription. Those need separate decisions.

**End of draft.**
