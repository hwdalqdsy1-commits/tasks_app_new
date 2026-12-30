import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
bool gAr = true;
Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); runApp(BootApp()); }
class BootApp extends StatefulWidget { BootApp({super.key}); @override State<BootApp> createState() => _BootAppState(); }
class _BootAppState extends State<BootApp> {
  bool ready = false; String error = '';
  @override void initState() { super.initState(); init(); }
  Future<void> init() async {
    setState(() { ready = false; error = ''; });
    try {
      await Supabase.initialize(url: 'https://tsjjjlbvcrvlyqpjryum.supabase.co', publishableKey: 'sb_publishable_iw7VO-8jYWMlb5FD94nBWg_kh6LDpqs').timeout(Duration(seconds: 20));
      if (mounted) setState(() => ready = true);
    } catch (e) { if (mounted) setState(() => error = '$e'); }
  }
  @override Widget build(BuildContext context) {
    if (ready) return NabdhApp();
    return MaterialApp(debugShowCheckedModeBanner: false, home: Scaffold(backgroundColor: Color(0xFF16042B), body: Center(child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.bolt, size: 72, color: Colors.amber), SizedBox(height: 20),
      if (error.isEmpty) ...[CircularProgressIndicator(color: Colors.amber), SizedBox(height: 16), Text('جاري الاتصال...', style: TextStyle(color: Colors.white))]
      else ...[Text('ما قدر يتصل:\n$error', textAlign: TextAlign.center, style: TextStyle(color: Colors.white)), SizedBox(height: 16), ElevatedButton(onPressed: init, child: Text('إعادة المحاولة'))],
    ])))));
  }
}
final supabase = Supabase.instance.client;
final bg = BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF1A0533), Color(0xFF3B0764), Color(0xFF0F172A)]));
final filterColors = [Colors.transparent, Color(0x40FF9800), Color(0x402196F3), Color(0x59000000)];
final adminUsername = 'hwdalqdsy1';
class NabdhApp extends StatefulWidget { NabdhApp({super.key}); @override State<NabdhApp> createState() => _NabdhAppState(); }
class _NabdhAppState extends State<NabdhApp> {
  bool ar = true; void toggle() => setState(() { ar = !ar; gAr = ar; });
  @override Widget build(BuildContext context) => MaterialApp(debugShowCheckedModeBanner: false, title: ar ? 'نبضي' : 'Nabdh',
    theme: ThemeData(brightness: Brightness.dark, scaffoldBackgroundColor: Color(0xFF16042B), colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark), useMaterial3: true),
    home: Directionality(textDirection: ar ? TextDirection.rtl : TextDirection.ltr, child: AuthGate(ar: ar, toggle: toggle)));
}
Widget langButton(bool ar, VoidCallback toggle) => TextButton(onPressed: toggle, child: Text(gAr ? 'EN' : 'عربي', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)));
void msg(BuildContext c, String t) { final e = t.toLowerCase(); String x = t; if (e.contains('invalid login')) { x = 'اسم المستخدم أو كلمة المرور غلط'; } else if (e.contains('already registered') || e.contains('already exists')) { x = 'ذا الاسم مسجل من قبل، اضغط دخول'; } else if (e.contains('password should')) { x = 'كلمة المرور لازم تكون 6 حروف على الأقل'; } else if (e.contains('rate limit') || e.contains('too many')) { x = 'حاولت كثير، انتظر شوية وحاول مرة ثانية'; } else if (e.contains('failed to fetch') || e.contains('clientexception') || e.contains('socket') || e.contains('network')) { x = 'ما قدر يتصل، تأكد من النت وحاول مرة ثانية'; } else if (e.contains('duplicate key')) { x = 'ذا موجود من قبل'; } else if (e.contains('row-level security') || e.contains('permission') || e.contains('not authorized')) { x = 'ما عندك صلاحية تسوي ذا'; } else if (RegExp(r'^[A-Za-z]').hasMatch(t.trim())) { x = 'صار خطأ، حاول مرة ثانية'; } if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(x))); }
Future<String> uploadFile(String bucket, XFile file, String ext, String type, void Function(String)? onStatus) async {
  final bytes = await file.readAsBytes();
  if (bytes.length > 50 * 1024 * 1024) throw 'الملف كبير، اختر فيديو أقصر';
  final path = '${DateTime.now().millisecondsSinceEpoch}.$ext';
  final token = supabase.auth.currentSession?.accessToken ?? '';
  onStatus?.call('جاري الرفع 0%');
  final req = http.StreamedRequest('POST', Uri.parse('https://tsjjjlbvcrvlyqpjryum.supabase.co/storage/v1/object/$bucket/$path'));
  req.headers.addAll({'authorization': 'Bearer $token', 'apikey': 'sb_publishable_iw7VO-8jYWMlb5FD94nBWg_kh6LDpqs', 'content-type': type, 'x-upsert': 'true'});
  req.contentLength = bytes.length;
  final resFuture = req.send().timeout(Duration(minutes: 5));
  final chunk = 64 * 1024;
  for (int i = 0; i < bytes.length; i += chunk) {
    final end = i + chunk > bytes.length ? bytes.length : i + chunk;
    req.sink.add(bytes.sublist(i, end));
    onStatus?.call('جاري الرفع ${(end * 99 / bytes.length).toInt()}%');
    await Future.delayed(Duration(milliseconds: 1));
  }
  await req.sink.close();
  final res = await resFuture;
  final body = await res.stream.bytesToString();
  if (res.statusCode < 200 || res.statusCode >= 300) throw 'فشل الرفع ${res.statusCode}: $body';
  onStatus?.call('اكتمل الرفع 100%');
  return supabase.storage.from(bucket).getPublicUrl(path);
}

