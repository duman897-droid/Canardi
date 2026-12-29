from pathlib import Path
import configparser
p=Path(__file__).resolve().parents[2]
c=configparser.ConfigParser(interpolation=None); c.read(p/'export_presets.cfg',encoding='utf-8')
s=c['preset.0.options']
assert s['package/unique_name']=='"com.muhammed.canardi"'
assert int(s['version/code'])==20 and s['version/name']=='"0.20"'
assert s['package/name']=='"Canardı"'
assert s['package/signed']=='true' and s['architectures/arm64-v8a']=='true'
assert not any('keystore' in key for key in s)
print('PASS permanent package name, monotonic version code, arm64 signed preset, no embedded signing secret')
