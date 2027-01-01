#!/usr/bin/env bash
# Kiểm vùng sở hữu của PR (xem docs/OWNERSHIP.md).
# Từ 01/01/2027 (D-173) Claude và Codex sửa được mọi nơi như nhau, nên script chỉ còn giữ hai việc:
#   claude/*, codex/*: chặn sửa assets/maps/ (map chỉ Tuán sửa)
#   claude/*, codex/*: in cảnh báo khi PR sửa tệp luật hoặc CI, để Tuán để ý khi duyệt (không chặn)
#   nhánh khác (của Tuán): chỉ liệt kê
set -euo pipefail

BRANCH="${HEAD_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
BASE="${BASE_REF:-origin/main}"

CHANGED="$(git diff --name-only "$BASE"...HEAD)"
if [ -z "$CHANGED" ]; then
	echo "Không có file nào thay đổi."
	exit 0
fi

case "$BRANCH" in
claude/* | codex/*) ;;
*)
	echo "Nhánh $BRANCH không thuộc claude/ hay codex/: chỉ liệt kê, không chặn."
	echo "$CHANGED"
	exit 0
	;;
esac

# Chỉ Tuán sửa
is_tuan_zone() {
	case "$1" in
	assets/maps/*) return 0 ;;
	*) return 1 ;;
	esac
}
# Tệp luật và CI: sửa được, nhưng Tuán cần biết khi duyệt
is_rule_file() {
	case "$1" in
	AGENTS.md | CLAUDE.md | docs/OWNERSHIP.md) return 0 ;;
	.github/* | .claude/* | .roblox-kb/*) return 0 ;;
	*/*) return 1 ;;
	*) return 0 ;; # tệp cấu hình ở gốc repo
	esac
}

violations=()
rule_files=()
while IFS= read -r file; do
	[ -z "$file" ] && continue
	if is_tuan_zone "$file"; then
		violations+=("$file (map chỉ Tuán sửa)")
	elif is_rule_file "$file"; then
		rule_files+=("$file")
	fi
done <<<"$CHANGED"

if [ "${#rule_files[@]}" -gt 0 ]; then
	echo "::warning::Nhánh $BRANCH sửa tệp luật, CI hoặc cấu hình. Tuán xem kỹ các tệp này khi duyệt:"
	printf '  - %s\n' "${rule_files[@]}"
fi

if [ "${#violations[@]}" -gt 0 ]; then
	echo "::error::Nhánh $BRANCH sửa file ngoài vùng được phép (xem docs/OWNERSHIP.md):"
	printf '  - %s\n' "${violations[@]}"
	exit 1
fi

echo "Nhánh $BRANCH chỉ sửa file trong vùng được phép ($(echo "$CHANGED" | wc -l | tr -d ' ') file)."
