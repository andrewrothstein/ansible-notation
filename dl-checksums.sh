#!/usr/bin/env sh
set -e
MIRROR=https://github.com/notaryproject/notation/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT INT TERM

# https://github.com/notaryproject/notation/releases/download/v1.1.1/notation_1.1.1_checksums.txt
# https://github.com/notaryproject/notation/releases/download/v1.1.1/notation_1.1.1_darwin_arm64.tar.gz

dl()
{
    ver=$1
    lhashes=$2
    os=$3
    arch=$4
    archive_type=${5:-"tar.gz"}
    platform="${os}_${arch}"
    file="notation_${ver}_${platform}.${archive_type}"
    url="${MIRROR}/v${ver}/${file}"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lhashes")
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "ERROR: no valid sha256 for $file in checksums of $ver" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1
    cfile="notation_${ver}_checksums.txt"
    lhashes="${DIR}/${cfile}"

    # https://github.com/notaryproject/notation/releases/download/v1.1.1/notation_1.1.1_checksums.txt
    csums_url="${MIRROR}/v${ver}/${cfile}"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lhashes" "$csums_url"

    printf "  # %s\n" "$csums_url"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lhashes" darwin amd64
    dl "$ver" "$lhashes" darwin arm64
    dl "$ver" "$lhashes" linux amd64
    dl "$ver" "$lhashes" linux arm64
    dl "$ver" "$lhashes" windows amd64 zip
}

for v in "${@:-1.3.2}"; do
    dl_ver "$v"
done
