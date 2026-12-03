/// Tolerant JSON number parsing.
///
/// The Postgres backend returns `NUMERIC`/`DECIMAL` columns (prices, totals) as
/// **strings** (e.g. `"5.00"`), while integers come back as numbers. These
/// helpers accept either so `fromJson` never throws on a type mismatch.
double? asDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

int? asInt(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}
