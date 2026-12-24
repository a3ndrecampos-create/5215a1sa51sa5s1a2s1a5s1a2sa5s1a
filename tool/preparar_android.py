"""Ajusta a pasta android criada pelo 'flutter create'."""
import pathlib
import re

g = pathlib.Path('android/app/build.gradle.kts')
s = g.read_text()
s, n = re.subn(r'targetSdk = flutter\.targetSdkVersion', 'targetSdk = 36', s)
assert n == 1, 'targetSdk não encontrado'

if pathlib.Path('android/key.properties').exists():
    debug = 'signingConfigs.getByName("debug")'
    assert debug in s, 'assinatura não encontrada'
    s = s.replace(debug, 'signingConfigs.getByName("upload")')
    bloco = '''android {
    signingConfigs {
        create("upload") {
            val k = Properties()
            rootProject.file("key.properties").inputStream().use { k.load(it) }
            storeFile = file(k.getProperty("storeFile"))
            storePassword = k.getProperty("storePassword")
            keyAlias = k.getProperty("keyAlias")
            keyPassword = k.getProperty("keyPassword")
        }
    }'''
    s = 'import java.util.Properties\n' + s.replace('android {', bloco, 1)
g.write_text(s)

m = pathlib.Path('android/app/src/main/AndroidManifest.xml')
t = m.read_text().replace('android:label="somatix"',
                          'android:label="Somatix" android:allowBackup="false"')
m.write_text(t)

# Ícone e splash
import shutil
res = pathlib.Path('android/app/src/main/res')
shutil.copytree('recursos', res, dirs_exist_ok=True)
for pasta in ('drawable', 'drawable-v21'):
    (res / pasta / 'launch_background.xml').write_text(
        '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">'
        '<item><color android:color="#101433"/></item>'
        '<item><bitmap android:gravity="center" android:src="@mipmap/ic_launcher"/></item>'
        '</layer-list>')
