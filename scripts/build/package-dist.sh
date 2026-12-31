#!/bin/bash
set -euo pipefail

id=$1
format=$2
output_dir=$3

mkdir -p "$output_dir"
output_dir="$(cd "$output_dir" && pwd)"

if [[ "$format" == "star" ]]; then
  star_files=(dist/*.star)
  if [[ ${#star_files[@]} -ne 1 || ! -f "${star_files[0]}" ]]; then
    echo "::error::Expected exactly one .star file in dist"
    exit 1
  fi

  cp "${star_files[0]}" "$output_dir/$id.star"
  exit 0
fi

echo "Building plugin archive..."
(cd dist && zip -r "$output_dir/$id.zip" .)
echo "Successfully built plugin."
