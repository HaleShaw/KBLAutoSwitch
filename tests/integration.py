from pathlib import Path
import hashlib, re, shutil, subprocess, sys, time, uuid
import smoke as k
app=k.app; ahk=k.ahk
CURRENT_VERSION = re.search(r'global APPVersion := "(\d+\.\d+\.\d+)"', app.read_text(encoding="utf-8-sig")).group(1)
_version_parts = CURRENT_VERSION.split(".")
NEXT_VERSION = ".".join([*_version_parts[:2], str(int(_version_parts[2]) + 1)])

def mutate(p,start='',tail='',replace=None):
    s=p.read_text(encoding='utf-8-sig')
    if start:
        anchor='\n\tKblPublishReady()\n'
        assert s.count(anchor)==1
        s=s.replace(anchor,anchor+start+'\n',1)
    if replace:
        s=replace(s)
    p.write_text(s+tail,encoding='utf-8-sig',newline='\r\n')

def wait_file(path,timeout=15):
    until=time.monotonic()+timeout
    while time.monotonic()<until:
        if path.exists(): return path.read_text(encoding='utf-8-sig')
        time.sleep(.08)
    raise RuntimeError(f'no {path}')

def start(p): return k.call(p,'--start',expect=0)
def status(p): return k.call(p,'-s',expect=0)[1].strip()
def stop(p): return k.call(p,'-q',expect=0)

def network():
    p,cfg=k.case('utf16')
    mutate(p,'\tSetTimer, KblTestNetwork, -50','''
KblTestNetwork:
    KblRunUpdateJob("check")
    SetTimer, KblTestNetworkPoll, 300
Return

KblTestNetworkPoll:
    If (KblUpdater.State="checking")
        Return
    SetTimer, KblTestNetworkPoll, Off
    KblWriteText(A_ScriptDir "\\result.txt", KblUpdater.State "`n" KblUpdater.Error)
Return
''')
    try:
        start(p)
        out=wait_file(p.parent/'result.txt',35).strip()
        print('network live:',out)
        assert out in ['none','current','available'] or out.startswith('error\n')
        if out.startswith('error'):
            assert 'GitHub' in out or '网络' in out
    finally: stop(p)

def settings():
    p,cfg=k.case('utf16',k.base+'\n[保留其他插件]\n额外配置=仍保留\n')
    curs=p.parent/'Curs'; shutil.copytree(app.parent/'Curs',curs); shutil.copytree(app.parent/'Icos',p.parent/'Icos')
    mutate(p,'\tSetTimer, KblTestSave, -40','''
KblTestSave:
    If FileExist(A_ScriptDir "\\settings-test.txt")
        Return
    Gosub, Menu_Settings_Gui
    Gui, 55:Hide
    Gui, 55:Default
    GuiControl, ChooseString, Cur_Launch_Style, 简洁版
    Gosub, gChange_Cur_Launch_Style
    GuiControlGet, Style, 55:, Cur_Launch_Style
    GuiControl, ChooseString, Cur_Size, 1080
    GuiControlGet, Size, 55:, Cur_Size
    GuiControl,, TT_Display_Time, 1350
    KblWriteText(A_ScriptDir "\\settings-test.txt", Style " " Size)
    KblSaveSettings()
Return
''')
    try:
        start(p)
        assert wait_file(p.parent/'settings-test.txt')=='简洁版 1080'
        time.sleep(1.1)
        status(p)
        text=cfg.read_text(encoding='utf-16')
        for item in ['额外配置=仍保留','切换提示时间=1350','鼠标指针样式=简洁版','鼠标指针对应分辨率=1080','[焦点控件切换窗口列表]','上屏字符内容=2|1']:
            assert item in text, (item,p)
        assert not list(p.parent.glob('*.tmp.*'))
        print('settings + cursor theme + unknown section roundtrip passed')
    finally: stop(p)

