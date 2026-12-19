#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 || ! "$1" =~ ^[A-Z0-9]{10}$ ]]; then
  echo '用法：bash export-ipa.sh TEAM_ID [Bundle_ID]' >&2
  exit 2
fi

if [[ "$(uname -s)" != Darwin ]] || ! xcodebuild -version >/dev/null 2>&1; then
  echo '请在已安装完整版 Xcode 的 macOS 上运行。' >&2
  exit 1
fi

team_id="$1"
bundle_id="${2:-com.suishenstudy.shanghanlun}"
if [[ ! "$bundle_id" =~ ^[A-Za-z0-9-]+([.][A-Za-z0-9-]+)+$ ]]; then
  echo 'Bundle ID 必须是反向域名格式，例如 com.example.shanghanlun。' >&2
  exit 2
fi

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out_dir="$(mktemp -d "$project_dir/IPA-Export-XXXXXXXX")"
archive_path="$out_dir/Shanghanlun.xcarchive"
export_path="$out_dir/IPA"
options_path="$out_dir/ExportOptions.plist"

cat > "$options_path" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>debugging</string>
  <key>signingStyle</key><string>automatic</string>
  <key>teamID</key><string>$team_id</string>
</dict>
</plist>
PLIST

echo "归档和导出目录 $out_dir"
xcodebuild -project "$project_dir/Shanghanlun.xcodeproj" \
  -scheme Shanghanlun -configuration Release -destination 'generic/platform=iOS' \
  -archivePath "$archive_path" -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$team_id" PRODUCT_BUNDLE_IDENTIFIER="$bundle_id" archive

xcodebuild -exportArchive -archivePath "$archive_path" \
  -exportOptionsPlist "$options_path" -exportPath "$export_path" -allowProvisioningUpdates

shopt -s nullglob
ipa_files=("$export_path"/*.ipa)
if [[ ${#ipa_files[@]} -eq 0 ]]; then
  echo "Xcode 未生成 IPA，请检查导出日志和签名配置。输出目录 $out_dir" >&2
  exit 1
fi
printf '已导出 %s\n' "${ipa_files[@]}"
