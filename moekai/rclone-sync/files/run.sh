#!/bin/sh
set -u
set -f

MODE="${1:-run}"
WORK_DIR="/tmp/rclone-sync"
RUN_LOG="${WORK_DIR}/run.log"
SUMMARY="${WORK_DIR}/summary.log"
RUN_DATE="$(date -u +%Y-%m-%d)"
FAILED=0

INCLUDE="${INCLUDE:-}"
EXCLUDE="${EXCLUDE:-}"
SOURCE_PATH="${SOURCE_PATH:-}"
DESTINATION_PATH="${DESTINATION_PATH:-}"
EXTRA_ARGS="${EXTRA_ARGS:-}"
LAYOUT="${LAYOUT:-backup}"
STATS_INTERVAL="${STATS_INTERVAL:-1m}"
[ "${LAYOUT}" != "plain" ] || ARCHIVE_ENABLED="false"

mkdir -p "${WORK_DIR}"
[ -e "${RCLONE_CONFIG}" ] || : > "${RCLONE_CONFIG}"
: > "${RUN_LOG}"
: > "${SUMMARY}"

log() {
  printf '%s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*" | tee -a "${RUN_LOG}"
}

join_path() {
  _joined=""
  for _part in "$@"; do
    [ -n "${_part}" ] && _joined="${_joined:+${_joined}/}${_part}"
  done
  printf '%s' "${_joined}"
}

current_destination() {
  if [ "${LAYOUT}" = "plain" ]; then
    destination "$@"
  else
    destination current "$@"
  fi
}

destination() {
  printf '%s:%s' "${DESTINATION_REMOTE}" "$(join_path "${DESTINATION_PATH}" "$@")"
}

obscure_passwords() {
  env | sed -n 's/^\(RCLONE_CONFIG_[A-Za-z0-9_]*\)_TYPE=crypt$/\1/p' > "${WORK_DIR}/crypt-remotes"
  while read -r _prefix; do
    for _suffix in PASSWORD PASSWORD2; do
      eval "_value=\${${_prefix}_${_suffix}:-}"
      [ -n "${_value}" ] || continue
      _obscured="$(printf '%s' "${_value}" | rclone obscure -)" || return 1
      eval "export ${_prefix}_${_suffix}=\"\${_obscured}\""
    done
  done < "${WORK_DIR}/crypt-remotes"
}

discover() {
  if ! rclone lsf --dirs-only "${SOURCE_REMOTE}:" < /dev/null > "${WORK_DIR}/discovered" 2> "${WORK_DIR}/discover.err"; then
    log "Discovery on ${SOURCE_REMOTE} failed"
    cat "${WORK_DIR}/discover.err" | tee -a "${RUN_LOG}"
    return 1
  fi
  : > "${WORK_DIR}/units"
  sed 's|/$||' "${WORK_DIR}/discovered" | while read -r _name; do
    [ -n "${_name}" ] || continue
    if [ -n "${INCLUDE}" ] && ! printf '%s\n' "${INCLUDE}" | grep -Fxq -- "${_name}"; then
      continue
    fi
    if printf '%s\n' "${EXCLUDE}" | grep -Fxq -- "${_name}"; then
      continue
    fi
    printf '%s\n' "${_name}" >> "${WORK_DIR}/units"
  done
  if [ ! -s "${WORK_DIR}/units" ]; then
    log "Discovery on ${SOURCE_REMOTE} returned no buckets to process"
    return 1
  fi
}

record() {
  if [ "$2" -eq 0 ]; then
    printf '%s: OK\n' "$1" >> "${SUMMARY}"
  else
    printf '%s: FAILED (exit %s)\n' "$1" "$2" >> "${SUMMARY}"
    FAILED=$((FAILED + 1))
  fi
}

run_rclone() {
  { rclone "$@" < /dev/null 2>&1; echo "$?" > "${WORK_DIR}/status"; } | tee -a "${RUN_LOG}"
  return "$(cat "${WORK_DIR}/status")"
}

sync_unit() {
  _name="$1"
  _source="$2"
  _target="$3"
  _archive="$4"
  log "[${_name}] ${OPERATION} started"
  set -- "${OPERATION}" "${_source}" "${_target}" --max-delete "${MAX_DELETE}" --log-level "${LOG_LEVEL}" --stats "${STATS_INTERVAL}" --stats-one-line
  [ -z "${TRANSFERS:-}" ] || set -- "$@" --transfers "${TRANSFERS}"
  [ -z "${CHECKERS:-}" ] || set -- "$@" --checkers "${CHECKERS}"
  [ -z "${BANDWIDTH_LIMIT:-}" ] || set -- "$@" --bwlimit "${BANDWIDTH_LIMIT}"
  if [ "${ARCHIVE_ENABLED}" = "true" ]; then
    set -- "$@" --backup-dir "${_archive}" --suffix "-$(date -u +%H%M%S)" --suffix-keep-extension
  fi
  _old_ifs="${IFS}"
  IFS='
'
  # shellcheck disable=SC2086
  set -- "$@" ${EXTRA_ARGS}
  IFS="${_old_ifs}"
  run_rclone "$@"
  record "${_name}" "$?"
}

