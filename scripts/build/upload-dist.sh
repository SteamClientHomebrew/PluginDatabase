#!/bin/bash
set -euo pipefail

id=$1
format=$2
release_dir=$3

if [[ ! "$id" =~ ^[0-9a-f]{40}$ ]]; then
  echo "::error::Invalid plugin id '$id'"
  exit 1
fi

case "$format" in
  star) extension="star" ;;
  loose) extension="zip" ;;
  *) echo "::error::Unknown plugin format '$format'"; exit 1 ;;
esac

file="$release_dir/$id.$extension"
if [[ ! -f "$file" || -L "$file" ]]; then
  echo "::error::$id.$extension is missing from the build artifact"
  exit 1
fi

echo "::group::Upload"
echo "Uploading $format plugin with id $id"
scp "$file" ubuntu@"$SSH_HOST":~/net/storage/steambrew/plugins/"$id.$extension" || { echo "::error::Failed to upload plugin to server"; exit 1; }
echo "Successfully uploaded plugin."
echo "::endgroup::"
