#!/usr/bin/env node
/*
  Landrace Hunters — AAB para Google Play (y el APK universal sacado de él) con Godot 4.7 y la plantilla Gradle
    0. La música (tools/musica.js) y los iconos del lanzador de art/icono por vecino más próximo (godot/icono, también el monocromo
       de Android 13: la silueta del de delante en blanco).
    1. Godot 4.7 (GODOT=…) exporta el AAB sin firmar con export_presets.cfg (gradle_build, targetSdk 36, minSdk 24, arm64-v8a +
       armeabi-v7a). Necesita el Android SDK de verdad (ANDROID_HOME, por defecto /home/user/android-sdk: platform-tools,
       platforms;android-36 y build-tools;36.1.0) y lo apunta en los ajustes del editor de 4.7. La plantilla Gradle se instala
       en godot/android la primera vez (no va al repo).
    2. Godot reescala los iconos con un filtro suave: se vuelven a escribir en el AAB (webp sin pérdida) por vecino más próximo.
    3. Firma con la upload key: LH_KEYSTORE_USER, LH_KEYSTORE_PASS y, o bien LH_KEYSTORE (la ruta del .jks), o bien
       LH_KEYSTORE_B64 (el .jks entero en base64, que es lo que sobrevive en un contenedor efímero); también vale
       LH_ENV=archivo con esas líneas. La keystore nunca va al repo. Sin ellas, sale el AAB sin firmar y el APK firmado
       con la clave de depuración fija de uber-apk-signer (pública, la misma en cada sesión: así una versión nueva se
       instala encima de la anterior y nadie pierde la partida). Un APK sin firmar Android lo rechaza («paquete no
       válido»), así que al final se comprueba siempre con apksigner que verifica.
    4. bundletool (BUNDLETOOL=…jar) saca el APK universal; se comprueba la alineación de 16 KB (zipalign -c -P 16 y los LOAD de
       cada .so) y targetSdkVersion 36 con aapt2 dump badging.
  Sale: dist/landrace-hunters.aab (Play, con la marca «tienda» y Datos.PLAY = true: la demo y el contenido reducido) y
  dist/landrace-hunters.apk (sin la marca y con Datos.PLAY = false: el juego entero, el que se entrega por el chat).   Uso: node tools/godot-aab.js
*/
const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { PNG } = require('pngjs');

const ROOT = path.join(__dirname, '..'), GD = path.join(ROOT, 'godot'), SAL = path.join(__dirname, 'salida'), DIST = path.join(ROOT, 'dist');
const GODOT = process.env.GODOT || '/home/user/godot-bin/Godot_v4.7-stable_linux.x86_64';
const SDK = process.env.ANDROID_HOME || '/home/user/android-sdk';
const BT = path.join(SDK, 'build-tools', '36.1.0');
const BUNDLETOOL = process.env.BUNDLETOOL || path.join(SDK, 'bundletool', 'bundletool.jar');
const JAVA_HOME = process.env.JAVA_HOME || path.dirname(path.dirname(fs.realpathSync(execFileSync('which', ['java']).toString().trim())));
const run = (cmd, args, opts = {}) => execFileSync(cmd, args, { stdio: ['ignore', 'pipe', 'pipe'], maxBuffer: 256 << 20, ...opts }).toString();
const falta = (f, que) => { if (!fs.existsSync(f)) throw new Error('falta ' + que + ': ' + f); };

falta(GODOT, 'Godot 4.7 (GODOT=…)');
falta(path.join(os.homedir(), '.local/share/godot/export_templates/4.7.stable/android_source.zip'), 'la plantilla Android de Godot 4.7');
falta(path.join(BT, 'zipalign'), 'build-tools 36.1.0 del Android SDK');
falta(path.join(SDK, 'platforms', 'android-36'), 'platforms;android-36 del Android SDK');
falta(BUNDLETOOL, 'bundletool (BUNDLETOOL=…)');

