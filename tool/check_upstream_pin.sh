#!/usr/bin/env bash
# Fails unless the third_party/Chart.js gitlink is the commit of the upstream
# release tag named by chartJsVersion (packages/flutter_chartjs_port/lib/src/upstream.dart).
# A commit pin (ADR 0006 item 5, packages/flutter_chartjs_port/doc/upstream-tracking.md
# section 2.4) has the version "<last version>+<sha8>". Then the gitlink must
# start with <sha8>, and the tag "v<last version>" must exist.
# Also fails unless the D3 gitlinks are the commits of their tags (ADR 0005 item 4,
# D3 ADR 0001):
# - third_party/d3: the release tag named by d3Version
#   (packages/flutter_d3_port/lib/src/upstream.dart).
# - Each other D3 submodule: the tag "ref" of its entry in
#   packages/flutter_d3_port/tool/port_sources.yaml. The gitlink must also
#   equal the "commit" of the entry.
# Also fails unless the ECharts gitlinks are the commits of their tags (ECharts
# ADR 0001):
# - third_party/echarts: the release tag named by echartsVersion
#   (packages/flutter_echarts_port/lib/src/upstream.dart). The ECharts tags
#   have no "v" prefix.
# - third_party/zrender: the release tag named by zrenderVersion.
# - The gitlinks must also equal the "commit" of their entries in
#   packages/flutter_echarts_port/tool/port_sources.yaml.
# Also fails unless the third_party/chartjs-plugin-zoom gitlink is the commit
# of chartjsPluginZoomVersion
# (packages/flutter_chartjs_plugin_zoom_port/lib/src/upstream.dart, Zoom ADR
# 0001). A commit pin "<last version>+<sha8>" needs a gitlink that starts
# with <sha8> and the tag "v<last version>". The gitlink must also equal the
# "commit" of the entry in
# packages/flutter_chartjs_plugin_zoom_port/tool/port_sources.yaml.
#
# Also fails unless the third_party/chartjs-chart-sankey gitlink is the commit
# of the tag "v<chartjsChartSankeyVersion>"
# (packages/flutter_chartjs_chart_sankey_port/lib/src/upstream.dart, Sankey
# ADR 0001) and the "commit" of its entry in
# packages/flutter_chartjs_chart_sankey_port/tool/port_sources.yaml.
# Also fails unless the third_party/d3-color gitlink is the commit of the tag
# "v<d3ColorVersion>" (packages/flutter_d3_color_port/lib/src/upstream.dart,
# D3 ADR 0008) and the "commit" of its entry in
# packages/flutter_d3_color_port/tool/port_sources.yaml.
# Also fails unless the third_party/d3-interpolate gitlink is the commit of the
# tag "v<d3InterpolateVersion>"
# (packages/flutter_d3_interpolate_port/lib/src/upstream.dart, D3 ADR 0008)
# and the "commit" of its entry in
# packages/flutter_d3_interpolate_port/tool/port_sources.yaml.
# Also fails unless the third_party/d3-scale-chromatic gitlink is the commit of
# the tag "v<d3ScaleChromaticVersion>"
# (packages/flutter_d3_scale_chromatic_port/lib/src/upstream.dart, D3 ADR 0008)
# and the "commit" of its entry in
# packages/flutter_d3_scale_chromatic_port/tool/port_sources.yaml.
# Also fails unless the third_party/d3-path gitlink is the commit of the tag
# "v<d3PathVersion>" (packages/flutter_d3_path_port/lib/src/upstream.dart,
# D3 ADR 0008) and the "commit" of its entry in
# packages/flutter_d3_path_port/tool/port_sources.yaml.
# Also fails on a submodule of .gitmodules that no entry of a
# packages/*/tool/port_sources.yaml file pins.
# Reads the gitlinks from the index. Thus it needs no submodule checkout. It
# also works before the first commit. It gets the commit of each tag with
# git ls-remote.
set -euo pipefail
cd "$(dirname "$0")/.."

version=$(sed -n "s/^const String chartJsVersion = '\(.*\)';\$/\1/p" \
  packages/flutter_chartjs_port/lib/src/upstream.dart)
if [ -z "$version" ]; then
  echo "chartJsVersion not found in packages/flutter_chartjs_port/lib/src/upstream.dart" >&2
  exit 1
