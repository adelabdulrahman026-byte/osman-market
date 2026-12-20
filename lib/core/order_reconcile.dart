/// Rules that keep the device's order list from becoming a second source of
/// truth. An order the server no longer has must never be written back by a
/// launch or a reconnect, and must not linger on the phone either.

/// May this order be written to the server as a NEW row?
/// Only the checkout that is creating it right now, or an order the device has
/// marked unsent (created here, never reached the server). An order that was
/// written once and is gone from the server has been deleted or cancelled
/// there: writing it again is a resurrection, not a sync.
bool mayCreateOnServer({required bool creating, required bool markedUnsent}) =>
    creating || markedUnsent;

/// May this order's lines be deleted and rewritten?
/// Same rule: only when this call is allowed to create it.
bool mayRewriteLines({required bool creating, required bool markedUnsent}) =>
    creating || markedUnsent;

class LocalOrderRef {
  const LocalOrderRef(this.id, this.createdAt);
  final String id;
  final DateTime createdAt;
}

/// Ids of local orders to drop after a successful server read.
///
/// Dropped: not on the server, not marked unsent, older than [pullStartedAt]
/// minus [grace] (so an order placed while the read was in flight survives),
/// and, when the read hit its [limit], newer than the oldest row returned
/// (older ones may simply be past the page).
List<String> staleLocalOrders({
  required List<LocalOrderRef> local,
  required Set<String> serverIds,
  required Set<String> unsent,
  required DateTime pullStartedAt,
  required DateTime? oldestServerCreatedAt,
  required int serverCount,
  int limit = 60,
  Duration grace = const Duration(minutes: 2),
}) {
  final cutoff = pullStartedAt.subtract(grace);
  final paged = serverCount >= limit;
  return [
    for (final o in local)
      if (!serverIds.contains(o.id) &&
          !unsent.contains(o.id) &&
          o.createdAt.isBefore(cutoff) &&
          (!paged ||
              (oldestServerCreatedAt != null &&
                  o.createdAt.isAfter(oldestServerCreatedAt))))
        o.id
  ];
}
