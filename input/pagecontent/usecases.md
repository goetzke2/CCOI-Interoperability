This page describes the use cases supported by this implementation guide. Each use case lists its actors, the flow of interactions and the FHIR artifacts involved.

<a name="encounter-events"></a>
### Subscribe to EMR Encounter events (used in FHIR Connectathon 2027)

#### Summary

A partner system (for example, a device data platform, a registry or a research repository) wants to receive the eye care measurements recorded during a patient visit as soon as the visit is finished, without polling the EMR. The partner's backend service subscribes once to finished Encounters. Whenever a visit is finished in the EMR, the EMR sends a notification that already contains the Encounter, the Patient and the requested measurements, for example refraction, visual acuity and intraocular pressure, in the shape of a requested implementation guide. The partner validates the content, stores it in its own FHIR server and makes it available to a viewer.

This use case is the scenario for the *HL7 FHIR Connectathon in January 2027*. It follows the draft connectathon profile agreed with partners and published in the [Moyae Ophthalmology FHIR Implementation Guide](https://fhir.moyae.com/subscriptions.html#connectathon).

#### Actors

| Actor | Role |
|---|---|
| **Data Creator** | EMR user, such as front desk staff, a technician, an optometrist or an ophthalmologist, who records patients, appointments and measurements in the EMR. |
| **EMR FHIR API** | FHIR R4 interface of the EMR, including its SMART authorization server. It accepts the Subscription, answers searches and sends notifications. |
| **Subscriber (SMART Backend Service)** | Partner backend service authorized with [SMART Backend Services](https://hl7.org/fhir/smart-app-launch/backend-services.html) (`client_credentials`). It creates the Subscription, receives notifications, matches patients and forwards data. |
| **FHIR Server** | The subscriber's own FHIR server, which persists Patients, Encounters and measurements. |
| **Viewer** | Application that retrieves and displays patients and measurements from the FHIR Server. |

#### Preconditions

* The Subscriber is registered with the EMR as a system app and has the [permissions needed to manage its own Subscriptions and read the clinical resources](subscriptions.html#subscription-permissions).
* The EMR supports the requested implementation guide and the profiles selected in the Subscription.
* The Subscriber exposes an `https` notification endpoint.

#### Trigger

An Encounter in the EMR changes to status `finished`. The EMR sends another notification when the finished Encounter is saved again with changed content. Whether a measurement added or amended after the visit is finished must trigger one is an [open point](#open-points).

#### The flow

<figure>
  <img src="subscription-flow.svg" alt="Sequence diagram of the subscription flow between Data Creator, EMR FHIR API, Subscriber (SMART Backend Service), FHIR Server and Viewer, steps 1 to 12 as listed in the table below" style="width:100%;max-width:1100px"/>
  <figcaption>Figure 1: Subscribe to EMR Encounter events</figcaption>
</figure>

| Step | From → To | What happens |
|---|---|---|
| 1 | Subscriber → EMR FHIR API | The Subscriber obtains an access token with SMART Backend Services and creates a [CCOI Encounter Subscription](StructureDefinition-ccoi-encounter-subscription.html) for finished Encounters, naming the requested implementation guide and the measurements to include. |
| 2 | Data Creator → EMR FHIR API | Front desk staff record the Patient and the Appointment in the EMR. |
| 3 | Subscriber → EMR FHIR API | The Subscriber periodically searches today's Appointments with their Patients: `GET [base]/Appointment?date=<today>&_include=Appointment:patient`. |
| 4 | Subscriber → FHIR Server | The Subscriber matches each Patient against its own FHIR Server (`Patient/$match`) and creates the Patient if no match exists. |
| 5 | Viewer → FHIR Server | The Viewer retrieves and displays the day's patients. |
| 6 | Data Creator → EMR FHIR API | During the exam, refraction, visual acuity and intraocular pressure are recorded. |
| 7 | EMR FHIR API | The Encounter for the visit is created and later set to `finished`. |
| 8 | EMR FHIR API → Subscriber | The EMR POSTs a notification to the subscription endpoint. The body is a `transaction` Bundle with the Encounter, the Patient and the selected measurements. |
| 9 | Subscriber → FHIR Server | If the Patient is not yet known, the Subscriber matches it again (`Patient/$match`). |
| 10 | Subscriber | The Subscriber validates the Bundle against the requested profiles. |
| 11 | Subscriber → FHIR Server | The Subscriber POSTs the transaction Bundle to its FHIR Server. Every entry is a conditional update on the EMR's identifier, so repeated deliveries overwrite instead of duplicating and the two servers do not need to share resource ids. |
| 12 | Viewer → FHIR Server | The Viewer retrieves and displays the measurements. |

Steps 3 to 5 work without a subscription: the appointment search, patient matching and retrieval make the day's patients available before any results arrive. Steps 8 to 12 are driven by the subscription.

#### Postconditions

* The Subscriber's FHIR Server holds the finished Encounter, its Patient and the selected measurements, conformant to the requested implementation guide.
* The Viewer can display the measurements without querying the EMR.

#### Alternative flows and exceptions

| Situation | Expected behavior |
|---|---|
| The requested implementation guide or a selected profile is not supported by the EMR | The EMR rejects the Subscription with `400` and an `OperationOutcome`, so mistakes are found when subscribing and not as missing notifications. |
| A measurement is added or amended after the Encounter is finished | Open point. When the EMR sends another notification, it includes all selected measurements, not just the changed one. |
| The Subscription names the generic refraction code | Every refraction of the Encounter is sent, whatever its type. A code for one refraction type returns only that type. See [Selecting measurements](subscriptions.html#selecting-measurements). |
| A measurement cannot meet the requested profile | It is left out of the Bundle and is not sent in another shape. |
| The notification endpoint is unavailable | The EMR retries with backoff. After repeated failures the Subscription moves to `status = error`. The Subscriber creates a new Subscription and catches up by search, as described in [Subscriptions](subscriptions.html#catching-up). |
| A notification was missed | The Subscriber uses [catch-up searches](subscriptions.html#catching-up) to find finished Encounters and subsequent measurement changes. |

#### FHIR artifacts

| Artifact | Use |
|---|---|
| [CCOI Encounter Subscription](StructureDefinition-ccoi-encounter-subscription.html) | Subscription created in step 1 |
| [Subscription Requested Implementation Guide](StructureDefinition-requested-implementation-guide.html) | Names the guide whose profiles the notification content conforms to |
| [Subscription Select Profile By Code](StructureDefinition-select-profile-by-code.html) | Selects the measurements to include, such as refraction, visual acuity and IOP |
| [Encounter Subscription - ZEISS Eyecare Concepts](Subscription-ccoi-encounter-subscription-zeiss-eyecare-concepts.html) | Example Subscription (step 1) requesting subjective refraction, visual acuity and IOP in the shape of ZEISS Eyecare Concepts 1.2.0 |
| [Encounter Subscription - FHIR4Eyes](Subscription-ccoi-encounter-subscription-fhir4eyes.html) | Example Subscription (step 1) requesting refraction, visual acuity and IOP in the shape of FHIR4Eyes 0.5.0 |
| [Notification Bundle - ZEISS Eyecare Concepts](Bundle-notification-bundle-zeiss-eyecare-concepts.html) | Example notification (step 8) with measurements conforming to ZEISS Eyecare Concepts 1.2.0 |
| [Notification Bundle - FHIR4Eyes](Bundle-notification-bundle-fhir4eyes.html) | Example notification (step 8) with the same visit conforming to FHIR4Eyes 0.5.0 |

<a name="open-points"></a>
#### Open points for the Connectathon

* Alignment of the extension URLs between this guide and the [Moyae guide](https://fhir.moyae.com/subscriptions.html#connectathon). The Moyae sandbox accepts `requested-implementation-guide` under the URL of this guide, but reads `select-profile-by-code` only under its own URL. See [Moyae sandbox at the Connectathon](subscriptions.html#moyae-sandbox).
* References within the transaction Bundle when the sending and receiving servers use different resource ids. This draft now proposes `urn:uuid:` values in `Bundle.entry.fullUrl` and a conditional update on the EMR's identifier for every entry. To be confirmed by the receivers at the Connectathon.
* After a measurement is amended, should the EMR resend all selected measurements, as this draft proposes, or only the amended measurement? And must an amendment trigger a notification on its own, without the Encounter being saved again?
* What if a requested observation cannot be represented properly in the requested guide? This draft leaves it out. One case is still open: a refraction without a recorded type cannot meet the FHIR4Eyes refraction profile, which requires `method`.
* How does a subscriber ask for one refraction type in a guide that has a single refraction profile, such as FHIR4Eyes? One option is to match the type code against `Observation.method` as well as `Observation.code`.
* Cycloplegic refraction: which code selects it, and how is it represented in each guide?
