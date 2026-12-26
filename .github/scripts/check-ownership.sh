#!/usr/bin/env bash
# Kiểm tra PR chỉ sửa file trong vùng của người làm (xem docs/OWNERSHIP.md).
# Claude và Codex cùng dùng một tài khoản GitHub, nên phân biệt theo tên nhánh:
#   codex/*  : chỉ được sửa vùng của Codex
#   codex/tiep-quan-*: việc Tuán giao Codex tiếp quản, sửa được mọi nơi trừ map, file luật, CI và cấu hình
#   claude/* : được sửa assets/ (trừ maps) và tools/; src/Shared/Data chỉ trong PR đổi hợp đồng (có sửa Contracts/Version.luau)
#              Ngoại lệ GĐ1 đến GĐ4 (kế hoạch triển khai mục 9 điểm 6): nhánh claude/gd1-* đến claude/gd4-* được sửa
#              src/Shared/Data (dữ liệu mẫu do Claude viết tới hết GĐ4)
#   codex/gd4-sung-*: thêm vùng code của việc GĐ4-SÚNG (docs/tasks/GD4-chinh-sung.md)
#   nhánh khác (của Tuán): chỉ cảnh báo
set -euo pipefail

BRANCH="${HEAD_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}"
BASE="${BASE_REF:-origin/main}"

CHANGED="$(git diff --name-only "$BASE"...HEAD)"
if [ -z "$CHANGED" ]; then
	echo "Không có file nào thay đổi."
	exit 0
fi

# Vùng của Codex
is_codex_zone() {
	case "$1" in
	assets/maps/*) return 1 ;;
	assets/* | src/Shared/Data/* | tools/* | docs/demos/X*) return 0 ;;
	*) return 1 ;;
	esac
}
# Vùng thêm cho Codex khi làm việc GĐ4-SÚNG (docs/OWNERSHIP.md, mục Ngoại lệ)
is_gd4_gun_zone() {
	case "$1" in
	src/* | tests/* | docs/CHANGELOG-contracts.md) return 0 ;;
	docs/tasks/GD4-chinh-sung.md | docs/demos/GD4-chinh-sung.md) return 0 ;;
	docs/demos/bang-chung/GD4-SUNG/* | docs/design/GD4/*) return 0 ;;
	*) return 1 ;;
	esac
}
# File cả hai bên được thêm dòng
is_shared_file() {
	case "$1" in
	docs/contract-requests.md | docs/DEVLOG.md | docs/TIEN-DO.md | docs/design/quyet-dinh-moi.md) return 0 ;;
	*) return 1 ;;
	esac
}
# Vùng Codex mà Claude chỉ được sửa trong PR đổi hợp đồng (dữ liệu game và phiếu demo của Codex)
is_codex_only_zone() {
	case "$1" in
	src/Shared/Data/* | docs/demos/X*) return 0 ;;
	*) return 1 ;;
	esac
}
# Vùng Codex được sửa khi tiếp quản một việc (docs/OWNERSHIP.md, mục Ngoại lệ)
is_takeover_zone() {
	case "$1" in
	assets/maps/* | docs/OWNERSHIP.md) return 1 ;;
	src/* | tests/* | scripts/* | docs/* | assets/* | tools/*) return 0 ;;
	*) return 1 ;;
	esac
}
# Chỉ Tuán sửa
is_tuan_zone() {
	case "$1" in
	assets/maps/*) return 0 ;;
	*) return 1 ;;
	esac
}

violations=()
contract_change=false
if echo "$CHANGED" | grep -qx "src/Shared/Contracts/Version.luau"; then
	contract_change=true
fi
sample_data_branch=false
case "$BRANCH" in
claude/gd1-* | claude/gd2-* | claude/gd3-* | claude/gd4-*) sample_data_branch=true ;;
esac

while IFS= read -r file; do
	[ -z "$file" ] && continue
	# File giữ thư mục trống (.gitkeep, init.meta.json của Folder), ai thêm cũng được.
	case "$file" in */.gitkeep | */init.meta.json) continue ;; esac
	if [[ "$BRANCH" == codex/tiep-quan-* ]]; then
		is_takeover_zone "$file" || violations+=("$file (Codex tiếp quản cũng không được sửa)")
		continue
	fi
	if is_shared_file "$file"; then
		continue
	fi
	case "$BRANCH" in
	codex/gd4-sung-*)
		if ! is_codex_zone "$file" && ! is_gd4_gun_zone "$file"; then
			violations+=("$file (ngoài vùng của việc GĐ4-SÚNG)")
		fi
		;;
	codex/*)
		if ! is_codex_zone "$file"; then
			violations+=("$file (ngoài vùng Codex)")
		fi
		;;
	claude/*)
		if is_tuan_zone "$file"; then
			violations+=("$file (map chỉ Tuán sửa)")
		elif is_codex_only_zone "$file" && [ "$contract_change" != true ]; then
			case "$file" in
			src/Shared/Data/*)
				if [ "$sample_data_branch" != true ]; then
					violations+=("$file (vùng Codex; chỉ được sửa trong PR đổi hợp đồng hoặc nhánh claude/gd1-* đến gd4-*)")
				fi
				;;
			*) violations+=("$file (vùng Codex; chỉ được sửa trong PR đổi hợp đồng)") ;;
			esac
		fi
		;;
	*)
		echo "Nhánh $BRANCH không thuộc claude/ hay codex/: chỉ liệt kê, không chặn."
		echo "$CHANGED"
		exit 0
		;;
	esac
done <<<"$CHANGED"

if [ "${#violations[@]}" -gt 0 ]; then
	echo "::error::Nhánh $BRANCH sửa file ngoài vùng được phép (xem docs/OWNERSHIP.md):"
	printf '  - %s\n' "${violations[@]}"
	exit 1
fi

echo "Nhánh $BRANCH chỉ sửa file trong vùng được phép ($(echo "$CHANGED" | wc -l | tr -d ' ') file)."
