#!/usr/bin/env bash
# push.sh - отправить коммиты пака локаций по всем его репозиториям.
#
# Пак - это несколько git-репозиториев:
#   уровни и textures (сабмодули gamedata\, по репо на каждый) -> GitLab great-war/level_packs/<группа>/<имя>
#   gamedata                                                    -> GitLab great-war/level_packs/<группа>/gamedata
#   корень пака (addon.ltx, catalog\, .github\, сабмодуль gamedata) -> GitHub Global-War-Addons/<id>
#
# Порядок отправки: сначала сабмодули, потом gamedata, потом корень. Корень уходит БЕЗ сабмодулей
# (--recurse-submodules=no): содержимое gamedata\ и уровней живёт только на GitLab, на GitHub - одни ссылки.
#
# Запускать из любого места (скрипт лежит в .github\ пака и сам находит корень пака):
#
#   bash .github/push.sh                отправить коммиты всех репозиториев пака
#   bash .github/push.sh --check        только проверить: нечего ли коммитить и что уже в origin (ничего не отправляет)
#   bash .github/push.sh --allow-dirty  отправлять, даже если в рабочих копиях есть незакоммиченное (в пуш оно не попадёт)
#   bash .github/push.sh --pack         то же, что без ключей (для явности)
#
# Windows: запускать в Git Bash. Нужен доступ по SSH к GitLab и GitHub (проверка: ssh -T git@gitlab.com).
set -uo pipefail

PUSH=1
ALLOW_DIRTY=0
for arg in "$@"; do
  case "$arg" in
    -h | --help)
      sed -n '2,22p' "$0"
      exit 0
      ;;
    --check | --dry-run)
      PUSH=0
      ;;
    --push | --pack)
      PUSH=1
      ;;
    --allow-dirty)
      ALLOW_DIRTY=1
      ;;
    *)
      echo "push.sh: неизвестный ключ: $arg (см. --help)" >&2
      exit 2
      ;;
  esac
done

die() {
  echo "push.sh: $*" >&2
  exit 1
}

step() {
  echo "push.sh: $*"
}

PACK=$(cd "$(dirname "$0")/.." && pwd) || die "не удалось определить папку пака"
GAMEDATA="$PACK/gamedata"

[ -f "$PACK/addon.ltx" ] || die "рядом нет addon.ltx: $PACK - это не папка пака"
git -C "$PACK" rev-parse --git-dir >/dev/null 2>&1 || die "корень пака не git-репозиторий: $PACK"
[ -d "$GAMEDATA" ] || die "нет папки gamedata: $GAMEDATA"
git -C "$GAMEDATA" rev-parse --git-dir >/dev/null 2>&1 || die "gamedata не git-репозиторий: $GAMEDATA"

ID=$(sed -nE 's/^[[:space:]]*id[[:space:]]*=[[:space:]]*([^[:space:];]+).*/\1/p' "$PACK/addon.ltx" | head -n 1)
[ -n "$ID" ] || die "в addon.ltx нет строки 'id = ...'"

ROOT_REMOTE=""
for r in github origin; do
  if git -C "$PACK" remote get-url "$r" >/dev/null 2>&1; then
    ROOT_REMOTE="$r"
    break
  fi
done
[ -n "$ROOT_REMOTE" ] || die "у корня пака нет remote 'github' или 'origin'"

LEVEL_URL_RE='gitlab\.com[:/]great-war/level_packs/[^/]+/[^/]+(\.git)?$'

# --- что уже в origin ------------------------------------------------------
# remote_head <репо> <remote> -> sha master в origin или пусто, если ветки там нет
remote_head() {
  git -C "$1" ls-remote --heads "$2" refs/heads/master 2>/dev/null | awk 'NR==1{print $1}'
}

# report <репо> <remote> <подпись> -> печатает состояние; код возврата 0, если всё уже отправлено
report() {
  local repo="$1" remote="$2" label="$3" head remote_sha
  head=$(git -C "$repo" rev-parse HEAD) || die "$label: не удалось прочитать HEAD"
  remote_sha=$(remote_head "$repo" "$remote")
  if [ -z "$remote_sha" ]; then
    echo "  $label: ветки master в $remote ещё нет (HEAD $(git -C "$repo" rev-parse --short=9 HEAD))"
    return 1
  fi
  if [ "$remote_sha" = "$head" ]; then
    echo "  $label: отправлено ($(git -C "$repo" rev-parse --short=9 HEAD))"
    return 0
  fi
  local ahead behind
  ahead=$(git -C "$repo" rev-list --count "$remote_sha..HEAD" 2>/dev/null || echo '?')
  behind=$(git -C "$repo" rev-list --count "HEAD..$remote_sha" 2>/dev/null || echo '?')
  echo "  $label: не отправлено: впереди $ahead, в origin есть ещё $behind (HEAD $(git -C "$repo" rev-parse --short=9 HEAD), origin $(echo "$remote_sha" | cut -c1-9))"
  return 1
}

# --- проверки до отправки --------------------------------------------------
check_repo() {
  local repo="$1" label="$2" branch
  branch=$(git -C "$repo" symbolic-ref -q --short HEAD) ||
    die "$label: отсоединённый HEAD (detached) - переключитесь на ветку"
  [ "$branch" = "master" ] || die "$label: ветка '$branch', а пак публикуется из master"
  local dirty
  dirty=$(git -C "$repo" status --porcelain 2>/dev/null)
  if [ -n "$dirty" ]; then
    if [ "$ALLOW_DIRTY" -eq 1 ] || [ "$PUSH" -eq 0 ]; then
      echo "  $label: есть незакоммиченное (в пуш не попадёт):"
    else
      echo "push.sh: $label: есть незакоммиченное - закоммитьте или запустите с --allow-dirty:" >&2
    fi
    echo "$dirty" | sed 's/^/      /' >&2
    [ "$ALLOW_DIRTY" -eq 1 ] || [ "$PUSH" -eq 0 ] || exit 1
  fi
}

