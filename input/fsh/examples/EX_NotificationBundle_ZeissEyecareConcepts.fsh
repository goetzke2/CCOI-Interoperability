// Notification Bundle sent for a finished Encounter, with measurements in the shape of
// ZEISS Eyecare Concepts 1.2.0 (https://fhir.emr.zeiss.com/ig/eyecare-concepts/en/index.html).

RuleSet: ZeissObservationCommon(effective)
* status = #final
* category[examCategory].coding = $ObsCat#exam "Exam"
* subject.reference = "urn:uuid:bdacc9eb-3b32-595b-9148-980a6ffc4e55"
* encounter.reference = "urn:uuid:eae8a4c4-615d-5d27-90d5-5cf75216a588"
* performer.reference = "urn:uuid:75da820c-5f01-5947-bb8c-e931ca279c0e"
* effectiveDateTime = {effective}

RuleSet: ZeissRightEye
* bodySite.coding[+] = $SCT#1290032005 "Structure of right eye proper"
* bodySite.coding[+] = $SCT#18944008 "Right eye"

RuleSet: ZeissLeftEye
* bodySite.coding[+] = $SCT#1290031003 "Structure of left eye proper"
* bodySite.coding[+] = $SCT#8966001 "Left eye"

Instance: zeiss-patient
InstanceOf: Patient
Usage: #inline
* identifier.system = "https://emr.example.org/fhir/sid/mrn"
* identifier.value = "MRN-004711"
* name.family = "Example"
* name.given = "Anna"
* gender = #female
* birthDate = "1968-04-12"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "patient-anna-example"

Instance: zeiss-practitioner
InstanceOf: Practitioner
Usage: #inline
* name.family = "Smith"
* name.given = "Jordan"
* name.prefix = "Dr."
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "practitioner-example"

Instance: zeiss-encounter
InstanceOf: Encounter
Usage: #inline
* status = #finished
* class = $ActCode#AMB "ambulatory"
* type.text = "Eye examination"
* serviceType = $ServiceType#217 "Ophthalmology"
* subject.reference = "urn:uuid:bdacc9eb-3b32-595b-9148-980a6ffc4e55"
* participant.individual.reference = "urn:uuid:75da820c-5f01-5947-bb8c-e931ca279c0e"
* period.start = "2027-01-12T09:00:00+01:00"
* period.end = "2027-01-12T09:45:00+01:00"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "encounter-2027-01-12"

// ---- Intraocular pressure ----

Instance: zeiss-iop-re
InstanceOf: $ZeissIntraocularPressure
Usage: #inline
* insert ZeissObservationCommon("2027-01-12T09:10:00+01:00")
* insert ZeissRightEye
* valueQuantity = 16 'mm[Hg]' "mmHg"
* method.coding = $SCT#389152008 "Goldmann applanation tonometry"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "iop-re"

Instance: zeiss-iop-le
InstanceOf: $ZeissIntraocularPressure
Usage: #inline
* insert ZeissObservationCommon("2027-01-12T09:11:00+01:00")
* insert ZeissLeftEye
* valueQuantity = 17 'mm[Hg]' "mmHg"
* method.coding = $SCT#389152008 "Goldmann applanation tonometry"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "iop-le"

// ---- Subjective refraction ----

Instance: zeiss-refraction-re
InstanceOf: $ZeissSubjectiveRefraction
Usage: #inline
* identifier.system = $ZeissLateralityCorrelation
* identifier.value = "3f6c2a9e-8b1d-4c7a-9e2f-5a1b6c3d7e40"
* insert ZeissObservationCommon("2027-01-12T09:20:00+01:00")
* insert ZeissRightEye
* code.coding[refraction] = $SCT#251794006 "Refraction"
* code.coding[subjectiveRefraction] = $SCT#397277005 "Subjective refraction"
* component[spherePower].valueQuantity = -1.75 '[diop]' "diopter"
* component[cylinderPower].valueQuantity = -0.50 '[diop]' "diopter"
* component[cylinderAxis].valueQuantity = 175 'deg' "degree"
* component[vertexDistance].valueQuantity = 12 'mm' "millimeter"
* component[nearAddPower].valueQuantity = 2.00 '[diop]' "diopter"
* component[nearViewingDistance].valueQuantity = 40 'cm' "centimeter"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "subjective-refraction-re"

Instance: zeiss-refraction-le
InstanceOf: $ZeissSubjectiveRefraction
Usage: #inline
* identifier.system = $ZeissLateralityCorrelation
* identifier.value = "3f6c2a9e-8b1d-4c7a-9e2f-5a1b6c3d7e40"
* insert ZeissObservationCommon("2027-01-12T09:20:00+01:00")
* insert ZeissLeftEye
* code.coding[refraction] = $SCT#251794006 "Refraction"
* code.coding[subjectiveRefraction] = $SCT#397277005 "Subjective refraction"
* component[spherePower].valueQuantity = -2.00 '[diop]' "diopter"
* component[cylinderPower].valueQuantity = -0.75 '[diop]' "diopter"
* component[cylinderAxis].valueQuantity = 10 'deg' "degree"
* component[vertexDistance].valueQuantity = 12 'mm' "millimeter"
* component[nearAddPower].valueQuantity = 2.00 '[diop]' "diopter"
* component[nearViewingDistance].valueQuantity = 40 'cm' "centimeter"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "subjective-refraction-le"

