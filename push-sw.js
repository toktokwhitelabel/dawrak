/* Service worker لإشعارات الدور: بيستقبل الـpush وهو شغال في الخلفية أو التطبيق مقفول. */
self.addEventListener('install', function (event) { self.skipWaiting(); });
self.addEventListener('activate', function (event) { event.waitUntil(self.clients.claim()); });

self.addEventListener('push', function (event) {
  var data = {};
  try { data = event.data ? event.data.json() : {}; } catch (e) { data = { title: 'مرايا', body: event.data ? event.data.text() : '' }; }
  var title = data.title || 'مرايا';
  var options = {
    body: data.body || '',
    icon: 'icons/Icon-192.png',
    badge: 'icons/Icon-192.png',
    dir: 'rtl',
    lang: 'ar',
    tag: data.tag || 'maraya-turn',
    renotify: true,
    data: { url: data.url || './' },
  };
  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', function (event) {
  event.notification.close();
  var url = (event.notification.data && event.notification.data.url) || './';
  event.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (list) {
    for (var i = 0; i < list.length; i++) {
      if ('focus' in list[i]) { list[i].focus(); return; }
    }
    return self.clients.openWindow(url);
  }));
});
