part of 'main.dart';

@pragma('vm:entry-point')
Future<void> secondEngine() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await race('peer');
  } catch (error) {
    print('U2_LAB_FAULT_FAILED peer $error');
  }
}

Future<void> race(String engine) async {
  final http = HttpClient();
  Future<Map> meet(String stage, [String result='ready']) async {
    final uri = Uri.http('127.0.0.1:19127', '/lab/race', {'stage':stage,'engine':engine,'result':result});
    final reply = await (await http.getUrl(uri)).close();
    if (reply.statusCode!=200) throw StateError('Synthetic peer missing');
    return jsonDecode(await utf8.decodeStream(reply)) as Map;
  }
  try {
    // Separate real engines rendezvous before either first invokes the native dispatcher.
    await meet('before-first-open');
    final before = await channel.invokeMapMethod('sessionSnapshot',{});
    require(before?['state']=='empty' && before?['generation']==0,'Unexpected first install');
    await meet('after-first-open');
    var result = 'won';
    try {
      final active = await channel.invokeMapMethod('activateSession',{
        'generation':0,'email':'$engine@example.invalid','token':'synthetic-$engine'});
      require(active?['state']=='active' && active?['generation']==1,'Unconfirmed winner');
    } on PlatformException catch (error) {
      if(error.code!='storage_unavailable') rethrow;
      result = 'stale';
    }
    final peers = await meet('writers', result);
    final winner = peers.keys.singleWhere((key) => peers[key]=='won');
    require(peers.values.where((v) => v=='stale').length==1,'Both writers succeeded');
    final observed = await channel.invokeMapMethod('sessionSnapshot',{});
    require(observed?['generation']==1 && observed?['email']=='$winner@example.invalid' &&
        observed?['token']=='synthetic-$winner','Engines disagree after commit');
    await meet('before-logout');
    if(engine=='main') {
      final cleared = await channel.invokeMapMethod('revokeSession',{'generation':1});
      require(cleared?['state']=='revoked' && cleared?['generation']==2,'Logout not acknowledged');
    }
    await meet('after-logout');
    if(engine=='peer') {
      try {
        await channel.invokeMapMethod('activateSession',{'generation':1,'email':'peer@example.invalid','token':'delayed-synthetic'});
        throw StateError('Late login crossed acknowledged logout');
      } on PlatformException catch (error) {
        if(error.code!='storage_unavailable') rethrow;
      }
    }
    await meet('after-delayed-login');
    final revoked=await channel.invokeMapMethod('sessionSnapshot',{});
    require(revoked?['state']=='revoked' && revoked?['generation']==2,'Unexpected final state');
    require(await storage.read(key:'sdb_token')==null,'Cleared token visible');
    print('U2_LAB_RACE_PASS $engine writer=$result');
  } finally { http.close(); }
}
