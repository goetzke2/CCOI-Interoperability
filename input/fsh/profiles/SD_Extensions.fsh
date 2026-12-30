Extension: RequestedImplementationGuide
Id: requested-implementation-guide
Title: "Subscription Requested Implementation Guide"
Description: "Canonical reference (optionally with |version) to the implementation guide whose profiles the subscriber wants the notification content to conform to. The EMR converts its stored data to the profiles of this guide before sending. A guide the EMR does not support is refused when the Subscription is created."
Context: Subscription
* value[x] 1..1
* value[x] only Canonical(ImplementationGuide)

Extension: SelectProfileByCode
Id: select-profile-by-code
Title: "Subscription Select Profile By Code"
Description: "Specifies one kind of measurement to add to a Subscription notification. The value is a FHIR search string on `Observation.code`, for example `Observation?code=http://snomed.info/sct|363983007`. The code selects the profile of the requested implementation guide that introduces it, and the measurements of the triggering Encounter are sent in that profile's shape. The extension can be repeated. The generic refraction code selects every refraction of the Encounter; a code for one refraction type selects only that type. If omitted, the EMR sends all measurements from that Encounter that it can represent using the requested guide."
Context: Subscription.channel
* value[x] 1..1
* value[x] only string
* value[x] obeys ccoi-sub-2
