RuleSet: EncounterSubscriptionCommon(refractionCode, visualAcuityCode)
* status = #requested
* reason = "Get notified of finished encounters"
* criteria = "Encounter?status=finished"
* channel.type = #rest-hook
* channel.endpoint = "https://subscriber.example.org/emr-hooks/123"
* channel.payload = #application/fhir+json
* channel.header[+] = "Authorization: Bearer <subscriber-issued-token>"
* channel.extension[selectProfileByCode][+].valueString = "Observation?code=http://snomed.info/sct|{refractionCode}"
* channel.extension[selectProfileByCode][+].valueString = "Observation?code=http://snomed.info/sct|{visualAcuityCode}"
* channel.extension[selectProfileByCode][+].valueString = "Observation?code=http://snomed.info/sct|41633001"

Instance: ccoi-encounter-subscription-zeiss-eyecare-concepts
InstanceOf: CcoiEncounterSubscription
Usage: #example
Title: "Encounter Subscription - ZEISS Eyecare Concepts"
Description: "A SMART Backend Service subscribes to finished Encounters and requests subjective refraction, visual acuity and intraocular pressure measurements in the shape of ZEISS Eyecare Concepts 1.2.0. See the resulting [notification](Bundle-notification-bundle-zeiss-eyecare-concepts.html)."
* extension[requestedGuide].valueCanonical = "https://zeiss.com/meditec-ag/fhir/eyecare/ImplementationGuide/czm.eyecare.concepts|1.2.0"
* insert EncounterSubscriptionCommon(397277005, 363983007)

Instance: ccoi-encounter-subscription-fhir4eyes
InstanceOf: CcoiEncounterSubscription
Usage: #example
Title: "Encounter Subscription - FHIR4Eyes"
Description: "A SMART Backend Service subscribes to finished Encounters and requests refraction, visual acuity and intraocular pressure measurements in the shape of FHIR4Eyes 0.5.0. See the resulting [notification](Bundle-notification-bundle-fhir4eyes.html)."
* extension[requestedGuide].valueCanonical = "https://YasniiSS.github.io/fhir4eyes/ImplementationGuide/fhir4eyes.core|0.5.0"
* insert EncounterSubscriptionCommon(251794006, 363983007)
