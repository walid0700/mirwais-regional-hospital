MIRWAIS REGIONAL HOSPITAL WEBSITE — SETUP GUIDE

WHAT IS INCLUDED
- index.html: public hospital website
- admin.html: secure administrator login and dashboard
- Design & appearance: admin can change brand colours, font, card shape, homepage image overlay, and show/hide major sections
- Website settings: hospital name, logo, contact details, hero text and images
- Content: pages, departments, services, news, gallery and achievements
- assets/: your supplied hospital logo and four hospital photos
- schema.sql: database tables and access policies

IMPORTANT: This is a source package, not yet a live hosted website. Supabase connection must be configured before admin login and shared online saving will work.

SETUP
1. Extract this ZIP.
2. Open config.js and enter your Supabase project URL and anon/public key. Never use the service_role key.
3. In Supabase SQL Editor, run schema.sql. Inspect the SQL first and keep existing tables/data. It creates site_settings and site_content and uses your existing admin_users table.
4. In Supabase Authentication, create an administrator login. Add that Auth user's UUID to admin_users.user_id.
5. Deploy the folder to your hosting provider.
6. Open /admin.html, sign in, then use Design & appearance to customize the look.

PASHTO QUICK GUIDE
۱. ZIP فایل خلاص کړئ.
۲. په config.js کې د Supabase پروژې URL او anon/public key ولیکئ؛ service_role key مه کاروئ.
۳. په Supabase > SQL Editor کې schema.sql اجرا کړئ. مخکې له اجرا څخه خپل موجود جدولونه او معلومات وساتئ.
۴. د Auth برخه کې د مدیر حساب جوړ او د هغه UUID د admin_users جدول user_id ته اضافه کړئ.
۵. ویب‌پاڼه کوربه‌توب ته پورته کړئ او /admin.html پرانیزئ.
۶. د Design & appearance له لارې رنګونه، فونټ، د برخو ښکاره/پټول او د ډیزاین نور تنظیمات بدل کړئ.

NOTE ABOUT PHOTOS
Your supplied logo and photos are included in assets/. The logo and corridor photo are used as initial defaults. Additional photos are available for the gallery; add them from the admin Media library after the Supabase storage bucket has been created by schema.sql.
