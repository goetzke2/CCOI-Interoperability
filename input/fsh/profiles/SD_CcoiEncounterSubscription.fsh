Profile: CcoiEncounterSubscription
Parent: Subscription
Id: ccoi-encounter-subscription
Title: "CCOI Encounter Subscription"
Description: "FHIR R4 Subscription (rest-hook) by which a SMART Backend Service subscribes to EMR Encounters reaching one or more statuses (for the Connectathon: finished). Each notification is a transaction Bundle with the Encounter, its Patient, and the measurements recorded in that Encounter, in the shape of the requested implementation guide. Draft profile for the FHIR Connectathon January 2027."
* extension contains RequestedImplementationGuide named requestedGuide 1..1 MS
* extension[requestedGuide] ^short = "Implementation guide whose profiles the notification content shall conform to"
* status MS
* status ^short = "Client SHALL create with 'requested'; server sets 'active', 'error' or 'off'"
* reason MS
* criteria MS
* criteria obeys ccoi-sub-3
* criteria ^short = "Trigger: Encounter?status=<code>[,<code>]; e.g. 'Encounter?status=finished'"
* error MS
* error ^short = "Last delivery failure, set by the server when status = error"
* end MS
* channel MS
* channel.extension contains SelectProfileByCode named selectProfileByCode 0.. MS
* channel.extension[selectProfileByCode] ^short = "Measurement kinds to include, as a search on Observation.code"
* channel.type MS
* channel.type = #rest-hook (exactly)
* channel.endpoint 1..1 MS
* channel.endpoint obeys ccoi-sub-1
* channel.endpoint ^short = "https URL of the subscriber's notification endpoint"
* channel.payload 1..1 MS
* channel.payload = #application/fhir+json (exactly)
* channel.payload ^short = "Notification body is a FHIR JSON transaction Bundle"
* channel.header MS
* channel.header ^short = "Headers sent with every notification, e.g. 'Authorization: Bearer <token>', i.e. the token needed for sending the payload to the subscriber's endpoint"
