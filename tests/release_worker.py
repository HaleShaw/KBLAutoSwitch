"""Exercise the embedded release worker against local byte/JSON fixtures, without network."""
from pathlib import Path
import base64
import hashlib
import json
import os
import subprocess
import tempfile

ROOT = Path(tempfile.mkdtemp(prefix="KBL release fixtures "))
SOURCE = Path(__file__).resolve().parents[1] / "KBLAutoSwitch.ahk"
PS = Path(os.environ['WINDIR']) / 'System32' / 'WindowsPowerShell' / 'v1.0' / 'powershell.exe'
BASE = 'https://github.com/HaleShaw/KBLAutoSwitch/releases/download/v2.5.1/'
KIND = 'KBLAutoSwitch.ahk'
PAYLOAD = b'Test fixture only. Not a released script.\r\n'
HASH = hashlib.sha256(PAYLOAD).hexdigest()


def fixture(name, mode, release, *, kind=KIND, request=None, sums=None, payload=PAYLOAD):
    path = ROOT / name
    path.mkdir()
    app = SOURCE.read_text(encoding='utf-8-sig')
    worker = app.split('KblNetworkWorker() {', 1)[1].split('\n', 3)[3].rsplit('\n)\n\tReturn Text', 1)[0]
    start = worker.index('function Request(')
    stop = worker.index('function Transfer(', start)
    # Replace only HTTP transport. Metadata, manifest, size and hash logic are unchanged.
    http_fixture = r'''
function Request([string]$Url) {
    $name = if ($Url -ceq $api) { 'release.json' } else { ([Uri]$Url).Segments[-1] }
    $p = Join-Path $JobDir $name
    $reply = [PSCustomObject]@{Path=$p; ContentLength=(Get-Item -LiteralPath $p).Length}
    Add-Member -InputObject $reply -MemberType ScriptMethod GetResponseStream { [IO.File]::OpenRead($this.Path) }
    Add-Member -InputObject $reply -MemberType ScriptMethod Dispose { }
    $reply
}
'''
    if release is not None:
        (path/'release.json').write_text(json.dumps(release),encoding='utf8')
    if request is not None:
        (path/'request.txt').write_text('\n'.join(map(str,request)),encoding='utf8')
    if sums is not None:
        (path/'SHA256SUMS.txt').write_text(sums,encoding='utf8')
    (path/KIND).write_bytes(payload)
    quoted = str(path).replace("'", "''")
    literal = f"$Mode = '{mode}'; $Kind = '{kind}'; $JobDir = '{quoted}'\n"
    program = path/'fixture.ps1'
    program.write_text(literal + worker[:start] + http_fixture + worker[stop:], encoding='utf-8-sig')
    encoded = base64.b64encode(program.read_text(encoding='utf-8-sig').encode('utf-16-le')).decode('ascii')
    subprocess.run([str(PS),'-NoProfile','-NonInteractive','-EncodedCommand',encoded],
                   timeout=20, check=True, capture_output=True, creationflags=0x08000000)
    result = (path/'result.txt').read_text(encoding='utf-8-sig').splitlines()
    print(name, result, flush=True)
    return result


def asset(name=KIND, **updates):
    return dict(name=name, size=len(PAYLOAD), state='uploaded', browser_download_url=BASE+name,
                digest='sha256:'+HASH) | updates


def release(*assets, **updates):
    return dict(tag_name='v2.5.1', published_at='2026-12-01T10:00:00Z', draft=False, prerelease=False,
                assets=list(assets)) | updates


def main():
    expected = ['release','v2.5.1','2026-12-01',KIND,str(len(PAYLOAD)),HASH,'0']
    assert fixture('matching', 'check', release(asset())) == expected
    assert fixture('same-architecture-only', 'check', release(asset('KBLAutoSwitch-x64.exe')), kind='KBLAutoSwitch-x86.exe')[3:] == ['-','0','-','0']
    assert fixture('prerelease', 'check', release(asset(),prerelease=True)) == ['none']
    assert fixture('wrong-host', 'check', release(asset(browser_download_url='https://example.invalid/invalid'))) == ['error','invalid-asset']
    args = ['v2.5.1',len(PAYLOAD),HASH,'0']
    assert fixture('download-digest', 'download', None, request=args) == ['verified',HASH]
    assert fixture('wrong-hash', 'download', None, request=[*args[:2], '0'*64,'0']) == ['error','sha256-mismatch']
    assert fixture('wrong-size', 'download', None, request=['v2.5.1',len(PAYLOAD)+1,HASH,'0']) == ['error','size-mismatch']
    unsigned = ['v2.5.1',len(PAYLOAD),'-','1']
    line = f'{HASH}  {KIND}\n'
    assert fixture('fallback-checksums', 'download', None, request=unsigned, sums=line) == ['verified',HASH]
    assert fixture('ambiguous-checksums', 'download', None, request=unsigned, sums=line*2) == ['error','invalid-sha256-list']
    print(f'9 fixtures passed; data: {ROOT}',flush=True)


if __name__ == '__main__':
    main()
