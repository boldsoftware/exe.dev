#!/bin/bash
set -euo pipefail

# retry runs a command up to N times, riding over transient failures such as
# Docker Hub returning a 502 while resolving the golang base image. Backoff
# grows with each attempt.
retry() {
    local attempts="$1"
    shift
    local n=1
    until "$@"; do
        if [[ "${n}" -ge "${attempts}" ]]; then
            return 1
        fi
        echo "protos: command failed (attempt ${n}/${attempts}); retrying in $((n * 5))s..." >&2
        sleep "$((n * 5))"
        n=$((n + 1))
    done
}

# install_generated copies the generated tree exported to $1 into pkg/,
# replacing only the files whose contents changed, each by rename.
#
# The build must not export into pkg/ itself: buildkit's local exporter (like
# limactl cp) puts each file in place empty and fills it in afterwards, and CI
# compiles Go packages that import pkg/api while make protos runs, so a
# concurrent build could parse a half-written .pb.go and fail with "expected
# 'package', found 'EOF'". A rename swaps the whole file at once, and files
# that didn't change aren't touched at all.
install_generated() {
    local src="$1" rel dst tmp
    while IFS= read -r -d '' rel; do
        rel="${rel#./}"
        dst="pkg/${rel}"
        cmp -s "${src}/${rel}" "${dst}" && continue
        mkdir -p "$(dirname "${dst}")"
        # A dot file next to the target, so the rename stays on one filesystem
        # and go build ignores the file meanwhile.
        tmp="$(mktemp "$(dirname "${dst}")/.protos.XXXXXX")"
        if ! { cat "${src}/${rel}" >"${tmp}" && chmod 0644 "${tmp}" && mv -f "${tmp}" "${dst}"; }; then
            rm -f "${tmp}"
            return 1
        fi
    done < <(cd "${src}" && find . -type f -print0)
}

build_with_docker() {
    local -a cmd=()
    read -r -a cmd <<<"${DOCKER:-docker}"
    if [[ ${#cmd[@]} -eq 0 ]] || ! command -v "${cmd[0]}" >/dev/null 2>&1; then
        return 1
    fi
    "${cmd[@]}" info >/dev/null 2>&1 || return 1
    "${cmd[@]}" buildx version >/dev/null 2>&1 || return 1
    # The privilege prefix, if the caller asked for one (DOCKER="sudo docker").
    local -a priv=()
    case "$(basename "${cmd[0]}")" in
    sudo | doas) priv=("${cmd[0]}") ;;
    esac
    # --pull=false reuses the locally cached base image instead of forcing a
    # refresh of the floating golang:latest tag against Docker Hub on every
    # build. A busy CI box already has the image; a flaky registry must not
    # fail a build whose base image is present. (A cold cache still fetches.)
    local out status=0
    out="$(mktemp -d)"
    retry 3 "${cmd[@]}" buildx build --pull=false -f ./Dockerfile.protobuf --output "type=local,dest=${out}" . || status=$?
    if [[ "${status}" -eq 0 ]]; then
        install_generated "${out}" || status=$?
    fi
    # With DOCKER="sudo docker", the exported files are root's.
    "${priv[@]+"${priv[@]}"}" rm -rf "${out}"
    exit "${status}"
}

# build_with_lima_nerdctl builds inside the Lima VM named "default", which ships
# containerd/nerdctl. The build output lands inside the VM, so copy it back to
# pkg/. This gives macOS developers a code-generation path without Docker.
build_with_lima_nerdctl() {
    command -v limactl >/dev/null 2>&1 || return 1
    limactl shell default -- nerdctl version >/dev/null 2>&1 || return 1

    local tmp out status=0
    tmp="$(limactl shell default -- mktemp -d)" || return 1
    out="$(mktemp -d)"
    retry 3 limactl shell default -- nerdctl build -f ./Dockerfile.protobuf --output "type=local,dest=${tmp}" . || status=$?
    if [[ "${status}" -eq 0 ]]; then
        limactl cp -r "default:${tmp}/." "${out}/" && install_generated "${out}" || status=$?
    fi
    limactl shell default -- rm -rf "${tmp}" >/dev/null 2>&1 || true
    rm -rf "${out}"
    exit "${status}"
}

build_with_docker || build_with_lima_nerdctl || {
    echo "protos: need Docker buildx (set \$DOCKER to override the docker command) or a Lima VM named default" >&2
    exit 1
}
