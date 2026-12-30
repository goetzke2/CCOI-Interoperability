// Notification Bundle sent for a finished Encounter, with measurements in the shape of
// FHIR4Eyes 0.5.0 (https://yasniiss.github.io/FHIR4Eyes/index.html).
// Same clinical content as notification-bundle-zeiss-eyecare-concepts, to show the differences.

RuleSet: F4eObservationCommon(effective)
* status = #final
* category[exam] = $ObsCat#exam "Exam"
* subject.reference = "urn:uuid:9d6c52ee-7a26-58cb-b739-6c9567be99c4"
* encounter.reference = "urn:uuid:10fc6910-ef05-5eb9-b245-0c982a50dae8"
* performer.reference = "urn:uuid:8b6f2d34-5c76-54d7-8c27-a4718ccdfdd4"
* effectiveDateTime = {effective}

RuleSet: F4eRightEye
* bodySite.extension[bodySiteEye].valueReference.reference = "urn:uuid:72d16a8e-0d17-5eb3-ba57-cbaaa8ac0a8a"
* bodySite.text = "Right eye"

RuleSet: F4eLeftEye
* bodySite.extension[bodySiteEye].valueReference.reference = "urn:uuid:9c0e60a5-3593-5ddc-8e01-63d6ac19c2a6"
* bodySite.text = "Left eye"

Instance: f4e-patient
InstanceOf: $F4ePatient
Usage: #inline
* identifier.system = "https://emr.example.org/fhir/sid/mrn"
* identifier.value = "MRN-004711"
* name.family = "Example"
* name.given = "Anna"
* gender = #female
* birthDate = "1968-04-12"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "patient-anna-example"

Instance: f4e-practitioner
InstanceOf: Practitioner
Usage: #inline
* name.family = "Smith"
* name.given = "Jordan"
* name.prefix = "Dr."
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "practitioner-example"

Instance: f4e-encounter
InstanceOf: $F4eEncounter
Usage: #inline
* status = #finished
* class = $ActCode#AMB "ambulatory"
* type.text = "Eye examination"
* serviceType = $ServiceType#217 "Ophthalmology"
* subject.reference = "urn:uuid:9d6c52ee-7a26-58cb-b739-6c9567be99c4"
* participant.individual.reference = "urn:uuid:8b6f2d34-5c76-54d7-8c27-a4718ccdfdd4"
* period.start = "2027-01-12T09:00:00+01:00"
* period.end = "2027-01-12T09:45:00+01:00"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "encounter-2027-01-12"

Instance: f4e-eye-right
InstanceOf: $F4eOcularBodyStructure
Usage: #inline
* location = $SCT#81745001 "Structure of eye proper"
* locationQualifier = $SCT#24028007 "Right"
* patient.reference = "urn:uuid:9d6c52ee-7a26-58cb-b739-6c9567be99c4"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "eye-right"

Instance: f4e-eye-left
InstanceOf: $F4eOcularBodyStructure
Usage: #inline
* location = $SCT#81745001 "Structure of eye proper"
* locationQualifier = $SCT#7771000 "Left"
* patient.reference = "urn:uuid:9d6c52ee-7a26-58cb-b739-6c9567be99c4"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "eye-left"

// ---- Intraocular pressure ----

Instance: f4e-iop-re
InstanceOf: $F4eIntraocularPressure
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:10:00+01:00")
* insert F4eRightEye
* code = $SCT#41633001 "Intraocular pressure"
* valueQuantity = 16 'mm[Hg]' "mmHg"
* method = $SCT#389152008 "Goldmann applanation tonometry"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "iop-re"

Instance: f4e-iop-le
InstanceOf: $F4eIntraocularPressure
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:11:00+01:00")
* insert F4eLeftEye
* code = $SCT#41633001 "Intraocular pressure"
* valueQuantity = 17 'mm[Hg]' "mmHg"
* method = $SCT#389152008 "Goldmann applanation tonometry"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "iop-le"

// ---- Subjective refraction ----
// The FHIR4Eyes profile does not define component slices for vertex distance or near viewing distance.

Instance: f4e-refraction-re
InstanceOf: $F4eRefraction
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:20:00+01:00")
* insert F4eRightEye
* code = $SCT#251794006 "Refraction"
* method = $SCT#397277005 "Subjective refraction"
* component[cycloplegia].valueBoolean = false
* component[sphere].valueQuantity = -1.75 '[diop]' "diopter"
* component[cylinder].valueQuantity = -0.50 '[diop]' "diopter"
* component[axis].valueQuantity = 175 'deg' "degree"
* component[add].valueQuantity = 2.00 '[diop]' "diopter"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "subjective-refraction-re"