fi
# A commit pin: the release before "+" and the abbreviated commit after it.
release=${version%%+*}
commit=
if [ "$release" != "$version" ]; then
  commit=${version#*+}
  if ! [[ $release =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && $commit =~ ^[0-9a-f]{8}$ ]]; then
    echo "chartJsVersion $version is not <version> or <version>+<sha8>" >&2
    exit 1
  fi
fi
tag="v$release"

pinned=$(git ls-files --stage -- third_party/Chart.js | awk '$1 == "160000" { print $2 }')
if [ -z "$pinned" ]; then
  echo "third_party/Chart.js is not recorded as a submodule" >&2
  exit 1
fi

url=$(git config -f .gitmodules submodule.third_party/Chart.js.url)
refs=$(git ls-remote "$url" "refs/tags/$tag" "refs/tags/$tag^{}")
# An annotated tag lists its commit as refs/tags/<tag>^{}; a lightweight tag
# points at the commit directly.
expected=$(awk -v ref="refs/tags/$tag^{}" '$2 == ref { print $1 }' <<<"$refs")
if [ -z "$expected" ]; then
  expected=$(awk -v ref="refs/tags/$tag" '$2 == ref { print $1 }' <<<"$refs")
fi
if [ -z "$expected" ]; then
  echo "Tag $tag not found in $url" >&2
  exit 1
fi

if [ -n "$commit" ]; then
  # git ls-remote lists only refs. Thus the script cannot see if the commit is
  # on master after the tag. The upstream ledger records the commits of the
  # range.
  if [[ $pinned != "$commit"* ]]; then
    echo "third_party/Chart.js is pinned to $pinned, but chartJsVersion $version names the commit $commit." >&2
    echo "Check out the commit in the submodule and stage it: git add third_party/Chart.js" >&2
    exit 1
  fi
  if [ "$pinned" = "$expected" ]; then
    echo "third_party/Chart.js is pinned to $tag ($pinned). Write chartJsVersion $release, not $version." >&2
    exit 1
  fi
  echo "third_party/Chart.js is pinned to the commit pin v$version ($pinned, after $tag)"
else
  if [ "$pinned" != "$expected" ]; then
    echo "third_party/Chart.js is pinned to $pinned, but $tag is $expected." >&2
    echo "Check out the tag in the submodule and stage it: git add third_party/Chart.js" >&2
    exit 1
  fi
  echo "third_party/Chart.js is pinned to $tag ($pinned)"
fi

# D3. The script examines every D3 pin and reports each failure. Then it exits
# with status 1 if one or more pins failed.
d3_upstream=packages/flutter_d3_port/lib/src/upstream.dart
d3_sources=packages/flutter_d3_port/tool/port_sources.yaml
d3_version=$(sed -n "s/^const String d3Version = '\(.*\)';\$/\1/p" "$d3_upstream")
if [ -z "$d3_version" ]; then
  echo "d3Version not found in $d3_upstream" >&2
  exit 1
fi
if [ ! -f "$d3_sources" ]; then
  echo "$d3_sources not found" >&2
  exit 1
fi

# The commit of tag <tag> in the repository <url>. Empty if the tag does not
# exist. Status 1 if git ls-remote fails.
tag_commit() {
  local refs commit
  refs=$(git ls-remote "$1" "refs/tags/$2" "refs/tags/$2^{}" </dev/null) || return 1
  # An annotated tag lists its commit as refs/tags/<tag>^{}. A lightweight tag
  # points at the commit directly.
  commit=$(awk -v ref="refs/tags/$2^{}" '$2 == ref { print $1 }' <<<"$refs")
  if [ -z "$commit" ]; then
    commit=$(awk -v ref="refs/tags/$2" '$2 == ref { print $1 }' <<<"$refs")
  fi
  echo "$commit"
}

failed=0
# Compares the gitlink of <path> with the commit of tag <tag> and with the
# commit <recorded> of the port_sources.yaml file <sources>. Sets failed to 1
# on a mismatch.
check_pin() {
  local path=$1 tag=$2 recorded=$3 sources=$4 pinned url expected
  pinned=$(git ls-files --stage -- "$path" | awk '$1 == "160000" { print $2 }')
  if [ -z "$pinned" ]; then
    echo "$path is not recorded as a submodule" >&2
    failed=1
    return
  fi
  if ! url=$(git config -f .gitmodules "submodule.$path.url"); then
    echo "$path has no url in .gitmodules" >&2
    failed=1
    return
  fi
  if ! expected=$(tag_commit "$url" "$tag"); then
    echo "git ls-remote failed for $url" >&2
    failed=1
    return
  fi
  if [ -z "$expected" ]; then
    echo "Tag $tag not found in $url" >&2
    failed=1
    return
  fi
  if [ "$pinned" != "$expected" ]; then
    echo "$path is pinned to $pinned, but $tag is $expected." >&2
    echo "Check out the tag in the submodule and stage it: git add $path" >&2
    failed=1
    return
  fi
  if [ "$recorded" != "$pinned" ]; then
    echo "$sources gives commit $recorded for $path, but the gitlink is $pinned." >&2
    failed=1
    return
  fi
  echo "$path is pinned to $tag ($pinned)"
}

# One line "<path> <ref> <commit>" for each pin block of port_sources.yaml.
# The unindented lines are the top-level keys ("sources", and "marker" and
# "host" of an add-on port). They are no pin keys.
d3_pins=$(awk '
  /^[^[:space:]]/ { next }
  $1 == "pin:" { path = ""; ref = ""; next }
  $1 == "path:" { path = $2 }
  $1 == "ref:" { ref = $2; gsub(/"/, "", ref) }
  $1 == "commit:" { print path, ref, $2 }
' "$d3_sources")
if [ -z "$d3_pins" ]; then
  echo "$d3_sources has no submodule pin" >&2
  exit 1
fi

d3_seen=0
while read -r path ref commit <&3; do
  if [ "$path" = third_party/d3 ]; then
    d3_seen=1
    if [ "$ref" != "v$d3_version" ]; then
      echo "$d3_sources gives ref $ref for third_party/d3, but d3Version is $d3_version." >&2
      failed=1
    fi
    check_pin "$path" "v$d3_version" "$commit" "$d3_sources"
  else
    check_pin "$path" "$ref" "$commit" "$d3_sources"
  fi
done 3<<<"$d3_pins"
if [ "$d3_seen" = 0 ]; then
  echo "$d3_sources has no entry for third_party/d3" >&2
  failed=1
fi

# ECharts. The script examines both ECharts pins and reports each failure.
echarts_upstream=packages/flutter_echarts_port/lib/src/upstream.dart
echarts_sources=packages/flutter_echarts_port/tool/port_sources.yaml
echarts_version=$(sed -n "s/^const String echartsVersion = '\(.*\)';\$/\1/p" "$echarts_upstream")
zrender_version=$(sed -n "s/^const String zrenderVersion = '\(.*\)';\$/\1/p" "$echarts_upstream")
if [ -z "$echarts_version" ] || [ -z "$zrender_version" ]; then
  echo "echartsVersion or zrenderVersion not found in $echarts_upstream" >&2
  exit 1
fi
if [ ! -f "$echarts_sources" ]; then
  echo "$echarts_sources not found" >&2
  exit 1
fi

# One line "<path> <ref> <commit>" for each pin block of a port_sources.yaml.
# The script skips the unindented lines: the top-level keys.
read_pins() {
  awk '
    /^[^[:space:]]/ { next }
    $1 == "pin:" { path = ""; ref = ""; next }
    $1 == "path:" { path = $2 }
    $1 == "ref:" { ref = $2; gsub(/"/, "", ref) }
    $1 == "commit:" { print path, ref, $2 }
  ' "$1"
}

echarts_seen=0
zrender_seen=0
while read -r path ref commit <&3; do
  case "$path" in
    third_party/echarts)
      echarts_seen=1
      expected_ref=$echarts_version
      ;;
    third_party/zrender)
      zrender_seen=1
      expected_ref=$zrender_version
      ;;
    *)
      expected_ref=$ref
      ;;
  esac
  if [ "$ref" != "$expected_ref" ]; then
    echo "$echarts_sources gives ref $ref for $path, but $echarts_upstream gives $expected_ref." >&2
    failed=1
  fi
  check_pin "$path" "$expected_ref" "$commit" "$echarts_sources"
done 3< <(read_pins "$echarts_sources")
if [ "$echarts_seen" = 0 ] || [ "$zrender_seen" = 0 ]; then
  echo "$echarts_sources needs an entry for third_party/echarts and for third_party/zrender" >&2
  failed=1
fi

# chartjs-plugin-zoom (Zoom ADR 0001). A commit pin "<last version>+<sha8>":
# the gitlink starts with <sha8>, is not the commit of the tag
# "v<last version>", and that tag exists. A release pin: the gitlink is the
# commit of the tag "v<version>". In both cases the gitlink is the "commit"
# of the entry.
zoom_upstream=packages/flutter_chartjs_plugin_zoom_port/lib/src/upstream.dart
zoom_sources=packages/flutter_chartjs_plugin_zoom_port/tool/port_sources.yaml
zoom_path=third_party/chartjs-plugin-zoom
zoom_version=$(sed -n "s/^const String chartjsPluginZoomVersion = '\(.*\)';\$/\1/p" "$zoom_upstream")
if [ -z "$zoom_version" ]; then
  echo "chartjsPluginZoomVersion not found in $zoom_upstream" >&2
  exit 1
fi
if [ ! -f "$zoom_sources" ]; then
  echo "$zoom_sources not found" >&2
  exit 1
fi
zoom_release=${zoom_version%%+*}
zoom_commit=
if [ "$zoom_release" != "$zoom_version" ]; then
  zoom_commit=${zoom_version#*+}
fi
if ! [[ $zoom_release =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
  { [ -n "$zoom_commit" ] && ! [[ $zoom_commit =~ ^[0-9a-f]{8}$ ]]; }; then
  echo "chartjsPluginZoomVersion $zoom_version is not <version> or <version>+<sha8>" >&2
  exit 1
fi
zoom_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$zoom_path" ]; then
    echo "$zoom_sources pins $path. It must pin only $zoom_path." >&2
    failed=1
    continue
  fi
  zoom_seen=1
  if [ -z "$zoom_commit" ]; then
    if [ "$ref" != "v$zoom_version" ]; then
      echo "$zoom_sources gives ref $ref for $path, but chartjsPluginZoomVersion is $zoom_version." >&2
      failed=1
    fi
    check_pin "$path" "v$zoom_version" "$recorded" "$zoom_sources"
    continue
  fi
  pinned=$(git ls-files --stage -- "$path" | awk '$1 == "160000" { print $2 }')
  if [ -z "$pinned" ]; then
    echo "$path is not recorded as a submodule" >&2
    failed=1
    continue
  fi
  if [[ $pinned != "$zoom_commit"* ]]; then
    echo "$path is pinned to $pinned, but chartjsPluginZoomVersion $zoom_version names the commit $zoom_commit." >&2
    echo "Check out the commit in the submodule and stage it: git add $path" >&2
    failed=1
    continue
  fi
  if [ "$ref" != "$recorded" ] || [ "$recorded" != "$pinned" ]; then
    echo "$zoom_sources gives ref $ref and commit $recorded for $path, but the gitlink is $pinned. A commit pin names the full gitlink in both." >&2
    failed=1
    continue
  fi
  if ! url=$(git config -f .gitmodules "submodule.$path.url"); then
    echo "$path has no url in .gitmodules" >&2
    failed=1
    continue
  fi
  if ! expected=$(tag_commit "$url" "v$zoom_release"); then
    echo "git ls-remote failed for $url" >&2
    failed=1
    continue
  fi
  if [ -z "$expected" ]; then
    echo "Tag v$zoom_release not found in $url" >&2
    failed=1
    continue
  fi
  if [ "$pinned" = "$expected" ]; then
    echo "$path is pinned to v$zoom_release ($pinned). Write chartjsPluginZoomVersion $zoom_release, not $zoom_version." >&2
    failed=1
    continue
  fi
  echo "$path is pinned to the commit pin v$zoom_version ($pinned, after v$zoom_release)"
done 3< <(read_pins "$zoom_sources")
if [ "$zoom_seen" = 0 ]; then
  echo "$zoom_sources has no entry for $zoom_path" >&2
  failed=1
fi

# chartjs-chart-sankey (Sankey ADR 0001). A release pin: the gitlink is the
# commit of the tag "v<chartjsChartSankeyVersion>" and the "commit" of the
# entry.
sankey_upstream=packages/flutter_chartjs_chart_sankey_port/lib/src/upstream.dart
sankey_sources=packages/flutter_chartjs_chart_sankey_port/tool/port_sources.yaml
sankey_path=third_party/chartjs-chart-sankey
sankey_version=$(sed -n "s/^const String chartjsChartSankeyVersion = '\(.*\)';\$/\1/p" "$sankey_upstream")
if [ -z "$sankey_version" ]; then
  echo "chartjsChartSankeyVersion not found in $sankey_upstream" >&2
  exit 1
fi
if [ ! -f "$sankey_sources" ]; then
  echo "$sankey_sources not found" >&2
  exit 1
fi
if ! [[ $sankey_version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "chartjsChartSankeyVersion $sankey_version is not <version>" >&2
  exit 1
fi
sankey_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$sankey_path" ]; then
    echo "$sankey_sources pins $path. It must pin only $sankey_path." >&2
    failed=1
    continue
  fi
  sankey_seen=1
  if [ "$ref" != "v$sankey_version" ]; then
    echo "$sankey_sources gives ref $ref for $path, but chartjsChartSankeyVersion is $sankey_version." >&2
    failed=1
  fi
  check_pin "$path" "v$sankey_version" "$recorded" "$sankey_sources"
done 3< <(read_pins "$sankey_sources")
if [ "$sankey_seen" = 0 ]; then
  echo "$sankey_sources has no entry for $sankey_path" >&2
  failed=1
fi

# d3-color (D3 ADR 0008). A release pin: the gitlink is the commit of the
# tag "v<d3ColorVersion>" and the "commit" of the entry.
d3color_upstream=packages/flutter_d3_color_port/lib/src/upstream.dart
d3color_sources=packages/flutter_d3_color_port/tool/port_sources.yaml
d3color_path=third_party/d3-color
d3color_version=$(sed -n "s/^const String d3ColorVersion = '\(.*\)';\$/\1/p" "$d3color_upstream")
if [ -z "$d3color_version" ]; then
  echo "d3ColorVersion not found in $d3color_upstream" >&2
  exit 1
fi
if [ ! -f "$d3color_sources" ]; then
  echo "$d3color_sources not found" >&2
  exit 1
fi
d3color_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3color_path" ]; then
    echo "$d3color_sources pins $path. It must pin only $d3color_path." >&2
    failed=1
    continue
  fi
  d3color_seen=1
  if [ "$ref" != "v$d3color_version" ]; then
    echo "$d3color_sources gives ref $ref for $path, but d3ColorVersion is $d3color_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3color_version" "$recorded" "$d3color_sources"
done 3< <(read_pins "$d3color_sources")
if [ "$d3color_seen" = 0 ]; then
  echo "$d3color_sources has no entry for $d3color_path" >&2
  failed=1
fi

# d3-interpolate (D3 ADR 0008). A release pin: the gitlink is the commit of
# the tag "v<d3InterpolateVersion>" and the "commit" of the entry.
d3interp_upstream=packages/flutter_d3_interpolate_port/lib/src/upstream.dart
d3interp_sources=packages/flutter_d3_interpolate_port/tool/port_sources.yaml
d3interp_path=third_party/d3-interpolate
d3interp_version=$(sed -n "s/^const String d3InterpolateVersion = '\(.*\)';\$/\1/p" "$d3interp_upstream")
if [ -z "$d3interp_version" ]; then
  echo "d3InterpolateVersion not found in $d3interp_upstream" >&2
  exit 1
fi
if [ ! -f "$d3interp_sources" ]; then
  echo "$d3interp_sources not found" >&2
  exit 1
fi
d3interp_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3interp_path" ]; then
    echo "$d3interp_sources pins $path. It must pin only $d3interp_path." >&2
    failed=1
    continue
  fi
  d3interp_seen=1
  if [ "$ref" != "v$d3interp_version" ]; then
    echo "$d3interp_sources gives ref $ref for $path, but d3InterpolateVersion is $d3interp_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3interp_version" "$recorded" "$d3interp_sources"
done 3< <(read_pins "$d3interp_sources")
if [ "$d3interp_seen" = 0 ]; then
  echo "$d3interp_sources has no entry for $d3interp_path" >&2
  failed=1
fi

# d3-scale-chromatic (D3 ADR 0008). A release pin: the gitlink is the commit of
# the tag "v<d3ScaleChromaticVersion>" and the "commit" of the entry.
d3chrom_upstream=packages/flutter_d3_scale_chromatic_port/lib/src/upstream.dart
d3chrom_sources=packages/flutter_d3_scale_chromatic_port/tool/port_sources.yaml
d3chrom_path=third_party/d3-scale-chromatic
d3chrom_version=$(sed -n "s/^const String d3ScaleChromaticVersion = '\(.*\)';\$/\1/p" "$d3chrom_upstream")
if [ -z "$d3chrom_version" ]; then
  echo "d3ScaleChromaticVersion not found in $d3chrom_upstream" >&2
  exit 1
fi
if [ ! -f "$d3chrom_sources" ]; then
  echo "$d3chrom_sources not found" >&2
  exit 1
fi
d3chrom_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3chrom_path" ]; then
    echo "$d3chrom_sources pins $path. It must pin only $d3chrom_path." >&2
    failed=1
    continue
  fi
  d3chrom_seen=1
  if [ "$ref" != "v$d3chrom_version" ]; then
    echo "$d3chrom_sources gives ref $ref for $path, but d3ScaleChromaticVersion is $d3chrom_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3chrom_version" "$recorded" "$d3chrom_sources"
done 3< <(read_pins "$d3chrom_sources")
if [ "$d3chrom_seen" = 0 ]; then
  echo "$d3chrom_sources has no entry for $d3chrom_path" >&2
  failed=1
fi

# d3-path (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3PathVersion>" and the "commit" of the entry.
d3path_upstream=packages/flutter_d3_path_port/lib/src/upstream.dart
d3path_sources=packages/flutter_d3_path_port/tool/port_sources.yaml
d3path_path=third_party/d3-path
d3path_version=$(sed -n "s/^const String d3PathVersion = '\(.*\)';\$/\1/p" "$d3path_upstream")
if [ -z "$d3path_version" ]; then
  echo "d3PathVersion not found in $d3path_upstream" >&2
  exit 1
fi
if [ ! -f "$d3path_sources" ]; then
  echo "$d3path_sources not found" >&2
  exit 1
fi
d3path_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3path_path" ]; then
    echo "$d3path_sources pins $path. It must pin only $d3path_path." >&2
    failed=1
    continue
  fi
  d3path_seen=1
  if [ "$ref" != "v$d3path_version" ]; then
    echo "$d3path_sources gives ref $ref for $path, but d3PathVersion is $d3path_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3path_version" "$recorded" "$d3path_sources"
done 3< <(read_pins "$d3path_sources")
if [ "$d3path_seen" = 0 ]; then
  echo "$d3path_sources has no entry for $d3path_path" >&2
  failed=1
fi

# d3-shape (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3ShapeVersion>" and the "commit" of the entry.
d3shape_upstream=packages/flutter_d3_shape_port/lib/src/upstream.dart
d3shape_sources=packages/flutter_d3_shape_port/tool/port_sources.yaml
d3shape_path=third_party/d3-shape
d3shape_version=$(sed -n "s/^const String d3ShapeVersion = '\(.*\)';\$/\1/p" "$d3shape_upstream")
if [ -z "$d3shape_version" ]; then
  echo "d3ShapeVersion not found in $d3shape_upstream" >&2
  exit 1
fi
if [ ! -f "$d3shape_sources" ]; then
  echo "$d3shape_sources not found" >&2
  exit 1
fi
d3shape_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3shape_path" ]; then
    echo "$d3shape_sources pins $path. It must pin only $d3shape_path." >&2
    failed=1
    continue
  fi
  d3shape_seen=1
  if [ "$ref" != "v$d3shape_version" ]; then
    echo "$d3shape_sources gives ref $ref for $path, but d3ShapeVersion is $d3shape_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3shape_version" "$recorded" "$d3shape_sources"
done 3< <(read_pins "$d3shape_sources")
if [ "$d3shape_seen" = 0 ]; then
  echo "$d3shape_sources has no entry for $d3shape_path" >&2
  failed=1
fi

# d3-dsv (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3DsvVersion>" and the "commit" of the entry.
d3dsv_upstream=packages/flutter_d3_dsv_port/lib/src/upstream.dart
d3dsv_sources=packages/flutter_d3_dsv_port/tool/port_sources.yaml
d3dsv_path=third_party/d3-dsv
d3dsv_version=$(sed -n "s/^const String d3DsvVersion = '\(.*\)';\$/\1/p" "$d3dsv_upstream")
if [ -z "$d3dsv_version" ]; then
  echo "d3DsvVersion not found in $d3dsv_upstream" >&2
  exit 1
fi
if [ ! -f "$d3dsv_sources" ]; then
  echo "$d3dsv_sources not found" >&2
  exit 1
fi
d3dsv_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3dsv_path" ]; then
    echo "$d3dsv_sources pins $path. It must pin only $d3dsv_path." >&2
    failed=1
    continue
  fi
  d3dsv_seen=1
  if [ "$ref" != "v$d3dsv_version" ]; then
    echo "$d3dsv_sources gives ref $ref for $path, but d3DsvVersion is $d3dsv_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3dsv_version" "$recorded" "$d3dsv_sources"
done 3< <(read_pins "$d3dsv_sources")
if [ "$d3dsv_seen" = 0 ]; then
  echo "$d3dsv_sources has no entry for $d3dsv_path" >&2
  failed=1
fi

# d3-format (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3FormatVersion>" and the "commit" of the entry.
d3format_upstream=packages/flutter_d3_format_port/lib/src/upstream.dart
d3format_sources=packages/flutter_d3_format_port/tool/port_sources.yaml
d3format_path=third_party/d3-format
d3format_version=$(sed -n "s/^const String d3FormatVersion = '\(.*\)';\$/\1/p" "$d3format_upstream")
if [ -z "$d3format_version" ]; then
  echo "d3FormatVersion not found in $d3format_upstream" >&2
  exit 1
fi
if [ ! -f "$d3format_sources" ]; then
  echo "$d3format_sources not found" >&2
  exit 1
fi
d3format_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3format_path" ]; then
    echo "$d3format_sources pins $path. It must pin only $d3format_path." >&2
    failed=1
    continue
  fi
  d3format_seen=1
  if [ "$ref" != "v$d3format_version" ]; then
    echo "$d3format_sources gives ref $ref for $path, but d3FormatVersion is $d3format_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3format_version" "$recorded" "$d3format_sources"
done 3< <(read_pins "$d3format_sources")
if [ "$d3format_seen" = 0 ]; then
  echo "$d3format_sources has no entry for $d3format_path" >&2
  failed=1
fi

# d3-array (D3 ADRs 0008 and 0017). Two release pins in one package:
# d3-array (v<d3ArrayVersion>) and internmap (v<internmapVersion>).
d3array_upstream=packages/flutter_d3_array_port/lib/src/upstream.dart
d3array_sources=packages/flutter_d3_array_port/tool/port_sources.yaml
d3array_version=$(sed -n "s/^const String d3ArrayVersion = '\(.*\)';\$/\1/p" "$d3array_upstream")
internmap_version=$(sed -n "s/^const String internmapVersion = '\(.*\)';\$/\1/p" "$d3array_upstream")
if [ -z "$d3array_version" ] || [ -z "$internmap_version" ]; then
  echo "d3ArrayVersion or internmapVersion not found in $d3array_upstream" >&2
  exit 1
fi
if [ ! -f "$d3array_sources" ]; then
  echo "$d3array_sources not found" >&2
  exit 1
fi
d3array_seen=0
internmap_seen=0
while read -r path ref recorded <&3; do
  case "$path" in
    third_party/d3-array)
      d3array_seen=1
      expected_ref="v$d3array_version"
      ;;
    third_party/internmap)
      internmap_seen=1
      expected_ref="v$internmap_version"
      ;;
    *)
      echo "$d3array_sources pins unexpected path $path." >&2
      failed=1
      continue
      ;;
  esac
  if [ "$ref" != "$expected_ref" ]; then
    echo "$d3array_sources gives ref $ref for $path, but $d3array_upstream gives $expected_ref." >&2
    failed=1
  fi
  check_pin "$path" "$expected_ref" "$recorded" "$d3array_sources"
done 3< <(read_pins "$d3array_sources")
if [ "$d3array_seen" = 0 ] || [ "$internmap_seen" = 0 ]; then
  echo "$d3array_sources needs entries for third_party/d3-array and third_party/internmap" >&2
  failed=1
fi

# d3-contour (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3ContourVersion>" and the "commit" of the entry.
d3contour_upstream=packages/flutter_d3_contour_port/lib/src/upstream.dart
d3contour_sources=packages/flutter_d3_contour_port/tool/port_sources.yaml
d3contour_path=third_party/d3-contour
d3contour_version=$(sed -n "s/^const String d3ContourVersion = '\(.*\)';\$/\1/p" "$d3contour_upstream")
if [ -z "$d3contour_version" ]; then
  echo "d3ContourVersion not found in $d3contour_upstream" >&2
  exit 1
fi
if [ ! -f "$d3contour_sources" ]; then
  echo "$d3contour_sources not found" >&2
  exit 1
fi
d3contour_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3contour_path" ]; then
    echo "$d3contour_sources pins $path. It must pin only $d3contour_path." >&2
    failed=1
    continue
  fi
  d3contour_seen=1
  if [ "$ref" != "v$d3contour_version" ]; then
    echo "$d3contour_sources gives ref $ref for $path, but d3ContourVersion is $d3contour_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3contour_version" "$recorded" "$d3contour_sources"
done 3< <(read_pins "$d3contour_sources")
if [ "$d3contour_seen" = 0 ]; then
  echo "$d3contour_sources has no entry for $d3contour_path" >&2
  failed=1
fi

# d3-hierarchy (D3 ADR 0008). A release pin: the gitlink is the commit of the
# tag "v<d3HierarchyVersion>" and the "commit" of the entry.
d3hierarchy_upstream=packages/flutter_d3_hierarchy_port/lib/src/upstream.dart
d3hierarchy_sources=packages/flutter_d3_hierarchy_port/tool/port_sources.yaml
d3hierarchy_path=third_party/d3-hierarchy
d3hierarchy_version=$(sed -n "s/^const String d3HierarchyVersion = '\(.*\)';\$/\1/p" "$d3hierarchy_upstream")
if [ -z "$d3hierarchy_version" ]; then
  echo "d3HierarchyVersion not found in $d3hierarchy_upstream" >&2
  exit 1
fi
if [ ! -f "$d3hierarchy_sources" ]; then
  echo "$d3hierarchy_sources not found" >&2
  exit 1
fi
d3hierarchy_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3hierarchy_path" ]; then
    echo "$d3hierarchy_sources pins $path. It must pin only $d3hierarchy_path." >&2
    failed=1
    continue
  fi
  d3hierarchy_seen=1
  if [ "$ref" != "v$d3hierarchy_version" ]; then
    echo "$d3hierarchy_sources gives ref $ref for $path, but d3HierarchyVersion is $d3hierarchy_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3hierarchy_version" "$recorded" "$d3hierarchy_sources"
done 3< <(read_pins "$d3hierarchy_sources")
if [ "$d3hierarchy_seen" = 0 ]; then
  echo "$d3hierarchy_sources has no entry for $d3hierarchy_path" >&2
  failed=1
fi

# d3-quadtree (D3 ADR 0008). A release pin: the gitlink is the commit of the
# tag "v<d3QuadtreeVersion>" and the "commit" of the entry.
d3quadtree_upstream=packages/flutter_d3_quadtree_port/lib/src/upstream.dart
d3quadtree_sources=packages/flutter_d3_quadtree_port/tool/port_sources.yaml
d3quadtree_path=third_party/d3-quadtree
d3quadtree_version=$(sed -n "s/^const String d3QuadtreeVersion = '\(.*\)';\$/\1/p" "$d3quadtree_upstream")
if [ -z "$d3quadtree_version" ]; then
  echo "d3QuadtreeVersion not found in $d3quadtree_upstream" >&2
  exit 1
fi
if [ ! -f "$d3quadtree_sources" ]; then
  echo "$d3quadtree_sources not found" >&2
  exit 1
fi
d3quadtree_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3quadtree_path" ]; then
    echo "$d3quadtree_sources pins $path. It must pin only $d3quadtree_path." >&2
    failed=1
    continue
  fi
  d3quadtree_seen=1
  if [ "$ref" != "v$d3quadtree_version" ]; then
    echo "$d3quadtree_sources gives ref $ref for $path, but d3QuadtreeVersion is $d3quadtree_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3quadtree_version" "$recorded" "$d3quadtree_sources"
done 3< <(read_pins "$d3quadtree_sources")
if [ "$d3quadtree_seen" = 0 ]; then
  echo "$d3quadtree_sources has no entry for $d3quadtree_path" >&2
  failed=1
fi

# d3-chord (D3 ADR 0008). A release pin: the gitlink is the commit of the tag
# "v<d3ChordVersion>" and the "commit" of the entry.
d3chord_upstream=packages/flutter_d3_chord_port/lib/src/upstream.dart
d3chord_sources=packages/flutter_d3_chord_port/tool/port_sources.yaml
d3chord_path=third_party/d3-chord
d3chord_version=$(sed -n "s/^const String d3ChordVersion = '\(.*\)';\$/\1/p" "$d3chord_upstream")
if [ -z "$d3chord_version" ]; then
  echo "d3ChordVersion not found in $d3chord_upstream" >&2
  exit 1
fi
if [ ! -f "$d3chord_sources" ]; then
  echo "$d3chord_sources not found" >&2
  exit 1
fi
d3chord_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3chord_path" ]; then
    echo "$d3chord_sources pins $path. It must pin only $d3chord_path." >&2
    failed=1
    continue
  fi
  d3chord_seen=1
  if [ "$ref" != "v$d3chord_version" ]; then
    echo "$d3chord_sources gives ref $ref for $path, but d3ChordVersion is $d3chord_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3chord_version" "$recorded" "$d3chord_sources"
done 3< <(read_pins "$d3chord_sources")
if [ "$d3chord_seen" = 0 ]; then
  echo "$d3chord_sources has no entry for $d3chord_path" >&2
  failed=1
fi

# d3-delaunay (D3 ADRs 0008 and 0022). Three release pins in one package:
# d3-delaunay (v<d3DelaunayVersion>), delaunator (v<delaunatorVersion>) and
# robust-predicates (v<robustPredicatesVersion>).
d3delaunay_upstream=packages/flutter_d3_delaunay_port/lib/src/upstream.dart
d3delaunay_sources=packages/flutter_d3_delaunay_port/tool/port_sources.yaml
d3delaunay_version=$(sed -n "s/^const String d3DelaunayVersion = '\(.*\)';\$/\1/p" "$d3delaunay_upstream")
delaunator_version=$(sed -n "s/^const String delaunatorVersion = '\(.*\)';\$/\1/p" "$d3delaunay_upstream")
robustpredicates_version=$(sed -n "s/^const String robustPredicatesVersion = '\(.*\)';\$/\1/p" "$d3delaunay_upstream")
if [ -z "$d3delaunay_version" ] || [ -z "$delaunator_version" ] || [ -z "$robustpredicates_version" ]; then
  echo "d3DelaunayVersion, delaunatorVersion or robustPredicatesVersion not found in $d3delaunay_upstream" >&2
  exit 1
fi
if [ ! -f "$d3delaunay_sources" ]; then
  echo "$d3delaunay_sources not found" >&2
  exit 1
fi
d3delaunay_seen=0
delaunator_seen=0
robustpredicates_seen=0
while read -r path ref recorded <&3; do
  case "$path" in
    third_party/d3-delaunay)
      d3delaunay_seen=1
      expected_ref="v$d3delaunay_version"
      ;;
    third_party/delaunator)
      delaunator_seen=1
      expected_ref="v$delaunator_version"
      ;;
    third_party/robust-predicates)
      robustpredicates_seen=1
      expected_ref="v$robustpredicates_version"
      ;;
    *)
      echo "$d3delaunay_sources pins unexpected path $path." >&2
      failed=1
      continue
      ;;
  esac
  if [ "$ref" != "$expected_ref" ]; then
    echo "$d3delaunay_sources gives ref $ref for $path, but $d3delaunay_upstream gives $expected_ref." >&2
    failed=1
  fi
  check_pin "$path" "$expected_ref" "$recorded" "$d3delaunay_sources"
done 3< <(read_pins "$d3delaunay_sources")
if [ "$d3delaunay_seen" = 0 ] || [ "$delaunator_seen" = 0 ] || [ "$robustpredicates_seen" = 0 ]; then
  echo "$d3delaunay_sources needs entries for third_party/d3-delaunay, third_party/delaunator and third_party/robust-predicates" >&2
  failed=1
fi

# d3-time (D3 ADRs 0008 and 0021). A release pin: the gitlink is the commit of
# the tag "v<d3TimeVersion>" and the "commit" of the entry.
d3time_upstream=packages/flutter_d3_time_port/lib/src/upstream.dart
d3time_sources=packages/flutter_d3_time_port/tool/port_sources.yaml
d3time_path=third_party/d3-time
d3time_version=$(sed -n "s/^const String d3TimeVersion = '\(.*\)';\$/\1/p" "$d3time_upstream")
if [ -z "$d3time_version" ]; then
  echo "d3TimeVersion not found in $d3time_upstream" >&2
  exit 1
fi
if [ ! -f "$d3time_sources" ]; then
  echo "$d3time_sources not found" >&2
  exit 1
fi
d3time_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3time_path" ]; then
    echo "$d3time_sources pins $path. It must pin only $d3time_path." >&2
    failed=1
    continue
  fi
  d3time_seen=1
  if [ "$ref" != "v$d3time_version" ]; then
    echo "$d3time_sources gives ref $ref for $path, but d3TimeVersion is $d3time_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3time_version" "$recorded" "$d3time_sources"
done 3< <(read_pins "$d3time_sources")
if [ "$d3time_seen" = 0 ]; then
  echo "$d3time_sources has no entry for $d3time_path" >&2
  failed=1
fi

# d3-time-format (D3 ADRs 0008 and 0025). A release pin: the gitlink is the
# commit of the tag "v<d3TimeFormatVersion>" and the "commit" of the entry.
d3timeformat_upstream=packages/flutter_d3_time_format_port/lib/src/upstream.dart
d3timeformat_sources=packages/flutter_d3_time_format_port/tool/port_sources.yaml
d3timeformat_path=third_party/d3-time-format
d3timeformat_version=$(sed -n "s/^const String d3TimeFormatVersion = '\(.*\)';\$/\1/p" "$d3timeformat_upstream")
if [ -z "$d3timeformat_version" ]; then
  echo "d3TimeFormatVersion not found in $d3timeformat_upstream" >&2
  exit 1
fi
if [ ! -f "$d3timeformat_sources" ]; then
  echo "$d3timeformat_sources not found" >&2
  exit 1
fi
d3timeformat_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3timeformat_path" ]; then
    echo "$d3timeformat_sources pins $path. It must pin only $d3timeformat_path." >&2
    failed=1
    continue
  fi
  d3timeformat_seen=1
  if [ "$ref" != "v$d3timeformat_version" ]; then
    echo "$d3timeformat_sources gives ref $ref for $path, but d3TimeFormatVersion is $d3timeformat_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3timeformat_version" "$recorded" "$d3timeformat_sources"
done 3< <(read_pins "$d3timeformat_sources")
if [ "$d3timeformat_seen" = 0 ]; then
  echo "$d3timeformat_sources has no entry for $d3timeformat_path" >&2
  failed=1
fi

# d3-random (D3 ADRs 0008 and 0026). A release pin: the gitlink is the commit
# of the tag "v<d3RandomVersion>" and the "commit" of the entry.
d3random_upstream=packages/flutter_d3_random_port/lib/src/upstream.dart
d3random_sources=packages/flutter_d3_random_port/tool/port_sources.yaml
d3random_path=third_party/d3-random
d3random_version=$(sed -n "s/^const String d3RandomVersion = '\(.*\)';\$/\1/p" "$d3random_upstream")
if [ -z "$d3random_version" ]; then
  echo "d3RandomVersion not found in $d3random_upstream" >&2
  exit 1
fi
if [ ! -f "$d3random_sources" ]; then
  echo "$d3random_sources not found" >&2
  exit 1
fi
d3random_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3random_path" ]; then
    echo "$d3random_sources pins $path. It must pin only $d3random_path." >&2
    failed=1
    continue
  fi
  d3random_seen=1
  if [ "$ref" != "v$d3random_version" ]; then
    echo "$d3random_sources gives ref $ref for $path, but d3RandomVersion is $d3random_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3random_version" "$recorded" "$d3random_sources"
done 3< <(read_pins "$d3random_sources")
if [ "$d3random_seen" = 0 ]; then
  echo "$d3random_sources has no entry for $d3random_path" >&2
  failed=1
fi

# d3-geo (D3 ADRs 0008 and 0024). A release pin: the gitlink is the commit
# of the tag "v<d3GeoVersion>" and the "commit" of the entry.
d3geo_upstream=packages/flutter_d3_geo_port/lib/src/upstream.dart
d3geo_sources=packages/flutter_d3_geo_port/tool/port_sources.yaml
d3geo_path=third_party/d3-geo
d3geo_version=$(sed -n "s/^const String d3GeoVersion = '\(.*\)';\$/\1/p" "$d3geo_upstream")
if [ -z "$d3geo_version" ]; then
  echo "d3GeoVersion not found in $d3geo_upstream" >&2
  exit 1
fi
if [ ! -f "$d3geo_sources" ]; then
  echo "$d3geo_sources not found" >&2
  exit 1
fi
d3geo_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3geo_path" ]; then
    echo "$d3geo_sources pins $path. It must pin only $d3geo_path." >&2
    failed=1
    continue
  fi
  d3geo_seen=1
  if [ "$ref" != "v$d3geo_version" ]; then
    echo "$d3geo_sources gives ref $ref for $path, but d3GeoVersion is $d3geo_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3geo_version" "$recorded" "$d3geo_sources"
done 3< <(read_pins "$d3geo_sources")
if [ "$d3geo_seen" = 0 ]; then
  echo "$d3geo_sources has no entry for $d3geo_path" >&2
  failed=1
fi

# d3-scale (D3 ADRs 0008 and 0027). A release pin: the gitlink is the commit
# of the tag "v<d3ScaleVersion>" and the "commit" of the entry.
d3scale_upstream=packages/flutter_d3_scale_port/lib/src/upstream.dart
d3scale_sources=packages/flutter_d3_scale_port/tool/port_sources.yaml
d3scale_path=third_party/d3-scale
d3scale_version=$(sed -n "s/^const String d3ScaleVersion = '\(.*\)';\$/\1/p" "$d3scale_upstream")
if [ -z "$d3scale_version" ]; then
  echo "d3ScaleVersion not found in $d3scale_upstream" >&2
  exit 1
fi
if [ ! -f "$d3scale_sources" ]; then
  echo "$d3scale_sources not found" >&2
  exit 1
fi
d3scale_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3scale_path" ]; then
    echo "$d3scale_sources pins $path. It must pin only $d3scale_path." >&2
    failed=1
    continue
  fi
  d3scale_seen=1
  if [ "$ref" != "v$d3scale_version" ]; then
    echo "$d3scale_sources gives ref $ref for $path, but d3ScaleVersion is $d3scale_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3scale_version" "$recorded" "$d3scale_sources"
done 3< <(read_pins "$d3scale_sources")
if [ "$d3scale_seen" = 0 ]; then
  echo "$d3scale_sources has no entry for $d3scale_path" >&2
  failed=1
fi

# d3-dispatch (D3 ADRs 0008 and 0029). A release pin: the gitlink is the commit
# of the tag "v<d3DispatchVersion>" and the "commit" of the entry.
d3dispatch_upstream=packages/flutter_d3_dispatch_port/lib/src/upstream.dart
d3dispatch_sources=packages/flutter_d3_dispatch_port/tool/port_sources.yaml
d3dispatch_path=third_party/d3-dispatch
d3dispatch_version=$(sed -n "s/^const String d3DispatchVersion = '\(.*\)';\$/\1/p" "$d3dispatch_upstream")
if [ -z "$d3dispatch_version" ]; then
  echo "d3DispatchVersion not found in $d3dispatch_upstream" >&2
  exit 1
fi
if [ ! -f "$d3dispatch_sources" ]; then
  echo "$d3dispatch_sources not found" >&2
  exit 1
fi
d3dispatch_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3dispatch_path" ]; then
    echo "$d3dispatch_sources pins $path. It must pin only $d3dispatch_path." >&2
    failed=1
    continue
  fi
  d3dispatch_seen=1
  if [ "$ref" != "v$d3dispatch_version" ]; then
    echo "$d3dispatch_sources gives ref $ref for $path, but d3DispatchVersion is $d3dispatch_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3dispatch_version" "$recorded" "$d3dispatch_sources"
done 3< <(read_pins "$d3dispatch_sources")
if [ "$d3dispatch_seen" = 0 ]; then
  echo "$d3dispatch_sources has no entry for $d3dispatch_path" >&2
  failed=1
fi

# d3-ease (D3 ADRs 0008 and 0031). A release pin: the gitlink is the commit
# of the tag "v<d3EaseVersion>" and the "commit" of the entry.
d3ease_upstream=packages/flutter_d3_ease_port/lib/src/upstream.dart
d3ease_sources=packages/flutter_d3_ease_port/tool/port_sources.yaml
d3ease_path=third_party/d3-ease
d3ease_version=$(sed -n "s/^const String d3EaseVersion = '\(.*\)';\$/\1/p" "$d3ease_upstream")
if [ -z "$d3ease_version" ]; then
  echo "d3EaseVersion not found in $d3ease_upstream" >&2
  exit 1
fi
if [ ! -f "$d3ease_sources" ]; then
  echo "$d3ease_sources not found" >&2
  exit 1
fi
d3ease_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3ease_path" ]; then
    echo "$d3ease_sources pins $path. It must pin only $d3ease_path." >&2
    failed=1
    continue
  fi
  d3ease_seen=1
  if [ "$ref" != "v$d3ease_version" ]; then
    echo "$d3ease_sources gives ref $ref for $path, but d3EaseVersion is $d3ease_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3ease_version" "$recorded" "$d3ease_sources"
done 3< <(read_pins "$d3ease_sources")
if [ "$d3ease_seen" = 0 ]; then
  echo "$d3ease_sources has no entry for $d3ease_path" >&2
  failed=1
fi

# d3-force (D3 ADRs 0008 and 0034). A release pin: the gitlink is the commit
# of the tag "v<d3ForceVersion>" and the "commit" of the entry.
d3force_upstream=packages/flutter_d3_force_port/lib/src/upstream.dart
d3force_sources=packages/flutter_d3_force_port/tool/port_sources.yaml
d3force_path=third_party/d3-force
d3force_version=$(sed -n "s/^const String d3ForceVersion = '\(.*\)';\$/\1/p" "$d3force_upstream")
if [ -z "$d3force_version" ]; then
  echo "d3ForceVersion not found in $d3force_upstream" >&2
  exit 1
fi
if [ ! -f "$d3force_sources" ]; then
  echo "$d3force_sources not found" >&2
  exit 1
fi
d3force_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3force_path" ]; then
    echo "$d3force_sources pins $path. It must pin only $d3force_path." >&2
    failed=1
    continue
  fi
  d3force_seen=1
  if [ "$ref" != "v$d3force_version" ]; then
    echo "$d3force_sources gives ref $ref for $path, but d3ForceVersion is $d3force_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3force_version" "$recorded" "$d3force_sources"
done 3< <(read_pins "$d3force_sources")
if [ "$d3force_seen" = 0 ]; then
  echo "$d3force_sources has no entry for $d3force_path" >&2
  failed=1
fi

# d3-axis (D3 ADRs 0008 and 0032). A release pin: the gitlink is the commit
# of the tag "v<d3AxisVersion>" and the "commit" of the entry.
d3axis_upstream=packages/flutter_d3_axis_port/lib/src/upstream.dart
d3axis_sources=packages/flutter_d3_axis_port/tool/port_sources.yaml
d3axis_path=third_party/d3-axis
d3axis_version=$(sed -n "s/^const String d3AxisVersion = '\(.*\)';\$/\1/p" "$d3axis_upstream")
if [ -z "$d3axis_version" ]; then
  echo "d3AxisVersion not found in $d3axis_upstream" >&2
  exit 1
fi
if [ ! -f "$d3axis_sources" ]; then
  echo "$d3axis_sources not found" >&2
  exit 1
fi
d3axis_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3axis_path" ]; then
    echo "$d3axis_sources pins $path. It must pin only $d3axis_path." >&2
    failed=1
    continue
  fi
  d3axis_seen=1
  if [ "$ref" != "v$d3axis_version" ]; then
    echo "$d3axis_sources gives ref $ref for $path, but d3AxisVersion is $d3axis_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3axis_version" "$recorded" "$d3axis_sources"
done 3< <(read_pins "$d3axis_sources")
if [ "$d3axis_seen" = 0 ]; then
  echo "$d3axis_sources has no entry for $d3axis_path" >&2
  failed=1
fi

# d3-zoom (D3 ADRs 0008 and 0035). A release pin: the gitlink is the commit
# of the tag "v<d3ZoomVersion>" and the "commit" of the entry.
d3zoom_upstream=packages/flutter_d3_zoom_port/lib/src/upstream.dart
d3zoom_sources=packages/flutter_d3_zoom_port/tool/port_sources.yaml
d3zoom_path=third_party/d3-zoom
d3zoom_version=$(sed -n "s/^const String d3ZoomVersion = '\(.*\)';\$/\1/p" "$d3zoom_upstream")
if [ -z "$d3zoom_version" ]; then
  echo "d3ZoomVersion not found in $d3zoom_upstream" >&2
  exit 1
fi
if [ ! -f "$d3zoom_sources" ]; then
  echo "$d3zoom_sources not found" >&2
  exit 1
fi
d3zoom_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3zoom_path" ]; then
    echo "$d3zoom_sources pins $path. It must pin only $d3zoom_path." >&2
    failed=1
    continue
  fi
  d3zoom_seen=1
  if [ "$ref" != "v$d3zoom_version" ]; then
    echo "$d3zoom_sources gives ref $ref for $path, but d3ZoomVersion is $d3zoom_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3zoom_version" "$recorded" "$d3zoom_sources"
done 3< <(read_pins "$d3zoom_sources")
if [ "$d3zoom_seen" = 0 ]; then
  echo "$d3zoom_sources has no entry for $d3zoom_path" >&2
  failed=1
fi

# d3-transition (D3 ADRs 0008 and 0039). A release pin: the gitlink is the
# commit of the tag "v<d3TransitionVersion>" and the "commit" of the entry.
d3transition_upstream=packages/flutter_d3_transition_port/lib/src/upstream.dart
d3transition_sources=packages/flutter_d3_transition_port/tool/port_sources.yaml
d3transition_path=third_party/d3-transition
d3transition_version=$(sed -n "s/^const String d3TransitionVersion = '\(.*\)';\$/\1/p" "$d3transition_upstream")
if [ -z "$d3transition_version" ]; then
  echo "d3TransitionVersion not found in $d3transition_upstream" >&2
  exit 1
fi
if [ ! -f "$d3transition_sources" ]; then
  echo "$d3transition_sources not found" >&2
  exit 1
fi
d3transition_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3transition_path" ]; then
    echo "$d3transition_sources pins $path. It must pin only $d3transition_path." >&2
    failed=1
    continue
  fi
  d3transition_seen=1
  if [ "$ref" != "v$d3transition_version" ]; then
    echo "$d3transition_sources gives ref $ref for $path, but d3TransitionVersion is $d3transition_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3transition_version" "$recorded" "$d3transition_sources"
done 3< <(read_pins "$d3transition_sources")
if [ "$d3transition_seen" = 0 ]; then
  echo "$d3transition_sources has no entry for $d3transition_path" >&2
  failed=1
fi

# d3-fetch (D3 ADRs 0008 and 0036). A release pin: the gitlink is the commit
# of the tag "v<d3FetchVersion>" and the "commit" of the entry.
d3fetch_upstream=packages/flutter_d3_fetch_port/lib/src/upstream.dart
d3fetch_sources=packages/flutter_d3_fetch_port/tool/port_sources.yaml
d3fetch_path=third_party/d3-fetch
d3fetch_version=$(sed -n "s/^const String d3FetchVersion = '\(.*\)';\$/\1/p" "$d3fetch_upstream")
if [ -z "$d3fetch_version" ]; then
  echo "d3FetchVersion not found in $d3fetch_upstream" >&2
  exit 1
fi
if [ ! -f "$d3fetch_sources" ]; then
  echo "$d3fetch_sources not found" >&2
  exit 1
fi
d3fetch_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3fetch_path" ]; then
    echo "$d3fetch_sources pins $path. It must pin only $d3fetch_path." >&2
    failed=1
    continue
  fi
  d3fetch_seen=1
  if [ "$ref" != "v$d3fetch_version" ]; then
    echo "$d3fetch_sources gives ref $ref for $path, but d3FetchVersion is $d3fetch_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3fetch_version" "$recorded" "$d3fetch_sources"
done 3< <(read_pins "$d3fetch_sources")
if [ "$d3fetch_seen" = 0 ]; then
  echo "$d3fetch_sources has no entry for $d3fetch_path" >&2
  failed=1
fi

# d3-selection (D3 ADRs 0008 and 0040). A release pin: the gitlink is the
# commit of the tag "v<d3SelectionVersion>" and the "commit" of the entry.
d3selection_upstream=packages/flutter_d3_selection_port/lib/src/upstream.dart
d3selection_sources=packages/flutter_d3_selection_port/tool/port_sources.yaml
d3selection_path=third_party/d3-selection
d3selection_version=$(sed -n "s/^const String d3SelectionVersion = '\(.*\)';\$/\1/p" "$d3selection_upstream")
if [ -z "$d3selection_version" ]; then
  echo "d3SelectionVersion not found in $d3selection_upstream" >&2
  exit 1
fi
if [ ! -f "$d3selection_sources" ]; then
  echo "$d3selection_sources not found" >&2
  exit 1
fi
d3selection_seen=0
while read -r path ref recorded <&3; do
  if [ "$path" != "$d3selection_path" ]; then
    echo "$d3selection_sources pins $path. It must pin only $d3selection_path." >&2
    failed=1
    continue
  fi
  d3selection_seen=1
  if [ "$ref" != "v$d3selection_version" ]; then
    echo "$d3selection_sources gives ref $ref for $path, but d3SelectionVersion is $d3selection_version." >&2
    failed=1
  fi
  check_pin "$path" "v$d3selection_version" "$recorded" "$d3selection_sources"
done 3< <(read_pins "$d3selection_sources")
if [ "$d3selection_seen" = 0 ]; then
  echo "$d3selection_sources has no entry for $d3selection_path" >&2
  failed=1
fi

# The loops above examine the D3, d3-color, d3-interpolate, d3-scale-chromatic, d3-path, d3-shape, d3-dispatch, d3-ease, d3-fetch, d3-force, d3-axis, d3-format, d3-geo, d3-array (with internmap), d3-chord, d3-contour, d3-delaunay (with delaunator and robust-predicates), d3-hierarchy, d3-quadtree, d3-random, d3-scale, d3-time, d3-time-format, d3-transition, ECharts, zoom and sankey entries. This loop finds a
# submodule without an entry. Each port lists its submodules in its own
# tool/port_sources.yaml. The Chart.js file lists the Chart.js submodules.
listed=$(awk '/^[^[:space:]]/ { next } $1 == "path:" { print $2 }' packages/*/tool/port_sources.yaml)
while read -r _ path <&3; do
  if ! grep -qxF -- "$path" <<<"$listed"; then
    echo "$path is in .gitmodules, but no port_sources.yaml entry pins it." >&2
    failed=1
  fi
done 3< <(git config -f .gitmodules --get-regexp '^submodule\..*\.path$')
exit "$failed"