check_url() {
  local repo="$1" remote="$2" label="$3" url
  url=$(git -C "$repo" remote get-url "$remote" 2>/dev/null) ||
    die "$label: нет remote '$remote'"
  if ! [[ "$url" =~ $LEVEL_URL_RE ]]; then
    die "$label: remote '$remote' не в gitlab.com/great-war/level_packs: $url"
  fi
  echo "$url"
}

# --- сбор списка сабмодулей ------------------------------------------------
SUBS=()
if [ -f "$GAMEDATA/.gitmodules" ]; then
  while IFS= read -r path; do
    [ -n "$path" ] && SUBS+=("$path")
  done < <(git -C "$GAMEDATA" config --file "$GAMEDATA/.gitmodules" --get-regexp '^submodule\..*\.path$' | awk '{print $2}')
fi
[ "${#SUBS[@]}" -gt 0 ] || echo "push.sh: внимание: в gamedata нет сабмодулей (.gitmodules пуст)" >&2

echo "push.sh: пак $ID"
echo "push.sh: папка $PACK"
echo "push.sh: сабмодулей gamedata: ${#SUBS[@]}"
echo "push.sh: корень пака уходит в '$ROOT_REMOTE': $(git -C "$PACK" remote get-url "$ROOT_REMOTE") (без сабмодулей)"
echo

step "проверяю рабочие копии"
check_repo "$PACK" "корень"
check_repo "$GAMEDATA" "gamedata"
for sub in "${SUBS[@]}"; do
  [ -d "$GAMEDATA/$sub" ] || die "сабмодуль $sub не выгружен: git -C \"$GAMEDATA\" submodule update --init --recursive"
  check_url "$GAMEDATA/$sub" origin "$sub" >/dev/null
  check_repo "$GAMEDATA/$sub" "$sub"
done

step "сверяю с origin (git ls-remote, сеть)"
PENDING=0
declare -a TODO_SUBS=()
for sub in "${SUBS[@]}"; do
  report "$GAMEDATA/$sub" origin "$sub" || {
    PENDING=$((PENDING + 1))
    TODO_SUBS+=("$sub")
  }
done
GAMEDATA_PENDING=0
report "$GAMEDATA" origin "gamedata" || {
  PENDING=$((PENDING + 1))
  GAMEDATA_PENDING=1
}
ROOT_PENDING=0
report "$PACK" "$ROOT_REMOTE" "корень" || {
  PENDING=$((PENDING + 1))
  ROOT_PENDING=1
}
echo

if [ "$PENDING" -eq 0 ]; then
  step "готово: все репозитории пака уже отправлены"
  exit 0
fi
echo "push.sh: репозиториев с неотправленными коммитами: $PENDING"

if [ "$PUSH" -eq 0 ]; then
  step "режим --check: ничего не отправляю"
  exit 1
fi
echo

step "отправляю сабмодули gamedata (${#TODO_SUBS[@]} шт.) -> GitLab"
for sub in "${TODO_SUBS[@]}"; do
  git -C "$GAMEDATA/$sub" push -q -u origin master || die "$sub: git push не прошёл"
  echo "  $sub: отправлено ($(git -C "$GAMEDATA/$sub" rev-parse --short=9 HEAD))"
done

if [ "$GAMEDATA_PENDING" -eq 1 ]; then
  step "отправляю gamedata -> GitLab"
  git -C "$GAMEDATA" push -q -u origin master || die "gamedata: git push не прошёл"
  echo "  gamedata: отправлено ($(git -C "$GAMEDATA" rev-parse --short=9 HEAD))"
fi

if [ "$ROOT_PENDING" -eq 1 ]; then
  step "отправляю корень пака -> $ROOT_REMOTE ($(git -C "$PACK" remote get-url "$ROOT_REMOTE")) без сабмодулей"
  git -C "$PACK" push -q -u --recurse-submodules=no "$ROOT_REMOTE" master ||
    die "корень: git push не прошёл"
  echo "  корень: отправлено ($(git -C "$PACK" rev-parse --short=9 HEAD))"
fi
echo

step "проверяю, что всё ушло"
STILL=0
for sub in "${SUBS[@]}"; do
  report "$GAMEDATA/$sub" origin "$sub" >/dev/null || {
    echo "  НЕ ОТПРАВЛЕНО: $sub" >&2
    STILL=$((STILL + 1))
  }
done
report "$GAMEDATA" origin "gamedata" >/dev/null || {
  echo "  НЕ ОТПРАВЛЕНО: gamedata" >&2
  STILL=$((STILL + 1))
}
report "$PACK" "$ROOT_REMOTE" "корень" >/dev/null || {
  echo "  НЕ ОТПРАВЛЕНО: корень" >&2
  STILL=$((STILL + 1))
}
if [ "$STILL" -ne 0 ]; then
  die "после отправки осталось неотправленных репозиториев: $STILL (повторите запуск)"
fi

step "готово: сабмодули и gamedata в GitLab, корень в GitHub, всё сверено"
