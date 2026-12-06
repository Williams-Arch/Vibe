"""Adapte le projet Android généré par `flutter create` :
permissions, lecture en arrière-plan (service + bouton média) et nom de l'app."""
import pathlib
import re
import sys

path = pathlib.Path('android/app/src/main/AndroidManifest.xml')
s = path.read_text(encoding='utf-8')

permissions = '''
    <uses-permission android:name="android.permission.READ_MEDIA_AUDIO"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32"/>
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK"/>
'''

service = '''
        <service
            android:name="com.ryanheise.audioservice.AudioService"
            android:foregroundServiceType="mediaPlayback"
            android:exported="true">
            <intent-filter>
                <action android:name="android.media.browse.MediaBrowserService"/>
            </intent-filter>
        </service>
        <receiver
            android:name="com.ryanheise.audioservice.MediaButtonReceiver"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MEDIA_BUTTON"/>
            </intent-filter>
        </receiver>
'''

if 'READ_MEDIA_AUDIO' not in s:
    s = s.replace('<application', permissions + '    <application', 1)

s = s.replace('android:name=".MainActivity"',
              'android:name="com.ryanheise.audioservice.AudioServiceActivity"')

s = re.sub(r'android:label="[^"]*"', 'android:label="Vibe"', s, count=1)

if 'com.ryanheise.audioservice.AudioService"' not in s:
    s = s.replace('</application>', service + '    </application>', 1)

path.write_text(s, encoding='utf-8')

ok = ('READ_MEDIA_AUDIO' in s
      and 'AudioServiceActivity' in s
      and 'MediaButtonReceiver' in s)
print('Manifest patché :', 'OK' if ok else 'ECHEC')
if not ok:
    print(s)
    sys.exit(1)
