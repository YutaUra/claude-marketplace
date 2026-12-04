#!/usr/bin/env bash
# plugin 同梱のシェルスクリプトが /bin/bash を shebang で直接指していないことを確かめる。
# NixOS など /bin/bash が存在しない環境では、hook が bad interpreter で起動できないため。
set -u

repo_root="$(cd "$(dirname "$0")/../../.." && pwd)"
failures=0

while IFS= read -r -d '' script; do
  first_line="$(head -n 1 "$script")"
  if [ "$first_line" = "#!/bin/bash" ]; then
    echo "FAIL: ${script#"$repo_root"/} の shebang が #!/bin/bash（#!/usr/bin/env bash にする）"
    failures=$((failures + 1))
  fi
done < <(find "$repo_root/plugins" -type f -name '*.sh' -print0)

if [ "$failures" -gt 0 ]; then
  echo "${failures} 件失敗"
  exit 1
fi
echo "OK: /bin/bash を直接指す shebang はない"
