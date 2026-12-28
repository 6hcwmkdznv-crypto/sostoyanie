import json
import os
import re

p = 'android/app/build.gradle'
s = open(p, encoding='utf-8').read()

# version из package.json → versionName / versionCode
try:
    ver = json.load(open('package.json', encoding='utf-8')).get('version', '1.0.0')
except Exception:
    ver = '1.0.0'
parts = [int(x) for x in re.findall(r'\d+', ver)][:3] + [0, 0, 0]
code = parts[0] * 10000 + parts[1] * 100 + parts[2]

s = re.sub(r'versionCode\s+\d+', f'versionCode {code}', s)
s = re.sub(r'versionName\s+"[^"]*"', f'versionName "{ver}"', s)

if 'signingConfigs' not in s:
    signing = '''    signingConfigs {
        release {
            storeFile file("sostoyanie.keystore")
            storePassword System.getenv("KEYSTORE_PASS")
            keyAlias System.getenv("KEY_ALIAS")
            keyPassword System.getenv("KEY_PASS")
        }
    }
'''
    s = s.replace('android {', 'android {\n' + signing, 1)
    s = re.sub(r'(buildTypes\s*\{\s*release\s*\{)', r'\1\n            signingConfig signingConfigs.release', s, count=1)

open(p, 'w', encoding='utf-8').write(s)
print('patched build.gradle: versionName', ver, 'versionCode', code)