def model_and_cache():
    p,cfg=k.case('utf16',k.base+'\n[保留其他插件]\n额外配置=仍保留\n')
    mutate(p,'\tSetTimer, KblTestModel, -40','''
KblTestModel:
    If FileExist(A_ScriptDir "\\unit.txt")
        Return
    Verdict := []
    Verdict.Push(ClassifyImeState(0x804,1,1025)=0)
    Verdict.Push(ClassifyImeState(0x804,1,1024)=1)
    Verdict.Push(ClassifyImeState(0x804,0,-1)=1)
    Verdict.Push(ClassifyImeState(0x804,-1,-1)=-1)
    Verdict.Push(ClassifyImeState(0x409,-1,-1)=2)
    Verdict.Push(ClassifyImeState(0x411,-1,-1)=-1)
    Verdict.Push(ResolveImeAction(2,0,0)=1)
    Verdict.Push(ResolveImeAction(3,-1,1)=-1)
    Verdict.Push(ResolveImeAction(4,0,1)=2)
    ; 企微的跨进程网页焦点要区别于普通企微控件和其他 Chromium 宿主。
    Verdict.Push(IsWxWorkCefFocus("WXWork.exe","WXWorkWeb.exe","Chrome_WidgetWin_1"))
    Verdict.Push(IsWxWorkCefFocus("WXWork.exe","WXWorkWeb.exe","Chrome_RenderWidgetHostHWND"))
    Verdict.Push(!IsWxWorkCefFocus("WXWork.exe","WXWork.exe","Chrome_WidgetWin_1"))
    Verdict.Push(!IsWxWorkCefFocus("WXWork.exe","WXWorkWeb.exe","Edit"))
    Verdict.Push(!IsWxWorkCefFocus("CIWORK-desk.exe","msedgewebview2.exe","Chrome_WidgetWin_1"))
    Verdict.Push(!IsWxWorkCefFocus("Other.exe","WXWorkWeb.exe","Chrome_WidgetWin_1"))
    Embedded := {Top:1, TopThread:2, Pid:3, Focus:4, Web:0, WxWorkHost:1, WxWorkCef:1, Ready:1}
    Native := Embedded.Clone(), Native.WxWorkCef := 0
    Verdict.Push(IsSameImeContext(Embedded,Embedded.Clone()) && !IsSameImeContext(Embedded,Native))
    ; 从外部窗口切回企微后，外层可能先有焦点，之后才点进工作台网页。
    Pending := 1
    Verdict.Push(TakeImeActivation(Pending,Native) && Pending=2)
    Verdict.Push(!TakeImeActivation(Pending,Native) && Pending=2)
    Verdict.Push(TakeImeActivation(Pending,Embedded) && Pending=0)
    Verdict.Push(!TakeImeActivation(Pending,Embedded) && !TakeImeActivation(Pending,Native))
    ; 直接恢复网页焦点不应再补切外层。手动请求也会清空待应用的规则。
    Pending := 1
    Verdict.Push(TakeImeActivation(Pending,Embedded) && Pending=0 && !TakeImeActivation(Pending,Native))
    Pending := 0
    Verdict.Push(!TakeImeActivation(Pending,Embedded))
    ; 非企微窗口仍只在首个就绪焦点应用一次，包括 CIWORK DESK。
    Ciwork := {Web:1, WxWorkHost:0, WxWorkCef:0, Ready:0}, Pending := 1
    Verdict.Push(!TakeImeActivation(Pending,Ciwork) && Pending=1)
    Ciwork.Ready := 1
    Verdict.Push(TakeImeActivation(Pending,Ciwork) && Pending=0 && !TakeImeActivation(Pending,Ciwork))
    Verdict.Push(KblIsNewer("v2.10.0","2.9.9"))
    Verdict.Push(!KblIsNewer("v2.5.0","2.5.0"))
    Verdict.Push(!KblIsNewer("v2.4.9","2.5.0"))
    Verdict.Push(!KblIsNewer("v2.6.0-beta.1","2.5.0"))
    KblAcceptRelease(["none"])
    Verdict.Push(KblUpdater.State="none")
    KblAcceptRelease(["release","v2.5.0","2026-12-01","-","0","-","0"])
    Verdict.Push(KblUpdater.State="current")
    KblAcceptRelease(["release","v2.10.0","2026-12-01","-","0","-","0"])
    Verdict.Push(KblUpdater.State="available" && !KblReleaseDownloadable(KblUpdater.Release))
    IniRead, Keep, %INI%, 保留其他插件, 额外配置, 缺失
    Verdict.Push(Keep="仍保留" && KblIniFingerprint(INI)=KblLoadedIniStamp)
    Total := Verdict.Length(), Fail := 0
    For _, Value in Verdict
        If !Value
            Fail++
    KblWriteText(A_ScriptDir "\\unit.txt", Total " checks, " Fail " failures")
Return
''')
    try:
        start(p)
        old=status(p)
        print('model:',wait_file(p.parent/'unit.txt'))
        assert '0 failures' in wait_file(p.parent/'unit.txt')
        time.sleep(2.6)
        assert status(p)==old
        assert '最近发布版本=v2.10.0' in cfg.read_text(encoding='utf-16')
    finally: stop(p)