// la firma: variables o un archivo .env fuera del repo
const FIRMA = {};
if (process.env.LH_ENV) for (const l of fs.readFileSync(process.env.LH_ENV, 'utf8').split('\n')) { const m = l.match(/^(\w+)=(.*)$/); if (m) FIRMA[m[1]] = m[2]; }
for (const k of ['LH_KEYSTORE', 'LH_KEYSTORE_B64', 'LH_KEYSTORE_USER', 'LH_KEYSTORE_PASS']) if (process.env[k]) FIRMA[k] = process.env[k];
// la keystore, en los ajustes del entorno: en una sesión que corre en un contenedor efímero, un archivo en disco no sobrevive
// (así se perdió la primera clave). LH_KEYSTORE_B64 es el .jks en base64; se escribe en un temporal de 0600 fuera del repo.
if (FIRMA.LH_KEYSTORE_B64 && !FIRMA.LH_KEYSTORE) {
  const b = Buffer.from(FIRMA.LH_KEYSTORE_B64.replace(/\s+/g, ''), 'base64');
  if (b.length < 1000) throw new Error('LH_KEYSTORE_B64 no parece una keystore (' + b.length + ' bytes)');
  const d = fs.mkdtempSync(path.join(os.tmpdir(), 'lh-firma-'));
  FIRMA.LH_KEYSTORE = path.join(d, 'upload.jks');
  fs.writeFileSync(FIRMA.LH_KEYSTORE, b, { mode: 0o600 });
  process.on('exit', () => { try { fs.rmSync(d, { recursive: true, force: true }); } catch {} });
}
const firmado = !!(FIRMA.LH_KEYSTORE && FIRMA.LH_KEYSTORE_USER && FIRMA.LH_KEYSTORE_PASS);
if (firmado && path.resolve(FIRMA.LH_KEYSTORE).startsWith(path.resolve(ROOT, '..') + path.sep)) throw new Error('la keystore no puede estar dentro del repo');

// 0 · música e iconos
execFileSync(process.execPath, [path.join(__dirname, 'musica.js')], { stdio: 'inherit' });
const ICO = path.join(GD, 'icono');
fs.mkdirSync(ICO, { recursive: true });
fs.writeFileSync(path.join(ICO, 'icono-192.png'), PNG.sync.write(vecino('icono-48.png', 192)));
fs.writeFileSync(path.join(ICO, 'icono-delante-432.png'), PNG.sync.write(vecino('icono-delante-72.png', 432)));
fs.writeFileSync(path.join(ICO, 'icono-fondo-432.png'), PNG.sync.write(vecino('icono-fondo-72.png', 432)));
fs.writeFileSync(path.join(ICO, 'icono-mono-432.png'), PNG.sync.write(vecino('icono-delante-72.png', 432, true)));
// un PNG de art/icono a lado × lado por vecino más próximo; mono: blanco con el alfa del original
function vecino(f, lado, mono) {
  const t = PNG.sync.read(fs.readFileSync(path.join(ROOT, 'art', 'icono', f))), o = new PNG({ width: lado, height: lado });
  for (let y = 0; y < lado; y++) for (let x = 0; x < lado; x++) {
    const i = (Math.floor(y * t.height / lado) * t.width + Math.floor(x * t.width / lado)) * 4, j = (y * lado + x) * 4;
    t.data.copy(o.data, j, i, i + 4);
    if (mono) o.data[j] = o.data[j + 1] = o.data[j + 2] = 255;
  }
  return o;
}