class AuthGate extends StatefulWidget { final bool ar; final VoidCallback toggle; AuthGate({super.key, required this.ar, required this.toggle}); @override State<AuthGate> createState() => _AuthGateState(); }
class _AuthGateState extends State<AuthGate> {
  bool get ar => gAr;
  bool recovery = false;
  @override void initState() { super.initState(); supabase.auth.onAuthStateChange.listen((data) { if (data.event == AuthChangeEvent.passwordRecovery && mounted) setState(() => recovery = true); }); }
  @override Widget build(BuildContext context) {
    if (recovery) return NewPasswordPage(ar: widget.ar, done: () => setState(() => recovery = false));
    return StreamBuilder<AuthState>(stream: supabase.auth.onAuthStateChange, builder: (context, s) => supabase.auth.currentUser == null ? LoginPage(ar: widget.ar, toggle: widget.toggle) : HomePage(ar: widget.ar, toggle: widget.toggle));
  }
}
class NewPasswordPage extends StatefulWidget { final bool ar; final VoidCallback done; NewPasswordPage({super.key, required this.ar, required this.done}); @override State<NewPasswordPage> createState() => _NewPasswordPageState(); }
class _NewPasswordPageState extends State<NewPasswordPage> {
  bool get ar => gAr;
  final password = TextEditingController(), confirm = TextEditingController(); bool loading = false;
  Future<void> save() async {
    if (password.text.length < 6) { msg(context, 'كلمة المرور 6 حروف على الأقل'); return; }
    if (password.text != confirm.text) { msg(context, 'كلمتا المرور مش متطابقتين'); return; }
    setState(() => loading = true);
    try { await supabase.auth.updateUser(UserAttributes(password: password.text)); if (mounted) msg(context, 'تغيّرت كلمة المرور'); widget.done(); }
    catch (e) { if (mounted) msg(context, '$e'); }
    if (mounted) setState(() => loading = false);
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: Colors.transparent, title: Text((gAr ? 'كلمة مرور جديدة' : 'New password'))), body: Container(decoration: bg, padding: EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.lock_reset, size: 64, color: Colors.amber), SizedBox(height: 20),
    TextField(controller: password, obscureText: true, decoration: InputDecoration(labelText: (gAr ? 'كلمة المرور الجديدة' : 'New password'), border: OutlineInputBorder())), SizedBox(height: 12),
    TextField(controller: confirm, obscureText: true, decoration: InputDecoration(labelText: (gAr ? 'كررها' : 'Repeat it'), border: OutlineInputBorder())), SizedBox(height: 20),
    ElevatedButton(onPressed: loading ? null : save, child: Text((gAr ? 'حفظ والدخول' : 'Save and login'))),
  ])));
}
class LoginPage extends StatefulWidget { final bool ar; final VoidCallback toggle; LoginPage({super.key, required this.ar, required this.toggle}); @override State<LoginPage> createState() => _LoginPageState(); }
class _LoginPageState extends State<LoginPage> {
  bool get ar => gAr;
  final email = TextEditingController(), password = TextEditingController(); bool loading = false;
 String get fakeEmail { final v = email.text.trim().toLowerCase().replaceAll(' ', ''); if (RegExp(r'^[a-z0-9._-]+$').hasMatch(v)) return '$v@nabdh.app'; final code = base64UrlEncode(utf8.encode(email.text.trim().toLowerCase())).replaceAll('=', ''); return 'u$code@nabdh.app'; }
  Future<void> auth(bool signUp) async {
    if (email.text.trim().isEmpty || password.text.length < 6) { msg(context, 'اكتب اسمك وكلمة مرور 6 حروف على الأقل'); return; }
    setState(() => loading = true);
    try {
      if (signUp) { await supabase.auth.signUp(email: fakeEmail, password: password.text.trim()); } else { await supabase.auth.signInWithPassword(email: fakeEmail, password: password.text.trim()); }
      final u = supabase.auth.currentUser;
      if (u != null) await supabase.from('profiles').upsert({'id': u.id, 'username': email.text.trim().split('@').first}, ignoreDuplicates: true);
      if (u == null && mounted) msg(context, 'انعمل الحساب، اضغط دخول');
    } catch (e) { if (mounted) msg(context, '$e'); }
    if (mounted) setState(() => loading = false);
  }
  Future<void> guest() async {
    setState(() => loading = true);
    try { await supabase.auth.signInAnonymously(); final u = supabase.auth.currentUser; if (u != null) await supabase.from('profiles').upsert({'id': u.id, 'username': 'زائر'}, ignoreDuplicates: true); }
    catch (e) { if (mounted) msg(context, '$e'); }
    if (mounted) setState(() => loading = false);
  }@override Widget build(BuildContext context) => Scaffold(appBar: AppBar(backgroundColor: Colors.transparent, title: Text(gAr ? 'نبضي' : 'Nabdh'), actions: [langButton(widget.ar, widget.toggle)]), body: Container(decoration: bg, padding: EdgeInsets.all(20), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.bolt, size: 72, color: Colors.amber), SizedBox(height: 20),
    TextField(controller: email, decoration: InputDecoration(labelText: widget.ar ? 'اسم المستخدم' : 'Username', border: OutlineInputBorder())), SizedBox(height: 12),
    TextField(controller: password, obscureText: true, decoration: InputDecoration(labelText: widget.ar ? (gAr ? 'كلمة المرور' : 'Password') : 'Password', border: OutlineInputBorder())), SizedBox(height: 20),
    ElevatedButton(onPressed: loading ? null : () => auth(false), child: Text(gAr ? 'دخول' : 'Login')),
    TextButton(onPressed: loading ? null : () => auth(true), child: Text(gAr ? 'إنشاء حساب' : 'Create account')), SizedBox(height: 8),
    OutlinedButton(onPressed: loading ? null : guest, child: Text(gAr ? 'دخول كزائر بدون حساب' : 'Continue as guest')),
  ])));
}
class HomePage extends StatefulWidget { final bool ar; final VoidCallback toggle; HomePage({super.key, required this.ar, required this.toggle}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  bool get ar => gAr;
  List<Map<String, dynamic>> posts = [], likes = [], comments = [], profiles = [], follows = [], products = [], wallet = [], notifications = [], blocks = [], stories = [], messagesAll = [];
  bool loading = true; int tab = 0; String query = ''; int postLimit = 10; int reelIndex = 0;
  final Set<String> savedIds = {}, sharedIds = {}; bool countedOpen = false;
  String get myId => supabase.auth.currentUser!.id;
  bool get isGuest => supabase.auth.currentUser?.isAnonymous ?? false;
  Map<String, dynamic>? get me { final l = profiles.where((p) => p['id'] == myId).toList(); return l.isEmpty ? null : l.first; }
  bool get isAdmin => me?['is_admin'] == true || '${me?['username'] ?? ''}' == adminUsername;
  String nameOf(String? id) { final l = profiles.where((p) => p['id'] == id).toList(); if (l.isEmpty) return 'مستخدم'; final n = '${l.first['username'] ?? ''}'.trim(); return (n.isEmpty || n.contains('@')) ? 'مستخدم' : n; }
  String? avatarOf(String? id) { final l = profiles.where((p) => p['id'] == id).toList(); if (l.isEmpty) return null; final a = l.first['avatar_url']; return (a == null || '$a'.isEmpty) ? null : '$a'; }
Widget avatar(String? id, double r) { final a = avatarOf(id); if (a == null) return CircleAvatar(radius: r, child: Icon(Icons.person)); return CircleAvatar(radius: r, backgroundImage: NetworkImage(a), onBackgroundImageError: (e, s) {}); }  Future<List<Map<String, dynamic>>> safe(Future<dynamic> f) async { try { return List<Map<String, dynamic>>.from(await f.timeout(Duration(seconds: 15))); } catch (_) { return []; } }
  Future<void> load() async {
    if (mounted && posts.isEmpty) setState(() => loading = true);
    if (!countedOpen) { countedOpen = true; supabase.from('app_opens').insert({'user_id': myId}).then((_) {}, onError: (_) {}); }
    for (int attempt = 1; attempt <= 3; attempt++) {
      try {
        final r = await Future.wait([
          safe(supabase.from('posts').select().order('created_at', ascending: false).limit(postLimit)),
          safe(supabase.from('likes').select().limit(200)), safe(supabase.from('comments').select().order('created_at').limit(200)),
          safe(supabase.from('follows').select().limit(200)), safe(supabase.from('profiles').select().limit(100)),
          safe(supabase.from('products').select().limit(100)), safe(supabase.from('wallet_transactions').select().eq('user_id', myId)),
          safe(supabase.from('notifications').select().eq('user_id', myId).order('created_at', ascending: false).limit(30)),
          safe(supabase.from('blocks').select().eq('blocker_id', myId)), safe(supabase.from('stories').select().order('created_at', ascending: false).limit(30)),
          safe(supabase.from('messages').select().order('created_at').limit(200)),
        ]);
        posts = r[0]; likes = r[1]; comments = r[2]; follows = r[3]; profiles = r[4]; products = r[5]; wallet = r[6]; notifications = r[7]; blocks = r[8]; stories = r[9]; messagesAll = r[10];
        break;
      } catch (e) { if (attempt == 3 && mounted) msg(context, '$e'); await Future.delayed(Duration(seconds: attempt * 2)); }
    }
    if (mounted) setState(() => loading = false);
  }
  Future<void> notify(String? to, String type, String? postId, String content) async { if (to == null || to == myId) return; try { await supabase.from('notifications').insert({'user_id': to, 'actor_id': myId, 'type': type, 'post_id': postId, 'content': content}); } catch (_) {} }
  Future<void> toggleLike(Map<String, dynamic> p) async {
    final id = p['id'].toString(); final liked = likes.any((l) => l['post_id'] == id && l['user_id'] == myId);
    if (liked) { await supabase.from('likes').delete().eq('post_id', id).eq('user_id', myId); }
    else { await supabase.from('likes').insert({'post_id': id, 'user_id': myId}); await notify(p['user_id'], 'like', id, (gAr ? 'أعجب بمنشورك' : 'Liked your post')); }
    load();
  }
  Future<void> toggleFollow(String userId) async {
    final following = follows.any((f) => f['follower_id'] == myId && f['following_id'] == userId);
    if (following) { await supabase.from('follows').delete().eq('follower_id', myId).eq('following_id', userId); }
    else { await supabase.from('follows').insert({'follower_id': myId, 'following_id': userId}); await notify(userId, 'follow', null, (gAr ? 'بدأ يتابعك' : 'Started following you')); }
    load();
  }
  Future<void> buy(Map<String, dynamic> p, Map<String, dynamic> product) async {
    try {
      final price = (product['price'] as num).toDouble();
      final percent = ((product['profit_percent'] ?? 10) as num).toDouble();
      final total = price * percent / 100;
      final creatorProfit = total * 0.5, sharerProfit = total * 0.2, appProfit = total * 0.3;
      await supabase.from('orders').insert({'buyer_id': myId, 'product_id': product['id'], 'post_id': p['id'], 'amount': price, 'commission': total});
      await supabase.from('wallet_transactions').insert({'user_id': p['user_id'], 'amount': creatorProfit, 'reason': 'ربح صاحب الفيديو: ${product['name']}'});
      await notify(p['user_id'], 'sale', p['id'].toString(), 'انباع منتج من فيديوك، ربحك $creatorProfit ريال');
      if (mounted) msg(context, 'تم الشراء: صاحب الفيديو ربح $creatorProfit، المشارك $sharerProfit، التطبيق $appProfit ريال');
      load();
    } catch (e) { if (mounted) msg(context, '$e'); }
  }
  Future<void> deletePost(Map<String, dynamic> p) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text((gAr ? 'حذف المنشور؟' : 'Delete post?')), actions: [
      TextButton(onPressed: () => Navigator.pop(c, false), child: Text((gAr ? 'إلغاء' : 'Cancel'))),
      TextButton(onPressed: () => Navigator.pop(c, true), child: Text((gAr ? 'حذف' : 'Delete'), style: TextStyle(color: Colors.red))),
    ]));
    if (ok != true) return;
    await supabase.from('likes').delete().eq('post_id', p['id']);
    await supabase.from('comments').delete().eq('post_id', p['id']);
    await supabase.from('posts').delete().eq('id', p['id']); load();
  }
  Future<void> postMenu(Map<String, dynamic> p) async {
    final mine = p['user_id'] == myId;
    final choice = await showModalBottomSheet<String>(context: context, builder: (c) => Column(mainAxisSize: MainAxisSize.min, children: [
      if (mine || isAdmin) ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text((gAr ? 'حذف المنشور' : 'Delete post')), onTap: () => Navigator.pop(c, 'delete')),
      if (!mine) ListTile(leading: Icon(Icons.flag), title: Text((gAr ? 'بلاغ' : 'Report')), onTap: () => Navigator.pop(c, 'report')),
      if (!mine) ListTile(leading: Icon(Icons.block), title: Text((gAr ? 'حظر المستخدم' : 'Block user')), onTap: () => Navigator.pop(c, 'block')),
    ]));
    if (choice == 'delete') deletePost(p);
    if (choice == 'report') { await supabase.from('reports').insert({'reporter_id': myId, 'post_id': p['id'], 'reason': 'بلاغ من التطبيق'}); if (mounted) msg(context, (gAr ? 'وصل البلاغ' : 'Report received')); }
    if (choice == 'block') { await supabase.from('blocks').insert({'blocker_id': myId, 'blocked_id': p['user_id']}); load(); }
  }
    void showShare(Map<String, dynamic> p) {
    final link = 'https://drive.google.com/file/d/18ygtaVZBZ201G0Lv7rHygoXAkLb9zNsz/view?usp=sharing';
    final media = '${p['video_url'] ?? p['image_url'] ?? ''}';
    void done(String t) { Navigator.pop(context); msg(context, t); }
    void copy(String t) { Clipboard.setData(ClipboardData(text: link)); done(t); }
    Widget opt(IconData i, String t, Color c, VoidCallback f) => Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Column(children: [CircleAvatar(radius: 27, backgroundColor: c, child: IconButton(icon: Icon(i, color: Colors.white), onPressed: f)), SizedBox(height: 4), SizedBox(width: 62, child: Text(t, maxLines: 2, textAlign: TextAlign.center, style: TextStyle(fontSize: 11)))]));
    showModalBottomSheet(context: context, shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))), builder: (_) => Padding(padding: EdgeInsets.all(12), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [IconButton(icon: Icon(Icons.close), onPressed: () => Navigator.pop(context)), Expanded(child: Text((gAr ? 'إرسال إلى' : 'Send to'), textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17))), SizedBox(width: 48)]),
      SizedBox(height: 88, child: ListView(scrollDirection: Axis.horizontal, children: profiles.where((u) => u['id'] != myId).map((u) => Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Column(children: [InkWell(onTap: () async { await supabase.from('messages').insert({'sender_id': myId, 'receiver_id': u['id'], 'content': 'شوف هذا المنشور: ${p['content'] ?? ''} $link'}); done('تم الإرسال إلى ${nameOf(u['id'])}'); }, child: avatar(u['id'], 27)), SizedBox(height: 4), SizedBox(width: 58, child: Text(nameOf(u['id']), maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: 11)))]))).toList())),
      Divider(),
      SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: [
        opt(Icons.repeat, (gAr ? 'إعادة النشر' : 'Repost'), Colors.amber, () async { await supabase.from('posts').insert({'user_id': myId, 'content': p['content'], 'video_url': p['video_url'], 'image_url': p['image_url'], 'overlay_text': p['overlay_text'], 'filter': p['filter'], 'trim_start': p['trim_start'], 'trim_end': p['trim_end'], 'product_id': p['product_id']}); await load(); done('تمت إعادة النشر'); }),
        opt(Icons.facebook, 'Facebook', Colors.blue, () => copy('انسخ الرابط والصقه في فيسبوك')),
        opt(Icons.link, (gAr ? 'نسخ الرابط' : 'Copy link'), Colors.indigo, () => copy((gAr ? 'تم نسخ الرابط' : 'Link copied'))),
        opt(Icons.send, (gAr ? 'رسالة' : 'Message'), Colors.pink, () => done('اختر مستخدم من فوق للإرسال له')),
        opt(Icons.email, 'Email', Colors.lightBlue, () => copy('انسخ الرابط والصقه في الإيميل')),
        opt(Icons.chat, 'WhatsApp', Colors.green, () => copy('انسخ الرابط والصقه في واتساب')),
      ])),
      Divider(),
      SizedBox(height: 90, child: ListView(scrollDirection: Axis.horizontal, children: [
        opt(Icons.flag, (gAr ? 'إبلاغ' : 'Report'), Colors.grey, () async { await supabase.from('reports').insert({'reporter_id': myId, 'post_id': p['id'], 'reason': 'بلاغ من المشاركة'}); done('وصل البلاغ، شكرًا لك'); }),
        opt(Icons.heart_broken, (gAr ? 'غير مهتم' : 'Not interested'), Colors.grey, () => done('بنقلل منشورات مثل هذي')),
opt(Icons.download, (gAr ? 'حفظ الفيديو' : 'Save video'), Colors.grey, () { Clipboard.setData(ClipboardData(text: media)); done('تم نسخ رابط الفيديو للحفظ'); }),        opt(Icons.add_circle_outline, (gAr ? 'إضافة إلى قصة' : 'Add to story'), Colors.grey, () async { if (media.isEmpty) { done('هذا المنشور ما فيه صورة أو فيديو'); return; } await supabase.from('stories').insert({'user_id': myId, 'media_url': media, 'media_type': p['video_url'] != null && '${p['video_url']}'.isNotEmpty ? 'video' : 'image'}); await load(); done('أضيف إلى قصتك'); }),
        opt(Icons.help_outline, (gAr ? 'لماذا هذا المنشور' : 'Why this post'), Colors.grey, () => done('لأنه من منشورات نبض الجديدة')),
        if (p['user_id'] != myId) opt(Icons.block, (gAr ? 'حظر' : 'Block'), Colors.red, () async { await supabase.from('blocks').insert({'blocker_id': myId, 'blocked_id': p['user_id']}); await load(); done('تم حظر ${nameOf(p['user_id'])}'); }),
      ])),
    ])));
  }
  void openComments(Map<String, dynamic> p) {
    final id = p['id'].toString(); final c = TextEditingController();
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (context) {
      final list = comments.where((x) => x['post_id'] == id).toList();
      return Padding(padding: EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text((gAr ? 'التعليقات' : 'Comments'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ...list.map((x) => ListTile(leading: avatar(x['user_id'], 18), title: Text(nameOf(x['user_id']), style: TextStyle(fontSize: 12, color: Colors.white70)), subtitle: Text(x['content'] ?? ''),
          trailing: x['user_id'] == myId ? IconButton(icon: Icon(Icons.delete, size: 18), onPressed: () async { await supabase.from('comments').delete().eq('id', x['id']); if (context.mounted) Navigator.pop(context); load(); }) : null)),
        Row(children: [Expanded(child: TextField(controller: c, decoration: InputDecoration(hintText: (gAr ? 'اكتب تعليق' : 'Write a comment')))),
          IconButton(icon: Icon(Icons.send), onPressed: () async {
            if (c.text.trim().isEmpty) return;
            await supabase.from('comments').insert({'post_id': id, 'user_id': myId, 'content': c.text.trim()});
            await notify(p['user_id'], 'comment', id, 'علّق على منشورك: ${c.text.trim()}');
            if (context.mounted) Navigator.pop(context); load();
          })]),
        SizedBox(height: 20),
      ]));
    });
  }
  Widget sideActions(Map<String, dynamic> p) {
    final id = p['id'].toString();
    final likeCount = likes.where((l) => l['post_id'] == id).length;
    final liked = likes.any((l) => l['post_id'] == id && l['user_id'] == myId);
    final commentCount = comments.where((c) => c['post_id'] == id).length;
    final following = follows.any((f) => f['follower_id'] == myId && f['following_id'] == p['user_id']);
    Widget btn(IconData icon, String count, VoidCallback onTap, {Color color = Colors.white}) => Column(children: [
      IconButton(onPressed: onTap, icon: Icon(icon, color: color, size: 34)),
      Text(count, style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    ]);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Stack(clipBehavior: Clip.none, children: [
        GestureDetector(onTap: () { if (p['user_id'] != myId) toggleFollow('${p['user_id']}'); }, child: avatar(p['user_id'], 24)),
        if (p['user_id'] != myId) Positioned(bottom: -8, left: 14, child: CircleAvatar(radius: 9, backgroundColor: following ? Colors.white : Colors.red, child: Icon(following ? Icons.check : Icons.add, size: 13, color: following ? Colors.red : Colors.white))),
      ]),
      SizedBox(height: 18),
      btn(liked ? Icons.favorite : Icons.favorite_border, '$likeCount', () => toggleLike(p), color: liked ? Colors.red : Colors.white), SizedBox(height: 10),
      btn(Icons.comment, '$commentCount', () => openComments(p)), SizedBox(height: 10),
      btn(savedIds.contains(id) ? Icons.bookmark : Icons.bookmark_border, savedIds.contains(id) ? '1' : '0', () => setState(() => savedIds.contains(id) ? savedIds.remove(id) : savedIds.add(id)), color: savedIds.contains(id) ? Colors.amber : Colors.white), SizedBox(height: 10),
btn(Icons.share, sharedIds.contains(id) ? '1' : '0', () => showShare(p)),      IconButton(onPressed: () => postMenu(p), icon: Icon(Icons.more_vert, color: Colors.white)),
    ]);
  }
  Widget reelCard(Map<String, dynamic> p, bool active) {
    final prodList = products.where((x) => x['id'] == p['product_id']).toList();
    final product = prodList.isEmpty ? null : prodList.first;
    final price = product == null ? 0.0 : ((product['price'] ?? 0) as num).toDouble();
    final percent = product == null ? 10.0 : ((product['profit_percent'] ?? 10) as num).toDouble();
    return Stack(fit: StackFit.expand, children: [
      Container(color: Colors.black, child: VideoWidget(key: ValueKey('reel-${p['id']}'), url: p['video_url'], overlay: p['overlay_text'] ?? '', filter: (p['filter'] ?? 0) as int, trimStart: (p['trim_start'] ?? 0) as int, trimEnd: (p['trim_end'] ?? 0) as int, autoStart: active, active: active, fill: true)),
      Positioned(left: 8, bottom: 100, child: sideActions(p)),
      Positioned(right: 14, left: 90, bottom: 84, child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Text('@${nameOf(p['user_id'])}', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 6, color: Colors.black)])),
        SizedBox(height: 4),
        Text('${p['content'] ?? ''}'.isEmpty ? (gAr ? 'بدون عنوان' : 'No title') : '${p['content']}', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 6, color: Colors.black)])),
        if (product != null) ...[
          SizedBox(height: 6),
          Text('${product['name']} • $price ريال', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, shadows: [Shadow(blurRadius: 6, color: Colors.black)])),
          Text('نسبة الربح $percent%: صاحب الفيديو يربح ${(price * percent / 100 * 0.5).toStringAsFixed(0)}، المشارك ${(price * percent / 100 * 0.2).toStringAsFixed(0)}، التطبيق ${(price * percent / 100 * 0.3).toStringAsFixed(0)} ريال', style: TextStyle(color: Colors.white, fontSize: 12, shadows: [Shadow(blurRadius: 6, color: Colors.black)])),
          SizedBox(height: 6),
          ElevatedButton(onPressed: () => buy(p, product), child: Text((gAr ? 'شراء' : 'Buy'))),
        ],
      ])),
    ]);
  }
  Widget postCard(Map<String, dynamic> p) {
    final id = p['id'].toString();
    final likeCount = likes.where((l) => l['post_id'] == id).length;
    final liked = likes.any((l) => l['post_id'] == id && l['user_id'] == myId);
    final commentCount = comments.where((c) => c['post_id'] == id).length;
    final hasVideo = p['video_url'] != null && '${p['video_url']}'.isNotEmpty;
    return Card(color: Colors.white.withOpacity(0.08), margin: EdgeInsets.all(10), child: Padding(padding: EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [avatar(p['user_id'], 18), SizedBox(width: 8), Expanded(child: Text(nameOf(p['user_id']), style: TextStyle(fontWeight: FontWeight.bold))), IconButton(onPressed: () => postMenu(p), icon: Icon(Icons.more_vert))]),
      if (hasVideo) VideoWidget(key: ValueKey('post-${p['id']}'), url: p['video_url'], overlay: p['overlay_text'] ?? '', filter: (p['filter'] ?? 0) as int, trimStart: (p['trim_start'] ?? 0) as int, trimEnd: (p['trim_end'] ?? 0) as int),
      if (p['image_url'] != null && '${p['image_url']}'.isNotEmpty) Stack(alignment: Alignment.center, children: [
Image.network(p['image_url'], width: double.infinity, height: 300, fit: BoxFit.cover, cacheWidth: 600, errorBuilder: (c, e, s) => SizedBox(height: 300, child: Icon(Icons.broken_image)))  , Positioned.fill(child: Container(color: filterColors[((p['filter'] ?? 0) as int).clamp(0, 3)])),
        if ((p['overlay_text'] ?? '').toString().isNotEmpty) Text(p['overlay_text'], textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 8, color: Colors.black)])),
      ]),
      if ('${p['content'] ?? ''}'.isNotEmpty) Padding(padding: EdgeInsets.only(top: 8), child: Text('${p['content']}')),
      Row(children: [
        IconButton(onPressed: () => toggleLike(p), icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? Colors.red : Colors.white)), Text('$likeCount'), SizedBox(width: 16),
        IconButton(onPressed: () => openComments(p), icon: Icon(Icons.comment)), Text('$commentCount'),
      ]),
    ])));
  }
  Widget postList(List<Map<String, dynamic>> list, {bool more = false}) {
    final blockedIds = blocks.map((b) => b['blocked_id']).toSet();
    final visible = list.where((p) => !blockedIds.contains(p['user_id'])).toList();
    if (visible.isEmpty) return Center(child: Text((gAr ? 'لا توجد منشورات' : 'No posts')));
    return ListView.builder(itemCount: visible.length + (more ? 1 : 0), itemBuilder: (c, i) {
      if (i == visible.length) return TextButton(onPressed: () { postLimit += 10; load(); }, child: Text((gAr ? 'تحميل المزيد' : 'Load more')));
      return postCard(visible[i]);
    });
  }
  Widget storiesRow() {
    final blockedIds = blocks.map((b) => b['blocked_id']).toSet();
    final visible = stories.where((s) => !blockedIds.contains(s['user_id'])).toList();
    return SizedBox(height: 104, child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.all(8), children: [
      GestureDetector(onTap: addStory, child: Column(children: [
        Stack(children: [avatar(myId, 30), Positioned(bottom: 0, right: 0, child: CircleAvatar(radius: 11, backgroundColor: Colors.amber, child: Icon(Icons.add, size: 16, color: Colors.black)))]),
        Text((gAr ? 'إضافة قصة' : 'Add story'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ])),
      ...visible.map((s) => Padding(padding: EdgeInsets.only(right: 12), child: GestureDetector(onTap: () => viewStory(s), child: Column(children: [
        Container(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.amber, width: 2)), child: avatar(s['user_id'], 30)),
        Text(nameOf(s['user_id']), style: TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis),
      ])))),
    ]));
  }
  Future<void> addStory() async {
    final choice = await showModalBottomSheet<String>(context: context, builder: (c) => Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(leading: Icon(Icons.photo_camera), title: Text((gAr ? 'تصوير صورة' : 'Take photo')), onTap: () => Navigator.pop(c, 'cameraImage')),
      ListTile(leading: Icon(Icons.videocam), title: Text((gAr ? 'تصوير فيديو' : 'Record video')), onTap: () => Navigator.pop(c, 'cameraVideo')),
      ListTile(leading: Icon(Icons.image), title: Text((gAr ? 'صورة من المعرض' : 'Photo from gallery')), onTap: () => Navigator.pop(c, 'image')),
      ListTile(leading: Icon(Icons.video_library), title: Text((gAr ? 'فيديو من المعرض' : 'Video from gallery')), onTap: () => Navigator.pop(c, 'video')),
    ]));
    if (choice == null) return;
    try {
      XFile? file; final isImage = choice.contains('mage');
      if (choice == 'cameraImage') { file = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 60, maxWidth: 1080); }
      else if (choice == 'cameraVideo') { file = await ImagePicker().pickVideo(source: ImageSource.camera, maxDuration: Duration(seconds: 60)); }
      else if (choice == 'image') { file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 60, maxWidth: 1080); }
      else { file = await ImagePicker().pickVideo(source: ImageSource.gallery, maxDuration: Duration(seconds: 60)); }
      if (file == null) return;
           final progress = ValueNotifier<String>('جاري الرفع 0%');
      bool dialogOpen = true;
      void closeDialog() { if (dialogOpen && mounted) { dialogOpen = false; Navigator.of(context, rootNavigator: true).pop(); } }
      showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(content: ValueListenableBuilder<String>(valueListenable: progress, builder: (_, v, __) => Text(v, textAlign: TextAlign.center))));
      try {
        final url = isImage ? await uploadFile('images', file, 'jpg', 'image/jpeg', (s) => progress.value = s) : await uploadFile('videos', file, 'mp4', 'video/mp4', (s) => progress.value = s);
        await supabase.from('stories').insert({'user_id': myId, 'media_url': url, 'media_type': isImage ? 'image' : 'video'});
await Future.delayed(Duration(seconds: 1)); closeDialog(); load();      } catch (e) { closeDialog(); if (mounted) msg(context, '$e'); }    } catch (e) { if (mounted) msg(context, '$e'); }
  }
    void viewStory(Map<String, dynamic> s) { showDialog(context: context, builder: (c) => Dialog(backgroundColor: Colors.black, child: s['media_type'] == 'video' ? VideoWidget(url: s['media_url'], autoStart: true) : Image.network(s['media_url'], fit: BoxFit.contain, errorBuilder: (c, e, s) => Icon(Icons.broken_image, color: Colors.white)))); }
  Future<void> editProfile() async {
    final name = TextEditingController(text: '${me?['username'] ?? ''}'); final bio = TextEditingController(text: '${me?['bio'] ?? ''}');
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text((gAr ? 'تعديل البروفايل' : 'Edit profile')), content: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: name, decoration: InputDecoration(labelText: (gAr ? 'الاسم' : 'Name'))),
      TextField(controller: bio, decoration: InputDecoration(labelText: (gAr ? 'نبذة' : 'Bio'))),
    ]), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text((gAr ? 'إلغاء' : 'Cancel'))), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: Text((gAr ? 'حفظ' : 'Save')))]));
    if (ok != true) return;
    try { await supabase.from('profiles').update({'username': name.text.trim(), 'bio': bio.text.trim()}).eq('id', myId); load(); } catch (e) { if (mounted) msg(context, '$e'); }
  }
  Future<void> requestWithdrawal(dynamic balance) async {
    final amount = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text((gAr ? 'طلب سحب' : 'Withdraw')), content: TextField(controller: amount, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'المبلغ، رصيدك $balance')), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text((gAr ? 'إلغاء' : 'Cancel'))), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: Text((gAr ? 'إرسال' : 'Send')))]));
    if (ok != true) return;
    final value = double.tryParse(amount.text.trim()) ?? 0;
    if (value <= 0 || value > (balance as num)) { if (mounted) msg(context, (gAr ? 'المبلغ غلط' : 'Wrong amount')); return; }
    try { await supabase.from('withdrawals').insert({'user_id': myId, 'amount': value, 'status': 'pending'}); if (mounted) msg(context, (gAr ? 'وصل طلب السحب' : 'Withdrawal requested')); } catch (e) { if (mounted) msg(context, '$e'); }
  }
  Future<void> changePassword() async {
    final pass = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text((gAr ? 'كلمة مرور جديدة' : 'New password')), content: TextField(controller: pass, obscureText: true, decoration: InputDecoration(labelText: (gAr ? 'كلمة المرور' : 'Password'))), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text((gAr ? 'إلغاء' : 'Cancel'))), ElevatedButton(onPressed: () => Navigator.pop(c, true), child: Text((gAr ? 'حفظ' : 'Save')))]));
    if (ok != true || pass.text.length < 6) return;
    try { await supabase.auth.updateUser(UserAttributes(password: pass.text)); if (mounted) msg(context, 'تغيّرت كلمة المرور'); } catch (e) { if (mounted) msg(context, '$e'); }
  }
   Widget inboxPage() {
    final newFollowers = notifications.where((n) => n['type'] == 'follow').toList();
    final others = profiles.where((p) => p['id'] != myId).toList();
    return ListView(children: [
      ListTile(leading: CircleAvatar(backgroundColor: Colors.pink, child: Icon(Icons.notifications, color: Colors.white)), title: Text((gAr ? 'النشاط' : 'Activity'), style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(notifications.isEmpty ? (gAr ? 'لا يوجد نشاط' : 'No activity') : '${nameOf(notifications.first['actor_id'])} ${notifications.first['content'] ?? ''}'), trailing: notifications.isEmpty ? null : Badge(label: Text('${notifications.length}'))),
      ListTile(leading: CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.person_add, color: Colors.white)), title: Text((gAr ? 'متابعون جدد' : 'New followers'), style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(newFollowers.isEmpty ? (gAr ? 'لا يوجد متابعون جدد' : 'No new followers') : '${nameOf(newFollowers.first['actor_id'])} بدأ يتابعك'), trailing: newFollowers.isEmpty ? null : Badge(label: Text('${newFollowers.length}'))),
      Divider(),
      Padding(padding: EdgeInsets.all(12), child: Text('مستخدمو نبض، اضغط زر المحادثة وكلّم أي واحد', style: TextStyle(fontWeight: FontWeight.bold))),
      ...others.map((p) {
        final chat = messagesAll.where((m) => (m['sender_id'] == myId && m['receiver_id'] == p['id']) || (m['sender_id'] == p['id'] && m['receiver_id'] == myId)).toList();
        final last = chat.isEmpty ? null : chat.last;
        void openChat() => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: ChatPage(otherId: '${p['id']}', name: nameOf(p['id'])))));
        return ListTile(
          leading: avatar(p['id'], 24),
          title: Text(nameOf(p['id']), style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(last == null ? (gAr ? 'ابدأ محادثة معه' : 'Start a chat') : '${last['content'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: ElevatedButton.icon(onPressed: openChat, icon: Icon(Icons.chat), label: Text((gAr ? 'محادثة' : 'Chat'))),
          onTap: openChat,
        );
      }),
    ]);
  }