def rules_reset():
    p,cfg=k.case('utf16',k.base+'\n[额外功能]\n未知键=不会丢失于一般保存\n')
    before=cfg.read_bytes()
    mutate(p,'\tSetTimer, KblTestRules, -80',r"""
KblTestRules:
    Gui, KblRuleTest:New, +HwndTestHwnd, KBL self-test rule target
    Gui, KblRuleTest:Show, Hide
    Target := {Top:TestHwnd}
    Name := "ahk_id " TestHwnd
    Real_Default_Keyboard := 2
    Results := [RuleForImeWindow(Target)=1,RuleForImeWindow(Target,1)=-1]
    GroupAdd, cn_ahk_group_custom, %Name%
    Results.Push(RuleForImeWindow(Target)=0)
    GroupAdd, en_ahk_group, %Name%
    KBLEnglish_Exist := 1
    Results.Push(RuleForImeWindow(Target)=2)
    KBLEnglish_Exist := 0
    Results.Push(RuleForImeWindow(Target)=1)
    GroupAdd, cnen_ahk_group, %Name%
    GroupAdd, cn_ahk_group, %Name%
    Results.Push(RuleForImeWindow(Target)=0)
    GroupAdd, DisableSwitchAppList_ahk_group, %Name%
    Results.Push(RuleForImeWindow(Target)=-1)
    Gui, KblRuleTest:Destroy
    Save := KblReplaceIniText(KblDefaultIni(),KblIniFingerprint(INI),"reset")
    KblLoadedIniStamp := KblIniFingerprint(INI)  ; Keep default hotkeys disabled in this test instance.
    IniRead, Shift, %INI%, 特殊热键, 左Shift, 0
    Results.Push(Shift=1)
    Count := 0
    For _, Value in Results
        If !Value
            Count++
    KblWriteText(A_ScriptDir "\rules.txt", Results.Length() " checks, " Count " failures`n" Save)
Return
""")
    try:
        start(p)
        stats, saved=wait_file(p.parent/'rules.txt').splitlines()
        assert stats=='8 checks, 0 failures',stats
        assert Path(saved).read_bytes()==before
        assert cfg.read_bytes().startswith(b'\xff\xfe') and '左Shift=1' in cfg.read_text(encoding='utf-16')
        print('rule priority and reset with byte-matching backup:',stats)
    finally: stop(p)


def ui_cancel():
    p,cfg=k.case('utf16')
    # Keep update UI/action logic, substitute an isolated slow worker for network I/O.
    def slow_worker(source):
        filler = 'x' * 7300  # Forces a command longer than AHK v1 Run accepts.
        return source.split('\nKblNetworkWorker() {',1)[0] + f'\nKblNetworkWorker() {{\n\tReturn "Start-Sleep -Seconds 15 # {filler}"\n}}\n'
    mutate(p,'\tSetTimer, KblTestUI, -100',r"""
KblTestUI:
    KblShowAbout()
    About := WinExist("关于 KBLAutoSwitch ahk_class AutoHotkeyGUI ahk_pid " KblPid())
    WinGet, LinkControls, ControlList, ahk_id %About%
    Gui, KblAbout:Destroy
    SetFormat, IntegerFast, D
    Hash := Format("{:064}", 0)
    KblAcceptRelease(["release","v__KBL_NEXT_VERSION__","2026-12-01","KBLAutoSwitch.ahk","1500",Hash,"0"])
    KblOpenUpdate()
    GuiControlGet, Before, KblUpdate:, % KblUpdater.View.Primary
    Update := WinExist("KBLAutoSwitch 检查更新 ahk_class AutoHotkeyGUI ahk_pid " KblPid())
    Gosub, KblUpdatePrimary
    Job := KblUpdater.Job
    Sleep, 150
    Gosub, KblUpdateClose
    OK := About && InStr(LinkControls,"SysLink2") && !InStr(LinkControls,"SysLink3") && Update
        && Before="下载更新" && IsObject(Job) && !FileExist(Job.Dir) && !KblUpdater.Job && KblUpdater.State="available"
    KblWriteText(A_ScriptDir "\ui-test.txt", (OK ? "ok" : "failed") "`n" Before "`n" LinkControls)
Return
""".replace("__KBL_NEXT_VERSION__", NEXT_VERSION),replace=slow_worker)
    try:
        start(p)
        result=wait_file(p.parent/'ui-test.txt')
        assert result.splitlines()[0]=='ok',result
        print('native About, update UI and download cancellation passed')
    finally: stop(p)


