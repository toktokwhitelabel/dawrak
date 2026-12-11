/* Web Push من غير سيرفر: توليد مفاتيح VAPID، اشتراك المتصفح، وإرسال مشفّر (RFC 8291). */
(function (root) {
  'use strict';
  var cryptoImpl = root.crypto && root.crypto.subtle ? root.crypto
    : (typeof require !== 'undefined' ? require('crypto').webcrypto : null);
  var subtle = cryptoImpl.subtle;
  var enc = new TextEncoder();
  var dec = new TextDecoder();

  function b64u(buf) {
    var bytes = buf instanceof Uint8Array ? buf : new Uint8Array(buf);
    var s = '';
    for (var i = 0; i < bytes.length; i++) s += String.fromCharCode(bytes[i]);
    return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
  }

  function fromb64u(str) {
    var pad = str.length % 4 === 0 ? '' : '='.repeat(4 - (str.length % 4));
    var s = atob(str.replace(/-/g, '+').replace(/_/g, '/') + pad);
    var out = new Uint8Array(s.length);
    for (var i = 0; i < s.length; i++) out[i] = s.charCodeAt(i);
    return out;
  }

  function concat() {
    var total = 0, i;
    for (i = 0; i < arguments.length; i++) total += arguments[i].length;
    var out = new Uint8Array(total), off = 0;
    for (i = 0; i < arguments.length; i++) { out.set(arguments[i], off); off += arguments[i].length; }
    return out;
  }

  async function hkdf(ikm, salt, info, bits) {
    var key = await subtle.importKey('raw', ikm, { name: 'HKDF' }, false, ['deriveBits']);
    var out = await subtle.deriveBits({ name: 'HKDF', hash: 'SHA-256', salt: salt, info: info }, key, bits);
    return new Uint8Array(out);
  }

  async function generateVapid() {
    var pair = await subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify']);
    var rawPub = new Uint8Array(await subtle.exportKey('raw', pair.publicKey));
    var jwk = await subtle.exportKey('jwk', pair.privateKey);
    return { publicKey: b64u(rawPub), privateJwk: JSON.stringify(jwk) };
  }

  async function encryptPayload(payloadText, uaPublicRaw, authSecret, saltOverride) {
    var eph = await subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, true, ['deriveBits']);
    var asPublicRaw = new Uint8Array(await subtle.exportKey('raw', eph.publicKey));
    var uaKey = await subtle.importKey('raw', uaPublicRaw, { name: 'ECDH', namedCurve: 'P-256' }, false, []);
    var shared = new Uint8Array(await subtle.deriveBits({ name: 'ECDH', public: uaKey }, eph.privateKey, 256));
    var ikm = await hkdf(shared, authSecret, concat(enc.encode('WebPush: info\0'), uaPublicRaw, asPublicRaw), 256);
    var salt = saltOverride || cryptoImpl.getRandomValues(new Uint8Array(16));
    var cek = await hkdf(ikm, salt, enc.encode('Content-Encoding: aes128gcm\0'), 128);
    var nonce = await hkdf(ikm, salt, enc.encode('Content-Encoding: nonce\0'), 96);
    var plain = concat(enc.encode(payloadText), new Uint8Array([2]));
    var aesKey = await subtle.importKey('raw', cek, 'AES-GCM', false, ['encrypt']);
    var ct = new Uint8Array(await subtle.encrypt({ name: 'AES-GCM', iv: nonce }, aesKey, plain));
    var rs = new Uint8Array([0, 0, 16, 0]);
    return concat(salt, rs, new Uint8Array([asPublicRaw.length]), asPublicRaw, ct);
  }

  async function vapidJwt(endpoint, privateJwk, subject) {
    var header = { typ: 'JWT', alg: 'ES256' };
    var claims = { aud: new URL(endpoint).origin, exp: Math.floor(Date.now() / 1000) + 12 * 3600, sub: subject };
    var signingInput = b64u(enc.encode(JSON.stringify(header))) + '.' + b64u(enc.encode(JSON.stringify(claims)));
    var key = await subtle.importKey('jwk', JSON.parse(privateJwk), { name: 'ECDSA', namedCurve: 'P-256' }, false, ['sign']);
    var sig = new Uint8Array(await subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, key, enc.encode(signingInput)));
    return signingInput + '.' + b64u(sig);
  }

  async function sendOne(subJson, payloadText, privateJwk, publicKeyB64, subject) {
    var sub = typeof subJson === 'string' ? JSON.parse(subJson) : subJson;
    var uaPublic = fromb64u(sub.keys.p256dh);
    var auth = fromb64u(sub.keys.auth);
    var body = await encryptPayload(payloadText, uaPublic, auth);
    var jwt = await vapidJwt(sub.endpoint, privateJwk, subject || 'mailto:tuktuk7ba@gmail.com');
    var res = await fetch(sub.endpoint, {
      method: 'POST',
      headers: {
        'Content-Encoding': 'aes128gcm',
        'Content-Type': 'application/octet-stream',
        'TTL': '600',
        'Authorization': 'vapid t=' + jwt + ', k=' + publicKeyB64,
      },
      body: body,
    });
    return res.status;
  }

  async function subscribe(publicKeyB64) {
    if (!root.navigator || !root.navigator.serviceWorker) throw new Error('no-sw');
    var reg = await root.navigator.serviceWorker.register('push-sw.js');
    await root.navigator.serviceWorker.ready;
    var existing = await reg.pushManager.getSubscription();
    var sub = existing || await reg.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: fromb64u(publicKeyB64),
    });
    return JSON.stringify(sub.toJSON ? sub.toJSON() : sub);
  }

  root.MarayaPush = {
    generateVapid: generateVapid,
    subscribe: subscribe,
    send: sendOne,
    encryptPayload: encryptPayload,
    vapidJwt: vapidJwt,
    b64u: b64u,
    fromb64u: fromb64u,
  };
})(typeof self !== 'undefined' ? self : globalThis);
