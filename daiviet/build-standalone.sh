#!/usr/bin/env bash
# Bọc file HTML "trần" (định dạng artifact claude.ai, không có <head>/<body>)
# thành HTML hoàn chỉnh có <!doctype>, <head> và quan trọng nhất là
# <meta viewport> — để host trên web (GitHub Pages...) hiển thị đúng trên mobile.
#
# Dùng:
#   ./build-standalone.sh <source.html> <out1.html> [out2.html ...]
#
# Ví dụ:
#   ./build-standalone.sh \
#     /private/tmp/.../scratchpad/daiviet-ke-hoach-d2c.html \
#     ~/Projects/claude/mkt/daiviet/reports/2026-12-11-daiviet-ke-hoach-d2c.html \
#     ~/Projects/claude/documents/daiviet/2026-12-11-daiviet-ke-hoach-d2c.html

set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "Dùng: $0 <source.html> <out1.html> [out2.html ...]" >&2
  exit 1
fi

SRC="$1"; shift
if [ ! -f "$SRC" ]; then
  echo "✗ Không thấy file nguồn: $SRC" >&2
  exit 1
fi

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

if grep -qi '<!doctype' "$SRC"; then
  # Nguồn đã là HTML hoàn chỉnh -> dùng nguyên
  cp "$SRC" "$TMP"
else
  # Nguồn là file "trần": chèn skeleton + viewport, đóng </head><body> trước <header>
  awk '
    NR==1{
      print "<!doctype html>";
      print "<html lang=\"vi\">";
      print "<head>";
      print "<meta charset=\"utf-8\">";
      print "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1, viewport-fit=cover\">";
    }
    /^<header>/ && !d { print "</head>"; print "<body>"; d=1 }
    { print }
    END{
      if (!d) {
        print "Lỗi: không tìm thấy dòng bắt đầu bằng <header> để chèn <body>." > "/dev/stderr";
        exit 1;
      }
      print "</body>";
      print "</html>";
    }
  ' "$SRC" > "$TMP"
fi

for OUT in "$@"; do
  mkdir -p "$(dirname "$OUT")"
  cp "$TMP" "$OUT"
  echo "✓ $OUT"
done
