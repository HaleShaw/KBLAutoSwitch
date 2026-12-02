"""Windows-only KBL checks. All programs/configs are isolated under a new temp directory."""
from pathlib import Path
import os, re, shutil, subprocess, tempfile, uuid

root = Path(tempfile.mkdtemp(prefix="KBL regression "))
app = Path(__file__).resolve().parents[1] / "KBLAutoSwitch.ahk"
ahk = os.environ.get("KBL_TEST_AHK", r"C:\Program Files\AutoHotkey\AutoHotkeyU64.exe")
base = """[基本设置]
开机自启=0
管理员启动=0
自动切换=0
默认输入法=2
切换提示=0
托盘图标显示=0
鼠标指针显示输入法=0
[特殊热键]
左Shift=0
右Shift=0
左Ctrl=0
右Ctrl=0
左Alt=0
右Alt=0
[高级设置]
左键点击输入位置显示输入法状态=0|全局窗口
上屏字符内容=2|1
切换重置大小写=0
自动检查更新=0
[自定义窗口组]
1=全局窗口=0=AllGlobalWin=测试窗口组
[焦点控件切换窗口列表]
资源管理器=ahk_exe explorer.exe
[中文窗口]
示例=ahk_exe example-not-installed.exe
"""

def call(p,*args,expect=None,bin=ahk):
    cmd=[bin,'/ErrorStdOut',str(p),*args]
    n=uuid.uuid4().hex
    f=root/(n+'.txt')
    with f.open('wb') as o:
        proc=subprocess.Popen(cmd,stdin=subprocess.DEVNULL,stdout=o,stderr=o,creationflags=0x08000000,cwd=p.parent)
        rc=proc.wait(timeout=28)
    raw=f.read_bytes()
    try: out=raw.decode('utf-8-sig')
    except: out=raw.decode('gbk','replace')
    print(p.parent.name, args, rc, out.strip() if args[:1]!=('--help',) else out.splitlines()[0:1],flush=True)
    if expect is not None and rc!=expect:
        raise RuntimeError(f'expected {expect}, got {rc}; log {p.parent}')
    return rc,out

def case(mode='utf16',source=base):
    w=root/(mode+' '+uuid.uuid4().hex[:8]); w.mkdir()
    p=w/('KBL-Iso-' + root.name.split()[-1] + '.ahk')
    shutil.copy2(app,p)
    cfg=w/'KBLAutoSwitch.ini'
    if mode!='missing':
        cfg.write_bytes(source.encode({'utf16':'utf-16','cp936':'gbk','bom8':'utf-8-sig','utf8raw':'utf-8','mixed':'utf-8-sig'}.get(mode, 'utf-16')))
        if mode=='mixed':
            with cfg.open('ab') as f: f.write('另一个键=一个值\r\n'.encode('gbk'))
    return p,cfg

def main():
    p,cfg=case('utf16'); before=cfg.read_bytes()
    for a,ex in [('--version',0),('-v',0),('--help',0),('-h',0),('--bad',2),('--status',1),('-s',1),('-q',0)]: call(p,a,expect=ex)
    assert cfg.read_bytes()==before
    try:
        call(p,'--start',expect=0)
        pid1=call(p,'-s',expect=0)[1].split('pid=')[-1].strip()
        call(p,'--start',expect=0)
        assert call(p,'--status',expect=0)[1].split('pid=')[-1].strip()==pid1
        call(p,'-r',expect=0)
        pid2=call(p,'--status',expect=0)[1].split('pid=')[-1].strip()
        assert pid1 != pid2
        call(p,'--restart',expect=0)
        call(p,expect=0)
        assert cfg.read_bytes()==before
    finally:
        call(p,'-q',expect=0)
        call(p,'-s',expect=1)
        call(p,'--quit',expect=0)
    for mode in ['cp936','bom8','utf8raw','mixed','missing']:
        p,cfg=case(mode); before=cfg.read_bytes() if cfg.exists() else b''
        try:
            if mode=='missing':
                # Exercise first-run config creation without enabling default desktop hooks.
                test=p.read_text(encoding='utf-8-sig').replace('\tKblDispatch()', '\tKblPrepareIni()\n\tExitApp, 0', 1)
                p.write_text(test,encoding='utf-8-sig')
                call(p,expect=0)
            else:
                call(p,'--start',expect=4 if mode=='mixed' else 0)
            if mode=='mixed':
                assert cfg.read_bytes()==before and not list(p.parent.glob('*.bak'))
            else:
                assert cfg.read_bytes().startswith(b'\xff\xfe')
                if mode=='missing':
                    assert '[基本设置]' in cfg.read_text(encoding='utf-16') and '%权限%' in cfg.read_text(encoding='utf-16')
                else:
                    assert cfg.read_text(encoding='utf-16')==base
                    backups=list(p.parent.glob('*.encoding.*.bak'))
                    assert len(backups)==1 and backups[0].read_bytes()==before
        finally:
            if mode!='missing':
                call(p,'-q',expect=0)
    logs = list(root.rglob('*.log*'))
    assert not logs, f'unexpected runtime logs: {logs}'

if __name__=='__main__':
    print('isolated results:', root, flush=True)
    main()
