#!/bin/bash
# Dev test: open ONE image in the installed puru.V through its weasis-puru:// link (fast, no full
# study download). Uses your own gcloud login for the DICOMweb token.
#
# Usage: puru/package/test-open-single-image.sh [dataset] [store] [modality]
#   defaults: puru-dataset-btct puru-datastore-btct CR   (location asia-south1, project puru-255206)
set -euo pipefail

DATASET=${1:-puru-dataset-btct}
STORE=${2:-puru-datastore-btct}
MODALITY=${3:-CR}
BASE="https://healthcare.googleapis.com/v1/projects/puru-255206/locations/asia-south1/datasets/$DATASET/dicomStores/$STORE/dicomWeb"
TOKEN=$(gcloud auth print-access-token)

# One instance of the modality; only the SOP Instance UID is read (no patient fields printed).
SOP=$(curl -s -H "Authorization: Bearer $TOKEN" "$BASE/instances?Modality=$MODALITY&limit=1&includefield=00080018" |
  python3 -c 'import json,sys; d=json.load(sys.stdin); print(d[0]["00080018"]["Value"][0])')
echo "Opening SOP Instance UID $SOP in puru.V"

CMD="\$dicom:rs --url \"$BASE\" -r \"objectUID=$SOP\" -H \"Authorization: Bearer $TOKEN\""
open "weasis-puru://$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$CMD")"
