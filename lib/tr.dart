import 'dart:io';
void main() {
  var p = 'main.dart';
  var s = File(p).readAsStringSync();
  var d = {
'كلمة مرور جديدة':'New password','كلمة المرور الجديدة':'New password','كررها':'Repeat it','حفظ والدخول':'Save and login',
'أعجب بمنشورك':'Liked your post','بدأ يتابعك':'Started following you','شراء':'Buy','حذف المنشور؟':'Delete post?','إلغاء':'Cancel','حذف':'Delete','حذف المنشور':'Delete post','بلاغ':'Report','حظر المستخدم':'Block user','وصل البلاغ':'Report received',
'إرسال إلى':'Send to','إعادة النشر':'Repost','نسخ الرابط':'Copy link','تم نسخ الرابط':'Link copied','رسالة':'Message','إبلاغ':'Report','غير مهتم':'Not interested','حفظ الفيديو':'Save video','إضافة إلى قصة':'Add to story','لماذا هذا المنشور':'Why this post','حظر':'Block',
'التعليقات':'Comments','اكتب تعليق':'Write a comment','بدون عنوان':'No title','ريال':'SAR','لا توجد منشورات':'No posts','تحميل المزيد':'Load more',
'إضافة قصة':'Add story','تصوير صورة':'Take photo','تصوير فيديو':'Record video','صورة من المعرض':'Photo from gallery','فيديو من المعرض':'Video from gallery',
'تعديل البروفايل':'Edit profile','الاسم':'Name','نبذة':'Bio','حفظ':'Save','طلب سحب':'Withdraw','إرسال':'Send','المبلغ غلط':'Wrong amount','وصل طلب السحب':'Withdrawal requested','كلمة المرور':'Password',
'النشاط':'Activity','لا يوجد نشاط':'No activity','متابعون جدد':'New followers','لا يوجد متابعون جدد':'No new followers','محادثة':'Chat','ابدأ محادثة معه':'Start a chat','لا يوجد شي هنا':'Nothing here',
'أتابع':'Following','متابعون':'Followers','تسجيلات إعجاب':'Likes','محفظتي':'My wallet','فيديوهاتي':'My videos','المحفوظة':'Saved','أعجبني':'Liked','الخاصة':'Private','لا توجد إعادة نشر':'No reposts','لا توجد فيديوهات خاصة':'No private videos',
'ريلز':'Reels','استكشاف':'Explore','الرسائل':'Messages','حسابي':'Profile','أنت تتصفح كزائر':'Browsing as guest','تسجيل الدخول':'Login','الإشعارات':'Notifications','لا توجد إشعارات':'No notifications','لا توجد فيديوهات':'No videos',
'ابحث عن منشور أو مستخدم':'Search posts or users','إلغاء المتابعة':'Unfollow','متابعة':'Follow','الرئيسية':'Home','نشر':'Publish','لوحة المدير':'Admin panel',
'عنوان الريلز / وصف المنشور':'Reel title / post description','عنوان الريلز/وصف المنشور':'Reel title / post description','اسم المنتج (اختياري)':'Product name (optional)','سعر المنتج':'Product price','نص على الفيديو (اختياري)':'Text on video (optional)','رابط موسيقى (اختياري)':'Music link (optional)',
'فيديو':'Video','صورة':'Photo','كاميرا':'Camera','المعرض':'Gallery','اختر فيديو':'Choose video','اختر صورة':'Choose photo','جاري النشر...':'Publishing...','نشر جديد':'New Post',
  };
  String tr(String t, String v) {
    d.forEach((a, e) {
      t = t.replaceAll("'$a'", "($v ? '$a' : '$e')");
    });
    return t.split('\n').map((l) =>
      (l.contains(" ? '") && l.contains('const '))
        ? l.replaceAll('const ', '') : l).join('\n');
  }
  var parts = s.split('class AdminPage');
  var head = tr(parts[0], 'widget.ar');
  var rest = parts.length > 1 ? 'class AdminPage${parts[1]}' : '';
  var pub = rest.split('class PublishPage');
  if (pub.length > 1) {
    rest = '${pub[0]}class PublishPage${tr(pub[1], 'ar')}';
  }
  File(p).writeAsStringSync(head + rest);
  print('done');
}