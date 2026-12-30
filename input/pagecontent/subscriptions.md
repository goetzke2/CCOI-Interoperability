This page explains how a partner system is notified about events in an EMR without polling, and what both sides must do. It is the technical counterpart of the use case [Subscribe to EMR Encounter events](usecases.html#encounter-events).

<div class="dragon">
The content of this page is a <b>draft</b> for the HL7 FHIR Connectathon in January 2027 and may change.
</div>

### Approach

This guide uses the core FHIR R4 [`Subscription`](https://hl7.org/fhir/R4/subscription.html) resource with a `rest-hook` channel. It does not use R5 topic-based subscriptions or the Subscriptions R5 Backport guide. Two extensions let the subscriber say *which* implementation guide and *which* measurements it wants with a finished visit, so a single notification is enough to store and show a result.

This profile follows the draft Connectathon design agreed with partners and initially described in the [Moyae Ophthalmology FHIR Implementation Guide](https://fhir.moyae.com/subscriptions.html#connectathon).

| Artifact | Purpose |
|---|---|
| [CCOI Encounter Subscription](StructureDefinition-ccoi-encounter-subscription.html) | Profile for notifications when an Encounter enters a selected status. This draft is intended only for the January 2027 Connectathon, which uses `finished`. |
| [Subscription Requested Implementation Guide](StructureDefinition-requested-implementation-guide.html) | Extension on `Subscription`: canonical URL and version of the guide whose profiles the notification content conforms to |
| [Subscription Select Profile By Code](StructureDefinition-select-profile-by-code.html) | Extension on `Subscription.channel`: selects the measurements to include by `Observation.code` |

### Getting connected

Subscribers are system apps that use [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/backend-services.html). The EMR registers the subscriber's app once, with its scopes and the organization it may read. After registration, everything is done by the subscriber's backend.

1. **Discover** the token endpoint from `[base]/.well-known/smart-configuration`.
2. **Get a token** with the `client_credentials` grant. Reuse the token until shortly before it expires.
3. **Read** any data the app's scopes allow, for example `GET [base]/Appointment?date=<today>&_include=Appointment:patient`.
4. **Subscribe** with `POST [base]/Subscription` using the same token.

<a name="subscription-permissions"></a>
Required scopes:

* permission to create, read, search and delete the app's own Subscriptions (for example, `system/Subscription.read` and `system/Subscription.write` with SMART v1 scopes)
* read scopes for `Encounter`, `Patient` and `Observation`, plus `Appointment` for the daily search and any supporting resource types retrieved separately during recovery

### Supported events

A subscription is triggered by an Encounter entering a selected status, not by every save during a visit. A further notification for the same Encounter is sent only when the content of the Bundle has changed. Whether adding or amending a measurement after the visit is finished must trigger one is an [open Connectathon question](usecases.html#open-points).

| `criteria` | Fires | Notification content |
|---|---|---|
| `Encounter?status=<code>[,<code>...]` | When an Encounter enters one of the listed statuses | `transaction` Bundle with the Encounter, its Patient and the selected measurements recorded so far |
| `Encounter?status=finished` (January 2027 Connectathon) | When the visit finishes, and again when the finished visit is saved with changed content | `transaction` Bundle with the finished Encounter, its Patient and the selected measurements |

`<code>` is an R4 [Encounter status](https://hl7.org/fhir/R4/valueset-encounter-status.html) code: `planned`, `arrived`, `triaged`, `in-progress`, `onleave`, `finished`, `cancelled`, `entered-in-error` or `unknown`. Several codes are combined with a comma, for example `Encounter?status=arrived,finished`. Other search parameters are not allowed (invariant `ccoi-sub-3`). The FHIR Connectathon January 2027 uses `Encounter?status=finished`.

An EMR SHALL reject other `criteria`, status codes it does not support, an unknown requested guide, or an unsupported `select-profile-by-code` value with `400` and an `OperationOutcome`.

### Creating a subscription

`POST [base]/Subscription`

```json
{
  "resourceType": "Subscription",
  "meta": {
    "profile": [
      "https://www.cc-oi.org/fhir/eyecare/StructureDefinition/ccoi-encounter-subscription"
    ]
  },
  "extension": [
    {
      "url": "https://www.cc-oi.org/fhir/eyecare/StructureDefinition/requested-implementation-guide",
      "valueCanonical": "https://zeiss.com/meditec-ag/fhir/eyecare/ImplementationGuide/czm.eyecare.concepts|1.2.0"
    }
  ],
  "status": "requested",
  "reason": "Get notified of finished encounters",
  "criteria": "Encounter?status=finished",
  "channel": {
    "extension": [
      {
        "url": "https://www.cc-oi.org/fhir/eyecare/StructureDefinition/select-profile-by-code",
        "valueString": "Observation?code=http://snomed.info/sct|397277005"
      },
      {
        "url": "https://www.cc-oi.org/fhir/eyecare/StructureDefinition/select-profile-by-code",
        "valueString": "Observation?code=http://snomed.info/sct|363983007"
      },
      {
        "url": "https://www.cc-oi.org/fhir/eyecare/StructureDefinition/select-profile-by-code",
        "valueString": "Observation?code=http://snomed.info/sct|41633001"
      }
    ],
    "type": "rest-hook",
    "endpoint": "https://subscriber.example.org/emr-hooks/123",
    "payload": "application/fhir+json",
    "header": ["Authorization: Bearer <subscriber-issued-token>"]
  }
}
```

See the example Subscriptions requesting [ZEISS Eyecare Concepts](Subscription-ccoi-encounter-subscription-zeiss-eyecare-concepts.html) or [FHIR4Eyes](Subscription-ccoi-encounter-subscription-fhir4eyes.html).

| Element | Rule | Meaning |
|---|---|---|
| `extension:requestedGuide` | 1..1 | Canonical of the implementation guide, optionally followed by a version suffix such as <code>...czm.eyecare.concepts&#124;1.2.0</code>, whose profiles the notification content shall conform to. The EMR converts its stored data to these profiles before sending. |
| `status` | 1..1 | The subscriber creates the Subscription with `requested`. The EMR sets `active` when accepted, and `error` after repeated delivery failures. |
| `criteria` | 1..1, `ccoi-sub-3` | `Encounter?status=` followed by one or more comma-separated status codes. An Encounter matches if its status is **any one** of the listed codes. In the example: `finished`. |
| `channel.extension:selectProfileByCode` | 0..* | A search string on `Observation.code`. The code selects the profile of the requested guide that introduces it. In the example: subjective refraction (`397277005`), visual acuity (`363983007`) and intraocular pressure (`41633001`). If omitted, the EMR sends all measurements from the Encounter that it can represent using the requested guide. See [Selecting measurements](#selecting-measurements). |
| `channel.type` | fixed | `rest-hook` |
| `channel.endpoint` | 1..1 | The subscriber's notification endpoint. SHALL use `https`. |
| `channel.payload` | fixed | `application/fhir+json` |
| `channel.header` | 0..* | Headers sent with every notification, so the subscriber can protect its endpoint with its own `Authorization` value. |

Subscribers manage their own subscriptions with `GET [base]/Subscription`, `GET [base]/Subscription/[id]` and `DELETE [base]/Subscription/[id]`.

<a name="selecting-measurements"></a>
### Selecting measurements

Each `select-profile-by-code` value names one code. The EMR looks up the profile of the requested guide that introduces that code and sends the matching measurements of the Encounter in that profile's shape.

* A measurement is sent once, even if several codes select it. It is sent in the most specific selected profile whose required codes it carries.
* A measurement that no code selects is not sent at all. It is not sent as an empty or partial resource.
* A code that selects no profile in the requested guide is an unsupported value and is refused when the Subscription is created.

For refraction, the generic code returns every refraction of the visit and a code for one refraction type returns only that type:

| Code on the Subscription | What the notification contains | What it is for |
|---|---|---|
| None | Every refraction, each in the most specific profile of the guide, together with all other measurements | Receive the whole visit |
| `251794006` Refraction (generic) | Every refraction of the visit, whatever its type, in the guide's general refraction profile | Receive all refractions without knowing how each was measured |
| `397277005` Subjective refraction | Only subjective refractions | Receive the refraction a prescription is based on |
| `397276001` Objective refraction | Only objective refractions, for example from an autorefractor or retinoscopy | Receive instrument measurements only |
| Generic code plus a type code | Every refraction; those of the named type in their own profile, the rest in the general profile | Receive everything and still tell one type apart by profile |

A type code only narrows the result if the requested guide has a profile for that type. ZEISS Eyecare Concepts 1.2.0 has separate profiles for subjective and objective refraction. FHIR4Eyes 0.5.0 has one refraction profile that carries the type in `method`, so only the generic code selects it. How a subscriber narrows by type in such a guide is an [open Connectathon question](usecases.html#open-points).

### Notification

On a trigger, the EMR sends a `POST` to `channel.endpoint` with all headers listed in `channel.header`. The body is a `Bundle` of type `transaction`. The subscriber can post it unchanged to its own FHIR server: every entry is a conditional update on an identifier, so the two servers do not need to share resource ids. It contains:

1. the triggering Encounter (with `finished` status in the Connectathon scenario),
2. its Patient,
3. the measurements selected as described above, as Observations conforming to the requested guide, plus the supporting resources the requested guide needs, such as the Practitioner or the FHIR4Eyes `BodyStructure` for each eye.

Rules for the Bundle content:

* Every entry is a conditional update: `PUT [type]?identifier=[system]|[value]`. The identifier is the EMR's own id for the resource and is also present in `Resource.identifier`. A repeated delivery overwrites and does not duplicate.
* Resources carry no `id`. `Bundle.entry.fullUrl` is a `urn:uuid:` value, and references between the resources of the Bundle use these values. The receiving server replaces them with its own ids when it processes the transaction.
* A reference to a resource that is not part of the Bundle carries no `reference`. It names the resource by type and by the EMR's identifier, for example `{ "type": "Practitioner", "identifier": { "system": "https://emr.example.org/fhir/id", "value": "practitioner-example" } }`, so the receiver can resolve it if it holds that resource.

```json
{
  "fullUrl": "urn:uuid:5d1c2f2e-0f0b-5f0b-9a57-3c1b1d6f2a10",
  "resource": {
    "resourceType": "Observation",
    "identifier": [
      { "system": "https://emr.example.org/fhir/id", "value": "iop-re" }
    ],
    "subject": { "reference": "urn:uuid:8a6f0c3e-3c0b-5a0e-8f0a-2b7e4d9c1f55" }
  },
  "request": {
    "method": "PUT",
    "url": "Observation?identifier=https://emr.example.org/fhir/id|iop-re"
  }
}
```

* A measurement recorded for both eyes in one exam entry becomes one Observation per eye.
* A measurement that cannot meet the requested profile is left out; it is not sent in another shape.
* Saving a finished Encounter without changes does not trigger a notification. When the content has changed, the notification carries all selected measurements again, not only the changed one. Whether to send only the changed measurement remains an [open Connectathon question](usecases.html#open-points).

#### Example notifications

The examples below carry the **same visit**: one patient, IOP, subjective refraction and corrected distance visual acuity for each eye. The requested guide determines the measurement codes and how the results are represented:

| Notification | Requested guide (Subscription) | Entries | Notes |
|---|---|---|---|
| [Notification Bundle - ZEISS Eyecare Concepts](Bundle-notification-bundle-zeiss-eyecare-concepts.html) | [ZEISS Eyecare Concepts 1.2.0](https://fhir.emr.zeiss.com/ig/eyecare-concepts/en/index.html) ([Subscription](Subscription-ccoi-encounter-subscription-zeiss-eyecare-concepts.html)) | Encounter, Patient, Practitioner, 2 × `IntraocularPressure`, 2 × `SubjectiveRefraction`, 2 × `VisualAcuity` | Laterality coded in `bodySite` (the profile requires the inactive SNOMED codes `18944008`/`8966001`, which the validator flags); refraction type and VA context as additional codings in `Observation.code`; vertex distance and near add power with viewing distance; VA linked to the refraction via `derivedFrom`; left and right refraction paired by a correlation identifier |
| [Notification Bundle - FHIR4Eyes](Bundle-notification-bundle-fhir4eyes.html) | [FHIR4Eyes 0.5.0](https://yasniiss.github.io/FHIR4Eyes/index.html) ([Subscription](Subscription-ccoi-encounter-subscription-fhir4eyes.html)) | Encounter, Patient, Practitioner, 2 × `OcularBodyStructure`, 2 × `IntraocularPressure`, 2 × `OphthalmicRefraction`, 2 × `OphthalmicVisualAcuity` | Laterality via a `BodyStructure` reference, so the eyes are sent as resources; `OphthalmicEncounter` requires a participating Practitioner; refraction type in `method`; VA context and notation scale as components. The example omits vertex distance and near viewing distance. The VA profile does not allow `derivedFrom` to reference the refraction. |

The example Bundles use `https://emr.example.org/fhir/id` as the identifier system of the EMR.

### Delivery

* Delivery is **at least once**. The same content can arrive more than once.
* Any `2xx` answer within 15 seconds counts as success.
* A failed delivery is retried with exponential backoff.
* After repeated consecutive failures the EMR sets the Subscription to `status = error` and records the last failure in `Subscription.error`. The subscriber then deletes it, creates a new Subscription and catches up by search.

### What a receiver must do

* Check the `Authorization` (or other agreed) header on every call and reject anything else.
* Answer `2xx` quickly and process the Bundle afterwards; a slow answer is retried and arrives twice.
* Handle repeated deliveries without creating duplicates. Identify a resource by the EMR identifier (system and value) used in `request.url`. A FHIR server that supports conditional update in a transaction does this when the Bundle is posted to it.
* Validate the Bundle against the requested profiles before storing it.
* After any downtime, catch up by search and read the Subscription back to check that it is still `active`.

<a name="catching-up"></a>
### Catching up after a missed notification

A notification carries the full visit data, but delivery is not guaranteed, and a receiver cannot tell that a notification never arrived. The catch-up search closes that gap. Run it on a schedule (for example every 15 minutes and once at the end of the day) and after every outage:

```
GET [base]/Encounter?status=finished&_lastUpdated=ge<time of last successful check>&_sort=-_lastUpdated
Authorization: Bearer <token>
```

* `_lastUpdated` applies to the resource being searched. An Observation can change without updating its Encounter. Also search `GET [base]/Observation?_lastUpdated=ge<time of last successful check>` and check whether each result belongs to a finished Encounter and matches the Subscription. If a guide stores measurement values on another resource type, check that resource type for changes too.
* Prefer `_lastUpdated` over `Encounter.date`: the latter describes when the visit took place, not when the record changed. Advance the checkpoint only after processing all pages of the catch-up searches.
* Results are paged; follow the `next` link until there is none.
* In FHIR R4, a completed visit has `Encounter.status = finished`. (FHIR R5 renamed this code to `completed`.)
* Read the measurements of each Encounter with `GET [base]/Observation?encounter=<id>`.

<a name="moyae-sandbox"></a>
### Moyae sandbox at the Connectathon

The Connectathon EMR is the Moyae developer sandbox. Its Subscription API is described on the [Subscriptions page of the Moyae guide](https://fhir.moyae.com/subscriptions.html), and its Connectathon profile in the section [The connectathon profile](https://fhir.moyae.com/subscriptions.html#connectathon). The table lists what it does today, including where it still differs from this draft.

| Topic | Sandbox today | What it is for |
|---|---|---|
| Base URL | `https://api.moyae-dev.com/fhir` | Where to send every request |
| Requested guides | ZEISS Eyecare Concepts `1.2.0` and FHIR4Eyes `0.5.0`. Any other guide, or another version after the version suffix, is refused with `400` and a list of the guides that are available. | Know which guides can be requested |
| `criteria` | `Encounter?status=finished` only (`completed` is read as `finished`). Other statuses and several statuses are refused with `400`. | The Connectathon scenario |
| `requested-implementation-guide` | Accepted under the URL of this guide | Use the example Subscriptions as they are |
| `select-profile-by-code` | Read only under `https://moyae.com/fhir/StructureDefinition/select-profile-by-code` ([definition](https://fhir.moyae.com/StructureDefinition-select-profile-by-code.html)). The URL of this guide is refused with `400`. | Until the two URLs are aligned, send the Moyae URL to the sandbox |
| Unsupported code | The Subscription is accepted and nothing is sent for that code. It is not yet refused with `400`. | Explains a notification without the expected measurement |
| Refraction types | Subjective, objective (autorefractor, retinoscopy) and no recorded type. A cycloplegic refraction type is not recorded, and over-refractions are not sent. | Know which type codes can return data |
| Refraction without a recorded type | ZEISS: sent in the general refraction profile. FHIR4Eyes: sent without a profile claim, because that profile requires `method`. | See the [open Connectathon questions](usecases.html#open-points) |
| Identifier system | `https://moyae.com/fhir/id` | The system in `request.url` and `Resource.identifier` |
| Notification headers | The `channel.header` lines of the Subscription, plus `X-Subscription-Id` and `X-Subscription-Secret`. The subscriber may choose the secret with an `X-Subscription-Secret: <value>` line in `channel.header`; otherwise the sandbox creates one. It is shown once, in `channel.header` of the answer to the `POST` that creates the Subscription. | Check that a call really comes from the sandbox |
| Change after the visit is finished | A new notification is sent when the finished Encounter is saved again and the Bundle content differs from the last one sent. It always carries the whole Bundle. | Decide whether catch-up searches are needed for amendments |

### Security considerations

* Notification endpoints SHALL use `https`.
* Tokens and secrets in channel.header are sensitive. The EMR SHALL NOT return them to other clients, SHOULD NOT log them and SHOULD store them encrypted at rest. Subscribers SHOULD use a separate token for each Subscription that only grants access to the notification endpoint, and SHOULD rotate it by updating the Subscription.
* A subscription belongs to the app that created it and only covers the data its scopes and registration allow.