// 1 · exportar el AAB sin firmar
const AJ = path.join(os.homedir(), '.config/godot/editor_settings-4.7.tres');
if (fs.existsSync(AJ)) {
  let s = fs.readFileSync(AJ, 'utf8');
  const pon = (k, v) => { const l = `${k} = "${v}"`; s = new RegExp('^' + k.replace(/\//g, '\\/') + ' = .*$', 'm').test(s) ? s.replace(new RegExp('^' + k.replace(/\//g, '\\/') + ' = .*$', 'm'), l) : s.replace(/\n*$/, '\n' + l + '\n'); };
  pon('export/android/android_sdk_path', SDK);
  pon('export/android/java_sdk_path', JAVA_HOME);
  fs.writeFileSync(AJ, s);
}
const TMP = path.join(SAL, 'godot-aab');
fs.rmSync(TMP, { recursive: true, force: true });fs.mkdirSync(TMP, { recursive: true });
const crudo = path.join(TMP, 'sin-firmar.aab'), libre = path.join(TMP, 'sin-firmar-libre.aab');
const env = { ...process.env, ANDROID_HOME: SDK, JAVA_HOME };
delete env.ANDROID_SDK_ROOT;
const args = ['--headless', '--path', GD];
if (!fs.existsSync(path.join(GD, 'android', 'build', 'build.gradle'))) args.push('--install-android-build-template');
// dos exportaciones (lo pidió el usuario): el AAB de Play con la marca «tienda» (Retencion.DEMO: el bloqueo de la demo) y otro
// igual sin ella, del que sale el APK universal (como WordPress, sin el bloqueo). export_presets.cfg vuelve a como estaba
const PRE = path.join(GD, 'export_presets.cfg'), pre0 = fs.readFileSync(PRE, 'utf8');
if (!/^custom_features=""$/m.test(pre0)) throw new Error('export_presets.cfg: se espera custom_features="" en el preset Android');
// el APK (lo que se entrega por el chat, nunca Play) con Datos.PLAY = false: el juego entero, con setas y Txomin (lo pidió el
// usuario: su partida avanzada perdía el bajo de las setas porque Datos.PLAY = true, de serie, lo vacía en migrate()). El AAB
// de Play sigue con el valor de repo (true); DATOS.gd vuelve a como estaba.
const DATOSGD = path.join(GD, 'src', 'datos.gd'), datosgd0 = fs.readFileSync(DATOSGD, 'utf8');
const PLAY_RE = /^static var PLAY := true$/m;
if (!PLAY_RE.test(datosgd0)) throw new Error('src/datos.gd: se espera «static var PLAY := true» en el preset de PLAY');
function exporta(dest, marca, play) {
  fs.writeFileSync(PRE, pre0.replace(/^custom_features=""$/m, `custom_features="${marca}"`));
  if (!play) fs.writeFileSync(DATOSGD, datosgd0.replace(PLAY_RE, 'static var PLAY := false'));
  let log = '';
  try { log = run(GODOT, [...args, '--export-release', 'Android', dest], { env }); }
  catch (e) { log = (e.stdout || '') + (e.stderr || ''); }
  finally { fs.writeFileSync(PRE, pre0); fs.writeFileSync(DATOSGD, datosgd0); }
  if (!fs.existsSync(dest)) { console.error(log.slice(-6000)); throw new Error('Godot no ha exportado el AAB'); }
  iconos(dest);
}
exporta(crudo, 'tienda', true);
exporta(libre, '', false);

// 2 · iconos nítidos en el AAB (webp sin pérdida, al tamaño que dejó Godot)
function iconos(crudo) {
  const DE = { 'icon': ['icono-48.png'], 'icon_foreground': ['icono-delante-72.png'], 'icon_background': ['icono-fondo-72.png'], 'icon_monochrome': ['icono-delante-72.png', true] };
  const ents = run('unzip', ['-Z1', crudo]).split('\n').filter(e => /^base\/res\/mipmap[^/]*\/icon(_foreground|_background|_monochrome)?\.webp$/.test(e));
  if (ents.length < 20) throw new Error('el AAB no trae los iconos esperados: ' + ents.join(', '));
  const lista = [];
  for (const e of ents) {
    const k = path.basename(e, '.webp'), png = path.join(TMP, e.replace(/\.webp$/, '.png'));
    fs.mkdirSync(path.dirname(png), { recursive: true });
    run('unzip', ['-o', '-q', crudo, e, '-d', TMP]);
    lista.push([png, path.join(TMP, e), DE[k][0], !!DE[k][1]]);
  }
  // el lado de cada webp lo mide Pillow; el PNG nítido lo hace vecino() y Pillow lo pasa a webp sin pérdida
  const lados = JSON.parse(run('python3', ['-I', '-c', 'import sys,json\nfrom PIL import Image\nprint(json.dumps([Image.open(f).size[0] for f in sys.argv[1:]]))', ...lista.map(l => l[1])]));
  lista.forEach((l, i) => fs.writeFileSync(l[0], PNG.sync.write(vecino(l[2], lados[i], l[3]))));
  run('python3', ['-I', '-c', 'import sys\nfrom PIL import Image\na=sys.argv[1:]\nfor p,w in zip(a[::2],a[1::2]):\n  im=Image.open(p)\n  im=im.convert("RGB") if w.endswith("icon_background.webp") else im.convert("RGBA")\n  im.save(w,"WEBP",lossless=True,quality=100)', ...lista.flatMap(l => [l[0], l[1]])]);
  execFileSync('zip', ['-q', '-0', crudo, ...ents], { cwd: TMP });
  for (const l of lista) { fs.rmSync(l[0], { force: true }); fs.rmSync(l[1], { force: true }); }
}

// 3 · firma con la upload key (jarsigner, como Gradle)
fs.mkdirSync(DIST, { recursive: true });
const AAB = path.join(DIST, 'landrace-hunters.aab'), APKS = path.join(TMP, 'universal.apks'), APK = path.join(DIST, 'landrace-hunters.apk');
fs.copyFileSync(crudo, AAB);
// bundletool solo lee la clave de un archivo: uno temporal fuera del repo, solo para el dueño, que se borra al salir
const PASS = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'lh-')), 'p');
if (firmado) { fs.writeFileSync(PASS, FIRMA.LH_KEYSTORE_PASS, { mode: 0o600 });process.on('exit', () => fs.rmSync(path.dirname(PASS), { recursive: true, force: true })); }
const ks = firmado ? ['--ks', FIRMA.LH_KEYSTORE, '--ks-key-alias', FIRMA.LH_KEYSTORE_USER, '--ks-pass', 'file:' + PASS, '--key-pass', 'file:' + PASS] : [];
const envF = { ...env, LH_KEYSTORE_PASS: FIRMA.LH_KEYSTORE_PASS || '' };
if (firmado) {
  run(path.join(JAVA_HOME, 'bin', 'jarsigner'), ['-sigalg', 'SHA256withRSA', '-digestalg', 'SHA-256', '-storepass:env', 'LH_KEYSTORE_PASS', '-keystore', FIRMA.LH_KEYSTORE, AAB, FIRMA.LH_KEYSTORE_USER], { env: envF });
  const v = run(path.join(JAVA_HOME, 'bin', 'jarsigner'), ['-verify', AAB], { env });
  if (!/jar verified/.test(v)) throw new Error('el AAB no verifica: ' + v);
} else console.warn('AVISO: sin LH_KEYSTORE*: el AAB sale sin firmar (Play no lo acepta) y el APK con la clave de depuración');