Widget thumbGrid(List<Map<String, dynamic>> list, {bool shrink = false}) {    if (list.isEmpty) return Center(child: Text((gAr ? 'لا يوجد شي هنا' : 'Nothing here')));
    return GridView.builder( shrinkWrap: shrink, physics: shrink ? NeverScrollableScrollPhysics() : null,gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2), itemCount: list.length, itemBuilder: (c, i) {
      final p = list[i];
return GestureDetector(onTap: () => showDialog(context: context, builder: (_) => Dialog(backgroundColor: Colors.black, child: p['video_url'] != null && '${p['video_url']}'.isNotEmpty ? VideoWidget(url: p['video_url'], autoStart: true) : Image.network('${p['image_url'] ?? ''}', fit: BoxFit.contain, errorBuilder: (c, e, s) => Icon(Icons.broken_image, color: Colors.white)))),        child: Stack(fit: StackFit.expand, children: [
if (p['image_url'] != null && '${p['image_url']}'.isNotEmpty) Image.network(p['image_url'], fit: BoxFit.cover, cacheWidth: 300, errorBuilder: (c, e, s) => Container(color: Colors.black45, child: Icon(Icons.broken_image, color: Colors.white))) else Container(color: Colors.black45, child: Icon(Icons.play_arrow, size: 40, color: Colors.white)),          Positioned(bottom: 4, right: 4, child: Row(children: [Icon(Icons.play_arrow, size: 14, color: Colors.white), Text('${likes.where((l) => l['post_id'] == p['id']).length}', style: TextStyle(color: Colors.white, fontSize: 12))])),
        ]));
    });
  }
  Widget profilePage(List<Map<String, dynamic>> myPosts, dynamic balance) {
    final myName = nameOf(myId);
    final likedIds = likes.where((l) => l['user_id'] == myId).map((l) => l['post_id']).toSet();
    final likedPosts = posts.where((p) => likedIds.contains(p['id'])).toList();
    final savedPosts = posts.where((p) => savedIds.contains('${p['id']}')).toList();
    final myLikes = likes.where((l) => myPosts.any((p) => p['id'] == l['post_id'])).length;
    Widget stat(String n, String label) => Column(children: [Text(n, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(label, style: TextStyle(color: Colors.white54, fontSize: 12))]);
    return DefaultTabController(length: 5, child: Column(children: [
      SizedBox(height: 20),
      Stack(clipBehavior: Clip.none, children: [avatar(myId, 46), Positioned(bottom: -4, left: 30, child: GestureDetector(onTap: editProfile, child: CircleAvatar(radius: 12, backgroundColor: Colors.cyan, child: Icon(Icons.add, size: 16, color: Colors.white))))]),
      SizedBox(height: 10), Text(myName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text('@$myName', style: TextStyle(color: Colors.white54)), SizedBox(height: 14),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [stat('${follows.where((f) => f['follower_id'] == myId).length}', (gAr ? 'أتابع' : 'Following')), SizedBox(width: 36), stat('${follows.where((f) => f['following_id'] == myId).length}', (gAr ? 'متابعون' : 'Followers')), SizedBox(width: 36), stat('$myLikes', (gAr ? 'تسجيلات إعجاب' : 'Likes'))]),
      if ((me?['bio'] ?? '').toString().isNotEmpty) Padding(padding: EdgeInsets.only(top: 10), child: Text('${me?['bio']}')),
      SizedBox(height: 10),
      Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
        Chip(avatar: Icon(Icons.account_balance_wallet, color: Colors.amber), label: Text('محفظتي: $balance ريال')),
        ElevatedButton(onPressed: () => requestWithdrawal(balance), child: Text((gAr ? 'طلب سحب' : 'Withdraw'))),
        OutlinedButton.icon(onPressed: editProfile, icon: Icon(Icons.edit), label: Text((gAr ? 'تعديل البروفايل' : 'Edit profile'))),
        OutlinedButton.icon(onPressed: changePassword, icon: Icon(Icons.lock), label: Text((gAr ? 'كلمة المرور' : 'Password'))),
        if (isAdmin) ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: AdminPage()))), icon: Icon(Icons.admin_panel_settings), label: Text((gAr ? 'لوحة المدير' : 'Admin panel'))),
      ]),
      SizedBox(height: 10),
      TabBar(isScrollable: true, tabs: [Tab(icon: Icon(Icons.grid_view), text: (gAr ? 'فيديوهاتي' : 'My videos')), Tab(icon: Icon(Icons.bookmark_border), text: (gAr ? 'المحفوظة' : 'Saved')), Tab(icon: Icon(Icons.repeat), text: (gAr ? 'إعادة النشر' : 'Repost')), Tab(icon: Icon(Icons.favorite_border), text: (gAr ? 'أعجبني' : 'Liked')), Tab(icon: Icon(Icons.lock_outline), text: (gAr ? 'الخاصة' : 'Private'))]),
      Expanded(child: TabBarView(children: [thumbGrid(myPosts), thumbGrid(savedPosts), Center(child: Text((gAr ? 'لا توجد إعادة نشر' : 'No reposts'))), thumbGrid(likedPosts), Center(child: Text((gAr ? 'لا توجد فيديوهات خاصة' : 'No private videos')))])),
    ]));
  }
  @override Widget build(BuildContext context) {
    final ar = widget.ar;
    final myPosts = posts.where((p) => p['user_id'] == myId).toList();
    final found = posts.where((p) => (p['content'] ?? '').toString().contains(query)).toList();
    final foundUsers = profiles.where((p) => nameOf(p['id']).contains(query)).toList();
    final balance = wallet.fold<double>(0, (s, w) => s + ((w['amount'] ?? 0) as num).toDouble());
    final reels = posts.where((p) => p['video_url'] != null && '${p['video_url']}'.isNotEmpty).toList();
    return Scaffold(
appBar: AppBar(backgroundColor: Colors.transparent, title: Text(tab == 0 ? 'نبضي' : tab == 1 ? (gAr ? 'ريلز' : 'Reels') : tab == 2 ? (gAr ? 'استكشاف' : 'Explore') : tab == 3 ? (gAr ? 'الرسائل' : 'Messages') : (gAr ? 'حسابي' : 'Profile')),        bottom: isGuest ? PreferredSize(preferredSize: Size.fromHeight(44), child: Container(color: Colors.black45, padding: EdgeInsets.symmetric(horizontal: 12), child: Row(children: [Expanded(child: Text((gAr ? 'أنت تتصفح كزائر' : 'Browsing as guest'), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))), ElevatedButton(onPressed: () => supabase.auth.signOut(), child: Text((gAr ? 'تسجيل الدخول' : 'Login')))]))) : null,
        actions: [
          IconButton(tooltip: (gAr ? 'إضافة قصة' : 'Add story'), onPressed: addStory, icon: Icon(Icons.add_circle, color: Colors.amber)),
IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(appBar: AppBar(title: Text((gAr ? 'الرسائل' : 'Messages'))), body: Container(decoration: bg, child: inboxPage()))))), icon: Icon(Icons.message)),          if (isAdmin) IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: AdminPage()))), icon: Icon(Icons.admin_panel_settings, color: Colors.amber)),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: TextDirection.rtl, child: Scaffold(appBar: AppBar(title: Text((gAr ? 'الإشعارات' : 'Notifications'))), body: Container(decoration: bg, child: notifications.isEmpty ? Center(child: Text((gAr ? 'لا توجد إشعارات' : 'No notifications'))) : ListView(children: notifications.map((n) => ListTile(leading: avatar(n['actor_id'], 18), title: Text('${nameOf(n['actor_id'])} ${n['content'] ?? ''}'))).toList())))))), icon: Badge(isLabelVisible: notifications.isNotEmpty, label: Text('${notifications.length}'), child: Icon(Icons.notifications))),
          langButton(ar, widget.toggle), IconButton(onPressed: load, icon: Icon(Icons.refresh)), IconButton(onPressed: () => supabase.auth.signOut(), icon: Icon(Icons.logout)),
        ]),
      body: Container(decoration: bg, child: loading ? Center(child: CircularProgressIndicator()) : tab == 0 ? Column(children: [storiesRow(), Expanded(child: postList(posts, more: true))])
        : tab == 1 ? (reels.isEmpty ? Center(child: Text((gAr ? 'لا توجد فيديوهات' : 'No videos'))) : PageView.builder(scrollDirection: Axis.vertical, onPageChanged: (i) => setState(() => reelIndex = i), itemCount: reels.length, itemBuilder: (c, i) => reelCard(reels[i], i == reelIndex)))
        : tab == 2 ? Column(children: [
            Padding(padding: EdgeInsets.all(12), child: TextField(onChanged: (v) => setState(() => query = v), decoration: InputDecoration(hintText: (gAr ? 'ابحث عن منشور أو مستخدم' : 'Search posts or users'), prefixIcon: Icon(Icons.search), border: OutlineInputBorder()))),
            if (query.isNotEmpty)...foundUsers.where((p) => p['id'] != myId).map((p) => ListTile(leading: avatar(p['id'], 18), title: Text(nameOf(p['id'])), trailing: TextButton(onPressed: () => toggleFollow(p['id']), child: Text(follows.any((f) => f['follower_id'] == myId && f['following_id'] == p['id']) ? (gAr ? 'إلغاء المتابعة' : 'Unfollow') : (gAr ? 'متابعة' : 'Follow'))))),
Expanded(child: thumbGrid(found.isEmpty ? posts : found)),          ]) : tab == 3 ? inboxPage() : profilePage(myPosts, balance)),
      bottomNavigationBar: BottomNavigationBar(
currentIndex: tab == 2 ? 3 : tab,        onTap: (i) async {
          if (i == 2) {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => Directionality(textDirection: ar ? TextDirection.rtl : TextDirection.ltr, child: PublishPage(ar: ar, toggle: widget.toggle))));
            load();
          } else { setState(() { tab = i == 3 ? 2 : i; reelIndex = 0; }); }        },
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: (gAr ? 'الرئيسية' : 'Home')),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle), label: (gAr ? 'ريلز' : 'Reels')),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle, size: 40, color: Colors.amber), label: (gAr ? 'نشر' : 'Publish')),
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: (gAr ? 'استكشاف' : 'Explore')),          BottomNavigationBarItem(icon: Icon(Icons.person), label: (gAr ? 'حسابي' : 'Profile')),
        ],
      ),
    );
  }
}
class AdminPage extends StatefulWidget { AdminPage({super.key}); @override State<AdminPage> createState() => _AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
  bool get ar => gAr;
  List<Map<String, dynamic>> profiles = [], posts = [], likes = [], comments = [], follows = [], reports = [], blocks = [], products = [], orders = [], withdrawals = [], opens = [];
  bool loading = true; String query = '';
  String get myId => supabase.auth.currentUser!.id;
  String nameOf(String? id) { final l = profiles.where((p) => p['id'] == id).toList(); if (l.isEmpty) return 'مستخدم'; final n = '${l.first['username'] ?? ''}'.trim(); return (n.isEmpty || n.contains('@')) ? 'مستخدم' : n; }
  @override void initState() { super.initState(); load(); }
  Future<List<Map<String, dynamic>>> safe(Future<dynamic> f) async { try { return List<Map<String, dynamic>>.from(await f); } catch (_) { return []; } }
  Future<void> load() async {
    final r = await Future.wait([
      safe(supabase.from('profiles').select().limit(1000)), safe(supabase.from('posts').select().order('created_at', ascending: false).limit(500)),
      safe(supabase.from('likes').select().limit(2000)), safe(supabase.from('comments').select().limit(2000)),
      safe(supabase.from('follows').select().limit(2000)), safe(supabase.from('reports').select().order('created_at', ascending: false).limit(500)),
      safe(supabase.from('blocks').select().limit(500)), safe(supabase.from('products').select().limit(500)),
      safe(supabase.from('orders').select().limit(500)), safe(supabase.from('withdrawals').select().limit(500)),
      safe(supabase.from('app_opens').select().limit(5000)),
    ]);
    profiles = r[0]; posts = r[1]; likes = r[2]; comments = r[3]; follows = r[4]; reports = r[5]; blocks = r[6]; products = r[7]; orders = r[8]; withdrawals = r[9]; opens = r[10];
    if (mounted) setState(() => loading = false);
  }
  Future<void> deleteVideo(Map<String, dynamic> p) async {
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: Text('حذف هذا الفيديو؟'), content: Text('${p['content'] ?? ''}'), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: Text('إلغاء')), TextButton(onPressed: () => Navigator.pop(c, true), child: Text('حذف', style: TextStyle(color: Colors.red)))]));
    if (ok != true) return;
    await supabase.from('likes').delete().eq('post_id', p['id']); await supabase.from('comments').delete().eq('post_id', p['id']);
    await supabase.from('reports').delete().eq('post_id', p['id']); await supabase.from('posts').delete().eq('id', p['id']); load();
  }
  @override Widget build(BuildContext context) {
    final guests = profiles.where((p) => '${p['username'] ?? ''}' == 'زائر').length;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final newToday = profiles.where((p) => '${p['created_at'] ?? ''}'.startsWith(today)).length;
    final sales = orders.fold<double>(0, (s, o) => s + ((o['amount'] ?? 0) as num).toDouble());
    final commissions = orders.fold<double>(0, (s, o) => s + ((o['commission'] ?? 0) as num).toDouble());
    final videos = posts.where((p) => '${p['content'] ?? ''} ${nameOf(p['user_id'])}'.contains(query)).toList();
    Widget stat(String label, String value, IconData icon) => Card(color: Colors.white.withOpacity(0.08), child: Padding(padding: EdgeInsets.all(12), child: Column(children: [Icon(icon, color: Colors.amber), SizedBox(height: 6), Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), Text(label, style: TextStyle(color: Colors.white54, fontSize: 12), textAlign: TextAlign.center)])));
    return Scaffold(appBar: AppBar(title: Text('لوحة المدير'), actions: [IconButton(onPressed: load, icon: Icon(Icons.refresh))]),
      body: Container(decoration: bg, child: loading ? Center(child: CircularProgressIndicator()) : ListView(padding: EdgeInsets.all(12), children: [
        GridView.count(crossAxisCount: 3, shrinkWrap: true, physics: NeverScrollableScrollPhysics(), children: [
          stat('المشتركون', '${profiles.length - guests}', Icons.people), stat('الزوار', '$guests', Icons.person_outline), stat('جدد اليوم', '$newToday', Icons.person_add),
          stat('المتابعات', '${follows.length}', Icons.group), stat('الفيديوهات والمنشورات', '${posts.length}', Icons.video_library), stat('اللايكات', '${likes.length}', Icons.favorite),
          stat('التعليقات', '${comments.length}', Icons.comment), stat('التنزيلات وفتح التطبيق', '${opens.length}', Icons.download), stat('البلاغات', '${reports.length}', Icons.flag),
          stat('المحظورون', '${blocks.length}', Icons.block), stat('المنتجات', '${products.length}', Icons.shopping_bag), stat('المبيعات', '$sales', Icons.attach_money),
          stat('العمولات', '$commissions', Icons.account_balance_wallet), stat('طلبات السحب', '${withdrawals.length}', Icons.money),
        ]),
        SizedBox(height: 16), Text('البلاغات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (reports.isEmpty) Text('لا توجد بلاغات'),
        ...reports.map((r) { final p = posts.where((x) => x['id'] == r['post_id']).toList();
          return ListTile(leading: Icon(Icons.flag, color: Colors.red), title: Text(p.isEmpty ? 'منشور محذوف' : '${p.first['content'] ?? ''}'), subtitle: Text('بلّغ: ${nameOf(r['reporter_id'])} • ${r['reason'] ?? ''}'), trailing: p.isEmpty ? null : IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => deleteVideo(p.first))); }),
        SizedBox(height: 16), Text('كل الفيديوهات والمنشورات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Padding(padding: EdgeInsets.symmetric(vertical: 8), child: TextField(onChanged: (v) => setState(() => query = v), decoration: InputDecoration(hintText: 'ابحث بالعنوان أو باسم المستخدم', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()))),
        ...videos.map((p) => ListTile(
          leading: p['image_url'] != null && '${p['image_url']}'.isNotEmpty ? Image.network(p['image_url'], width: 48, height: 48, fit: BoxFit.cover, cacheWidth: 200, errorBuilder: (c, e, s) => Icon(Icons.broken_image)) : CircleAvatar(child: Icon(Icons.play_arrow)),
          title: Text('${p['content'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${nameOf(p['user_id'])} • ${'${p['created_at'] ?? ''}'.substring(0, 10)} • ❤️ ${likes.where((l) => l['post_id'] == p['id']).length} • 💬 ${comments.where((c) => c['post_id'] == p['id']).length} • 🚩 ${reports.where((r) => r['post_id'] == p['id']).length}'),
onTap: () => showDialog(context: context, builder: (_) => Dialog(backgroundColor: Colors.black, child: p['video_url'] != null && '${p['video_url']}'.isNotEmpty ? VideoWidget(url: p['video_url'], autoStart: true) : Image.network('${p['image_url'] ?? ''}', fit: BoxFit.contain, errorBuilder: (c, e, s) => Icon(Icons.broken_image, color: Colors.white)))),          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: Icon(Icons.block, color: Colors.orange), onPressed: () async { await supabase.from('blocks').insert({'blocker_id': myId, 'blocked_id': p['user_id']}); load(); }),
            IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => deleteVideo(p)),
          ]),
        )),
        SizedBox(height: 16), Text('المستخدمون', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ...profiles.map((p) => ListTile(leading: CircleAvatar(child: Icon(Icons.person)), title: Text(nameOf(p['id'])), subtitle: Text('منشورات: ${posts.where((x) => x['user_id'] == p['id']).length} • متابعون: ${follows.where((f) => f['following_id'] == p['id']).length}'),
          trailing: p['id'] == myId ? null : IconButton(icon: Icon(Icons.block, color: Colors.orange), onPressed: () async { await supabase.from('blocks').insert({'blocker_id': myId, 'blocked_id': p['id']}); load(); }))),
      ])));
  }
}
class ChatPage extends StatefulWidget { final String otherId; final String name; ChatPage({super.key, required this.otherId, required this.name}); @override State<ChatPage> createState() => _ChatPageState(); }
class _ChatPageState extends State<ChatPage> {
  bool get ar => gAr;
  final c = TextEditingController(); String get myId => supabase.auth.currentUser!.id;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.name)), body: Container(decoration: bg, child: Column(children: [
    Expanded(child: StreamBuilder<List<Map<String, dynamic>>>(stream: supabase.from('messages').stream(primaryKey: ['id']).order('created_at'), builder: (context, snap) {
      final msgs = (snap.data ?? []).where((m) => (m['sender_id'] == myId && m['receiver_id'] == widget.otherId) || (m['sender_id'] == widget.otherId && m['receiver_id'] == myId)).toList();
      return ListView(children: msgs.map((m) => Align(alignment: m['sender_id'] == myId ? Alignment.centerLeft : Alignment.centerRight, child: Container(margin: EdgeInsets.all(6), padding: EdgeInsets.all(10), decoration: BoxDecoration(color: m['sender_id'] == myId ? Colors.deepPurple : Colors.white24, borderRadius: BorderRadius.circular(14)), child: Text('${m['content'] ?? ''}')))).toList());
    })),
    Row(children: [Expanded(child: TextField(controller: c, decoration: InputDecoration(hintText: 'اكتب رسالة'))),
      IconButton(icon: Icon(Icons.send), onPressed: () async { if (c.text.trim().isEmpty) return; await supabase.from('messages').insert({'sender_id': myId, 'receiver_id': widget.otherId, 'content': c.text.trim()}); c.clear(); })]),
  ])));
}
String videoKey(String url) { var h = 0x811c9dc5; for (final c in url.codeUnits) { h = ((h ^ c) * 0x01000193) & 0xffffffff; } return h.toRadixString(16); }
Future<File?> cachedVideoFile(String url) async {
  try {
    final f = File('${Directory.systemTemp.path}/nabdh_videos/${videoKey(url)}.mp4');
    if (await f.exists() && await f.length() > 0) { await f.setLastModified(DateTime.now()); return f; }
  } catch (_) {}
  return null;
}
Future<void> cacheVideo(String url) async {
  try {
    final dir = Directory('${Directory.systemTemp.path}/nabdh_videos');
    await dir.create(recursive: true);
    final f = File('${dir.path}/${videoKey(url)}.mp4');
    if (await f.exists()) return;
    final part = File('${f.path}.part');
    final req = await HttpClient().getUrl(Uri.parse(url));
    final res = await req.close();
    if (res.statusCode != 200) return;
    await res.pipe(part.openWrite());
    await part.rename(f.path);
    final files = dir.listSync().whereType<File>().where((e) => e.path.endsWith('.mp4')).toList()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
    for (final old in files.skip(30)) { try { await old.delete(); } catch (_) {} }
  } catch (_) {}
}
class VideoWidget extends StatefulWidget {
  final String url; final String overlay; final int filter; final int trimStart; final int trimEnd; final bool autoStart; final bool active; final bool fill;
  VideoWidget({super.key, required this.url, this.overlay = '', this.filter = 0, this.trimStart = 0, this.trimEnd = 0, this.autoStart = false, this.active = true, this.fill = false});
  @override State<VideoWidget> createState() => _VideoWidgetState();
}
class _VideoWidgetState extends State<VideoWidget> {
  bool get ar => gAr;
  VideoPlayerController? controller; bool starting = false; bool dragging = false; double dragValue = 0; bool userPaused = false;
  @override void initState() { super.initState(); if (widget.autoStart) start(); }
  @override void didUpdateWidget(VideoWidget old) {
    super.didUpdateWidget(old);
    if (controller == null || !controller!.value.isInitialized) {
      if (widget.active && widget.autoStart) start();
      return;
    }
    if (!widget.active) controller!.pause();
    else if (!userPaused) controller!.play();
  }
  Future<void> start() async {
    if (controller != null) return;
    setState(() => starting = true);
   final cached = await cachedVideoFile(widget.url);
    controller = cached != null ? VideoPlayerController.file(cached) : VideoPlayerController.networkUrl(Uri.parse(widget.url));
    if (cached == null) cacheVideo(widget.url);
    controller!.addListener(() {
      if (!mounted) return;
      if (widget.trimEnd > widget.trimStart && controller!.value.position.inSeconds >= widget.trimEnd) {
        controller!.seekTo(Duration(seconds: widget.trimStart));
      }
      setState(() {});
    });
    await controller!.initialize();
    await controller!.setVolume(1); // الصوت كامل، والتحكم بأزرار التلفون الجانبية
    await controller!.setLooping(true);
    if (widget.trimStart > 0) await controller!.seekTo(Duration(seconds: widget.trimStart));
    if (widget.active) await controller!.play();
    if (mounted) setState(() => starting = false);
  }
  void toggle() {
    if (controller == null) { start(); return; }
    setState(() {
      if (controller!.value.isPlaying) { controller!.pause(); userPaused = true; }
      else { controller!.play(); userPaused = false; }
    });
  }
  @override void dispose() { controller?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return GestureDetector(onTap: start, child: Container(height: widget.fill ? null : 220, width: double.infinity, color: Colors.black45,
        child: Center(child: starting ? CircularProgressIndicator() : Icon(Icons.play_circle, size: 72, color: Colors.white))));
    }
    final dur = controller!.value.duration.inMilliseconds.toDouble();
    final pos = dragging ? dragValue : controller!.value.position.inMilliseconds.toDouble();
    final video = widget.fill
        ? FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge,
            child: SizedBox(width: controller!.value.size.width, height: controller!.value.size.height, child: VideoPlayer(controller!)))
        : AspectRatio(aspectRatio: controller!.value.aspectRatio, child: VideoPlayer(controller!));
    final bar = Slider(
      value: dur == 0 ? 0 : pos.clamp(0, dur).toDouble(),
      min: 0, max: dur == 0 ? 1 : dur,
      activeColor: Color(0xFFFF2E63),
      onChangeStart: (v) => setState(() { dragging = true; dragValue = v; }),
      onChanged: (v) => setState(() => dragValue = v),
      onChangeEnd: (v) async {
        await controller!.seekTo(Duration(milliseconds: v.toInt()));
        setState(() => dragging = false);
      },
    );
    final stack = Stack(alignment: Alignment.center, fit: widget.fill ? StackFit.expand : StackFit.loose, children: [
      GestureDetector(onTap: toggle, child: video),
      Positioned.fill(child: IgnorePointer(child: Container(color: filterColors[widget.filter.clamp(0, 3)]))),
      Center(child: GestureDetector(onTap: toggle, child: Container(
        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
        padding: EdgeInsets.all(10),
        child: Icon(controller!.value.isPlaying ? Icons.pause : Icons.play_arrow, size: 44, color: Colors.white)))),
      if (widget.overlay.isNotEmpty) Positioned(top: 12, left: 12, right: 12,
        child: Text(widget.overlay, textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 8, color: Colors.black)]))),
      if (widget.fill) Positioned(left: 0, right: 0, bottom: 0, child: bar),
    ]);
    return widget.fill ? stack : Column(children: [stack, bar]);
  }
}
class PublishPage extends StatefulWidget { final bool ar; final VoidCallback toggle; PublishPage({super.key, required this.ar, required this.toggle}); @override State<PublishPage> createState() => _PublishPageState(); }
class _PublishPageState extends State<PublishPage> {
    late bool ar = widget.ar;
  void flip() { setState(() { ar = !ar; gAr = ar; }); widget.toggle(); }
  final controller = TextEditingController(), overlay = TextEditingController(), music = TextEditingController(), productName = TextEditingController(), productPrice = TextEditingController();
  final profitPercent = TextEditingController(text: '10');
  XFile? video; XFile? image; bool loading = false; String status = '';
  VideoPlayerController? preview; double start = 0, end = 0, volume = 1; int filter = 0;
  @override void dispose() { preview?.pause(); preview?.dispose(); super.dispose(); }
  Future<void> pickVideo(ImageSource source) async {
    final p = await ImagePicker().pickVideo(source: source, maxDuration: Duration(seconds: 60));
    if (p == null) return;
    await preview?.dispose();
    preview = VideoPlayerController.networkUrl(Uri.parse(p.path));
    await preview!.initialize(); await preview!.setVolume(volume); await preview!.setLooping(true);
    setState(() { video = p; image = null; start = 0; end = preview!.value.duration.inSeconds.toDouble(); });
    preview!.play();
  }
  Future<void> pickImage(ImageSource source) async {
    final p = await ImagePicker().pickImage(source: source, imageQuality: 60, maxWidth: 1080);
    if (p == null) return;
    setState(() { image = p; video = null; });
  }
  Future<void> publish() async {
    if (controller.text.trim().isEmpty && video == null && image == null) { setState(() => status = 'اكتب شي أو اختر صورة أو فيديو'); return; }
    setState(() { loading = true; status = ''; });
    try {
      String? videoUrl; String? imageUrl; dynamic productId;
      void onStatus(String s) { if (mounted) setState(() => status = s); }
      if (video != null) videoUrl = await uploadFile('videos', video!, 'mp4', 'video/mp4', onStatus);
      if (image != null) imageUrl = await uploadFile('images', image!, 'jpg', 'image/jpeg', onStatus);
      if (productName.text.trim().isNotEmpty && productPrice.text.trim().isNotEmpty) {
        final row = await supabase.from('products').insert({
          'seller_id': supabase.auth.currentUser!.id, 'name': productName.text.trim(),
          'price': double.tryParse(productPrice.text.trim()) ?? 0,
          'profit_percent': double.tryParse(profitPercent.text.trim()) ?? 10,
        }).select().single();
        productId = row['id'];
      }
      await supabase.from('posts').insert({
        'user_id': supabase.auth.currentUser!.id, 'content': controller.text.trim(),
        'video_url': videoUrl, 'image_url': imageUrl, 'overlay_text': overlay.text.trim(),
        'music_url': music.text.trim().isEmpty ? null : music.text.trim(),
        'filter': filter, 'trim_start': start.toInt(), 'trim_end': end.toInt(), 'product_id': productId,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) { if (mounted) setState(() => status = 'فشل النشر: $e'); }
    if (mounted) setState(() => loading = false);
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
appBar: AppBar(title: Text(gAr ? (gAr ? 'نشر جديد' : 'New Post') : 'New Post'), actions: [langButton(ar, flip)]),
      bottomNavigationBar: Padding(padding: EdgeInsets.all(16), child: ElevatedButton(onPressed: loading ? null : publish, style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: 16)), child: Text(loading ? (gAr ? (gAr ? 'جاري النشر...' : 'Publishing...') : 'Publishing...') : (gAr ? (gAr ? 'نشر' : 'Publish') : 'Publish'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),      body: Container(decoration: bg, child: ListView(padding: EdgeInsets.all(16), children: [
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => pickImage(ImageSource.gallery), icon: Icon(Icons.image), label: Text((gAr ? 'صورة' : 'Photo')))), SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => pickVideo(ImageSource.gallery), icon: Icon(Icons.videocam), label: Text((gAr ? 'فيديو' : 'Video')))),
        ]),
        SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => pickImage(ImageSource.camera), icon: Icon(Icons.photo_camera), label: Text('كاميرا صورة'))), SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(onPressed: () => pickVideo(ImageSource.camera), icon: Icon(Icons.videocam), label: Text('كاميرا فيديو'))),
        ]),
        SizedBox(height: 12),
        if (image != null) Text('الصورة: ${image!.name}'),
        if (video != null) Text('الفيديو: ${video!.name}'),
