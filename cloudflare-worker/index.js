function crc32(str) {
  const bytes = new TextEncoder().encode(str);
  let crc = 0xffffffff;
  for (let i = 0; i < bytes.length; i++) {
    crc ^= bytes[i];
    for (let j = 0; j < 8; j++) {
      crc = (crc >>> 1) ^ (crc & 1 ? 0xedb88320 : 0);
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function packUint16(v) {
  const b = new Uint8Array(2);
  new DataView(b.buffer).setUint16(0, v, true);
  return b;
}

function packUint32(v) {
  const b = new Uint8Array(4);
  new DataView(b.buffer).setUint32(0, v >>> 0, true);
  return b;
}

function packBytes(bytes) {
  const len = packUint16(bytes.length);
  const out = new Uint8Array(len.length + bytes.length);
  out.set(len, 0);
  out.set(bytes, len.length);
  return out;
}

function concatBytes(arrays) {
  const total = arrays.reduce((acc, a) => acc + a.length, 0);
  const out = new Uint8Array(total);
  let offset = 0;
  for (const a of arrays) {
    out.set(a, offset);
    offset += a.length;
  }
  return out;
}

async function buildAgoraToken(appId, appCertificate, channelName, uidStr, expireTs) {
  const salt = Math.floor(Math.random() * 0xffffffff);
  const ts = Math.floor(Date.now() / 1000) + 86400;
  const privileges = [
    [1, expireTs], // kJoinChannel
    [2, expireTs], // kPublishAudioStream
    [3, expireTs], // kPublishVideoStream
    [4, expireTs], // kPublishDataStream
  ];

  const msgParts = [packUint32(salt), packUint32(ts), packUint16(privileges.length)];
  for (const [k, v] of privileges) {
    msgParts.push(packUint16(k), packUint32(v));
  }
  const rawMessage = concatBytes(msgParts);

  const enc = new TextEncoder();
  const signInput = concatBytes([
    enc.encode(appId),
    enc.encode(channelName),
    enc.encode(uidStr),
    rawMessage,
  ]);

  const key = await crypto.subtle.importKey(
    'raw',
    enc.encode(appCertificate),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign']
  );
  const signature = new Uint8Array(await crypto.subtle.sign('HMAC', key, signInput));

  const content = concatBytes([
    packBytes(signature),
    packUint32(crc32(channelName)),
    packUint32(crc32(uidStr)),
    packBytes(rawMessage),
  ]);

  let bin = '';
  for (let i = 0; i < content.length; i++) {
    bin += String.fromCharCode(content[i]);
  }
  return '006' + appId + btoa(bin);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const channel = (url.searchParams.get('channel') || '').trim();
    const uidParam = (url.searchParams.get('uid') || '0').trim();
    const uidStr = uidParam === '0' ? '' : uidParam;

    if (!channel) {
      return Response.json({ error: 'Parametre channel requis' }, { status: 400 });
    }
    if (!env.AGORA_APP_ID || !env.AGORA_APP_CERTIFICATE) {
      return Response.json({ error: 'Secrets Agora manquants' }, { status: 500 });
    }

    // Token valide 45 minutes (session max 30 min)
    const expireTs = Math.floor(Date.now() / 1000) + 2700;
    const token = await buildAgoraToken(
      env.AGORA_APP_ID,
      env.AGORA_APP_CERTIFICATE,
      channel,
      uidStr,
      expireTs
    );

    return Response.json({
      appId: env.AGORA_APP_ID,
      channel,
      uid: Number(uidParam) || 0,
      token,
    });
  },
};
