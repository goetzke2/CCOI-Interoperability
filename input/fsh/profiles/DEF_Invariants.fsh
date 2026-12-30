Invariant: ccoi-sub-1
Description: "The notification endpoint SHALL use https."
Expression: "startsWith('https://')"
Severity: #error

Invariant: ccoi-sub-2
Description: "The value SHALL be a search string on Observation.code, e.g. 'Observation?code=http://snomed.info/sct|363983007'."
Expression: "startsWith('Observation?code=')"
Severity: #error

Invariant: ccoi-sub-3
Description: "The criteria SHALL be 'Encounter?status=' followed by one or more comma-separated Encounter status codes (planned | arrived | triaged | in-progress | onleave | finished | cancelled | entered-in-error | unknown), e.g. 'Encounter?status=finished' or 'Encounter?status=arrived,finished'."
Expression: "matches('^Encounter[?]status=(planned|arrived|triaged|in-progress|onleave|finished|cancelled|entered-in-error|unknown)(,(planned|arrived|triaged|in-progress|onleave|finished|cancelled|entered-in-error|unknown))*$')"
Severity: #error
