#!/usr/bin/env bash

# DJI Osmo Action 5 Pro creates a .LRF file alongside each video .MP4
# LRF stands for "low resolution file", and is a low-resolution MP4
# However, most asset management software and most video players do not recognise this file extension by default
# This script writes its original .LRF filename to its XMP Source field, then renames its file extension to .MP4
# A suffix is added to its file name to distinguish it from the full-resolution .MP4 that it accompanies

# Requires: exiftool, https://exiftool.org/

INPUT_DIR="Videos-source/oa5p"
NAME="Yu Shiyang"
OUTPUT_SUFFIX="_lowres"
OUTPUT_EXTENSION=".MP4"

counter=0
lrf_mv_strings=()

while read -r file; do
	if [ -n "$file" ]; then
		((counter++))

		input_file="$INPUT_DIR/$file"
		input_filename="$(basename "$input_file")"
		input_base_name="$(basename "$input_file" .LRF)"
		input_parent_dir="$(dirname "$input_file")"

		exiftool "$input_file" -IPTC:Source= -XMP-dc:Source="$NAME ($input_filename)" -IPTCDigest=new -overwrite_original

		new_filename="$input_base_name$OUTPUT_SUFFIX$OUTPUT_EXTENSION"
		mv -n "$input_file" "$input_parent_dir/$new_filename"

		lrf_mv_strings+=("$input_filename -> $new_filename")
	fi
done <<< "$(find "$INPUT_DIR" -type f -name '*.LRF' -printf '%P\n')"

echo ""
if [ ${#lrf_mv_strings[@]} -eq 0 ]; then
	echo "Set XMP Source field and renamed 0 out of $counter original *.LRF files"
else
	echo "Set XMP Source field and renamed ${#lrf_mv_strings[@]} out of $counter original .LRF files:"
	for mv_string in "${lrf_mv_strings[@]}"; do
		echo "$mv_string"
	done
	echo ""
fi
