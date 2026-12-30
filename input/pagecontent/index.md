This implementation guide is developed by the Interoperability Work Group of the [Collaborative Community on Ophthalmic Innovation (CCOI)](https://www.cc-oi.org/). It defines FHIR R4 artifacts and guidance that help eye care devices, EMR/EHR systems and other applications exchange data in a consistent way.

<div class="dragon">
This is a <b>draft</b> guide under active development. Content may change at any time and is not intended for production use.
</div>

### Scope

The first version focuses on the [HL7 FHIR Connectathon in January 2027](usecases.html#encounter-events), where a subscriber system receives eye care measurements from an EMR without polling. It includes:

* a FHIR R4 [Subscription profile](StructureDefinition-ccoi-encounter-subscription.html) for finished EMR Encounters,
* extensions that let a subscriber request an implementation guide and select the measurements (for example refraction, visual acuity and intraocular pressure) to be delivered with the notification in the shape defined in the requested guide

Dedicated profiles for eye care measurements (refraction, visual acuity, intraocular pressure and others) will follow in later versions.

### How this guide is organized

| Page | Content |
|---|---|
| [Home](index.html) | Purpose, scope and status of this guide |
| [Artifacts](artifacts.html) | Profiles, extensions and examples defined in this guide |
| [Use Cases](usecases.html) | Scenarios this guide supports, with actors and flows |
| [Subscriptions](subscriptions.html) | How to create a subscription, what a notification contains and how receivers must behave |

### Conformance language

This guide uses the conformance verbs of the [FHIR specification](https://hl7.org/fhir/R4/conformance-rules.html#conflang), based on [RFC 2119](https://www.rfc-editor.org/rfc/rfc2119). They are only normative when written in capitals:

| Keyword | Meaning |
|---|---|
| **SHALL** | An absolute requirement. An implementation that does not meet it is not conformant. |
| **SHALL NOT** | An absolute prohibition. |
| **SHOULD** | A strong recommendation. There may be valid reasons to deviate, but the implementer must understand and weigh the consequences. |
| **SHOULD NOT** | A strong recommendation against. There may be valid reasons to do it anyway, but the implementer must understand and weigh the consequences. |
| **MAY** | Truly optional. Implementations that support it and those that do not must still work together. |

### About CCOI

[CCOI](https://www.cc-oi.org/) is a nonprofit organisation that brings together academia, industry, regulators, clinicians and patient advocates to speed up ophthalmic medical product development. This Interoperability Work Group works with international members from device manufacturing, academic research, pharma and EMR/EHR vendors, and interacts with DICOM WG-09, the OHDSI Eye Care and Vision Work Group and IHE Eye Care.

### Dependencies

{% include dependency-table.xhtml %}

### Intellectual Property

{% include ip-statements.xhtml %}

<a name="join"></a>
### Join the Connectathon

* **Register** for the HL7 FHIR Connectathon in January 2027 on the [HL7 event registration page](https://hl7.my.site.com/LightningMemberPortal/s/lt-event?id=a1YVM00000iAfqC).
* **Connect and test before the event.** The Connectathon EMR is the Moyae developer sandbox. Write to [doug@moyae.com](mailto:doug@moyae.com) for a `client_id` and `client_secret`, then follow [Getting connected](subscriptions.html#getting-connected) to create a Subscription and receive your first notification. What the sandbox supports today is listed under [Moyae sandbox at the Connectathon](subscriptions.html#moyae-sandbox).
