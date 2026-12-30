#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/build/get-plugin-id.sh"

submodules=()

apply_filter="${1:-${APPLY_FILTER:-false}}"
changed_plugins="${2:-${CHANGED_PLUGINS:-}}"

while read -r line; do
    sha=$(echo "$line" | awk '{print $1}')
    name=$(echo "$line" | awk '{print $2}')

    if [[ "$apply_filter" == "true" ]] && ! grep -qxF "$name" <<< "$changed_plugins"; then
        continue
    fi

    url=$(git config --get submodule."$name".url)
    if [[ -n "$url" ]]; then
        owner=$(echo "$url" | sed -E 's|https://github.com/([^/]+)/.*|\1|')
        repo=$(echo "$url" | sed -E 's|https://github.com/[^/]+/([^/]+).*|\1|' | sed 's/.git$//')
        
        id=$(get_plugin_id "$name")
        [[ -f "$name/millennium.toml" ]] && format="star" || format="loose"

        submodules+=("{\"repository\": \"$owner/$repo\", \"sha\": \"$sha\", \"id\": \"$id\", \"format\": \"$format\"}")
    fi
done < <(git submodule)

jq -cn --argjson submodules "[$(IFS=,; echo "${submodules[*]}")]" '{submodules: $submodules}'