Instance: f4e-refraction-le
InstanceOf: $F4eRefraction
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:20:00+01:00")
* insert F4eLeftEye
* code = $SCT#251794006 "Refraction"
* method = $SCT#397277005 "Subjective refraction"
* component[cycloplegia].valueBoolean = false
* component[sphere].valueQuantity = -2.00 '[diop]' "diopter"
* component[cylinder].valueQuantity = -0.75 '[diop]' "diopter"
* component[axis].valueQuantity = 10 'deg' "degree"
* component[add].valueQuantity = 2.00 '[diop]' "diopter"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "subjective-refraction-le"

// ---- Visual acuity (corrected, distance, decimal) ----
// FHIR4Eyes correction status only distinguishes corrected/uncorrected and has no link to the refraction used.

Instance: f4e-va-re
InstanceOf: $F4eVisualAcuity
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:30:00+01:00")
* insert F4eRightEye
* code = $SCT#363983007 "Visual acuity"
* valueQuantity = 1.0 '1'
* component[distance].valueQuantity = 4 'm' "metre"
* component[correctionStatus].valueCodeableConcept = $SCT#33714007 "Corrected"
* component[chart].valueCodeableConcept = $SCT#400914004 "ETDRS visual acuity chart"
* component[scale].valueCodeableConcept = $F4eCS#decimal "Decimal"
* component[pinhole].valueBoolean = false
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "visual-acuity-re"

Instance: f4e-va-le
InstanceOf: $F4eVisualAcuity
Usage: #inline
* insert F4eObservationCommon("2027-01-12T09:32:00+01:00")
* insert F4eLeftEye
* code = $SCT#363983007 "Visual acuity"
* valueQuantity = 0.8 '1'
* component[distance].valueQuantity = 4 'm' "metre"
* component[correctionStatus].valueCodeableConcept = $SCT#33714007 "Corrected"
* component[chart].valueCodeableConcept = $SCT#400914004 "ETDRS visual acuity chart"
* component[scale].valueCodeableConcept = $F4eCS#decimal "Decimal"
* component[pinhole].valueBoolean = false
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "visual-acuity-le"

// ---- Notification Bundle ----

Instance: notification-bundle-fhir4eyes
InstanceOf: Bundle
Usage: #example
Title: "Notification Bundle - FHIR4Eyes"
Description: "Transaction Bundle an EMR sends to the subscriber when the Encounter is finished. The subscription requested the FHIR4Eyes 0.5.0 guide and refraction, visual acuity and intraocular pressure. Contains the Encounter, the Patient, the Practitioner and the OcularBodyStructure resources required by FHIR4Eyes and, per eye, IntraocularPressure, OphthalmicRefraction and OphthalmicVisualAcuity. The example represents the same visit as the ZEISS Eyecare Concepts example but omits vertex distance and near viewing distance."
* type = #transaction
* timestamp = "2027-01-12T09:46:00+01:00"
* insert PutEntry(0, Encounter, encounter-2027-01-12, 10fc6910-ef05-5eb9-b245-0c982a50dae8, f4e-encounter)
* insert PutEntry(1, Patient, patient-anna-example, 9d6c52ee-7a26-58cb-b739-6c9567be99c4, f4e-patient)
* insert PutEntry(2, Practitioner, practitioner-example, 8b6f2d34-5c76-54d7-8c27-a4718ccdfdd4, f4e-practitioner)
* insert PutEntry(3, BodyStructure, eye-right, 72d16a8e-0d17-5eb3-ba57-cbaaa8ac0a8a, f4e-eye-right)
* insert PutEntry(4, BodyStructure, eye-left, 9c0e60a5-3593-5ddc-8e01-63d6ac19c2a6, f4e-eye-left)
* insert PutEntry(5, Observation, iop-re, c931888f-8040-5d86-92f8-e19791bc24b6, f4e-iop-re)
* insert PutEntry(6, Observation, iop-le, a86a5d01-3e1b-571b-bfb3-84883dc36447, f4e-iop-le)
* insert PutEntry(7, Observation, subjective-refraction-re, 1a1c69d7-1f79-5348-9d05-586778a8a0f6, f4e-refraction-re)
* insert PutEntry(8, Observation, subjective-refraction-le, 9e0994b6-08a1-5816-9a5e-60c56a7d5098, f4e-refraction-le)
* insert PutEntry(9, Observation, visual-acuity-re, cea67ba8-81b6-5769-a782-0eb3a108a023, f4e-va-re)
* insert PutEntry(10, Observation, visual-acuity-le, 655cc5af-d7b7-5ec5-9baa-a8b2c04cecb5, f4e-va-le)