check_unit() {
  _name="$1"
  _source="$2"
  _target="$3"
  _command="check"
  if rclone listremotes --long < /dev/null | grep -Eq "^${DESTINATION_REMOTE}:[[:space:]]+crypt[[:space:]]*$"; then
    _command="cryptcheck"
  fi
  log "[${_name}] ${_command} started"
  set -- "${_command}" "${_source}" "${_target}" --log-level "${LOG_LEVEL}" --stats "${STATS_INTERVAL}" --stats-one-line
  [ "${OPERATION}" != "copy" ] || set -- "$@" --one-way
  [ -z "${CHECK_CHECKERS:-}" ] || set -- "$@" --checkers "${CHECK_CHECKERS}"
  set -- "$@" --min-age "${CHECK_MIN_AGE:-24h}"
  [ -z "${BANDWIDTH_LIMIT:-}" ] || set -- "$@" --bwlimit "${BANDWIDTH_LIMIT}"
  run_rclone "$@"
  record "${_name}" "$?"
}

for_each_unit() {
  _action="$1"
  if [ -n "${SOURCE_PATH}" ]; then
    "${_action}" "${SOURCE_PATH}" "${SOURCE_REMOTE}:${SOURCE_PATH}" "$(current_destination)" "$(destination archive "${RUN_DATE}")"
    return
  fi
  discover || { FAILED=$((FAILED + 1)); printf 'discovery: FAILED\n' >> "${SUMMARY}"; return; }
  while read -r _unit; do
    "${_action}" "${_unit}" "${SOURCE_REMOTE}:${_unit}" "$(current_destination "${_unit}")" "$(destination archive "${_unit}" "${RUN_DATE}")"
  done < "${WORK_DIR}/units"
}

list_dirs() {
  rclone lsf --dirs-only "$1" < /dev/null 2> /dev/null | sed 's|/$||'
}

prune_archive() {
  [ "${ARCHIVE_ENABLED}" = "true" ] || return 0
  _cutoff="$(date -u -d "@$(( $(date -u +%s) - RETENTION_DAYS * 86400 ))" +%Y%m%d)"
  if [ -n "${SOURCE_PATH}" ]; then
    printf '%s\n' "$(destination archive)" > "${WORK_DIR}/archive-roots"
  else
    list_dirs "$(destination archive)" | while read -r _bucket; do
      [ -z "${_bucket}" ] || printf '%s\n' "$(destination archive "${_bucket}")"
    done > "${WORK_DIR}/archive-roots"
  fi
  while read -r _root; do
    list_dirs "${_root}" > "${WORK_DIR}/archive-dates"
    while read -r _date; do
      case "${_date}" in
        [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
        *) continue ;;
      esac
      [ "$(printf '%s' "${_date}" | tr -d '-')" -lt "${_cutoff}" ] || continue
      log "Purging expired archive ${_root}/${_date}"
      run_rclone purge "${_root}/${_date}" || FAILED=$((FAILED + 1))
    done < "${WORK_DIR}/archive-dates"
  done < "${WORK_DIR}/archive-roots"
}

json_escape() {
  printf '%s' "$1" | tr -d '\r' | tr '\t' ' ' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' | awk 'BEGIN { ORS = "\\n" } { print }' | sed 's/\\n$//'
}

notify() {
  [ -n "${NOTIFY_URL:-}" ] || return 0
  if [ "${FAILED}" -eq 0 ]; then
    _state="finish"
    _type="success"
    _title="${NOTIFY_FINISH_TITLE}"
    _body="${NOTIFY_FINISH_BODY}"
  else
    _state="fail"
    _type="failure"
    _title="${NOTIFY_FAIL_TITLE}"
    _body="${NOTIFY_FAIL_BODY}"
  fi
  case " ${NOTIFY_STATES:-finish fail} " in
    *" ${_state} "*) ;;
    *) return 0 ;;
  esac
  _label="${JOB_NAME}"
  [ "${MODE}" != "check" ] || _label="${JOB_NAME} check"
  _title="$(printf '%s' "${_title}" | sed "s/\${JOB}/${_label}/g")"
  _message="${_body}
$(cat "${SUMMARY}")"
  if [ "${NOTIFY_SEND_LOGS:-true}" = "true" ]; then
    _message="${_message}

$(tail -c 3000 "${RUN_LOG}")"
  fi
  _payload="\"title\":\"$(json_escape "${_title}")\",\"body\":\"$(json_escape "${_message}")\",\"type\":\"${_type}\",\"format\":\"${NOTIFY_FORMAT:-text}\""
  if [ -n "${NOTIFY_KEY:-}" ]; then
    [ -z "${NOTIFY_TAG:-}" ] || _payload="${_payload},\"tag\":\"$(json_escape "${NOTIFY_TAG}")\""
    _endpoint="${NOTIFY_URL}/notify/${NOTIFY_KEY}"
  elif [ -n "${NOTIFY_SERVICES:-}" ]; then
    _payload="${_payload},\"urls\":\"$(printf '%s' "${NOTIFY_SERVICES}" | tr '\n' ',' | sed 's/,$//')\""
    _endpoint="${NOTIFY_URL}/notify"
  else
    log "Notification skipped as neither a key nor services are set"
    return 0
  fi
  wget -q -O /dev/null -T 30 --header "Content-Type: application/json" --post-data "{${_payload}}" "${_endpoint}" || log "Notification failed"
}

obscure_passwords || { log "Obscuring crypt passwords failed"; FAILED=$((FAILED + 1)); }

if [ "${FAILED}" -eq 0 ]; then
  case "${MODE}" in
    run)
      for_each_unit sync_unit
      prune_archive
      ;;
    check)
      for_each_unit check_unit
      ;;
    *)
      log "Unknown mode ${MODE}"
      FAILED=$((FAILED + 1))
      ;;
  esac
fi

log "Summary"
cat "${SUMMARY}"
notify
[ "${FAILED}" -eq 0 ]