def installed(mode):
    p,cfg=k.case('utf16')
    bak=p.read_bytes(); inibak=cfg.read_bytes(); digest=lambda b:hashlib.sha256(b).hexdigest()
    stage=p.parent/('.kbl-update-'+uuid.uuid4().hex); stage.mkdir()
    worker=stage/'worker.ahk'; worker.write_bytes(bak)
    raw=p.read_text(encoding='utf-8-sig').replace(f'global APPVersion := "{CURRENT_VERSION}"',f'global APPVersion := "{NEXT_VERSION}"')
    if mode=='rollback': raw=raw.replace('\n\tKblPublishReady()','\n\tExitApp, 4\n\tKblPublishReady()')
    if mode=='format': raw=raw.replace('#Requires AutoHotkey','#Requires AnotherProduct')
    payload=raw.encode('utf-8-sig')
    (stage/'payload.bin').write_bytes(payload)
    sha=digest(payload) if mode!='hash' else '0'*64
    size=len(payload) if mode!='size' else len(payload)+3
    (stage/'manifest.txt').write_text(f'{p.name}\n{digest(bak)}\nv{NEXT_VERSION}\n{size}\n{sha}',encoding='utf8')
    try:
        start(p); old=status(p)
        k.call(worker,'--_apply-update',expect=0 if mode=='ok' else 4)
        assert cfg.read_bytes()==inibak
        end=status(p)
        if mode in ['ok','rollback']:
            assert end!=old
            dirs=list((p.parent/'KBLAutoSwitch-backups').iterdir())
            assert len(dirs)==1 and (dirs[0]/p.name).read_bytes()==bak and (dirs[0]/cfg.name).read_bytes()==inibak
        else:
            assert old==end
        assert p.read_bytes()==(payload if mode=='ok' else bak)
        assert k.call(p,'--version',expect=0)[1].strip()==(NEXT_VERSION if mode=='ok' else CURRENT_VERSION)
        print('install:',mode,'passed')
    finally: stop(p)

def concurrency():
    p,cfg=k.case('utf16'); other,_=k.case('utf16')
    mutate(p,'\tSetTimer, KblTestHold, -450','''
KblTestHold:
    KblWriteText(A_ScriptDir "\\held.txt", "held")
    Critical
    DllCall("Sleep", "UInt", 11000)
Return
''')
    try:
        start(other); op=status(other)
        start(p); pid=status(p); wait_file(p.parent/'held.txt')
        proc=subprocess.Popen([ahk,'/ErrorStdOut',str(p),'-r'],creationflags=0x08000000)
        time.sleep(.45)
        k.call(p,'-r',expect=3)
        assert proc.wait(timeout=11)==5
        time.sleep(3.1)
        assert status(p)==pid and status(other)==op
        print('concurrent restart, deadline, expired message and same-name path isolation passed')
    finally:
        stop(p); stop(other)

if __name__=='__main__':
    print('isolated results:', k.root, flush=True)
    tasks={'network':network,'settings':settings,'model':model_and_cache,'rules':rules_reset,'ui':ui_cancel,'lifecycle':concurrency}
    for name in sys.argv[1:] or ['settings','model','rules','ui','ok','hash','size','format','rollback','lifecycle']:
        if name in tasks: tasks[name]()
        else: installed(name)
