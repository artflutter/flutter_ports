## 0.1.0

- Initial release: native, fully statically typed Dart and Flutter port of
  `d3-fetch` 3.0.1.
- Pure Dart library (`package:flutter_d3_fetch_port/d3_fetch.dart`) with
  `FetchRequestInit`, sealed `FetchBody`, `FetchStatusException`, `D3Blob`,
  `text`, `buffer`, `bytes`, `blob`, `json`, `jsonAs<T>`, `dsv`, `dsvAs<T>`,
  `csv`, `csvAs<T>`, `tsv`, `tsvAs<T>`, `xml`, `html`, and `svg`.
- Flutter integration (`package:flutter_d3_fetch_port/flutter_d3_fetch_port.dart`)
  with `image` / `imageFromUrl` decoding into native `ui.Image` via
  `ui.instantiateImageCodec`, plus `AssetBundle` loader helpers
  (`D3AssetBundleFetch` and top-level `asset*` functions).
