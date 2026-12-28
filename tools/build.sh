#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_DIR}/settings.env"
OUTPUT_DIR="${PROJECT_DIR}/dist"

declare -A ENV_VALUES=()

trim() {
  local value="$1"

  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"

  if [[ ${#value} -ge 2 ]]; then
    if [[ "${value:0:1}" == '"' && "${value: -1}" == '"' ]]; then
      value="${value:1:${#value}-2}"
    elif [[ "${value:0:1}" == "'" && "${value: -1}" == "'" ]]; then
      value="${value:1:${#value}-2}"
    fi
  fi

  printf '%s' "${value}"
}

load_env_file() {
  local file="$1"
  local line key value

  if [[ ! -f "${file}" ]]; then
    printf 'Build input not found: %s\n' "${file}" >&2
    exit 1
  fi

  while IFS= read -r line || [[ -n "${line}" ]]; do
    line="${line%$'\r'}"
    [[ -z "${line//[[:space:]]/}" ]] && continue
    [[ "${line}" =~ ^[[:space:]]*# ]] && continue
    [[ "${line}" != *=* ]] && continue

    key="$(trim "${line%%=*}")"
    value="$(trim "${line#*=}")"
    [[ -n "${key}" ]] && ENV_VALUES["${key}"]="${value}"
  done < "${file}"
}

build_file() {
  local source_file="$1"
  local destination_file="$2"
  local source_path="${PROJECT_DIR}/${source_file}"
  local output_path="${OUTPUT_DIR}/${destination_file}"
  local content key placeholder value unresolved

  if [[ ! -f "${source_path}" ]]; then
    printf 'Build input not found: %s\n' "${source_path}" >&2
    exit 1
  fi

  mkdir -p -- "$(dirname -- "${output_path}")"
  if [[ "${source_file}" != *".template"* ]]; then
    cp -- "${source_path}" "${output_path}"
    printf 'Generated %s\n' "${output_path}"
    return
  fi

  content="$(cat -- "${source_path}")"

  for key in "${!ENV_VALUES[@]}"; do
    placeholder="__${key}__"
    if [[ "${content}" == *"${placeholder}"* && -z "$(trim "${ENV_VALUES[${key}]}")" ]]; then
      printf 'Missing or empty .env value for template placeholder: %s\n' "${key}" >&2
      exit 1
    fi
    value="${ENV_VALUES[${key}]}"
    content="${content//"${placeholder}"/"${value}"}"
  done

  unresolved="$(printf '%s\n' "${content}" | grep -Eo '__[A-Za-z_][A-Za-z0-9_]*__' | head -n 1 || true)"
  if [[ -n "${unresolved}" ]]; then
    unresolved="${unresolved:2:${#unresolved}-4}"
    printf 'Missing .env value for template placeholder: %s\n' "${unresolved}" >&2
    exit 1
  fi

  printf '%s' "${content}" > "${output_path}"
  printf 'Generated %s\n' "${output_path}"
}

load_env_file "${ENV_FILE}"

rm -rf -- "${OUTPUT_DIR}" && mkdir -p -- "${OUTPUT_DIR}"

build_file "docker-compose.template.yaml" "docker-compose.yaml"
build_file "config.template.yaml"         "config.yaml"
build_file "dashboard.template.env"       "dashboard.env"
build_file "proxy.template.env"           "proxy.env"
build_file "traefik-dynamic.yaml"         "traefik-dynamic.yaml"
build_file "appsec.yaml"                  "crowdsec/acquis.d/appsec.yaml"