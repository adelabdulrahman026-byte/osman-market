/// A timestamp to send to the server.
///
/// Always UTC and always carrying its Z, because the server reads a timestamp
/// without an offset as UTC. A device wall clock sent bare is silently two
/// hours wrong in Cairo, which is exactly what happened to order OSM-1008:
/// created_at 16:16:21+00 against updated_at 14:16:21+00 for the same insert.
String serverIso(DateTime time) => time.toUtc().toIso8601String();