// 4 · APK universal, 16 KB y targetSdk
run('java', ['-jar', BUNDLETOOL, 'build-apks', '--bundle=' + libre, '--output=' + APKS, '--mode=universal', '--overwrite', ...ks], { env: envF });
run('unzip', ['-o', '-q', APKS, 'universal.apk', '-d', TMP]);
fs.copyFileSync(path.join(TMP, 'universal.apk'), APK);
const za = run(path.join(BT, 'zipalign'), ['-c', '-P', '16', '-v', '4', APK]);
if (!/Verification succesful|Verification successful/.test(za)) throw new Error('zipalign -P 16 falla:\n' + za.slice(-3000));
// las páginas de 16 KB solo se exigen en 64 bits (arm64-v8a, x86_64); armeabi-v7a puede ir a 4 KB
const sos = run('unzip', ['-Z1', APK]).split('\n').filter(e => /^lib\/(arm64-v8a|x86_64)\/.*\.so$/.test(e));
const LIBS = path.join(TMP, 'libs');
for (const so of sos) {
  run('unzip', ['-o', '-q', APK, so, '-d', LIBS]);
  const loads = run('readelf', ['-lW', path.join(LIBS, so)]).split('\n').filter(l => /^\s*LOAD/.test(l));
  for (const l of loads) if (parseInt(l.trim().split(/\s+/).pop(), 16) < 0x4000) throw new Error(so + ': LOAD alineado a menos de 16 KB: ' + l);
}
// la firma del APK: bundletool sin --ks no firma nada, y un APK sin firmar Android lo rechaza («paquete no válido»).
// Sin upload key se firma con la clave de depuración fija de uber-apk-signer (pública y siempre la misma, así la versión
// nueva se instala encima de la anterior); el zipalign de 16 KB se vuelve a comprobar después, porque el firmador realinea
if (!firmado) {
  const SIGNER = path.join(SAL, 'apk-cache', 'uber-apk-signer-1.3.0.jar');
  const SIGNER_URL = 'https://github.com/patrickfav/uber-apk-signer/releases/download/v1.3.0/uber-apk-signer-1.3.0.jar';
  const SIGNER_SHA = 'e1299fd6fcf4da527dd53735b56127e8ea922a321128123b9c32d619bba1d835';
  if (!fs.existsSync(SIGNER)) {
    fs.mkdirSync(path.dirname(SIGNER), { recursive: true });
    run('curl', ['-sS', '-L', '-o', SIGNER, SIGNER_URL]);
  }
  const h = require('crypto').createHash('sha256').update(fs.readFileSync(SIGNER)).digest('hex');
  if (h !== SIGNER_SHA) throw new Error('uber-apk-signer con otra huella: ' + h);
  run('java', ['-jar', SIGNER, '-a', APK, '--allowResign', '--overwrite'], { env });
  const za2 = run(path.join(BT, 'zipalign'), ['-c', '-P', '16', '-v', '4', APK]);
  if (!/Verification succesful|Verification successful/.test(za2)) throw new Error('zipalign -P 16 falla tras firmar:\n' + za2.slice(-3000));
}
const vf = run(path.join(BT, 'apksigner'), ['verify', '--print-certs', APK], { env });
if (!/certificate SHA-256 digest/.test(vf)) throw new Error('el APK no verifica (Android lo daría por no válido):\n' + vf.slice(-2000));
const firmaSha = (vf.match(/certificate SHA-1 digest: (\S+)/) || [])[1] || '?';

const badge = run(path.join(BT, 'aapt2'), ['dump', 'badging', APK]);
const tgt = (badge.match(/targetSdkVersion:'(\d+)'/) || [])[1], pkg = (badge.match(/package: name='([^']+)'/) || [])[1];
if (tgt !== '36') throw new Error('targetSdkVersion ' + tgt + ' (se espera 36)');
const mb = f => (fs.statSync(f).size / 1048576).toFixed(2) + ' MB';
console.log(`AAB ${firmado ? 'firmado' : 'SIN FIRMAR'}: ${AAB} (${mb(AAB)})\nAPK universal ${firmado ? 'firmado con la upload key' : 'firmado con la clave de depuración'}: ${APK} (${mb(APK)})\n${pkg} · targetSdk ${tgt} · 16 KB OK en ${sos.length} .so · firma SHA-1 ${firmaSha}`);
