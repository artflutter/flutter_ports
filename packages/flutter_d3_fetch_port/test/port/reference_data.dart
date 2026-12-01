// Original code, not ported from d3-fetch: Node.js reference parity dataset.
// Generated JSON literals use double quotes.
// ignore_for_file: prefer_single_quotes

const String referenceNodeVersion = "v24.22.1";
const String referenceTextHello = "Hello, 世界! 🌍\nLine 2";
const String referenceTextBom = "BOM stripped text";
const String referenceText204 = "";
const String referenceText205 = "";
const Map<String, Object?> referenceJsonData = {
  "name": "d3-fetch",
  "version": 3,
  "items": [1, 2, 3],
  "ok": true,
};
const Map<String, Object?> referenceJsonBom = {"bom": true, "count": 42};
const bool referenceJson204IsNull = true;
const bool referenceJson205IsNull = true;
const List<int> referenceBufferBytes = [0, 1, 2, 127, 128, 255];
const int referenceBuffer204Length = 0;
const int referenceBlobSize = 6;
const String referenceBlobType = "application/octet-stream";
const List<int> referenceBlobBytes = [0, 1, 2, 127, 128, 255];
const List<String> referenceCsvColumns = ["city", "pop", "region"];
const List<Map<String, String>> referenceCsvRows = [
  {"city": "Zurich", "pop": "434008", "region": "EU"},
  {"city": "Tokyo", "pop": "13960000", "region": "APAC"},
  {"city": "New York, NY", "pop": "8336817", "region": "NA"},
];
const List<String> referenceCsvFilteredColumns = ["city", "pop", "region"];
const List<Map<String, Object?>> referenceCsvFilteredRows = [
  {"city": "Tokyo", "pop": 13960000},
  {"city": "New York, NY", "pop": 8336817},
];
const List<String> referenceTsvColumns = ["id", "score"];
const List<Map<String, String>> referenceTsvRows = [
  {"id": "alpha", "score": "98.5"},
  {"id": "beta", "score": "84.0"},
  {"id": "gamma", "score": "91.25"},
];
const List<String> referenceDsvColumns = ["k", "v"];
const List<Map<String, String>> referenceDsvRows = [
  {"k": "x", "v": "10"},
  {"k": "y", "v": "20"},
  {"k": "z", "v": "30"},
];
const String referenceErr404Text = "404 Not Found";
const String referenceErr500Json = "500 Internal Server Error";
const String referenceErr404Buffer = "404 Not Found";
const String referenceErr500Blob = "500 Internal Server Error";
