#!/usr/bin/env zsh
set -euo pipefail

# ---------------- CONFIG ----------------
FITS_ROOT="/Users/hiner/Pictures/Microscope_Fits"
TIF_ROOT="/Users/hiner/Pictures/Microscope_Tifs"

# ---------------- INPUT ----------------
if [[ $# -ne 1 ]]; then
  echo "Usage: debay.sh relative/path/from/FITS_ROOT"
  exit 1
fi

REL_PATH="$1"
SRC_DIR="$FITS_ROOT/$REL_PATH"
DST_DIR="$TIF_ROOT/$REL_PATH"

if [[ ! -d "$SRC_DIR" ]]; then
  echo "Source directory does not exist:"
  echo "  $SRC_DIR"
  exit 1
fi

echo "Source: $SRC_DIR"
echo "Target: $DST_DIR"
echo

# ---------------- ZSH OPTIONS ----------------
setopt extendedglob nullglob globstarshort

# ---------------- FIND FITS FILES ----------------
FITS_FILES=(
  "$SRC_DIR"/**/*.FIT
  "$SRC_DIR"/**/*.FITS
  "$SRC_DIR"/**/*.fit
  "$SRC_DIR"/**/*.fits
)

if (( ${#FITS_FILES[@]} == 0 )); then
  echo "No FITS files found."
  exit 0
fi

# ---------------- PROCESS EACH FILE ----------------
for FIT in "${FITS_FILES[@]}"; do
  REL_FILE="${FIT#$SRC_DIR/}"
  REL_DIR="${REL_FILE:h}"
  BASENAME="${FIT:t}"
  NAME="${BASENAME:r}"

  # Create mirrored output folder
  OUT_DIR="$DST_DIR/$REL_DIR"
  mkdir -p "$OUT_DIR"

  echo "Processing: $REL_FILE"

  FIT_DIR="${FIT:h}"
  SCRIPT_NAME="convert.ssf"
  SCRIPT_PATH="$FIT_DIR/$SCRIPT_NAME"
  FIT_ABS_PATH="$FIT"
  OUTPUT_PATH="$OUT_DIR/$NAME"

# Write Siril script with cd inside
cat > "$SCRIPT_PATH" <<EOF
requires 1.4.0
cd "$FIT_DIR"
load "$BASENAME"
convert light -debayer -out=process
load process/light_00001.fit
savetif "$OUTPUT_PATH"
close
exit
EOF

  # Run Siril using the absolute path to the script
  siril-cli -s "$SCRIPT_PATH"

  # Clean up
  rm -rf "$FIT_DIR/process" "$SCRIPT_PATH"
done

echo
echo "Done."