// ---- Visual acuity (corrected, distance, decimal) ----

Instance: zeiss-va-re
InstanceOf: $ZeissVisualAcuity
Usage: #inline
* insert ZeissObservationCommon("2027-01-12T09:30:00+01:00")
* insert ZeissRightEye
* code.coding[visualAcuityBase] = $SCT#363983007 "Visual acuity"
* code.coding[visualAcuityViewingTypes][+] = $SCT#251739003 "Distance visual acuity"
* code.coding[visualAcuityViewingTypes][+] = $SCT#397536007 "Corrected visual acuity"
* valueQuantity = 1.0 '1'
* method.coding = $SCT#400914004 "ETDRS visual acuity chart"
* extension[visualAcuityMeasurementConditions].extension[optoType].valueCodeableConcept = $ZeissVisionCS#letters "Letters"
* derivedFrom.reference = "urn:uuid:438da44b-b6b0-5b98-8d9b-f55627e486f4"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "visual-acuity-re"

Instance: zeiss-va-le
InstanceOf: $ZeissVisualAcuity
Usage: #inline
* insert ZeissObservationCommon("2027-01-12T09:32:00+01:00")
* insert ZeissLeftEye
* code.coding[visualAcuityBase] = $SCT#363983007 "Visual acuity"
* code.coding[visualAcuityViewingTypes][+] = $SCT#251739003 "Distance visual acuity"
* code.coding[visualAcuityViewingTypes][+] = $SCT#397536007 "Corrected visual acuity"
* valueQuantity = 0.8 '1'
* method.coding = $SCT#400914004 "ETDRS visual acuity chart"
* extension[visualAcuityMeasurementConditions].extension[optoType].valueCodeableConcept = $ZeissVisionCS#letters "Letters"
* derivedFrom.reference = "urn:uuid:5ab8c1ba-487c-5152-a6d5-edc054e239e4"
* identifier[+].system = "https://emr.example.org/fhir/id"
* identifier[=].value = "visual-acuity-le"

// ---- Notification Bundle ----

// Every entry is a conditional update on the EMR's own identifier. The resource carries no id,
// fullUrl is a urn:uuid, and references inside the Bundle point at those urn:uuid values.
RuleSet: PutEntry(index, type, id, uuid, resource)
* entry[{index}].fullUrl = "urn:uuid:{uuid}"
* entry[{index}].resource = {resource}
* entry[{index}].request.method = #PUT
* entry[{index}].request.url = "{type}?identifier=https://emr.example.org/fhir/id|{id}"

Instance: notification-bundle-zeiss-eyecare-concepts
InstanceOf: Bundle
Usage: #example
Title: "Notification Bundle - ZEISS Eyecare Concepts"
Description: "Transaction Bundle an EMR sends to the subscriber when the Encounter is finished. The subscription requested the ZEISS Eyecare Concepts 1.2.0 guide and refraction, visual acuity and intraocular pressure. Contains the Encounter, the Patient, the Practitioner and, per eye, IntraocularPressure, SubjectiveRefraction and VisualAcuity (derived from the refraction)."
* type = #transaction
* timestamp = "2027-01-12T09:46:00+01:00"
* insert PutEntry(0, Encounter, encounter-2027-01-12, eae8a4c4-615d-5d27-90d5-5cf75216a588, zeiss-encounter)
* insert PutEntry(1, Patient, patient-anna-example, bdacc9eb-3b32-595b-9148-980a6ffc4e55, zeiss-patient)
* insert PutEntry(2, Practitioner, practitioner-example, 75da820c-5f01-5947-bb8c-e931ca279c0e, zeiss-practitioner)
* insert PutEntry(3, Observation, iop-re, 63276ed4-b770-5a53-97b4-15bfe7181f44, zeiss-iop-re)
* insert PutEntry(4, Observation, iop-le, aac28c78-1af4-55c3-a7e9-dcde923e0887, zeiss-iop-le)
* insert PutEntry(5, Observation, subjective-refraction-re, 438da44b-b6b0-5b98-8d9b-f55627e486f4, zeiss-refraction-re)
* insert PutEntry(6, Observation, subjective-refraction-le, 5ab8c1ba-487c-5152-a6d5-edc054e239e4, zeiss-refraction-le)
* insert PutEntry(7, Observation, visual-acuity-re, b6e68753-fbda-5cec-a05d-e1cccb62750b, zeiss-va-re)
* insert PutEntry(8, Observation, visual-acuity-le, f75e02a7-eef7-59f5-8fe5-ce882815a9ba, zeiss-va-le)
