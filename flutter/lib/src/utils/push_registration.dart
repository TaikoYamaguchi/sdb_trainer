import 'dart:convert';

import 'package:sdb_trainer/src/utils/account_session.dart';
import 'package:sdb_trainer/src/utils/app_storage.dart';

enum PushState { released, registering, binding, active, clearing, uncertain }

/// This record keeps the installation's server-write intent across process death.
/// It contains no bearer. A pending bind cannot be reassigned to a different user.
class PushRegistration {
  const PushRegistration(this.state, {this.email, this.generation, this.id, this.since});
  static const key = '_supero_push_v1';
  static const released = PushRegistration(PushState.released);
  final PushState state;
  final String? email;
  final int? generation;
  final String? id;
  final int? since;

  bool covers(DateTime? sent) => state == PushState.active && since != null && sent != null &&
      sent.millisecondsSinceEpoch >= since! && !sent.isAfter(DateTime.now());

  bool matches(SessionSnapshot owner) => email == owner.email && generation == owner.generation;

  PushRegistration asState(PushState next, {String? installation, int? start}) =>
      PushRegistration(next, email: email, generation: generation, id: installation ?? id, since: start ?? since);

  static Future<PushRegistration?> read() async {
    final value = await appStorage.read(key: key);
    if (value == null) return null;
    final json = jsonDecode(value) as Map<String, dynamic>;
    final state = PushState.values.byName(json['state'] as String);
    if (state == PushState.released) return released;
    final record = PushRegistration(state, email: json['email'] as String,
        generation: json['generation'] as int, id: json['id'] as String?, since: json['since'] as int?);
    if (record.email!.isEmpty || record.generation! < 0 ||
        ((state == PushState.active || state == PushState.binding) && (record.id == null || record.id!.isEmpty)) ||
        (state == PushState.active && record.since == null)) {
      throw const FormatException('Incomplete push registration');
    }
    return record;
  }

  Future<void> save() async {
    final encoded = jsonEncode({'state': state.name, if (email != null) 'email': email,
      if (generation != null) 'generation': generation, if (id != null) 'id': id,
      if (since != null) 'since': since});
    await appStorage.write(key: key, value: encoded);
    if (await appStorage.read(key: key) != encoded) throw StateError('Unconfirmed push receipt');
  }
}