if (image != null) ...[SizedBox(height: 12), Image.network(image!.path, height: 200, fit: BoxFit.cover, errorBuilder: (c, e, s) => SizedBox())],        if (preview != null && preview!.value.isInitialized) ...[
          SizedBox(height: 16),
          GestureDetector(onTap: () => setState(() => preview!.value.isPlaying ? preview!.pause() : preview!.play()),
            child: AspectRatio(aspectRatio: preview!.value.aspectRatio, child: ColorFiltered(
              colorFilter: ColorFilter.matrix(filter == 1 ? [0.393,0.769,0.189,0,0, 0.349,0.686,0.168,0,0, 0.272,0.534,0.131,0,0, 0,0,0,1,0] : filter == 2 ? [0.2126,0.7152,0.0722,0,0, 0.2126,0.7152,0.0722,0,0, 0.2126,0.7152,0.0722,0,0, 0,0,0,1,0] : [1,0,0,0,0, 0,1,0,0,0, 0,0,1,0,0, 0,0,0,1,0]),
              child: VideoPlayer(preview!)))),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(icon: Icon(preview!.value.isPlaying ? Icons.pause : Icons.play_arrow), onPressed: () => setState(() => preview!.value.isPlaying ? preview!.pause() : preview!.play())),
            Text('الصوت'), Expanded(child: Slider(value: volume, onChanged: (v) => setState(() { volume = v; preview!.setVolume(v); }))),
          ]),
          Row(children: [Text('البداية'), Expanded(child: Slider(value: start.clamp(0, preview!.value.duration.inSeconds.toDouble()), max: preview!.value.duration.inSeconds.toDouble() == 0 ? 1 : preview!.value.duration.inSeconds.toDouble(), onChanged: (v) => setState(() => start = v))), Text('${start.toInt()}ث')]),
          Row(children: [Text('النهاية'), Expanded(child: Slider(value: end.clamp(0, preview!.value.duration.inSeconds.toDouble()), max: preview!.value.duration.inSeconds.toDouble() == 0 ? 1 : preview!.value.duration.inSeconds.toDouble(), onChanged: (v) => setState(() => end = v))), Text('${end.toInt()}ث')]),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: Text('طبيعي'), selected: filter == 0, onSelected: (_) => setState(() => filter = 0)),
            ChoiceChip(label: Text('دافئ'), selected: filter == 1, onSelected: (_) => setState(() => filter = 1)),
            ChoiceChip(label: Text('أبيض وأسود'), selected: filter == 2, onSelected: (_) => setState(() => filter = 2)),
          ]),
        ],
        SizedBox(height: 16),
        TextField(controller: controller, maxLines: 3, decoration: InputDecoration(labelText: (gAr ? 'عنوان الريلز / وصف المنشور' : 'Reel title / post description'))),
        TextField(controller: productName, decoration: InputDecoration(labelText: (gAr ? 'اسم المنتج (اختياري)' : 'Product name (optional)'))),
        TextField(controller: productPrice, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: (gAr ? 'سعر المنتج' : 'Product price'))),
        TextField(controller: profitPercent, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: 'تحديد نسبة الربح %')),
        Builder(builder: (_) {
          final price = double.tryParse(productPrice.text.trim()) ?? 0;
          final percent = double.tryParse(profitPercent.text.trim()) ?? 10;
          final total = price * percent / 100;
          return Padding(padding: EdgeInsets.only(top: 8), child: Text(
            price == 0 ? 'اكتب سعر المنتج ونسبة الربح، وبنوريك إيش حيربحوا' :
            'إذا انباع بـ $price ريال ونسبة الربح $percent%:\nصاحب الفيديو يربح ${(total * 0.5).toStringAsFixed(0)} ريال، اللي شارك وجاب المشتري يربح ${(total * 0.2).toStringAsFixed(0)} ريال، التطبيق يربح ${(total * 0.3).toStringAsFixed(0)} ريال، والبائع يبقى له ${(price - total).toStringAsFixed(0)} ريال',
            style: TextStyle(color: Colors.amber)));
        }),
        TextField(controller: overlay, decoration: InputDecoration(labelText: 'نص على الفيديو')),
        TextField(controller: music, decoration: InputDecoration(labelText: (gAr ? 'رابط موسيقى (اختياري)' : 'Music link (optional)'))),
        SizedBox(height: 12),
        Text('تنبيه: أنت المسؤول عن المحتوى الذي تنشره، وعن صحة بيانات المنتج وسعره. التطبيق وسيط فقط ولا يتحمل مسؤولية البيع أو الشراء بين المستخدمين.', style: TextStyle(color: Colors.white54, fontSize: 12)),
        if (loading) Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        SizedBox(height: 12),
        Text(status, style: TextStyle(color: Colors.amber)),
      ])),
    );
  }
}