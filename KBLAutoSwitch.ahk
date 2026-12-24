; KBLAutoSwitch：根据窗口规则切换输入法，并以托盘、指针和浮窗提示实际状态。
; 原作者：tong  ·  维护：HaleShaw
;@Ahk2Exe-SetName KBLAutoSwitch
;@Ahk2Exe-SetDescription KBLAutoSwitch 自动切换输入法
;@Ahk2Exe-SetFileVersion 2.5.2.0
;@Ahk2Exe-SetProductVersion 2.5.2
#Requires AutoHotkey v1.1.33+
#NoEnv
#NoTrayIcon

Label_ScriptSetting:
	#MenuMaskKey vkE8
	#Persistent
	#SingleInstance Off
	#WinActivateForce
	#MaxHotkeysPerInterval 2000
	#HotkeyModifierTimeout 100
	SetBatchLines, -1
	SetControlDelay -1
	CoordMode Menu Window
	CoordMode Mouse Screen
	ListLines, Off
	SendMode Input
	SetTitleMatchMode 2
	DetectHiddenWindows on
	SetWorkingDir, %A_ScriptDir%

Label_DefVar:
	global StartTick:=A_TickCount
	global APPName := "KBLAutoSwitch"
	global APPVersion := "2.5.2"
	global INI := A_ScriptDir "\KBLAutoSwitch.ini"
	global AutoSwitchFrequency := 0

	global State_ShowTime := 1000
	global FontType := "Microsoft YaHei"
	global CN_Code:=0x804,EN_Code:=0x409
	global Display_Cn := "中",Display_CnEn := "英",Display_En := "ENG"
	global Auto_Reload_MTime:=2000

	global Auto_Launch,Launch_Admin,Auto_Switch,Default_Keyboard
	global TT_OnOff_Style,TT_Display_Time,TT_Font_Size,TT_Transparency,TT_Shift,TT_Pos_Coef
	global Tray_Display,Tray_Display_KBL,Tray_Double_Click,Tray_Display_Style
	global Disable_HotKey_App_List,Disable_Switch_App_List,Disable_TTShow_App_List,No_TwiceSwitch_App_List,FocusControl_App_List
	global Cur_Launch,Cur_Launch_Style,Cur_Size
	global Hotkey_Add_To_Cn,Hotkey_Add_To_CnEn,Hotkey_Add_To_En,Hotkey_Remove_From_All
	global Hotkey_Set_Chinese,Hotkey_Set_ChineseEnglish,Hotkey_Set_English,Hotkey_Display_KBL,Hotkey_Reset_KBL,Hotkey_Toggle_CN_CNEN,Hotkey_Toggle_CN_EN
	global Hotkey_Stop_KBLAS,Hotkey_Get_KeyBoard
	global Hotkey_Left_Shift,Hotkey_Right_Shift,Hotkey_Left_Ctrl,Hotkey_Right_Ctrl,Hotkey_Left_Alt,Hotkey_Right_Alt
	global Open_Ext,Outer_InputKey_Compatible,Left_Mouse_ShowKBL,Left_Mouse_ShowKBL_Up,SetTimer_Reset_KBL,Reset_CapsLock,Enter_Inputing_Content,GuiTTColor,TrayTipContent,AutoCheckUpdate
	global LatestCheckDateTime
	global Custom_Win_Group,Custom_Hotstring
	global INI_CN,INI_CNEN,INI_EN

	KblDispatch()
	OnExit("ExitFunc")
	OnError("KblUnhandled")

; 启动：读取显示器、系统布局和配置，之后才注册驻留接口。
Label_SystemVersion:
	global OSVersion := StrReplace(A_OSVersion, ".")
	If (OSVersion="WIN_7")
		OSVersion := 7
	Else If (OSVersion<10022000)
		OSVersion := 10
	Else If (OSVersion>=10022000)
		OSVersion := 11
	Else
		OSVersion := 0

Label_WindowsMonitor:
	OnMessage(0x007E, "monitorChange")
	SysGet, MonitorCount, MonitorCount
	global MonitorAreaObjects := Object()
	Loop, %MonitorCount%
	{
	    SysGet, Monitor, Monitor, %A_Index%
	    MonitorAreaObject := Object()
	    MonitorAreaObject[1] := MonitorLeft
	    MonitorAreaObject[2] := MonitorTop
	    MonitorAreaObject[3] := MonitorRight
	    MonitorAreaObject[4] := MonitorBottom
	    MonitorAreaObject[5] := Abs(MonitorRight-MonitorLeft)<Abs(MonitorBottom-MonitorTop)?Abs(MonitorRight-MonitorLeft):Abs(MonitorBottom-MonitorTop)
	    MonitorAreaObjects[A_Index] := MonitorAreaObject
	}

Label_SystemVersion_Var:
	global Ico_path := Object()
	global Ico_num := Object()
	If (OSVersion=10){
		Ico_path["关闭菜单"] := "imageres.dll",Ico_num["关闭菜单"] := 233
		Ico_path["帮助文档"] := "imageres.dll",Ico_num["帮助文档"] := 100
		Ico_path["检查更新"] := "shell32.dll",Ico_num["检查更新"] := 14
		Ico_path["语言首选项"] := "imageres.dll",Ico_num["语言首选项"] := 110
		Ico_path["设置"] := "shell32.dll",Ico_num["设置"] := 317
		Ico_path["关于"] := "imageres.dll",Ico_num["关于"] := 77
		Ico_path["停止"] := "imageres.dll",Ico_num["停止"] := 208
		Ico_path["重启"] := "imageres.dll",Ico_num["重启"] := 229
		Ico_path["退出"] := "imageres.dll",Ico_num["退出"] := 230
	}Else If (OSVersion=11){
		Ico_path["关闭菜单"] := "imageres.dll",Ico_num["关闭菜单"] := 234
		Ico_path["帮助文档"] := "imageres.dll",Ico_num["帮助文档"] := 110
		Ico_path["检查更新"] := "shell32.dll",Ico_num["检查更新"] := 14
		Ico_path["语言首选项"] := "imageres.dll",Ico_num["语言首选项"] := 110
		Ico_path["设置"] := "shell32.dll",Ico_num["设置"] := 315
		Ico_path["关于"] := "imageres.dll",Ico_num["关于"] := 77
		Ico_path["停止"] := "imageres.dll",Ico_num["停止"] := 208
		Ico_path["重启"] := "imageres.dll",Ico_num["重启"] := 230
		Ico_path["退出"] := "imageres.dll",Ico_num["退出"] := 231
	}Else If (OSVersion=7){
		Ico_path["关闭菜单"] := "imageres.dll",Ico_num["关闭菜单"] := 102
		Ico_path["帮助文档"] := "imageres.dll",Ico_num["帮助文档"] := 110
		Ico_path["检查更新"] := "shell32.dll",Ico_num["检查更新"] := 14
		Ico_path["语言首选项"] := "imageres.dll",Ico_num["语言首选项"] := 110
		Ico_path["设置"] := "imageres.dll",Ico_num["设置"] := 64
		Ico_path["关于"] := "imageres.dll",Ico_num["关于"] := 77
		Ico_path["停止"] := "imageres.dll",Ico_num["停止"] := 207
		Ico_path["重启"] := "shell32.dll",Ico_num["重启"] := 239
		Ico_path["退出"] := "shell32.dll",Ico_num["退出"] := 216
	}Else If (OSVersion=0){
		Ico_path["关闭菜单"] := "shell32.dll",Ico_num["关闭菜单"] := 3
		Ico_path["帮助文档"] := "shell32.dll",Ico_num["帮助文档"] := 3
		Ico_path["检查更新"] := "shell32.dll",Ico_num["检查更新"] := 14
		Ico_path["语言首选项"] := "shell32.dll",Ico_num["语言首选项"] := 3
		Ico_path["设置"] := "shell32.dll",Ico_num["设置"] := 3
		Ico_path["关于"] := "shell32.dll",Ico_num["关于"] := 3
		Ico_path["停止"] := "shell32.dll",Ico_num["停止"] := 3
		Ico_path["重启"] := "shell32.dll",Ico_num["重启"] := 3
		Ico_path["退出"] := "shell32.dll",Ico_num["退出"] := 3
	}

Label_KBLDetect:
	global KBLEnglish_Exist := GetLoadedImeLayout(EN_Code)!=0
	If (!KBLEnglish_Exist) {
		Loop, Reg, HKEY_CURRENT_USER\Keyboard Layout\Preload, V
		{
			RegRead, OutputVar
			If (SubStr(OutputVar,-2)="409")
				KBLEnglish_Exist := 1
		}
	}

Label_ReadINI:
	IniRead, Launch_Admin, %INI%, 基本设置, 管理员启动, 1

	iniread, Auto_Launch, %INI%, 基本设置,开机自启, 0
	iniread, Auto_Switch, %INI%, 基本设置, 自动切换, 1
	iniread, Default_Keyboard, %INI%, 基本设置, 默认输入法, 1

	iniread, TT_OnOff_Style, %INI%, 基本设置, 切换提示, 4
	iniread, TT_Display_Time, %INI%, 基本设置, 切换提示时间, 1500
	iniread, TT_Font_Size, %INI%, 基本设置, 切换提示文字大小, 15,30
	iniread, TT_Transparency, %INI%, 基本设置, 切换提示透明度, 235,180
	iniread, TT_Shift, %INI%, 基本设置, 切换提示偏移, 0,0
	iniread, TT_Pos_Coef, %INI%, 基本设置, 切换提示固定位置, 50,30

	iniread, Tray_Display, %INI%, 基本设置,托盘图标显示, 1
	iniread, Tray_Double_Click, %INI%, 基本设置,托盘图标双击, 2
	iniread, Tray_Display_KBL, %INI%, 基本设置,托盘图标显示输入法, 1
	iniread, Tray_Display_Style, %INI%, 基本设置,托盘图标样式, 原版
	iniread, Cur_Launch, %INI%, 基本设置,鼠标指针显示输入法, 1
	iniread, Cur_Launch_Style, %INI%, 基本设置,鼠标指针样式, 原版
	iniread, Cur_Size, %INI%, 基本设置,鼠标指针对应分辨率, 0

	iniread, Disable_HotKey_App_List, %INI%, 热键屏蔽窗口列表
	iniread, Disable_Switch_App_List, %INI%, 切换屏蔽窗口列表
	iniread, Disable_TTShow_App_List, %INI%, 切换提示屏蔽窗口列表
	iniread, No_TwiceSwitch_App_List, %INI%, 二次切换屏蔽窗口列表
	iniread, FocusControl_App_List, %INI%, 焦点控件切换窗口列表

	iniread, Hotkey_Add_To_Cn, %INI%, 热键设置,添加至中文窗口, %A_Space%
	iniread, Hotkey_Add_To_CnEn, %INI%, 热键设置,添加至英文(中文)窗口, %A_Space%
	iniread, Hotkey_Add_To_En, %INI%, 热键设置,添加至英文输入法窗口, %A_Space%
	iniread, Hotkey_Remove_From_All, %INI%, 热键设置,移除从中英文窗口, %A_Space%

	iniread, Hotkey_Set_Chinese, %INI%, 热键设置,切换中文, %A_Space%
	iniread, Hotkey_Set_ChineseEnglish, %INI%, 热键设置,切换英文(中文), %A_Space%
	iniread, Hotkey_Set_English, %INI%, 热键设置,切换英文输入法, %A_Space%
	iniread, Hotkey_Toggle_CN_CNEN, %INI%, 热键设置,切换中英文(中文), %A_Space%
	iniread, Hotkey_Toggle_CN_EN, %INI%, 热键设置,切换中英文输入法, %A_Space%
	iniread, Hotkey_Display_KBL, %INI%, 热键设置,显示当前输入法, %A_Space%
	iniread, Hotkey_Reset_KBL, %INI%, 热键设置,重置当前输入法, %A_Space%
	iniread, Hotkey_Stop_KBLAS, %INI%, 热键设置,停止自动切换, %A_Space%
	iniread, Hotkey_Get_KeyBoard, %INI%, 热键设置,获取输入法IME代码, %A_Space%

	iniread, Hotkey_Left_Shift, %INI%, 特殊热键,左Shift, 1
	iniread, Hotkey_Right_Shift, %INI%, 特殊热键,右Shift, 2
	iniread, Hotkey_Left_Ctrl, %INI%, 特殊热键,左Ctrl, 0
	iniread, Hotkey_Right_Ctrl, %INI%, 特殊热键,右Ctrl, 0
	iniread, Hotkey_Left_Alt, %INI%, 特殊热键,左Alt, 0
	iniread, Hotkey_Right_Alt, %INI%, 特殊热键,右Alt, 0

	iniread, Open_Ext, %INI%, 高级设置, 内部关联, %A_Space%
	iniread, Outer_InputKey_Compatible, %INI%, 高级设置, 快捷键兼容, 1
	iniread, Left_Mouse_ShowKBL, %INI%, 高级设置, 左键点击输入位置显示输入法状态, 1|全局窗口
	iniread, Left_Mouse_ShowKBL_Up, %INI%, 高级设置, 左键弹起后提示输入法状态生效窗口, Code.exe
	iniread, SetTimer_Reset_KBL, %INI%, 高级设置, 定时重置输入法, 60|编辑器
	iniread, Reset_CapsLock, %INI%, 高级设置, 切换重置大小写, 1
	iniread, Enter_Inputing_Content, %INI%, 高级设置, 上屏字符内容, 2|1
	iniread, GuiTTColor, %INI%, 高级设置, 提示颜色, 333434|dfe3e3|02ecfb|ff0000
	iniread, TrayTipContent, %INI%, 高级设置, 托盘提示内容, %A_Space%
	iniread, AutoCheckUpdate, %INI%, 高级设置, 自动检查更新, 0

	iniread, Custom_Win_Group, %INI%, 自定义窗口组
	iniread, Custom_Hotstring, %INI%, 自定义操作

	iniread, INI_CN, %INI%, 中文窗口
	IniRead, INI_CNEN, %INI%, 英文窗口
	IniRead, INI_EN, %INI%, 英文输入法窗口

	iniread, LatestCheckDateTime, %INI%, 信息变量, 最近检查更新日期, 2000-01-01 00:00:00

	global WinMenuObj := Object()
	global Custom_Win_Group_Cn,Custom_Win_Group_CnEn,Custom_Win_Group_En
	global groupNameList := "无",groupNameObj := Object(),groupNumObj := Object()
	groupNameObj["无"] := 0
	groupNumObj[0] := "无"
	Loop, parse, Custom_Win_Group, `n, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=")
		If (MyVar.Length()<4 || MyVar[2]="")
			Continue
		groupNum := MyVar[1]
		groupName := MyVar[2]
		groupState := MyVar[3]
		groupVal := MyVar[4]
		groupNameList .= "|" groupName
		groupNameObj[groupName] := groupNum
		groupNumObj[groupNum] := groupName
		getINISwitchWindows(groupVal,groupName,"|")
		If (Auto_Switch=1){
			Switch groupState
			{
				Case 1:GroupAdd, cn_ahk_group_custom, ahk_group%A_Space%%groupName%
				Case 2:GroupAdd, cnen_ahk_group_custom, ahk_group%A_Space%%groupName%
				Case 3:GroupAdd, en_ahk_group_custom, ahk_group%A_Space%%groupName%
			}
		}
	}

If (Auto_Switch=1) {
	getINISwitchWindows(INI_CN,"cn_ahk_group")
	getINISwitchWindows(INI_CNEN,"cnen_ahk_group")
	getINISwitchWindows(INI_EN,"en_ahk_group")

	GroupAdd, unswitch_ahk_group, ahk_class tooltips_class32
	GroupAdd, unswitch_ahk_group_after, ahk_class Qt5QWindowToolSaveBits
	GroupAdd, unswitch_ahk_group_after, ahk_class Windows.UI.Core.CoreWindow
	GroupAdd, unswitch_ahk_group_after, ahk_exe HipsTray.exe
	GroupAdd, unswitch_ahk_group_after, ahk_exe rundll32.exe
	GroupAdd, unswitch_ahk_group_before, ahk_class MultitaskingViewFrame
	GroupAdd, unswitch_ahk_group_before, ahk_class TaskListThumbnailWnd
	GroupAdd, unswitch_ahk_group_before, ahk_class Shell_TrayWnd
	GroupAdd, unswitch_ahk_group_before, ahk_class NotifyIconOverflowWindow
}

	GroupAdd, focus_control_ahk_group, ahk_exe ApplicationFrameHost.exe
	GroupAdd, focus_control_ahk_group, ahk_exe explorer.exe

	GroupAdd, GetCaretSleep_ahk_group, ahk_class Chrome_WidgetWin_1

	GroupAdd, IMEInput_ahk_group, ahk_class SoPY_Comp
	GroupAdd, IMEInput_ahk_group, ahk_class SoWB_Comp
	GroupAdd, IMEInput_ahk_group, ahk_class QQWubiCompWndII
	GroupAdd, IMEInput_ahk_group, ahk_class QQPinyinCompWndTSF
	GroupAdd, IMEInput_ahk_group, ahk_class PalmInputUICand
	GroupAdd, IMEInput_ahk_group, ahk_class i)^ATL:

Label_DisableAppList:
	getINISwitchWindows(Disable_HotKey_App_List,"DisableHotKeyAppList_ahk_group")
	getINISwitchWindows(Disable_Switch_App_List,"DisableSwitchAppList_ahk_group")
	getINISwitchWindows(Disable_TTShow_App_List,"DisableTTShowAppList_ahk_group")
	getINISwitchWindows(No_TwiceSwitch_App_List,"NoTwiceSwitchAppList_ahk_group")
	getINISwitchWindows(FocusControl_App_List,"focus_control_ahk_group")

Label_Hotstring:
	global TarFunList := {}, TarHotFunFlag := 0
	Loop, parse, Custom_Hotstring, `n, `r
	{
		Row := StrSplit(Trim(A_LoopField), "=",,5), Group := groupNumObj[Row[2]], Action := Row[4]+0
		If (Row.Length()<4 || Group="" || Action<1 || Action>6)
			Continue
		Context := Func("KblCustomContext").Bind(Group)
		Hotkey, If, %Context%
		Keys := SubStr(Row[3],3), Method := SubStr(Row[3],1,2)
		Loop, parse, Keys, |
		{
			If (A_LoopField="")
				Continue
			Handler := Func("KblCustomAction").Bind(Action)
			If (Method="s-")
				Try Hotstring(":*XB0:" A_LoopField, Handler)
			Else If (Method="k-")
				Try Hotkey, %A_LoopField%, %Handler%
		}
	}
	Hotkey, If

Label_ReadExtRunList:
	If (Open_Ext!=""){
		global openExtRunList := Object()
	global openExtRunList_Parm := Object()
	global openExtRunList_num := ReadExtRunList(Open_Ext,"ini|folder")
	}

Label_IcoLaunch:
	Gosub, Label_ReadExistIcoStyles
	global SystemUsesLightTheme
	RegRead, SystemUsesLightTheme, HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize, SystemUsesLightTheme
	SystemUsesLightTheme_Str := SystemUsesLightTheme=0?"black":"white"
	If (Tray_Display=1 && Tray_Display_KBL=1){
		ACNico_path = %A_ScriptDir%\Icos\%Tray_Display_Style%\%SystemUsesLightTheme_Str%_A_CN.ico
		AENico_path = %A_ScriptDir%\Icos\%Tray_Display_Style%\%SystemUsesLightTheme_Str%_A_EN.ico
		CNico_path = %A_ScriptDir%\Icos\%Tray_Display_Style%\%SystemUsesLightTheme_Str%_Cn.ico
		CNENico_path = %A_ScriptDir%\Icos\%Tray_Display_Style%\%SystemUsesLightTheme_Str%_CnEn.ico
		ENico_path = %A_ScriptDir%\Icos\%Tray_Display_Style%\%SystemUsesLightTheme_Str%_En.ico
		global ACNIcon := LoadPicture(ACNico_path,,ImageType)
		global AENIcon := LoadPicture(AENico_path,,ImageType)
		global CNIcon := LoadPicture(CNico_path,,ImageType)
		global CNENIcon := LoadPicture(CNENico_path,,ImageType)
		global ENIcon := LoadPicture(ENico_path,,ImageType)
	}

Label_CurLaunch:
	Gosub, Label_ReadExistCurStyles
	global ExistCurSize := ""
	Loop Files, %A_ScriptDir%\Curs\%Cur_Launch_Style%\*, D
		ExistCurSize := ExistCurSize "|" A_LoopFileName
	If (Cur_Launch=1){
		global OCR_IBEAM := 32513,OCR_NORMAL := 32512,OCR_APPSTARTING := 32650,OCR_WAIT := 32514,OCR_HAND := 32649
		global OCR_CROSS:=32515,OCR_HELP:=32651,OCR_NO:=32648,OCR_UP:=32516
		global OCR_SIZEALL:=32646,OCR_SIZENESW:=32643,OCR_SIZENS:=32645,OCR_SIZENWSE:=32642,OCR_SIZEWE:=32644
		global 	CurPathObjs := Object()
		Loop, % MonitorAreaObjects.Length(){
			If (ExistCurSize=""){
				realWindowsHeight := 0
			}Else{
				WindowsHeight := MonitorAreaObjects[A_Index][5]
				realWindowsHeight := WindowsHeight
			}
			If (!FileExist(A_ScriptDir "\Curs\" Cur_Launch_Style "\" realWindowsHeight)){
				Loop, parse, ExistCurSize, |
				{
					If (A_Index=1)
						Continue
					Else If (A_Index=2)
						realWindowsHeight := A_LoopField
					Else
						realWindowsHeight := Abs(A_LoopField-WindowsHeight)<Abs(WindowsHeight-realWindowsHeight)?A_LoopField:realWindowsHeight
				}
			}
			If (Cur_Size)
				realWindowsHeight := Cur_Size
			MonitorAreaObjects[A_Index][5] := realWindowsHeight
			CurPathObjs[MonitorAreaObjects[A_Index][5]] := 1
		}
		For k, v in CurPathObjs{
			CurPathObj := Object()
			CurPathObj[1] := getCurPath(Cur_Launch_Style,k,"IBEAM_Cn_A")
			CurPathObj[2] := getCurPath(Cur_Launch_Style,k,"IBEAM_En_A")
			CurPathObj[3] := getCurPath(Cur_Launch_Style,k,"IBEAM_Cn")
			CurPathObj[4] := getCurPath(Cur_Launch_Style,k,"IBEAM_En")
			CurPathObj[5] := getCurPath(Cur_Launch_Style,k,"NORMAL_Cn_A")
			CurPathObj[6] := getCurPath(Cur_Launch_Style,k,"NORMAL_En_A")
			CurPathObj[7] := getCurPath(Cur_Launch_Style,k,"NORMAL_Cn")
			CurPathObj[8] := getCurPath(Cur_Launch_Style,k,"NORMAL_En")
			CurPathObj[9] := getCurPath(Cur_Launch_Style,k,"APPSTARTING")
			CurPathObj[10] := getCurPath(Cur_Launch_Style,k,"WAIT")
			CurPathObj[11] := getCurPath(Cur_Launch_Style,k,"HAND")

			CurPathObj[12] := getCurPath(Cur_Launch_Style,k,"CROSS")
			CurPathObj[13] := getCurPath(Cur_Launch_Style,k,"HELP")
			CurPathObj[14] := getCurPath(Cur_Launch_Style,k,"NO")
			CurPathObj[15] := getCurPath(Cur_Launch_Style,k,"UP")

			CurPathObj[16] := getCurPath(Cur_Launch_Style,k,"SIZEALL")
			CurPathObj[17] := getCurPath(Cur_Launch_Style,k,"SIZENESW")
			CurPathObj[18] := getCurPath(Cur_Launch_Style,k,"SIZENS")
			CurPathObj[19] := getCurPath(Cur_Launch_Style,k,"SIZENWSE")
			CurPathObj[20] := getCurPath(Cur_Launch_Style,k,"SIZEWE")

			CurPathObjs[k] := CurPathObj
		}
	}

Label_AutoRun:
	KblAutostart()

Label_NecessaryVar:
	global ImeQueue := [], ImeTapDown := {}, KblReady := 0
	global SwitchTT_id, SwitchTT1_id, TT_Edit_Hwnd, TT_Edit_Hwnd1, LastKBLState := -2, LastCapsState := -1, LastMonitorNum := 0
	global Real_Default_Keyboard := Default_Keyboard
	If (KBLEnglish_Exist=0 && Default_Keyboard=3)
		Real_Default_Keyboard := 2
	GuiTTColorObj := StrSplit(GuiTTColor, "|")
	global GuiTTBackCnColor:=GuiTTColorObj[1],GuiTTBackEnColor:=GuiTTColorObj[2],GuiTTCnColor:=GuiTTColorObj[3],GuiTTEnColor:=GuiTTColorObj[4]
	Enter_Inputing_ContentObj := StrSplit(Enter_Inputing_Content, "|")
	global Enter_Inputing_Content_Core := Enter_Inputing_ContentObj[1], Enter_Inputing_Content_CnTo := Enter_Inputing_ContentObj[2]
	global 启动时间 := A_YYYY "/" A_MM "/" A_DD "  " A_Hour ":" A_Min ":" A_Sec
	global 权限 := A_IsAdmin ? "管理员" : "非管理员", 版本 := "v" APPVersion
	global 启动时长 := 0, 最新版本, 自动切换次数 := 0
	KblInitUpdater()

Label_DropDownListData:
	global OnOffState := "禁止|开启"
	global KBLSwitchState := "无|中文|英文(中文)|英文"
	global TrayFuncState := "无|语言首选项|设置|停止"
	global OperationState := "无|切换至中文|切换至英文(中文)|切换至英文输入法|切换中英文(中文)|切换中英文输入法|重置输入法"
	global ListViewKBLState := "无|中|英(中)|英"
	global DefaultCapsLockState := "无|小写|大写"

Label_Init:
	Gosub, Label_Init_ShowKBLGui

Label_Left_Mouse_ShowKBL:
	Left_Mouse_ShowKBL_temp := StrSplit(Left_Mouse_ShowKBL,"|",,2)
	Left_Mouse_ShowKBL_State := Left_Mouse_ShowKBL_temp[1]
	getINISwitchWindows(Left_Mouse_ShowKBL_temp[2],"Left_Mouse_ShowKBL_WinGroup","|")
	Hotkey, IfWinActive, ahk_group Left_Mouse_ShowKBL_WinGroup
	If (Left_Mouse_ShowKBL_State=1 && TT_OnOff_Style!=0){
		Hotkey, ~LButton, Label_Click_showSwitch
		Hotkey, ~WheelUp, Label_Hide_All
		Hotkey, ~WheelDown, Label_Hide_All
	}
	getINISwitchWindows(Left_Mouse_ShowKBL_Up,"Left_Mouse_ShowKBL_Up_WinGroup","|")

Label_CreateHotkey:
	Hotkey, IfWinNotActive, ahk_group DisableHotKeyAppList_ahk_group
	if (Hotkey_Add_To_Cn != "")
		Hotkey, %Hotkey_Add_To_Cn%, Add_To_Cn
	if (Hotkey_Add_To_CnEn != "")
		Hotkey, %Hotkey_Add_To_CnEn%, Add_To_CnEn
	if (Hotkey_Add_To_En != "")
		Hotkey, %Hotkey_Add_To_En%, Add_To_En
	if (Hotkey_Remove_From_All != "")
		Hotkey, %Hotkey_Remove_From_All%, Remove_From_All

	if (Hotkey_Set_Chinese != ""){
		TarFunList[Hotkey_Set_Chinese] := 1
		try Hotkey, %Hotkey_Set_Chinese%, TarHotFun
	}
	if (Hotkey_Set_ChineseEnglish != ""){
		TarFunList[Hotkey_Set_ChineseEnglish] := 2
		try Hotkey, %Hotkey_Set_ChineseEnglish%, TarHotFun
	}
	if (Hotkey_Set_English != ""){
		TarFunList[Hotkey_Set_English] := 3
		try Hotkey, %Hotkey_Set_English%, TarHotFun
	}
	if (Hotkey_Toggle_CN_CNEN != ""){
		TarFunList[Hotkey_Toggle_CN_CNEN] := 4
		try Hotkey, %Hotkey_Toggle_CN_CNEN%, TarHotFun
	}
	if (Hotkey_Toggle_CN_EN != ""){
		TarFunList[Hotkey_Toggle_CN_EN] := 5
		try Hotkey, %Hotkey_Toggle_CN_EN%, TarHotFun
	}
	if (Hotkey_Reset_KBL != ""){
		TarFunList[Hotkey_Reset_KBL] := 6
		try Hotkey, %Hotkey_Reset_KBL%, TarHotFun
	}

	if (Hotkey_Display_KBL != "")
		Hotkey, %Hotkey_Display_KBL%, Display_KBL
	if (Hotkey_Stop_KBLAS != "")
		Hotkey, %Hotkey_Stop_KBLAS%, Stop_KBLAS
	if (Hotkey_Get_KeyBoard != "")
		Hotkey, %Hotkey_Get_KeyBoard%, Get_KeyBoard

Label_BoundHotkey:
	extraKey := Outer_InputKey_Compatible=1 ? " Up" : ""
	BoundHotkey("~LShift Up",Hotkey_Left_Shift)
	BoundHotkey("~RShift Up",Hotkey_Right_Shift)
	BoundHotkey("~LControl" extraKey,Hotkey_Left_Ctrl)
	BoundHotkey("~RControl" extraKey,Hotkey_Right_Ctrl)
	BoundHotkey("~LAlt" extraKey,Hotkey_Left_Alt)
	BoundHotkey("~RAlt" extraKey,Hotkey_Right_Alt)
	Hotkey, IfWinNotActive

Label_SetTimer:
	If (Tray_Display=1)
		Gosub, Label_Create_Tray
	SetTimer_Reset_KBL_temp := StrSplit(SetTimer_Reset_KBL,"|",,2)
	global SetTimer_Reset_KBL_Time := SetTimer_Reset_KBL_temp[1]+0
	getINISwitchWindows(SetTimer_Reset_KBL_temp[2],"SetTimer_Reset_KBL_WinGroup","|")
	global Reset_CapsLock_State := SubStr(Reset_CapsLock, 1, 1)
	getINISwitchWindows(SubStr(Reset_CapsLock, 3),"Inner_AHKGroup_NoCapsLock","|")

Label_AutoSwitch:
	If (A_IsAdmin)
		DllCall("ChangeWindowMessageFilterEx", "Ptr", A_ScriptHwnd, "UInt", 0x004A, "UInt", 1, "Ptr", 0)
	OnMessage(0x004A, "Receive_WM_COPYDATA")
	If (Auto_Switch=1) {
		global shell_msg_num := DllCall("RegisterWindowMessageW", "WStr", "SHELLHOOK", "UInt")
		If (shell_msg_num && DllCall("RegisterShellHookWindow", "Ptr", A_ScriptHwnd))
			OnMessage(shell_msg_num,"shellMessage")
	}

Label_End:
	启动时长 := Round((A_TickCount-StartTick)/1000,3) " 秒"
	Gosub, Label_Change_TrayTip
	If (Tray_Display=1)
		Menu, Tray, Icon
	KblPublishReady()
	SetTimer, Label_KBLState_Detect, 65
	SetTimer, KblMonitorConfig, %Auto_Reload_MTime%
	If (AutoCheckUpdate>0) {
		SetTimer, KblFirstUpdate, -3500
		SetTimer, KblUpdateAuto, 3600000
	}
	SetTimer, KblCleanupUpdateStages, -6000

Label_Return:
Return

KblFirstUpdate() {
	KblUpdateAuto()
}

Label_KBLState_Detect:
Label_ImeShellPoll:
	PollInputLanguage()
Return

ExitFunc(Reason, Code) {
	global KblLife, KblUpdater
	If (IsObject(KblLife))
		DllCall("RemovePropW", "Ptr", A_ScriptHwnd, "WStr", KblLife.Key, "Ptr")
	DllCall("DeregisterShellHookWindow", "Ptr", A_ScriptHwnd)
	KblRestoreCursors()
	If (IsObject(KblUpdater)) {
		KblDropJob(KblUpdater.Job)
		If IsObject(KblUpdater.Verified)
			KblDropJob(KblUpdater.Verified.Job)
	}
}

Label_Change_TrayTip:
	自动切换次数 := AutoSwitchFrequency
	Transform, TrayTipContent_new, Deref, % TrayTipContent
	Menu, Tray, Tip, % TrayTipContent_new="" ? APPName : SubStr(TrayTipContent_new,1,127)
Return

Label_UpdateCheckDateTimeInterval:
	CheckDateTimeInterval := A_Now
	EnvSub, CheckDateTimeInterval, % RegExReplace(LatestCheckDateTime,"[^0-9]"), Days
Return

; ShellHook 只提供事件；切换和读回统一由一个队列执行。
shellMessage(Event, Window) {
	global ImeShellBefore, ImeShellRestore, ImeFocusSeen, ImeLastConfirmed, ImeQueue
	If (A_IsSuspended)
		Return
	If (Event=1 || Event=4 || Event=5 || Event=32772) {
		SetTimer, Label_ImeShellPoll, -1
		Return
	}
	If (Event!=56 && Event!=2)
		Return
	Critical, 20
	Now := ImeNow()
	If (Event=56) {
		ImeShellBefore := 0
		Target := ImeFocusSeen, Last := ImeLastConfirmed
		If (IsObject(Last) && Now-Last.At<=750 && IsSameImeTarget(Target,Last.Target)
			&& IsImeTargetCurrent(Target) && !ImeQueue.Length())
			ImeShellBefore := {Target:Target, Observed:Last.Observed, Until:Now+1100}
	} Else {
		Before := ImeShellBefore, ImeShellBefore := 0
		If (IsObject(Before) && Before.Until>=Now && IsImeTargetCurrent(Before.Target))
			ImeShellRestore := {Before:Before, Due:Now+45, Until:Now+700}
	}
}

PollInputLanguage(Force:=0) {
	Critical, 20
	global KblReady, ImeFocusSeen, ImeActiveTop, ImeQueue, ImeIdleAfter, ImeActivationPending, ImeLastIntentAt
	global ImeShellBefore, ImeShellRestore, ImeLastConfirmed, ImeTransient, SetTimer_Reset_KBL_Time
	If (!KblReady || A_IsSuspended)
		Return
	Target := CaptureImeTarget()
	If (!IsObject(Target) || IsTransientImeWindow(Target)) {
		ImeQueue := [], ImeShellBefore := 0, ImeShellRestore := 0, ImeFocusSeen := 0
		If (!ImeTransient) {
			ImeTransient := 1
			showSwitch(-1)
		}
		Return
	}
	ImeTransient := 0
	Now := ImeNow(), Preferred := Target
	If (Target.Top!=ImeActiveTop) {
		ImeActiveTop := Target.Top, ImeActivationPending := 1, ImeIdleAfter := 0, ImeLastIntentAt := Now
	}
	If (!IsSameImeContext(ImeFocusSeen,Target)) {
		ImeQueue := [], ImeShellBefore := 0, ImeShellRestore := 0, ImeLastConfirmed := 0
		Gosub, Label_Hide_All
	} Else If (ImeFocusSeen.Hwnd!=Target.Hwnd && Target.Alt=ImeFocusSeen.Hwnd) {
		; 本焦点已选过回退目标。切换不进行中途换目标。
		Target := ImeFocusSeen
	}
	Observed := ReadImeState(Target)
	If (!ImeQueue.Length() && Observed.Mode<0 && Target.Hwnd=Preferred.Hwnd && Preferred.Alt) {
		Alt := MakeImeTarget(Preferred, Preferred.Alt, 0)
		If (IsObject(Alt)) {
			AltState := ReadImeState(Alt)
			If (AltState.Mode>=0)
				Target := Alt, Observed := AltState
		}
	}
	If !IsImeTargetCurrent(Target)
		Return
	ImeFocusSeen := Target
	If (Observed.Mode>=0 && Target.Ready)
		ImeLastConfirmed := {Target:Target, Observed:Observed, At:Now}
	If (Auto_Switch=1 && TakeImeActivation(ImeActivationPending, Target))
		QueueImeRequest(Target, RuleForImeWindow(Target), 1, 0, 1)
	If (Auto_Switch=1 && !ImeQueue.Length()) {
		If (IsObject(ImeShellRestore)) {
			Restore := ImeShellRestore
			If (Now>Restore.Until || !IsSameImeTarget(Target,Restore.Before.Target))
				ImeShellRestore := 0
			Else If (Now>=Restore.Due && Observed.Lang=CN_Code && Observed.Mode>=0) {
				ImeShellRestore := 0
				If (Restore.Before.Observed.Lang=CN_Code)
					Mode := Restore.Before.Observed.Mode
				Else
					Mode := RuleForImeWindow(Target, 1)
				If (!IsImeWindowIn(Target,"DisableSwitchAppList_ahk_group") && (Mode=0 || Mode=1) && Observed.Mode!=Mode)
					QueueImeRequest(Target, Mode, 1)
			}
		}
		If (!ImeQueue.Length() && Now>=ImeIdleAfter && SetTimer_Reset_KBL_Time>0 && Observed.Mode>=0
			&& Min(A_TimeIdlePhysical, Now-ImeLastIntentAt)>=SetTimer_Reset_KBL_Time*1000
			&& IsImeWindowIn(Target,"SetTimer_Reset_KBL_WinGroup")) {
			ImeIdleAfter := Now+1800
			Mode := RuleForImeWindow(Target)
			If (Mode>=0 && Mode!=Observed.Mode)
				QueueImeRequest(Target, Mode, 1)
			Else If (Mode>=0)
				ResetImeCapsLock(Target)
		}
	}
	ProcessImeObservation(Target, Observed, Force)
}

TakeImeActivation(ByRef Pending, Target) {
	; 1：等待窗口焦点；2：企微外层已处理，等待本次激活后的首个工作台网页焦点。
	If (!Pending || !Target.Ready || (Pending=2 && !Target.WxWorkCef))
		Return 0
	Pending := Target.WxWorkHost && !Target.WxWorkCef ? 2 : 0
	Return 1
}

IsImeWindowIn(Target, GroupName) {
	Return WinExist("ahk_id " Target.Top " ahk_group " GroupName)=Target.Top
}

IsTransientImeWindow(Target) {
	If (Target.Pid=KblPid() || Target.Class="" || RegExMatch(Target.Class,"i)^(ForegroundStaging|MultitaskingViewFrame|TaskListThumbnailWnd|Shell_(Secondary)?TrayWnd|NotifyIconOverflowWindow|tooltips_class32|XamlExplorerHostIslandWindow|MSCTFIME UI|#32768|So(WB|PY)_Comp)$"))
		Return 1
	Return IsImeWindowIn(Target,"unswitch_ahk_group_after") && !IsImeWindowIn(Target,"DisableSwitchAppList_ahk_group")
		&& RuleForImeWindow(Target)<0
}

RuleForImeWindow(Target, ExplicitOnly:=0) {
	If IsImeWindowIn(Target,"DisableSwitchAppList_ahk_group")
		Return -1
	For _, Suffix in ["_ahk_group", "_ahk_group_custom"] {
		For Mode, Group in ["cn", "cnen", "en"] {
			If IsImeWindowIn(Target,Group Suffix)
				Return Mode=3 && !KBLEnglish_Exist ? 1 : Mode-1
		}
	}
	Return ExplicitOnly || IsImeWindowIn(Target,"unswitch_ahk_group_after") ? -1 : Real_Default_Keyboard-1
}

CaptureImeTarget() {
	Top := DllCall("GetForegroundWindow", "Ptr")
	TopThread := DllCall("GetWindowThreadProcessId", "Ptr", Top, "UInt*", Pid, "UInt")
	If (!Top || !TopThread)
		Return
	Size := 8+A_PtrSize*6+16
	VarSetCapacity(Info, Size, 0), NumPut(Size, Info, 0, "UInt")
	Focus := DllCall("GetGUIThreadInfo", "UInt", TopThread, "Ptr", &Info) ? NumGet(Info, 8+A_PtrSize, "Ptr") : 0
	If (!Focus || (Focus!=Top && !DllCall("IsChild", "Ptr", Top, "Ptr", Focus)))
		Focus := Top
	WinGetClass, Class, ahk_id %Top%
	Web := 0, WxWorkHost := 0, WxWorkCef := 0, Console := 0, Ready := 1
	If (Class="Tauri Window" || Class="ConsoleWindowClass") {
		WinGet, Exe, ProcessName, ahk_id %Top%
		Web := Exe="CIWORK-desk.exe", Console := Class="ConsoleWindowClass"
	}
	If (Web) {
		WinGetClass, FocusClass, ahk_id %Focus%
		Ready := Focus!=Top && RegExMatch(FocusClass,"i)^(Chrome_(WidgetWin_\d+|RenderWidgetHostHWND)|WebView2)$") && DllCall("IsWindowVisible", "Ptr", Focus)
	} Else If (Class="WeWorkWindow") {
		WinGet, Exe, ProcessName, ahk_id %Top%
		WxWorkHost := Exe="WXWork.exe"
		If (WxWorkHost && Focus!=Top && DllCall("IsWindowVisible", "Ptr", Focus)) {
			WinGet, FocusExe, ProcessName, ahk_id %Focus%
			WinGetClass, FocusClass, ahk_id %Focus%
			WxWorkCef := IsWxWorkCefFocus(Exe, FocusExe, FocusClass)
		}
	}
	Context := {Top:Top, Focus:Focus, TopThread:TopThread, Pid:Pid, Class:Class, Web:Web
		, WxWorkHost:WxWorkHost, WxWorkCef:WxWorkCef, Ready:Ready, CrossThread:0}
	Preferred := Top, Alt := 0
	; 企微网页的外层窗口有独立 IME，不能作为读写回退；CEF 仍走 IMM，不发送 Ctrl+Space。
	If (Web || WxWorkCef)
		Preferred := Focus
	Else If (!Console && IsImeWindowIn(Context,"focus_control_ahk_group"))
		Preferred := Focus, Alt := Focus!=Top ? Top : 0
	Else If (!Console && Focus!=Top) {
		Alt := Focus
		; XAML/WinUI 类应用把真正的输入控件放在独立线程，输入法上下文属于该线程。
		; 此时必须直接读写焦点控件，否则操作的是外层窗口那套不参与输入的输入法。
		If (IsCrossThreadImeFocus(Focus, Top, TopThread))
			Preferred := Focus, Alt := 0, Context.CrossThread := 1
	}
	; 传统控制台只接受已验证的前台控制台宿主，不搜索任意 conhost 窗口。
	If (Console && Exe!="conhost.exe" && Exe!="OpenConsole.exe")
		Return
	If (DllCall("GetForegroundWindow", "Ptr")!=Top)
		Return
	Return MakeImeTarget(Context, Preferred, Alt)
}

IsCrossThreadImeFocus(Focus, Top, TopThread) {
	; 焦点控件与前台窗口同进程但不在同一线程，且该线程自带输入法时，
	; 输入上下文就在焦点控件这一侧（XAML/WinUI 类应用的独立输入线程）。
	If (!Focus || !Top || !TopThread || Focus=Top)
		Return 0
	FocusPid := 0, TopPid := 0
	DllCall("GetWindowThreadProcessId", "Ptr", Focus, "UInt*", FocusPid, "UInt")
	DllCall("GetWindowThreadProcessId", "Ptr", Top, "UInt*", TopPid, "UInt")
	If (FocusPid!=TopPid)
		Return 0
	If (DllCall("GetWindowThreadProcessId", "Ptr", Focus, "Ptr", 0, "UInt")=TopThread)
		Return 0
	If (!DllCall("IsWindowVisible", "Ptr", Focus))
		Return 0
	Return DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", Focus, "Ptr")!=0
}

IsWxWorkCefFocus(TopExe, FocusExe, FocusClass) {
	Return TopExe="WXWork.exe" && FocusExe="WXWorkWeb.exe"
		&& RegExMatch(FocusClass,"i)^Chrome_(WidgetWin_\d+|RenderWidgetHostHWND)$")
}

MakeImeTarget(Context, Hwnd, Alt) {
	Thread := DllCall("GetWindowThreadProcessId", "Ptr", Hwnd, "Ptr", 0, "UInt")
	If (!Thread)
		Return
	Result := Context.Clone(), Result.Hwnd := Hwnd, Result.Thread := Thread, Result.Alt := Alt
	Return Result
}

IsSameImeContext(Left, Right) {
	Return IsObject(Left) && IsObject(Right) && Left.Top=Right.Top && Left.TopThread=Right.TopThread
		&& Left.Pid=Right.Pid && Left.Focus=Right.Focus && Left.Web=Right.Web && Left.Ready=Right.Ready
		&& Left.WxWorkHost=Right.WxWorkHost && Left.WxWorkCef=Right.WxWorkCef
		&& Left.CrossThread=Right.CrossThread
}

IsSameImeTarget(Left, Right) {
	Return IsSameImeContext(Left,Right) && Left.Hwnd=Right.Hwnd && Left.Thread=Right.Thread
}

IsImeTargetCurrent(Target) {
	Return IsSameImeContext(Target,CaptureImeTarget())
		&& Target.Thread=DllCall("GetWindowThreadProcessId", "Ptr", Target.Hwnd, "Ptr", 0, "UInt")
}

ReadImeState(Target) {
	If !IsObject(Target)
		Return {Mode:-1, Lang:0, HKL:0, Ime:0, Open:-1, Conv:-1}
	HKL := DllCall("GetKeyboardLayout", "UInt", Target.Thread, "Ptr")
	Lang := HKL & 0xFFFF, Open := -1, Conv := -1, Ime := 0
	If (Lang=CN_Code && Target.Ready) {
		Ime := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", Target.Hwnd, "Ptr")
		Open := ImeControl(Ime, 0x5)
		If (Open=1)
			Conv := ImeControl(Ime, 0x1)
	}
	Return {Mode:Target.Ready ? ClassifyImeState(Lang, Open, Conv) : -1, Lang:Lang, HKL:HKL, Ime:Ime, Open:Open, Conv:Conv}
}

ClassifyImeState(Lang, Open, Conv) {
	If (Lang=EN_Code)
		Return 2
	If (Lang!=CN_Code)
		Return -1
	If (Open=0)
		Return 1
	Return Open=1 && Conv>=0 ? ((Conv & 1) ? 0 : 1) : -1
}

ImeControl(Ime, Cmd, Param:=0) {
	Result := 0

	Return Ime && DllCall("SendMessageTimeoutW", "Ptr", Ime, "UInt", 0x283, "Ptr", Cmd, "Ptr", Param
		, "UInt", 0x22, "UInt", 38, "UPtrP", Result, "Ptr") ? Result : -1
}

GetLoadedImeLayout(Lang) {
	Count := DllCall("GetKeyboardLayoutList", "Int", 0, "Ptr", 0, "Int")
	If (Count<=0)
		Return 0
	VarSetCapacity(Layouts, Count*A_PtrSize, 0)
	Count := DllCall("GetKeyboardLayoutList", "Int", Count, "Ptr", &Layouts, "Int")
	Standard := (Lang << 16) | Lang, First := 0
	Loop, %Count% {
		HKL := NumGet(Layouts, (A_Index-1)*A_PtrSize, "Ptr")
		If (HKL=Standard)
			Return HKL
		If (!First && (HKL & 0xFFFF)=Lang)
			First := HKL
	}
	Return First
}

ImeNow() {
	Return DllCall("GetTickCount64", "Int64")
}

ResolveImeAction(Action, Mode, HasEnglish) {
	If (Action>=0 && Action<=2)
		Return Action=2 && !HasEnglish ? 1 : Action
	If (Mode<0)
		Return -1
	Return Mode=0 ? (Action=4 && HasEnglish ? 2 : 1) : 0
}

QueueImeRequest(Target, Action, Automatic:=0, ResetOnly:=0, Activation:=0) {
	global ImeQueue
	If (Action<0 || !Target.Ready || ImeQueue.Length()>=6)
		Return
	ImeQueue.Push({Target:Target, Action:Action, Wanted:-1, Auto:Automatic, ResetOnly:ResetOnly, Activation:Activation
		, Created:ImeNow(), Deadline:0, Due:0, Wrote:0, NoRetry:0, LayoutAttempts:0
		, OpenAttempts:0, ConvAttempts:0, WebAttempts:0, HotkeyAttempts:0, HandledComposition:0})
}

setKBLlLayout(Action:=0, Source:=0) {
	Critical, 20
	global KblReady, ImeActiveTop, ImeFocusSeen, ImeQueue, ImeActivationPending, ImeLastIntentAt, ImeShellBefore, ImeShellRestore
	Target := CaptureImeTarget()
	If (!KblReady || A_IsSuspended || !IsObject(Target) || IsTransientImeWindow(Target) || !Target.Ready)
		Return
	If !IsSameImeContext(ImeFocusSeen,Target)
		ImeQueue := []
	Else
		Target := ImeFocusSeen
	ImeActiveTop := Target.Top, ImeFocusSeen := Target, ImeActivationPending := 0
	If (!Source) {
		ImeLastIntentAt := ImeNow(), ImeShellBefore := 0, ImeShellRestore := 0
		If (ImeQueue.Length() && ImeQueue[1].Auto) {
			; 已发出自动请求时等一次读回；新的手动操作不再重试旧意图。
			If (ImeQueue[1].Wrote) {
				ImeQueue[1].NoRetry := 1
				ImeQueue[1].Deadline := Min(ImeQueue[1].Deadline, ImeNow()+170)
			} Else
				ImeQueue.RemoveAt(1)
		}
	}
	QueueImeRequest(Target, Action=5 ? RuleForImeWindow(Target) : Action, Source, Action=5)
	PollInputLanguage()
}

ProcessImeObservation(Target, Observed, Force:=0) {
	global ImeQueue
	If (ImeQueue.Length()) {
		Request := ImeQueue[1]
		If (!IsSameImeTarget(Request.Target, Target) || ImeNow()-Request.Created>5600)
			ImeQueue.RemoveAt(1)
		Else {
			Status := AdvanceImeRequest(Request, Target, Observed)
			If (Status!=0) {
				ImeQueue.RemoveAt(1)
				If (Status=1) {
					If (Request.Auto && Request.Wrote) {
						AutoSwitchFrequency++
						SetTimer, Label_Change_TrayTip, -1000
					}
					ResetImeCapsLock(Target)
					Force := Force || !Request.Auto || Request.Activation
				} Else If (!Request.Auto && Status=-1) {
					If !IsImeWindowIn(Target,"DisableTTShowAppList_ahk_group")
						showToolTip("未能确认输入法切换", 1600)
				}
			}
		}
	}
	If IsImeTargetCurrent(Target)
		RenderImeObservation(Target, Observed, Force)
}

AdvanceImeRequest(Request, Target, Observed) {
	Now := ImeNow()
	If (!Request.Deadline)
		Request.Deadline := Now+(Target.Web ? 2400 : 920)
	If (Request.Wanted<0)
		Request.Wanted := ResolveImeAction(Request.Action, Observed.Mode, KBLEnglish_Exist)
	Wanted := Request.Wanted
	If (Now<Request.Due)
		Return 0
	If (Now>=Request.Deadline)
		Return Wanted>=0 && Observed.Mode=Wanted ? 1 : (Request.NoRetry ? -2 : -1)
	If (!Request.Auto && !Request.ResetOnly && !Request.HandledComposition && Wanted>=0 && Observed.Mode=0
		&& (Wanted!=0 || Enter_Inputing_Content_CnTo=1)) {
		If ImeModifierIsDown()
			Return 0
		Request.HandledComposition := 1
		If HandleImeComposition(Target, Observed.Ime) {
			Request.Due := ImeNow()+65
			Return 0
		}
	}
	If (Wanted>=0 && Observed.Mode=Wanted)
		Return 1
	If (Wanted<0 || !Target.Ready || Request.NoRetry || !IsImeTargetCurrent(Target))
		Return 0
	DesiredLang := Wanted=2 ? EN_Code : CN_Code
	Limit := IsImeWindowIn(Target,"NoTwiceSwitchAppList_ahk_group") ? 1 : 2
	If (!Observed.Lang)
		Return 0
	If (Observed.Lang!=DesiredLang) {
		If (Request.LayoutAttempts>=Limit)
			Return 0
		Layout := GetLoadedImeLayout(DesiredLang)
		If (!Layout || !IsImeTargetCurrent(Target))
			Return 0
		Request.LayoutAttempts++, Request.Wrote := 1
		PostImeLayout(Target.Hwnd, Layout)
		Request.Due := ImeNow()+165
		Return 0
	}
	If (Target.Web) {
		; 此分支只匹配 CIWORK 的 WebView2；不能为未知模式或失败读回再发送一次 Ctrl+Space。
		If (Observed.Mode<0 || Request.WebAttempts || ImeModifierIsDown() || !IsImeTargetCurrent(Target))
			Return 0
		Request.WebAttempts++, Request.Wrote := 1
		SendInput, ^{Space}
		Request.Due := ImeNow()+110
	} Else If (Target.CrossThread && Observed.Ime) {
		; XAML/WinUI 类应用的输入法是 TSF 服务，IMC_SETOPENSTATUS 与 IMC_SETCONVERSIONMODE 都写不进去，
		; 只有把输入法自己的中英切换键（Ctrl+Space）送进去才会真正切换。
		If (Request.HotkeyAttempts<Limit) {
			Request.HotkeyAttempts++, Request.Wrote := 1
			SendInput, ^{Space}
			Request.Due := ImeNow()+150
		}
	} Else If (Observed.Ime && Observed.Open>=0) {
		If (Observed.Open!=(Wanted=0) && Request.OpenAttempts<Limit) {
			Request.OpenAttempts++, Request.Wrote := 1
			ImeControl(Observed.Ime, 0x6, Wanted=0 ? 1 : 0)
			Request.Due := ImeNow()+65
		} Else If (Observed.Open=1 && Observed.Conv>=0 && Request.ConvAttempts<Limit) {
			Request.ConvAttempts++, Request.Wrote := 1
			ImeControl(Observed.Ime, 0x2, (Observed.Conv & ~1) | (Wanted=0 ? 1 : 0))
			Request.Due := ImeNow()+65
		}
	}
	Return 0
}

PostImeLayout(Hwnd, Layout) {
	Return DllCall("PostMessageW", "Ptr", Hwnd, "UInt", 0x50, "Ptr", 0, "Ptr", Layout)
}

ImeModifierIsDown() {
	For _, Key in [0x10,0x11,0x12,0x5B,0x5C]
		If (DllCall("GetAsyncKeyState", "Int", Key, "Short") & 0x8000)
			Return 1
	Return 0
}

ResetImeCapsLock(Target) {
	If (!Reset_CapsLock_State || IsImeWindowIn(Target,"Inner_AHKGroup_NoCapsLock") || !IsImeTargetCurrent(Target))
		Return
	If (Reset_CapsLock_State=1 && GetKeyState("CapsLock","T"))
		SetCapsLockState, Off
	Else If (Reset_CapsLock_State=2 && !GetKeyState("CapsLock","T"))
		SetCapsLockState, On
}

HandleImeComposition(Target, ImeHwnd) {
	If (!ImeHwnd || !Enter_Inputing_Content_Core || (Target.Web && Enter_Inputing_Content_Core!=1))
		Return 0
	Old := A_DetectHiddenWindows
	DetectHiddenWindows, Off
	Mode := A_TitleMatchMode
	SetTitleMatchMode, RegEx
	WinGet, Candidates, List, ahk_group IMEInput_ahk_group
	SetTitleMatchMode, %Mode%
	DetectHiddenWindows, %Old%
	Loop, %Candidates% {
		Candidate := Candidates%A_Index%
		WinGetClass, Class, ahk_id %Candidate%
		If (!DllCall("IsWindowVisible","Ptr",Candidate) || Candidate=Target.Hwnd || RegExMatch(Class,"i)^ATL:"))
			Continue
		Owner := Candidate, Confirmed := 0
		Loop, 6 {
			Owner := DllCall("GetWindow","Ptr",Owner,"UInt",4,"Ptr")
			If (!Owner)
				Break
			If (Owner=Target.Hwnd || Owner=Target.Top || Owner=ImeHwnd) {
				Confirmed := 1
				Break
			}
		}
		If (!Confirmed || ImeModifierIsDown() || !IsImeTargetCurrent(Target))
			Continue
		Switch Enter_Inputing_Content_Core {
			Case 1: SendInput, {Esc}
			Case 2: SendInput, {Enter}
			Case 3: SendInput, {Space}
			Default: Return 0
		}
		Return 1
	}
	Return 0
}

RememberImeTap() {
	global ImeTapDown
	Key := SubStr(A_ThisHotkey,2)
	If (ImeTapDown.HasKey(Key) && ImeNow()-ImeTapDown[Key].At<350)
		Return
	Blocked := 0
	For _, Other in ["LShift","RShift","LControl","RControl","LAlt","RAlt","LWin","RWin"]
		If (Other!=Key && GetKeyState(Other,"P"))
			Blocked := 1
	ImeTapDown[Key] := {Target:CaptureImeTarget(), Blocked:Blocked, At:ImeNow()}
}

IsImeTapHotkey() {
	global ImeTapDown
	If (TarHotFunFlag || !RegExMatch(A_ThisHotkey,"i)^~([LR](?:Shift|Control|Alt)) Up$", Match))
		Return 1
	Key := Match1, Start := ImeTapDown.Delete(Key)
	If (!IsObject(Start) || Start.Blocked || A_PriorKey!=Key || !IsImeTargetCurrent(Start.Target))
		Return 0
	For _, Other in ["LShift","RShift","LControl","RControl","LAlt","RAlt","LWin","RWin"]
		If (Other!=Key && GetKeyState(Other,"P"))
			Return 0
	Return 1
}

RenderImeObservation(Target, Observed, Force:=0) {
	global ImeLastDisplay
	Now := ImeNow(), Mode := Observed.Mode
	If (Mode>=0)
		ImeLastDisplay := {Target:Target, At:Now, Lang:Observed.Lang}
	Else If (IsObject(ImeLastDisplay) && Observed.Lang=ImeLastDisplay.Lang && IsSameImeTarget(Target,ImeLastDisplay.Target)
		&& Now-ImeLastDisplay.At<(Target.Web ? 1400 : 720))
		Return
	If (Mode<0)
		ImeLastDisplay := 0
	showSwitch(Mode,,Force)
}

showSwitch(KBLState:="", CapsLockState:="", Force:=0) {
	global LastAutomaticTip
	If (KBLState="") {
		PollInputLanguage(Force)
		Return
	}
	If (CapsLockState="")
		CapsLockState := GetKeyState("CapsLock","T") ? 1 : 0
	MouseGetPos, X, Y
	MonitorNum := Cur_Size ? 1 : getMonitorNum(X,Y)
	Changed := LastKBLState!=KBLState || LastCapsState!=CapsLockState
	MonitorChanged := LastMonitorNum!=MonitorNum
	If (!Force && !Changed && !MonitorChanged)
		Return
	LastKBLState := KBLState, LastCapsState := CapsLockState, LastMonitorNum := MonitorNum
	If (Changed || Force)
		Tray_Display_KBL(KBLState, CapsLockState)
	If (KBLState<0) {
		KblRestoreCursors()
		Gosub, Label_Hide_All
		Return
	}
	If (Changed || MonitorChanged || Force)
		Cur_Display_KBL(KBLState, CapsLockState, MonitorNum)
	If (!WinActive("ahk_group DisableTTShowAppList_ahk_group") && TT_OnOff_Style && (Changed || Force)) {
		LastAutomaticTip := ImeNow()
		TT_Display_KBL(KBLState, CapsLockState)
	}
}

; 显示和资源：只用确认后的模式刷新状态。
Label_Init_ShowKBLGui:
	If (TT_OnOff_Style!=0){
		TT_Transparency := StrReplace(TT_Transparency, "，", ",")
		TT_Transparency_Input := StrSplit(TT_Transparency, ",")[1]
		TT_Transparency_Fix := StrSplit(TT_Transparency, ",")[2]
		TT_Transparency_Fix := TT_Transparency_Fix=""?TT_Transparency_Input:TT_Transparency_Fix
		TT_Font_Size := StrReplace(TT_Font_Size, "，", ",")
		TT_Font_Size_Input := StrSplit(TT_Font_Size, ",")[1]
		TT_Font_Size_Fix := StrSplit(TT_Font_Size, ",")[2]
		TT_Font_Size_Fix := TT_Font_Size_Fix=""?TT_Font_Size_Input:TT_Font_Size_Fix
		TT_Shift := StrReplace(TT_Shift, "，", ",")
		TT_Shift_X := StrSplit(TT_Shift, ",")[1]
		TT_Shift_Y := StrSplit(TT_Shift, ",")[2]
		TT_Shift_X := TT_Shift_X=""?0:TT_Shift_X,TT_Shift_Y := TT_Shift_Y=""?0:TT_Shift_Y
		TT_Pos_Coef := StrReplace(TT_Pos_Coef, "，", ",")
		global TT_Pos_Coef_X := StrSplit(TT_Pos_Coef, ",")[1]
		global TT_Pos_Coef_Y := StrSplit(TT_Pos_Coef, ",")[2]
		TT_Pos_Coef_X := TT_Pos_Coef_X=""?0:TT_Pos_Coef_X,TT_Pos_Coef_Y := TT_Pos_Coef_Y=""?0:TT_Pos_Coef_Y
		If (TT_OnOff_Style!=3){
			Gui, SwitchTT:Destroy
			Gui, SwitchTT:-SysMenu +ToolWindow +AlwaysOnTop -Caption -DPIScale +HwndSwitchTT_id +E0x20
			Gui, SwitchTT:Color, %GuiTTBackCnColor%
			Gui, SwitchTT:Font, c%GuiTTCnColor% s%TT_Font_Size_Input%, %FontType%
			Gui, SwitchTT:Add,Text, x18 y3 HwndTT_Edit_Hwnd Center, %Display_En%
			ControlGetPos, , , Text_W, Text_H, , ahk_id %TT_Edit_Hwnd%
			global TT_W := Text_W+18
			global TT_H := Text_H+8
			WinSet, Transparent,%TT_Transparency_Input%, ahk_id %SwitchTT_id%
			WinSet, Region, 10-0 W%TT_W% H%TT_H% R5-5, ahk_id %SwitchTT_id%
			global TT_Shift_X_Real:=TT_Shift_X-TT_W-12
			global TT_Shift_Y_Real:=TT_Shift_Y-2-TT_H
		}
		If (TT_OnOff_Style=3 || TT_OnOff_Style=4){
			Gui, SwitchTT1:Destroy
			Gui, SwitchTT1:-SysMenu +ToolWindow +AlwaysOnTop -Caption -DPIScale +HwndSwitchTT_id1 +E0x20
			Gui, SwitchTT1:Color, %GuiTTBackCnColor%
			Gui, SwitchTT1:Font, c%GuiTTCnColor% s%TT_Font_Size_Fix%, %FontType%
			Gui, SwitchTT1:Add,Text, x18 y3 HwndTT_Edit_Hwnd1 Center, %Display_En%
			ControlGetPos, , , Text_W, Text_H, , ahk_id %TT_Edit_Hwnd1%
			global TT_W1 := Text_W+18
			global TT_H1 := Text_H+8
			WinSet, Transparent,%TT_Transparency_Fix%, ahk_id %SwitchTT_id1%
			WinSet, Region, 10-0 W%TT_W1% H%TT_H1% R5-5, ahk_id %SwitchTT_id1%
		}
	}
Return

TT_Display_KBL(KBLState,CapsLockState) {
	If (TT_OnOff_Style=0 || WinExist("ahk_class #32768") || WinActive("ahk_group DisableTTShowAppList_ahk_group")){
		Gosub, Label_Hide_All
		Return
	}
	KBLMsg := CapsLockState!=0?"A":KBLState=0?Display_Cn:KBLState=1?Display_CnEn:Display_En
	TT_Shift_flag := 0
	If (TT_OnOff_Style=1){
		MouseGetPos, CaretX, CaretY
	}Else{
		If (TT_OnOff_Style=3){
			Caret := getDisplayPos(TT_Pos_Coef_X,TT_Pos_Coef_Y,TT_W1,TT_H1)
			CaretX := Caret["x"],CaretY := Caret["y"]
			TT_Shift_flag := 1
		}Else{
			GetCaret(CaretX, CaretY)
			If (TT_OnOff_Style=2 && A_Cursor="IBeam" && CaretX=0 && CaretY=0)
				MouseGetPos, CaretX, CaretY
			Else If (TT_OnOff_Style=4 && CaretX=0 && CaretY=0){
				Caret := getDisplayPos(TT_Pos_Coef_X,TT_Pos_Coef_Y,TT_W1,TT_H1)
				CaretX := Caret["x"],CaretY := Caret["y"]
				TT_Shift_flag := 1
			}
		}
	}
	If (TT_Shift_flag=0){
		Gui, SwitchTT1:Hide
		Gosub, Label_Change_SwitchTT
		CaretX := CaretX+TT_Shift_X_Real, CaretY := CaretY+TT_Shift_Y_Real
		try Gui, SwitchTT:Show, x%CaretX% y%CaretY% NoActivate
	}Else{
		Gui, SwitchTT:Hide
		Gosub, Label_Change_SwitchTT
		try Gui, SwitchTT1:Show, x%CaretX% y%CaretY% NoActivate
	}
	SetTimer, Hide_TT, % -Max(10,TT_Display_Time)
	Return

	Hide_TT:
		SetTimer, Hide_TT, Off
		Gui, SwitchTT:Hide
		Gui, SwitchTT1:Hide
	Return

	Label_Change_SwitchTT:
		If (KBLState=0){
			If (TT_OnOff_Style!=3){
				Gui, SwitchTT:Color, %GuiTTBackCnColor%
				Gui, SwitchTT:Font, c%GuiTTCnColor%, %FontType%
			}
			If (TT_OnOff_Style=3 || TT_OnOff_Style=4){
				Gui, SwitchTT1:Color, %GuiTTBackCnColor%
				Gui, SwitchTT1:Font, c%GuiTTCnColor%, %FontType%
			}
		}Else{
			If (TT_OnOff_Style!=3){
				Gui, SwitchTT:Color, %GuiTTBackEnColor%
				Gui, SwitchTT:Font, c%GuiTTEnColor%, %FontType%
			}
			If (TT_OnOff_Style=3 || TT_OnOff_Style=4){
				Gui, SwitchTT1:Color, %GuiTTBackEnColor%
				Gui, SwitchTT1:Font, c%GuiTTEnColor%, %FontType%
			}
		}
		If (TT_OnOff_Style!=3){
			GuiControl, Text, %TT_Edit_Hwnd%, %KBLMsg%
			GuiControl, Font, %TT_Edit_Hwnd%
			Gui SwitchTT:+AlwaysOnTop
		}
		If (TT_OnOff_Style=3 || TT_OnOff_Style=4){
			GuiControl, Text, %TT_Edit_Hwnd1%, %KBLMsg%
			GuiControl, Font, %TT_Edit_Hwnd1%
			Gui SwitchTT:+AlwaysOnTop
		}
	Return
}

Tray_Display_KBL(Mode:=0, Caps:=0) {
	If (!Tray_Display)
		Return
	Icon := Tray_Display_KBL && Mode>=0 ? (Mode=0 ? (Caps ? ACNIcon : CNIcon) : (Caps ? AENIcon : (Mode=1 ? CNENIcon : ENIcon))) : 0
	If (Icon)
		Try Menu, Tray, Icon, HICON:*%Icon%
	Else
		Try Menu, Tray, Icon, % A_IsCompiled ? A_ScriptFullPath : A_AhkPath
}

Cur_Display_KBL(Mode:=0, Caps:=0, Monitor:=1) {
	global KblCursorOptionsApplied
	If (!Cur_Launch || !IsObject(CurPathObjs))
		Return
	Paths := CurPathObjs[MonitorAreaObjects[Monitor][5]]
	If (!IsObject(Paths))
		Return
	Index := Mode=0 ? (Caps ? 1 : 3) : (Caps ? 2 : 4)
	KblSetCursor(Paths[Index], OCR_IBEAM)
	KblSetCursor(Paths[Index+4], OCR_NORMAL)
	If (!KblCursorOptionsApplied) {
		KblCursorOptionsApplied := 1
		For I, Id in [OCR_APPSTARTING, OCR_WAIT, OCR_HAND, OCR_CROSS, OCR_HELP, OCR_NO, OCR_UP, OCR_SIZEALL, OCR_SIZENESW, OCR_SIZENS, OCR_SIZENWSE, OCR_SIZEWE]
			KblSetCursor(Paths[I+8], Id)
	}
}

KblSetCursor(Path, Id) {
	global KblCursorTouched
	If (Path="" || !FileExist(Path))
		Return
	Handle := DllCall("LoadCursorFromFileW", "WStr", Path, "Ptr")
	If (!Handle)
		Return
	If DllCall("SetSystemCursor", "Ptr", Handle, "UInt", Id)
		KblCursorTouched := 1
	Else
		DllCall("DestroyCursor", "Ptr", Handle)
}

KblRestoreCursors() {
	global KblCursorTouched, KblCursorOptionsApplied
	If (KblCursorTouched)
		DllCall("SystemParametersInfoW", "UInt",0x57, "UInt",0, "Ptr",0, "UInt",0)
	KblCursorTouched := 0, KblCursorOptionsApplied := 0
}

Label_Create_Tray:
	Menu, Tray, NoStandard
	Menu, Tray, Add, 关闭菜单, Menu_Close
	Menu, Tray, Icon, 关闭菜单, % Ico_path["关闭菜单"], % Ico_num["关闭菜单"]
	Menu, Tray, Add, 检查更新, gMenu_CheckUpdate
	Menu, Tray, Icon, 检查更新, % Ico_path["检查更新"], % Ico_num["检查更新"]
	Menu, Tray, Add, 帮助文档, gMenu_Help
	Menu, Tray, Icon, 帮助文档, % Ico_path["帮助文档"], % Ico_num["帮助文档"]
	Menu, Tray, Add, 语言首选项, Menu_Language
	Menu, Tray, Icon, 语言首选项, % Ico_path["语言首选项"], % Ico_num["语言首选项"]
	Menu, Tray, Add
	Menu, Tray, Add, 设置, Menu_Settings_Gui
	Menu, Tray, Icon, 设置, % Ico_path["设置"], % Ico_num["设置"]
	Menu, Tray, Add
	Menu, Tray, Add, 关于, Menu_About
	Menu, Tray, Icon, 关于, % Ico_path["关于"], % Ico_num["关于"]
	Menu, Tray, Add
	Menu, Tray, Add, 停止, Menu_Stop
	Menu, Tray, Icon, 停止, % Ico_path["停止"], % Ico_num["停止"]
	Menu, Tray, unCheck, 停止
	Menu, Tray, Add, 重启, Menu_Reload
	Menu, Tray, Icon, 重启, % Ico_path["重启"], % Ico_num["重启"]
	Menu, Tray, Add, 退出, Menu_Exit
	Menu, Tray, Icon, 退出, % Ico_path["退出"], % Ico_num["退出"]
	If (Tray_Double_Click>0){
		Menu, Tray, Click, 2
		Switch Tray_Double_Click
		{
			Case 1: Menu, Tray, Default ,语言首选项
			Case 2: Menu, Tray, Default ,设置
			Case 3: Menu, Tray, Default ,停止
		}
	}
Return

Menu_Close:
Return

gMenu_CheckUpdate:
	KblOpenUpdate()
Return

gMenu_Help:
	Run, %KblWiki%
Return

Menu_Language:
	If (OSVersion<=7)
		Run,rundll32.exe shell32.dll`,Control_RunDLL input.dll
	Else
		Run,ms-settings:regionlanguage
Return

Menu_Settings_Gui:
	Critical On
	Gosub, Label_ReadCustomKBLWinGroup
	Gosub, Label_ReadExistEXEIcos
	Gosub, Label_ReadExistIcoStyles
	Gosub, Label_ReadExistCurStyles
	Gosub, Label_UpdateCheckDateTimeInterval
	global EditSliderobj := Object()
	Edit_Hwnd:="",Slider_Hwnd:=""
	Gui_width_55 := 520
	tab_width_55 := Gui_width_55-20
	group_width_55 := tab_width_55-20
	global group_list_width_55 := tab_width_55-40
	text_width := 110
	left_margin := 12
	Gui, 55:Destroy
	Gui, 55:Default
	Gui, 55:Margin, 30, 20
	Gui, 55:Font, W400, Microsoft YaHei
	Gui, 55:Add, Tab3, x10 y10 w%tab_width_55% h593 vConfigTab +0x8000, 基础设置1|基础设置2|热键配置|中英窗口|高级窗口|高级配置

	Gui, 55:Tab, 基础设置1
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h69, 【启动】设置
	Gui, 55:Add, Text, xm+%left_margin% yp+30, 开机自启
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vAuto_Launch, %OnOffState%
	GuiControl, Choose, Auto_Launch, % Auto_Launch+1
	Gui, 55:Add, Text, x+82 yp+2 cred, 启动权限
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vLaunch_Admin, 普通|管理员
	GuiControl, Choose, Launch_Admin, % Launch_Admin+1

	Gui, 55:Add, GroupBox, xm-10 y+26 w%group_width_55% h69, 【输入法切换】设置
	Gui, 55:Add, Text, xm+%left_margin% yp+30 cred, 自动切换
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vAuto_Switch, %OnOffState%
	GuiControl, Choose, Auto_Switch, % Auto_Switch+1
	Gui, 55:Add, Text, x+70 yp+2 cred, 默认输入法
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vDefault_Keyboard, %KBLSwitchState%
	GuiControl, Choose, Default_Keyboard, % Default_Keyboard+1

	Gui, 55:Add, GroupBox, xm-10 y+26 w%group_width_55% h149, 【切换提示】设置
	Gui, 55:Add, Text, cred xm+%left_margin% yp+30, 切换提示
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vTT_OnOff_Style, 关闭|鼠标位置|输入+鼠标位置|固定位置|输入+固定位置
	GuiControl, Choose, TT_OnOff_Style, % TT_OnOff_Style+1
	Gui, 55:Add, Text, x+82 yp+2, 提示时间
	Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vTT_Display_Time, %TT_Display_Time%
	Gui, 55:Add, Text, x+10 yp+2, 毫秒
	Gui, 55:Add, Text, xm+%left_margin% yp+40, 文字大小
	Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vTT_Font_Size, %TT_Font_Size%
	Gui, 55:Add, Text, x+10 yp+2, 榜 (输入,固定)
	Gui, 55:Add, Text, x+59 yp, 透明度
	Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vTT_Transparency, %TT_Transparency%
	Gui, 55:Add, Text, x+10 yp-5, (0-255)`n(输入,固定)
	Gui, 55:Add, Text, xm+%left_margin% yp+47, 提示偏移
	Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vTT_Shift, %TT_Shift%
	Gui, 55:Add, Text, x+10 yp+2, (x,y) 像素 (输入)
	Gui, 55:Add, Text, x+35 yp, 固定位置
	Gui, 55:Add, Edit, x+5 yp-2 w60 h25 vTT_Pos_Coef, %TT_Pos_Coef%
	Gui, 55:Add, Text, x+10 yp+2, (x,y) (0-100)

	Gui, 55:Add, GroupBox, xm-10 y+32 w%group_width_55% h109, 【托盘图标】设置
	Gui, 55:Add, Text, cred xm+%left_margin% yp+30, 托盘图标
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vTray_Display, 关闭|显示
	GuiControl, Choose, Tray_Display, % Tray_Display+1
	Gui, 55:Add, Text, x+82 yp+2, 双击图标
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vTray_Double_Click, %TrayFuncState%
	GuiControl, Choose, Tray_Double_Click, % Tray_Double_Click+1
	Gui, 55:Add, Text, xm+left_margin-12 yp+43, 图标输入法
	Gui, 55:Add, DropDownList, x+5 yp-3 w%text_width% vTray_Display_KBL, %OnOffState%
	GuiControl, Choose, Tray_Display_KBL, % Tray_Display_KBL+1
	Gui, 55:Add, Text, x+82 yp+3, 图标样式
	Gui, 55:Add, DropDownList, x+5 yp-3 w%text_width% vTray_Display_Style ggChange_Tray_Display_Style, %ExistIcoStyles%
	GuiControl, Choose, Tray_Display_Style, % TransformStateReverse(ExistIcoStyles,Tray_Display_Style)+1
	Gui, 55:Add, Picture, x+10 yp w24 h24 HwndTray_Display_Style_Pic_hwnd, % CNico_path
	Gosub, gChange_Tray_Display_Style

	Gui, 55:Add, GroupBox, xm-10 y+25 w%group_width_55% h109, 【鼠标指针】设置
	Gui, 55:Add, Text, cred xm+left_margin-12 yp+30, 鼠标输入法
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vCur_Launch, %OnOffState%
	GuiControl, Choose, Cur_Launch, % Cur_Launch+1
	Gui, 55:Add, Text, x+82 yp+2, 鼠标样式
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vCur_Launch_Style ggChange_Cur_Launch_Style, %ExistCurStyles%
	GuiControl, Choose, Cur_Launch_Style, % TransformStateReverse(ExistCurStyles,Cur_Launch_Style)+1
	Gui, 55:Add, Picture, x+10 yp w24 h24 HwndCur_Launch_Style_Pic_hwnd, % CurPathObj[7]
	Gosub, gChange_Cur_Launch_Style
	Gui, 55:Add, Text, xm+left_margin-12 yp+43, 鼠标分辨率
	Gui, 55:Add, DropDownList, x+5 yp-3 w%text_width% vCur_Size, 自动%ExistCurSize%
	GuiControl, Choose, Cur_Size, % !Cur_Size?1:getIndexDropDownList(ExistCurSize,Cur_Size)

	Gui, 55:Tab
	gui, 55:Font, underline
	Gui, 55:Add, Text, Cblue x30 y625  GgMenu_CheckUpdate, 检查更新
	gui, 55:Font, Norm
	Gui, 55:Add, Button, Default w75 x110 y625 GgSet_OK, 确定
	Gui, 55:Add, Button, w75 x+20 yp G55GuiClose, 取消
	Gui, 55:Add, Button, w75 x+20 yp GgSet_ReSet, 恢复默认
	gui, 55:Font, underline
	Gui, 55:Add, Text, Cblue x+20 yp-5  GgMenu_Config, 配置文件
	Gui, 55:Add, Text, Cblue xp+60 yp GgMenu_Icos, 图标文件
	Gui, 55:Add, Text, Cblue xp-60 yp+20 GgMenu_Curs, 鼠标文件
	Gui, 55:Add, Text, Cblue xp+60 yp GgMenu_Help, 帮助文档
	Gui, 55:Font, norm , Microsoft YaHei

	Gui, 55:Tab, 基础设置2
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h310, 【屏蔽】设置（换行分隔）
	Gui, 55:Add, Edit, xm yp+45 w%group_list_width_55% r3 vDisable_HotKey_App_List HwndDisableHotKey_hwnd, %Disable_HotKey_App_List%
	Gui, 55:Add, Text, cred xm yp-24, 【热键】
	Gui, 55:Add, Text, x+5 yp, 屏蔽窗口列表
	Gui, 55:Add, Button, w30 h20 x380 yp vvCurrentWin_Add_Disable_HotKey ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_Disable_HotKey ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_Disable_HotKey ggReset_Value, R
	Gui, 55:Add, Text, cred xm yp+95, 【自动切换】
	Gui, 55:Add, Text, x+5 yp, 屏蔽窗口列表
	Gui, 55:Add, Button, w30 h20 x380 yp vvCurrentWin_Add_Disable_Switch ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_Disable_Switch ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_Disable_Switch ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+24 w%group_list_width_55% r3 vDisable_Switch_App_List HwndDisableSwitch_hwnd, %Disable_Switch_App_List%
	Gui, 55:Add, Text, cred xm yp+71, 【切换提示】
	Gui, 55:Add, Text, x+5 yp, 屏蔽窗口列表
	Gui, 55:Add, Button, w30 h20 x380 yp vvCurrentWin_Add_Disable_TTShow ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_Disable_TTShow ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_Disable_TTShow ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+24 w%group_list_width_55% r3 vDisable_TTShow_App_List HwndDisableTTShow_hwnd, %Disable_TTShow_App_List%

	Gui, 55:Add, GroupBox, xm-10 y+26 w%group_width_55% h223, 【特殊窗口】设置（换行分隔）
	Gui, 55:Add, Text, cred xm yp+21, 【二次切换】
	Gui, 55:Add, Text, x+5 yp, 屏蔽窗口列表（建议手动谨慎添加，一般配合高级窗口使用）
	Gui, 55:Add, Button, w30 h20 x450 yp vvReset_No_TwiceSwitch ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+24 w%group_list_width_55% r3 vNo_TwiceSwitch_App_List HwndNoTwiceSwitch_hwnd, %No_TwiceSwitch_App_List%
	Gui, 55:Add, Text, cred xm yp+71, 【焦点控件切换】
	Gui, 55:Add, Text, x+5 yp, 窗口列表（建议谨慎添加，切换无效时使用）
	Gui, 55:Add, Button, w30 h20 x380 yp vvCurrentWin_Add_FocusControl ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_FocusControl ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_FocusControl ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+24 w%group_list_width_55% r3 vFocusControl_App_List HwndFocusControl_hwnd, %FocusControl_App_List%

	Gui, 55:Tab, 热键配置
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h110, 【窗口】添加移除快捷键
	Gui, 55:Add, Text, xm+%left_margin% yp+22, %A_Space%添加至`n中文窗口
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Add_To_Cn, %Hotkey_Add_To_Cn%
	Gui, 55:Add, Text, x+70 yp-6,  添加至英文`n(中文)窗口
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Add_To_CnEn, %Hotkey_Add_To_CnEn%
	Gui, 55:Add, Text, xm+left_margin-12 yp+35, 添加至英文`n输入法窗口
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Add_To_En, %Hotkey_Add_To_En%
	Gui, 55:Add, Text, x+70 yp-6,  %A_Space%%A_Space%移除从`n中英文窗口
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Remove_From_All, %Hotkey_Remove_From_All%

	Gui, 55:Add, GroupBox, xm-10 y+22 w%group_width_55% h192, 【输入法】快捷键
	Gui, 55:Add, Text, xm+left_margin-12 yp+30, 显示输入法
	Gui, 55:Add, Hotkey, x+5 yp-2 w%text_width% vHotkey_Display_KBL, %Hotkey_Display_KBL%
	Gui, 55:Add, Text, x+70 yp+2, 切换至中文
	Gui, 55:Add, Hotkey, x+5 yp-2 w%text_width% vHotkey_Set_Chinese, %Hotkey_Set_Chinese%
	Gui, 55:Add, Text, xm+left_margin-12 yp+35, 切换至英文`n%A_Space%%A_Space%(中文)
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Set_ChineseEnglish, %Hotkey_Set_ChineseEnglish%
	Gui, 55:Add, Text, x+70 yp-6, 切换至英文`n%A_Space%输入法
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Set_English, %Hotkey_Set_English%
	Gui, 55:Add, Text, xm+left_margin-12 yp+35, 切换中英文`n%A_Space%%A_Space%(中文)
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Toggle_CN_CNEN, %Hotkey_Toggle_CN_CNEN%
	Gui, 55:Add, Text, x+70 yp-6, 切换中英文`n%A_Space%输入法
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Toggle_CN_EN, %Hotkey_Toggle_CN_EN%
	Gui, 55:Add, Text, xm+left_margin-12 yp+43, 重置输入法
	Gui, 55:Add, Hotkey, x+5 yp-2 w%text_width% vHotkey_Reset_KBL, %Hotkey_Reset_KBL%

	Gui, 55:Add, GroupBox, xm-10 y+21 w%group_width_55% h69, 【自动切换】程序快捷键
	Gui, 55:Add, Text, xm+%left_margin% yp+22, %A_Space%%A_Space%停止`n自动切换
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Stop_KBLAS, %Hotkey_Stop_KBLAS%
	Gui, 55:Add, Text, x+70 yp-6, 获取输入法`n%A_Space%%A_Space%IME代码
	Gui, 55:Add, Hotkey, x+5 yp+6 w%text_width% vHotkey_Get_KeyBoard, %Hotkey_Get_KeyBoard%

	Gui, 55:Add, GroupBox, xm-10 y+24 w%group_width_55% h158, 【特殊】热键（请关闭输入法内的中英切换快捷键，例如Shift）
	temp := left_margin + 7
	Gui, 55:Add, Text, xm+%temp% yp+30 cred, 左Shift%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Left_Shift, %OperationState%
	GuiControl, Choose, Hotkey_Left_Shift, % Hotkey_Left_Shift+1
	Gui, 55:Add, Text, x+89 yp+2 cred, 右Shift%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Right_Shift, %OperationState%
	GuiControl, Choose, Hotkey_Right_Shift, % Hotkey_Right_Shift+1
	temp := left_margin + 12
	Gui, 55:Add, Text, xm+%temp% yp+43, 左Ctrl%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Left_Ctrl, %OperationState%
	GuiControl, Choose, Hotkey_Left_Ctrl, % Hotkey_Left_Ctrl+1
	Gui, 55:Add, Text, x+94 yp+2, 右Ctrl%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Right_Ctrl, %OperationState%
	GuiControl, Choose, Hotkey_Right_Ctrl, % Hotkey_Right_Ctrl+1
	temp := left_margin + 17
	Gui, 55:Add, Text, xm+%temp% yp+43, 左Alt%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Left_Alt, %OperationState%
	GuiControl, Choose, Hotkey_Left_Alt, % Hotkey_Left_Alt+1
	Gui, 55:Add, Text, x+99 yp+2, 右Alt%A_Space%
	Gui, 55:Add, DropDownList, x+5 yp-2 w%text_width% vHotkey_Right_Alt, %OperationState%
	GuiControl, Choose, Hotkey_Right_Alt, % Hotkey_Right_Alt+1

	Gui, 55:Tab, 中英窗口
	group_list_width_55_KBLwin := group_list_width_55*0.75
	group_list_width_55_KBLwinGroup := group_list_width_55-group_list_width_55_KBLwin-10
	wingroupXpos := group_list_width_55_KBLwin+50
	wingroupAddButtonXpos := group_list_width_55_KBLwin-50-30
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h548, 【中英文窗口】设置（手动添加请按照示例格式）
	Gui, 55:Add, Edit, xm yp+45 w%group_list_width_55_KBLwin% r5 vINI_CN HwndKBLWinsCN_hwnd, %INI_CN%
	Gui, 55:Add, Edit, +ReadOnly cgreen x+10 yp w%group_list_width_55_KBLwinGroup% r5 , %Custom_Win_Group_Cn%
	Gui, 55:Add, Text, cred xm yp-24, 【中文】
	Gui, 55:Add, Text, x+5 yp, 窗口
	Gui, 55:Add, Button, w30 h20 x%wingroupAddButtonXpos% yp vvCurrentWin_Add_Cn ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_Cn ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_Cn ggReset_Value, R
	Gui, 55:Add, Text, x%wingroupXpos% yp cred, 【窗口组】
	Gui, 55:Add, Text, cred xm yp+137, 【英文】
	Gui, 55:Add, Text, x+5 yp, 窗口（中文输入法）
	Gui, 55:Add, Button, w30 h20 x%wingroupAddButtonXpos% yp vvCurrentWin_Add_CnEn ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_CnEn ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_CnEn ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+22 w%group_list_width_55_KBLwin% r11 vINI_CNEN HwndKBLWinsCNEN_hwnd, %INI_CNEN%
	Gui, 55:Add, Edit, +ReadOnly cgreen x+10 yp w%group_list_width_55_KBLwinGroup% r11 , %Custom_Win_Group_CnEn%
	Gui, 55:Add, Text, cred xm yp+209, 【英文】
	Gui, 55:Add, Text, x+5 yp, 窗口（英文输入法）
	Gui, 55:Add, Button, w30 h20 x%wingroupAddButtonXpos% yp vvCurrentWin_Add_En ggCurrentWin_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vvCurrentWin_Sub_En ggCurrentWin_Sub, -
	Gui, 55:Add, Button, w30 h20 x+5 yp vvReset_En ggReset_Value, R
	Gui, 55:Add, Edit, xm yp+22 w%group_list_width_55_KBLwin% r7 vINI_EN HwndKBLWinsEN_hwnd, %INI_EN%
	Gui, 55:Add, Edit, +ReadOnly cgreen x+10 yp w%group_list_width_55_KBLwinGroup% r7 , %Custom_Win_Group_En%

	Gui, 55:Tab, 高级窗口
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h275, 【自定义】窗口组（双击编辑查看，|分隔多个窗口内容）
	Gui, 55:Add, ListView, Count1 vahkGroupWin ggAdvanced_Config xm yp+22 r10 w%group_list_width_55%, 序号|窗口组|状态|内容|说明
	Gui, 55:Add, Button, w30 h20 xm+380 yp-25 vButton1 ggAdvanced_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vButton2 ggAdvanced_Remove, -
		ListViewUpdate_Custom_Win_Group(Custom_Win_Group)

	Gui, 55:Add, GroupBox, xm-10 y+277 w%group_width_55% h254, 自定义操作（双击编辑查看，|分割多个热字串和热键）
	Gui, 55:Add, ListView, Count1 vCustomOperation ggAdvanced_Config xm yp+22 r9 w%group_list_width_55%, 序号|窗口组|热字串(s-)或热键(k-)|操作|说明
	Gui, 55:Add, Button, w30 h20 xm+380 yp-25 vButton3 ggAdvanced_Add, +
	Gui, 55:Add, Button, w30 h20 x+5 yp vButton4 ggAdvanced_Remove, -
		ListViewUpdate_Custom_Hotstring(Custom_Hotstring)

	Gui, 55:Tab, 高级配置
	Gui, 55:Add, GroupBox, xm-10 y+10 w%group_width_55% h548, 【高级】配置（双击编辑查看）
	Gui, 55:Add, ListView, Count3 vAdvancedConfig ggAdvanced_Config xm yp+22 r23 w%group_list_width_55%, 序号|配置名称|状态|值|说明
		LV_Add(, 1, "内部关联", openExtRunList_num, Open_Ext,"-内部关联文件路径，用于打开配置文件和路径等`n-支持相对路径，兼容RA[RunAnyConfig.ini]（可以在中英窗口-移除窗口中利用RA无路径显示图标）")
		LV_Add(, 2, "快捷键兼容", Outer_InputKey_Compatible, Outer_InputKey_Compatible,"-软件内快捷键兼容：`n0：适用于左右shift分别对应中英文场景；`n1：适用于单shift切换中英文场景，兼容输入法，不影响中英文符号输入")
		LV_Add(, 3, "左键点击输入位置显示输入法状态", Left_Mouse_ShowKBL_State, Left_Mouse_ShowKBL,"-在指定窗口组左键点击提示输入法：`n1.参数1为开关，参数2为生效窗口组`n2.参数使用|分隔")
		LV_Add(, 4, "左键弹起后提示输入法状态生效窗口", Left_Mouse_ShowKBL_State, Left_Mouse_ShowKBL_Up,"-在指定窗口组左键点击提示输入法时，使用左键弹起响应：`n参数为窗口或窗口组")
		LV_Add(, 5, "定时重置输入法", "秒", SetTimer_Reset_KBL,"-无操作固定时间重置输入法（秒）：`n1.参数1为时间，参数2为窗口组`n2.参数使用|分隔")
		LV_Add(, 6, "切换重置大小写", TransformState(DefaultCapsLockState,Reset_CapsLock_State), Reset_CapsLock,"-切换输入法后自动重置大小写：`n1.参数1为大小写状态（0为不重置，1为小写，2为大写），参数2为屏蔽窗口组，该窗口组将不生效`n2.参数使用|分隔")
		LV_Add(, 7, "上屏字符内容", Enter_Inputing_ContentObj.Count(), Enter_Inputing_Content,"-中文输入法状态下输入待上屏的字符处理`n-需关闭输入法shift，开启软件内快捷键切换：`n1.参数1表示处理方式，其中0表示使用输入法处理，1表示丢弃字符，2表示上屏字符，3表示上屏第一个候选内容`n2.参数2表示中文切换快捷键是否上屏`n目前已支持输入法：搜狗输入法、QQ五笔输入法、QQ拼音输入法、手心输入法、冰凌五笔")
		LV_Add(, 8, "提示颜色", GuiTTColorObj.Count(), GuiTTColor,"-切换提示颜色设置：`n包含四个参数（|隔开）：中文背景色|英文背景色|中文字体颜色|英文字体颜色")
		LV_Add(, 9, "托盘提示内容", StrSplit(TrayTipContent, "``n").Count(), StrReplace(TrayTipContent, "``n", "`n"),"-托盘提示内容：`n1.变量可以使用内部变量、ahk变量、win系统变量`n2.变量使用百分号包裹（%变量名%），变量详情请查看帮助文档")
		LV_Add(, 10, "自动检查更新", CheckDateTimeInterval " 天", AutoCheckUpdate,"-自动检查更新：`n0表示不检查更新，非0表示间隔天数`n状态表示距离上次检查更新已经过天数")
		LV_ModifyCol(1,group_list_width_55*0.08 " Integer Center")
		LV_ModifyCol(2,group_list_width_55*0.22)
		LV_ModifyCol(3,group_list_width_55*0.08 " Integer Center")
		LV_ModifyCol(4,group_list_width_55*0.38)
		LV_ModifyCol(5,group_list_width_55*0.235)

	GuiTitleContent := A_IsAdmin=1?"（管理员）":"（非管理员）"
	Gui, 55:Show,w%Gui_width_55%, 设置：%APPName% v%APPVersion%%GuiTitleContent%
	Critical off
Return

Menu_About:
	KblShowAbout()
Return

Menu_Stop:
	Suspend, Permit
	If (A_IsSuspended){
		OnMessage(shell_msg_num, "shellMessage")
		Gosub, UnSuspendedApp
	}Else{
		OnMessage(shell_msg_num, "")
		Gosub, SuspendedApp
	}
Return

Menu_Reload:
	KblRestartFromTray()
Return

Menu_Exit:
	ExitApp
Return

Label_Hide_All:
	Gui, SwitchTT:Hide
	Gui, SwitchTT1:Hide
Return

SuspendedApp:
	Try Menu, Tray, Rename, 停止, 恢复
	Try Menu, Tray, Check, 恢复
	KblRestoreCursors()
	Tray_Display_KBL(-1)
	Gosub, Label_Hide_All
	ImeQueue := [], ImeTapDown := {}, ImeShellBefore := 0, ImeShellRestore := 0
	Suspend, On
Return

UnSuspendedApp:
	Try Menu, Tray, Rename, 恢复, 停止
	Try Menu, Tray, UnCheck, 停止
	Suspend, Off
	ImeActiveTop := 0, LastKBLState := -2
	PollInputLanguage()
Return

; 设置窗口仍使用 2.4.2 的配置键；保存只修改已编辑的键和名单。
gSet_OK:
	KblSaveSettings()
Return

KblSaveSettings() {
	Local Auto_Launch, Launch_Admin, Auto_Switch, Default_Keyboard, TT_OnOff_Style, TT_Display_Time, TT_Font_Size, TT_Transparency, TT_Shift, TT_Pos_Coef, Tray_Display, Tray_Double_Click, Tray_Display_KBL, Tray_Display_Style, Cur_Launch, Cur_Launch_Style, Cur_Size, Disable_HotKey_App_List, Disable_Switch_App_List, Disable_TTShow_App_List, No_TwiceSwitch_App_List, FocusControl_App_List, Hotkey_Add_To_Cn, Hotkey_Add_To_CnEn, Hotkey_Add_To_En, Hotkey_Remove_From_All, Hotkey_Display_KBL, Hotkey_Set_Chinese, Hotkey_Set_ChineseEnglish, Hotkey_Set_English, Hotkey_Toggle_CN_CNEN, Hotkey_Toggle_CN_EN, Hotkey_Reset_KBL, Hotkey_Stop_KBLAS, Hotkey_Get_KeyBoard, Hotkey_Left_Shift, Hotkey_Right_Shift, Hotkey_Left_Ctrl, Hotkey_Right_Ctrl, Hotkey_Left_Alt, Hotkey_Right_Alt, INI_CN, INI_CNEN, INI_EN
	GuiControlGet, Auto_Launch, 55:, Auto_Launch
	GuiControlGet, Launch_Admin, 55:, Launch_Admin
	GuiControlGet, Auto_Switch, 55:, Auto_Switch
	GuiControlGet, Default_Keyboard, 55:, Default_Keyboard
	GuiControlGet, TT_OnOff_Style, 55:, TT_OnOff_Style
	GuiControlGet, TT_Display_Time, 55:, TT_Display_Time
	GuiControlGet, TT_Font_Size, 55:, TT_Font_Size
	GuiControlGet, TT_Transparency, 55:, TT_Transparency
	GuiControlGet, TT_Shift, 55:, TT_Shift
	GuiControlGet, TT_Pos_Coef, 55:, TT_Pos_Coef
	GuiControlGet, Tray_Display, 55:, Tray_Display
	GuiControlGet, Tray_Double_Click, 55:, Tray_Double_Click
	GuiControlGet, Tray_Display_KBL, 55:, Tray_Display_KBL
	GuiControlGet, Tray_Display_Style, 55:, Tray_Display_Style
	GuiControlGet, Cur_Launch, 55:, Cur_Launch
	GuiControlGet, Cur_Launch_Style, 55:, Cur_Launch_Style
	GuiControlGet, Cur_Size, 55:, Cur_Size
	GuiControlGet, Disable_HotKey_App_List, 55:, Disable_HotKey_App_List
	GuiControlGet, Disable_Switch_App_List, 55:, Disable_Switch_App_List
	GuiControlGet, Disable_TTShow_App_List, 55:, Disable_TTShow_App_List
	GuiControlGet, No_TwiceSwitch_App_List, 55:, No_TwiceSwitch_App_List
	GuiControlGet, FocusControl_App_List, 55:, FocusControl_App_List
	GuiControlGet, Hotkey_Add_To_Cn, 55:, Hotkey_Add_To_Cn
	GuiControlGet, Hotkey_Add_To_CnEn, 55:, Hotkey_Add_To_CnEn
	GuiControlGet, Hotkey_Add_To_En, 55:, Hotkey_Add_To_En
	GuiControlGet, Hotkey_Remove_From_All, 55:, Hotkey_Remove_From_All
	GuiControlGet, Hotkey_Display_KBL, 55:, Hotkey_Display_KBL
	GuiControlGet, Hotkey_Set_Chinese, 55:, Hotkey_Set_Chinese
	GuiControlGet, Hotkey_Set_ChineseEnglish, 55:, Hotkey_Set_ChineseEnglish
	GuiControlGet, Hotkey_Set_English, 55:, Hotkey_Set_English
	GuiControlGet, Hotkey_Toggle_CN_CNEN, 55:, Hotkey_Toggle_CN_CNEN
	GuiControlGet, Hotkey_Toggle_CN_EN, 55:, Hotkey_Toggle_CN_EN
	GuiControlGet, Hotkey_Reset_KBL, 55:, Hotkey_Reset_KBL
	GuiControlGet, Hotkey_Stop_KBLAS, 55:, Hotkey_Stop_KBLAS
	GuiControlGet, Hotkey_Get_KeyBoard, 55:, Hotkey_Get_KeyBoard
	GuiControlGet, Hotkey_Left_Shift, 55:, Hotkey_Left_Shift
	GuiControlGet, Hotkey_Right_Shift, 55:, Hotkey_Right_Shift
	GuiControlGet, Hotkey_Left_Ctrl, 55:, Hotkey_Left_Ctrl
	GuiControlGet, Hotkey_Right_Ctrl, 55:, Hotkey_Right_Ctrl
	GuiControlGet, Hotkey_Left_Alt, 55:, Hotkey_Left_Alt
	GuiControlGet, Hotkey_Right_Alt, 55:, Hotkey_Right_Alt
	GuiControlGet, INI_CN, 55:, INI_CN
	GuiControlGet, INI_CNEN, 55:, INI_CNEN
	GuiControlGet, INI_EN, 55:, INI_EN
	IniRead, WasVisible, %INI%, 基本设置, 托盘图标显示, 1
	If (WasVisible=1 && Tray_Display="关闭") {
		MsgBox, 49, KBLAutoSwitch, 隐藏后可修改 INI 中的「托盘图标显示=1」恢复。确认隐藏托盘图标吗？
		IfMsgBox, Cancel
			Return
	}
	Critical, 30
	Stage := 0
	Try {
		Stage := KblBeginIni()
		Auto_Launch := TransformStateReverse(OnOffState,Auto_Launch)
		Launch_Admin := Launch_Admin="普通"?0:1
		Auto_Switch := TransformStateReverse(OnOffState,Auto_Switch)
		Default_Keyboard := TransformStateReverse(KBLSwitchState,Default_Keyboard)

		TT_OnOff_Style := TT_OnOff_Style="关闭"?0:TT_OnOff_Style="鼠标位置"?1:TT_OnOff_Style="输入+鼠标位置"?2:TT_OnOff_Style="固定位置"?3:4

		Tray_Display := Tray_Display="关闭"?0:1
		Tray_Display_KBL := TransformStateReverse(OnOffState,Tray_Display_KBL)
		Tray_Double_Click := TransformStateReverse(TrayFuncState,Tray_Double_Click)

		Cur_Launch := TransformStateReverse(OnOffState,Cur_Launch)
		Cur_Size := Cur_Size="自动"?0:Cur_Size

		Hotkey_Left_Shift := TransformStateReverse(OperationState,Hotkey_Left_Shift)
		Hotkey_Right_Shift := TransformStateReverse(OperationState,Hotkey_Right_Shift)
		Hotkey_Left_Ctrl := TransformStateReverse(OperationState,Hotkey_Left_Ctrl)
		Hotkey_Right_Ctrl := TransformStateReverse(OperationState,Hotkey_Right_Ctrl)
		Hotkey_Left_Alt := TransformStateReverse(OperationState,Hotkey_Left_Alt)
		Hotkey_Right_Alt := TransformStateReverse(OperationState,Hotkey_Right_Alt)

		KblWriteIni(Stage.Path,"基本设置",Auto_Launch,"开机自启")
		KblWriteIni(Stage.Path,"基本设置",Launch_Admin,"管理员启动")
		KblWriteIni(Stage.Path,"基本设置",Auto_Switch,"自动切换")
		KblWriteIni(Stage.Path,"基本设置",Default_Keyboard,"默认输入法")

		KblWriteIni(Stage.Path,"基本设置",TT_OnOff_Style,"切换提示")
		KblWriteIni(Stage.Path,"基本设置",TT_Display_Time,"切换提示时间")
		KblWriteIni(Stage.Path,"基本设置",TT_Font_Size,"切换提示文字大小")
		KblWriteIni(Stage.Path,"基本设置",TT_Transparency,"切换提示透明度")
		KblWriteIni(Stage.Path,"基本设置",TT_Shift,"切换提示偏移")
		KblWriteIni(Stage.Path,"基本设置",TT_Pos_Coef,"切换提示固定位置")

		KblWriteIni(Stage.Path,"基本设置",Tray_Display,"托盘图标显示")
		KblWriteIni(Stage.Path,"基本设置",Tray_Double_Click,"托盘图标双击")
		KblWriteIni(Stage.Path,"基本设置",Tray_Display_KBL,"托盘图标显示输入法")
		KblWriteIni(Stage.Path,"基本设置",Tray_Display_Style,"托盘图标样式")
		KblWriteIni(Stage.Path,"基本设置",Cur_Launch,"鼠标指针显示输入法")
		KblWriteIni(Stage.Path,"基本设置",Cur_Launch_Style,"鼠标指针样式")
		KblWriteIni(Stage.Path,"基本设置",Cur_Size,"鼠标指针对应分辨率")

		KblWriteIni(Stage.Path,"热键屏蔽窗口列表",Trim(Disable_HotKey_App_List, " `t`n"))
		KblWriteIni(Stage.Path,"切换屏蔽窗口列表",Trim(Disable_Switch_App_List, " `t`n"))
		KblWriteIni(Stage.Path,"切换提示屏蔽窗口列表",Trim(Disable_TTShow_App_List, " `t`n"))
		KblWriteIni(Stage.Path,"二次切换屏蔽窗口列表",Trim(No_TwiceSwitch_App_List, " `t`n"))
		KblWriteIni(Stage.Path,"焦点控件切换窗口列表",Trim(FocusControl_App_List, " `t`n"))

		KblWriteIni(Stage.Path,"热键设置",Hotkey_Add_To_Cn,"添加至中文窗口")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Add_To_CnEn,"添加至英文(中文)窗口")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Add_To_En,"添加至英文输入法窗口")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Remove_From_All,"移除从中英文窗口")

		KblWriteIni(Stage.Path,"热键设置",Hotkey_Set_Chinese,"切换中文")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Set_ChineseEnglish,"切换英文(中文)")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Set_English,"切换英文输入法")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Toggle_CN_CNEN,"切换中英文(中文)")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Toggle_CN_EN,"切换中英文输入法")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Display_KBL,"显示当前输入法")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Reset_KBL,"重置当前输入法")

		KblWriteIni(Stage.Path,"热键设置",Hotkey_Stop_KBLAS,"停止自动切换")
		KblWriteIni(Stage.Path,"热键设置",Hotkey_Get_KeyBoard,"获取输入法IME代码")

		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Left_Shift,"左Shift")
		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Right_Shift,"右Shift")
		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Left_Ctrl,"左Ctrl")
		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Right_Ctrl,"右Ctrl")
		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Left_Alt,"左Alt")
		KblWriteIni(Stage.Path,"特殊热键",Hotkey_Right_Alt,"右Alt")

		Gui, 55:ListView, AdvancedConfig
		LV_ModifyCol(1,"Sort")
		Loop, % LV_GetCount()
		{
			LV_GetText(OutputVar, A_Index , 4)
			OutputVar := StrReplace(Trim(OutputVar, "|"), "`n", "``n")
			Switch A_Index
			{
				Case 1: KblWriteIni(Stage.Path,"高级设置",OutputVar,"内部关联")
				Case 2: KblWriteIni(Stage.Path,"高级设置",OutputVar,"快捷键兼容")
				Case 3: KblWriteIni(Stage.Path,"高级设置",OutputVar,"左键点击输入位置显示输入法状态")
				Case 4: KblWriteIni(Stage.Path,"高级设置",OutputVar,"左键弹起后提示输入法状态生效窗口")
				Case 5: KblWriteIni(Stage.Path,"高级设置",OutputVar,"定时重置输入法")
				Case 6: KblWriteIni(Stage.Path,"高级设置",OutputVar,"切换重置大小写")
				Case 7: KblWriteIni(Stage.Path,"高级设置",OutputVar,"上屏字符内容")
				Case 8: KblWriteIni(Stage.Path,"高级设置",OutputVar,"提示颜色")
				Case 9: KblWriteIni(Stage.Path,"高级设置",OutputVar,"托盘提示内容")
				Case 10: KblWriteIni(Stage.Path,"高级设置",OutputVar,"自动检查更新")
			}
		}

		Gui, 55:ListView, ahkGroupWin
		SetListViewData(Stage.Path,"自定义窗口组")

		Gui, 55:ListView, CustomOperation
		SetListViewData(Stage.Path,"自定义操作")

		KblWriteIni(Stage.Path,"中文窗口",Trim(INI_CN, " `t`n"))
		KblWriteIni(Stage.Path,"英文窗口",Trim(INI_CNEN, " `t`n"))
		KblWriteIni(Stage.Path,"英文输入法窗口",Trim(INI_EN, " `t`n"))
		KblCommitIni(Stage)
	} Catch Error {
		Critical, Off
		MsgBox, 16, 保存配置, % Error.Message
		Return
	} Finally {
		KblDiscardIni(Stage)
	}
	Gui, 55:Destroy
	KblRestartFromTray()
}

gSet_ReSet:
	MsgBox, 49, 恢复默认配置, 确认恢复默认设置？当前配置将先备份。
	IfMsgBox, OK
	{
		Try {
			KblReplaceIniText(KblDefaultIni(),KblIniFingerprint(INI),"reset")
			KblRestartFromTray()
		} Catch Error {
			MsgBox, 16, 恢复默认配置, % Error.Message
		}
	}
Return

gMenu_Config:
	FilePathRun(INI)
Return

gMenu_Icos:
	FilePathRun(A_ScriptDir "\Icos\" Tray_Display_Style)
Return

gMenu_Curs:
	FilePathRun(A_ScriptDir "\Curs\" Cur_Launch_Style "\" WindowsHeight)
Return

gReset_Value:
	Switch A_GuiControl
	{
		Case "vReset_Disable_HotKey":tempVar:="",Hwnd:=DisableHotKey_hwnd
		Case "vReset_Disable_Switch":tempVar:="",Hwnd:=DisableSwitch_hwnd
		Case "vReset_Disable_TTShow":tempVar:="窗口切换=ahk_class MultitaskingViewFrame",Hwnd:=DisableTTShow_hwnd
		Case "vReset_No_TwiceSwitch":tempVar:="TC新建文件夹=ahk_class TCOMBOINPUT`nTC搜索=ahk_class TFindFile`nTC快搜=ahk_class TQUICKSEARCH",Hwnd:=NoTwiceSwitch_hwnd
		Case "vReset_FocusControl":tempVar:="Xshell=ahk_exe Xshell.exe`nSteam=ahk_exe Steam.exe`nYoudaoDict=ahk_exe YoudaoDict.exe",Hwnd:=FocusControl_hwnd

		Case "vReset_Cn":tempVar:="win搜索栏=ahk_exe SearchApp.exe`nOneNote for Windows 10=uwp  OneNote for Windows 10",Hwnd:=KBLWinsCN_hwnd
		Case "vReset_CnEn":tempVar:="win桌面=ahk_class WorkerW ahk_exe explorer.exe`nwin桌面=ahk_class Progman ahk_exe explorer.exe`n文件资源管理器=ahk_class CabinetWClass ahk_exe explorer.exe`ncmd=ahk_exe cmd.exe`n任务管理器=ahk_exe taskmgr.exe",Hwnd:=KBLWinsCNEN_hwnd
		Case "vReset_En":tempVar:="死亡细胞=ahk_exe deadcells.exe`n闹钟和时钟=uwp 闹钟和时钟",Hwnd:=KBLWinsEN_hwnd
	}
	GuiControl,, %Hwnd%, %tempVar%
Return

gChange_Tray_Display_Style:
	GuiControlGet, OutputVar,, Tray_Display_Style
	GuiControl,, %Tray_Display_Style_Pic_hwnd%, %A_ScriptDir%\Icos\%OutputVar%\%SystemUsesLightTheme_Str%_Cn.ico
Return

gChange_Cur_Launch_Style:
	GuiControlGet, OutputVar,, Cur_Launch_Style
	ExistCurSize_Show := ""
	Loop Files, %A_ScriptDir%\Curs\%OutputVar%\*, D
		ExistCurSize_Show := ExistCurSize_Show "|" A_LoopFileName
	If (ExistCurSize_Show="")
		CurSize_Show := 0
	Else
		CurSize_Show := StrSplit(ExistCurSize_Show, "|")[2]
	GuiControl,, Cur_Size, |自动%ExistCurSize_Show%
	GuiControl, ChooseString, Cur_Size, % (Cur_Size && InStr(ExistCurSize_Show "|","|" Cur_Size "|")) ? Cur_Size : "自动"
	GuiControl,, %Cur_Launch_Style_Pic_hwnd%, % getCurPath(OutputVar,CurSize_Show,"NORMAL_Cn")
Return

gCurrentWin_Add:
	global CurrentWin_AddFlag := A_GuiControl
	Switch CurrentWin_AddFlag
	{
		Case "vCurrentWin_Add_Cn":GuiControlGet, KBLWins,, %KBLWinsCN_hwnd%
		Case "vCurrentWin_Add_CnEn":GuiControlGet, KBLWins,, %KBLWinsCNEN_hwnd%
		Case "vCurrentWin_Add_En":GuiControlGet, KBLWins,, %KBLWinsEN_hwnd%
		Case "vCurrentWin_Add_Disable_HotKey":GuiControlGet, KBLWins,, %DisableHotKey_hwnd%
		Case "vCurrentWin_Add_Disable_Switch":GuiControlGet, KBLWins,, %DisableSwitch_hwnd%
		Case "vCurrentWin_Add_Disable_TTShow":GuiControlGet, KBLWins,, %DisableTTShow_hwnd%
		Case "vCurrentWin_Add_FocusControl":GuiControlGet, KBLWins,, %FocusControl_hwnd%
	}
	Menu, Menu_KBLWin, Add, Item1,Label_Return
	Menu, Menu_KBLWin, DeleteAll
	Menu, Menu_KBLWin, Add, --取消--（添加）, Label_Return
	Try Menu, Menu_KBLWin, Icon, --取消--（添加）,shell32.dll,132,24
	Prev_DetectHiddenWindows := A_DetectHiddenWindows
	DetectHiddenWindows off
	NoRepeatObj := Object()
	WinGet windows, List
	Loop %windows%
	{
		id := windows%A_Index%
		item_key_val := getINIItem("ahk_id " id)
		item_key := item_key_val[0]
		item_val := item_key_val[1]
		item_regex := item_key_val[2]
		If NoRepeatObj.HasKey(item_val)
			Continue
		If IsHasSameRegExStr(KBLWins,item_regex)
			Continue
		if AddMenu_KBLWin(id,item_key)
			NoRepeatObj[item_val] := 1
	}
	GuiControlGet, ControlHwnd, Hwnd, %A_GuiControl%
    ControlGetPos, x, y, w, h, ,ahk_id %ControlHwnd%
	Menu, Menu_KBLWin, Show,% x,% y+h+2
	DetectHiddenWindows %Prev_DetectHiddenWindows%
Return

gCurrentWin_Sub:
	global CurrentWin_SubFlag := A_GuiControl
	Switch CurrentWin_SubFlag
	{
		Case "vCurrentWin_Sub_Cn":GuiControlGet, KBLWins,, %KBLWinsCN_hwnd%
		Case "vCurrentWin_Sub_CnEn":GuiControlGet, KBLWins,, %KBLWinsCNEN_hwnd%
		Case "vCurrentWin_Sub_En":GuiControlGet, KBLWins,, %KBLWinsEN_hwnd%
		Case "vCurrentWin_Sub_Disable_HotKey":GuiControlGet, KBLWins,, %DisableHotKey_hwnd%
		Case "vCurrentWin_Sub_Disable_Switch":GuiControlGet, KBLWins,, %DisableSwitch_hwnd%
		Case "vCurrentWin_Sub_Disable_TTShow":GuiControlGet, KBLWins,, %DisableTTShow_hwnd%
		Case "vCurrentWin_Sub_FocusControl":GuiControlGet, KBLWins,, %FocusControl_hwnd%
	}
	Menu, Menu_KBLWin, Add, Item1,Label_Return
	Menu, Menu_KBLWin, DeleteAll
	Menu, Menu_KBLWin, Add, --取消--（移除）, Label_Return
	Try Menu, Menu_KBLWin, Icon, --取消--（移除）,shell32.dll,132,24
	Loop, parse, KBLWins, `n, `r
	{
		If (A_LoopField="")
			Continue
		If (euqalPos := InStr(A_LoopField, "=")){
			ReadyKey := SubStr(A_LoopField,1,euqalPos-1)
			ReadyValue := SubStr(A_LoopField,euqalPos+1)
		}Else{
			ReadyKey := ""
			ReadyValue := A_LoopField
		}
		If (SubStr(ReadyValue, -3)=".exe" and !InStr(ReadyValue, "ahk_exe"))
			ReadyValue := "ahk_exe " ReadyValue
		WinGet, IcoPath, ProcessPath, %ReadyValue%
		If (IcoPath=""){
			RegExMatch(ReadyValue, "ahk_exe (.*\.exe)", SubPat)
			IcoPath := getExeIcoPath(SubPat1)
		}
		Menu, Menu_KBLWin, Add, %A_LoopField%, Label_Sub_KBLWin
		If (IcoPath) {
			IcoPath := StrSplit(IcoPath, ","),IcoNum := IcoPath[2],IcoPath := IcoPath[1]
			Try Menu, Menu_KBLWin, Icon, %A_LoopField%, %IcoPath%,%IcoNum%,32
			Catch
				Menu, Menu_KBLWin, Icon, %A_LoopField%,shell32.dll,3,32
		}Else
			Menu, Menu_KBLWin, Icon, %A_LoopField%,shell32.dll,3,32
	}
	GuiControlGet, ControlHwnd, Hwnd, %A_GuiControl%
    ControlGetPos, x, y, w, h, ,ahk_id %ControlHwnd%
	Menu, Menu_KBLWin, Show,% x,% y+h+2
Return

gAdvanced_Add:
	ButtonNum := SubStr(A_GuiControl,7)
	If (ButtonNum=1)
		Gui, ListView, ahkGroupWin
	Else If (ButtonNum=3)
		Gui, ListView, CustomOperation
	RunRowNumber := LV_GetCount()+1
	ACvar1 := RunRowNumber,ACvar2 := ACvar3 := ACvar4 := ACvar5 := ""
	If (ButtonNum=1){
		gosub, Label_ahkGroupWin_Var
		Showvar := "添加窗口"
		NewOrder := getLVNewOrder()
	}
	Else If (ButtonNum=3){
		gosub, Label_CustomOperation_Var
		Showvar := "添加操作"
		NewOrder := getLVNewOrder()
	}
	gosub, Menu_AdvancedConfigEdit_Gui
Return

gAdvanced_Remove:
	ButtonNum := SubStr(A_GuiControl,7)
	If (ButtonNum=2)
		Gui, ListView, ahkGroupWin
	Else If (ButtonNum=4)
		Gui, ListView, CustomOperation
	Loop
	{
	    RowNumber := LV_GetNext(RowNumber)
	    if not RowNumber
	        break
	    LV_Delete(RowNumber)
	}
	gosub, Label_Update_ListView
Return

99GuiClose:
	Gui, 99:Destroy
Return

55GuiClose:
	Gui, 55:Destroy
return

ListViewUpdate_Custom_Win_Group(Custom_Win_Group) {
	Gui, ListView, ahkGroupWin
	LV_Delete()
	Loop, parse, Custom_Win_Group, `n, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=")
		LV_Add(, MyVar[1], MyVar[2], TransformState(ListViewKBLState,MyVar[3]), MyVar[4],MyVar[5])
	}
	LV_ModifyCol(1,group_list_width_55*0.08 " Integer Center")
	LV_ModifyCol(2,group_list_width_55*0.17)
	LV_ModifyCol(3,group_list_width_55*0.10 " Integer Center")
	LV_ModifyCol(4,group_list_width_55*0.4)
	LV_ModifyCol(5,group_list_width_55*0.24)
}

ListViewUpdate_Custom_Hotstring(Custom_Hotstring) {
	Gui, ListView, CustomOperation
	LV_Delete()
	Loop, parse, Custom_Hotstring, `n, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=")
		LV_Add(, MyVar[1], groupNumObj[MyVar[2]], MyVar[3], TransformState(OperationState,MyVar[4]),MyVar[5])
	}
	LV_ModifyCol(1,group_list_width_55*0.08 " Integer Center")
	LV_ModifyCol(2,group_list_width_55*0.17)
	LV_ModifyCol(3,group_list_width_55*0.28)
	LV_ModifyCol(4,group_list_width_55*0.22)
	LV_ModifyCol(5,group_list_width_55*0.24)
}

ListViewUpdate_Custom_Advanced_Config() {
	Gui, ListView, AdvancedConfig
	LV_GetText(OutputVar, 6, 4)
	LV_Modify(6, "Col3", TransformState(DefaultCapsLockState,SubStr(OutputVar, 1, 1)))
}

TransformState(String,State) {
	Loop, parse, String, |
	    If (State+1=A_Index)
			Return A_LoopField
	Return State
}

TransformStateReverse(String,State) {
	Loop, parse, String, |
	    If (State=A_LoopField)
			Return A_Index-1
	Return State
}

getIndexDropDownList(Str,objStr) {
	Loop, parse, Str, |
	{
	    If (A_LoopField=objStr)
	    	pos := A_Index
	}
	Return pos
}

getListViewData(Section) {
	Loop, % LV_GetCount()
	{
		LV_GetText(OutputVar, A_Index, 1)
		LV_GetText(OutputVar0, A_Index, 2)
		LV_GetText(OutputVar1, A_Index, 3)
		LV_GetText(OutputVar2, A_Index, 4)
		LV_GetText(OutputVar3, A_Index, 5)
		If (Section="自定义窗口组")
			IniWrite_Str .= OutputVar "=" OutputVar0 "=" TransformStateReverse(ListViewKBLState,OutputVar1) "=" Trim(OutputVar2,"|") "=" OutputVar3 "`n"
		Else If (Section="自定义操作")
			IniWrite_Str .= OutputVar "=" groupNameObj[OutputVar0] "=" Trim(OutputVar1,"|") "=" TransformStateReverse(OperationState,OutputVar2) "=" OutputVar3 "`n"
		Else
			IniWrite_Str .= OutputVar "=" OutputVar0 "=" OutputVar1 "=" OutputVar2 "=" OutputVar3 "`n"
	}
	Return Trim(IniWrite_Str,"`n")
}

SetListViewData(Path, Section) {
	LV_ModifyCol(1,"Sort")
	KblWriteIni(Path,Section,getListViewData(Section))
}

AddMenu_KBLWin(id,MenuItem) {
	WinGetTitle title, ahk_id %id%
	WinGet, ExStyle, ExStyle, ahk_id %id%
	if (ExStyle & 0x20 || title = "" || title = "Program Manager")
		Return 0
	WinGetClass class, ahk_id %id%
	If (class = "ApplicationFrameWindow"){
		WinGetText, text, ahk_id %id%
		If (text = "")
		{
			WinGet, style, style, ahk_id %id%
			If !(style = "0xB4CF0000")
				Return 0
		}
	}
	WinGet, IcoPath, ProcessPath, ahk_id %id%
	If StrLen(MenuItem)>56 {
		endPos := InStr(MenuItem, "-",,0,1)
		endPos := endPos=0?-10:endPos
		leastLen := endPos=0?(StrLen(MenuItem)-10):endPos
		If (leastLen<46)
			MenuItem := SubStr(MenuItem,1,leastLen) "..." SubStr(MenuItem,endPos)
		Else
			MenuItem := SubStr(MenuItem,1,20) "..." SubStr(MenuItem,endPos-26)
	}
	Menu, Menu_KBLWin, Add,%MenuItem%, Label_Add_KBLWin
	Try Menu, Menu_KBLWin, Icon,%MenuItem%, %IcoPath%,,32
	Catch
		Menu, Menu_KBLWin, Icon,%MenuItem%,shell32.dll,3,32
	WinMenuObj[MenuItem] := id
	Return 1
}

Label_Add_KBLWin:
	WinId := WinMenuObj[A_ThisMenuItem]
	item_key_val := getINIItem("ahk_id " WinId)
	item := item_key_val[0] "=" item_key_val[1]
	item := KBLWins=""?item:"`n" item
	item_regex := item_key_val[2]
	KBLWinsNew := KBLWins item
	Switch CurrentWin_AddFlag
	{
		Case "vCurrentWin_Add_Cn":KBLWins_hwnd:=KBLWinsCN_hwnd,RemoveFlag:=1
		Case "vCurrentWin_Add_CnEn":KBLWins_hwnd:=KBLWinsCNEN_hwnd,RemoveFlag:=1
		Case "vCurrentWin_Add_En":KBLWins_hwnd:=KBLWinsEN_hwnd,RemoveFlag:=1
		Case "vCurrentWin_Add_Disable_HotKey":KBLWins_hwnd:=DisableHotKey_hwnd,RemoveFlag:=0
		Case "vCurrentWin_Add_Disable_Switch":KBLWins_hwnd:=DisableSwitch_hwnd,RemoveFlag:=0
		Case "vCurrentWin_Add_Disable_TTShow":KBLWins_hwnd:=DisableTTShow_hwnd,RemoveFlag:=0
		Case "vCurrentWin_Add_FocusControl":KBLWins_hwnd:=FocusControl_hwnd,RemoveFlag:=0
	}
	GuiControl,, %KBLWins_hwnd% , %KBLWinsNew%
	WinMenuObj := Object()
	If (RemoveFlag!=1)
		Return
	KBLList := KBLWinsCN_hwnd "," KBLWinsCNEN_hwnd "," KBLWinsEN_hwnd
	Loop, parse, KBLList, `,
	{
	    If (A_LoopField=KBLWins_hwnd)
	    	Continue
	    Else {
	    	GuiControlGet, KBLWins,, %A_LoopField%
	    	RegExStr := IsHasSameRegExStr(KBLWins,item_regex)
	    	KBLWinsNew := RegExReplace(KBLWins, RegExStr)
	    	GuiControl,, %A_LoopField% , %KBLWinsNew%
	    }
	}
Return

Label_Sub_KBLWin:
	KBLWinsNew := StrReplace(KBLWins, "`n" A_ThisMenuItem)
	KBLWinsNew := StrReplace(KBLWinsNew, A_ThisMenuItem "`n")
	KBLWinsNew := StrReplace(KBLWinsNew, A_ThisMenuItem)
	Switch CurrentWin_SubFlag
	{
		Case "vCurrentWin_Sub_Cn":GuiControl,, %KBLWinsCN_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_CnEn":GuiControl,, %KBLWinsCNEN_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_En":GuiControl,, %KBLWinsEN_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_Disable_HotKey":GuiControl,, %DisableHotKey_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_Disable_Switch":GuiControl,, %DisableSwitch_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_Disable_TTShow":GuiControl,, %DisableTTShow_hwnd% , %KBLWinsNew%
		Case "vCurrentWin_Sub_FocusControl":GuiControl,, %FocusControl_hwnd% , %KBLWinsNew%
	}
Return

getLVNewOrder() {
	Loop % LV_GetCount()
	{
	    LV_GetText(Order, A_Index)
	    If (Order!=A_Index)
	    	Return A_Index
	}
	Return Order+1
}

getExeIcoPath(exeName){
	If (exeName!="" && RunAnyEvFullPath!="")
		try IniRead, ExeIcoPath, %RunAnyEvFullPath%, FullPath, %exeName%, %A_Space%
	If (ExeIcoPath=""){
		Switch exeName
		{
			Case "Taskmgr.exe":ExeIcoPath:="C:\Windows\System32\Taskmgr.exe"
			Case "cmd.exe":ExeIcoPath:="C:\Windows\System32\cmd.exe"
			Case "explorer.exe":ExeIcoPath:="C:\Windows\explorer.exe"
		}
	}Else{
		Attributes := DllCall("GetFileAttributes", "str", ExeIcoPath, "uint")
		If (Attributes=4294967295)
			ExeIcoPath := ""
		Else If (Attributes&4194304)
			ExeIcoPath := "imageres.dll,232"
	}
	Return ExeIcoPath
}

Menu_AdvancedConfigEdit_Gui:
	global Advanced_Config_Edit_Hwnd,Advanced_Config_Edit_Hwnd0,Advanced_Config_Edit_Hwnd1,Advanced_Config_Edit_Hwnd2
	global Advanced_Config_Group_Hwnd
	global Advanced_Config_Edit_Text0
	Gui,ConfigEdit:Destroy
	Gui,ConfigEdit:Default
	Gui,ConfigEdit:+Owner55
	Gui,ConfigEdit:Margin,20,20
	Gui,ConfigEdit:Font,,Microsoft YaHei
	Gui,ConfigEdit:Add, GroupBox,xm-10 y+10 w450 h%ConfigEdit_h% HwndAdvanced_Config_Group_Hwnd, %ACvar1%.%A_Space%%Showvar%：%Showvar4%
	If (ConfigEdit_Flag=1){
		Gui,ConfigEdit:Add, Text, Center xm yp+30 w%Text_w%,%Showvar1%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd x+5 yp-2 w350 r2, %ACvar2%
		Gui,ConfigEdit:Add, Text, Center xm yp+50 w%Text_w%, %Showvar2%
		Gui,ConfigEdit:Add, DropDownList, HwndAdvanced_Config_Edit_Hwnd0 x+5 yp-2 w120, %ListViewKBLState%
		GuiControl, Choose, %Advanced_Config_Edit_Hwnd0%, % TransformStateReverse(ListViewKBLState,ACvar3)+1
		Gui,ConfigEdit:Add, Text, Center xm yp+33 w%Text_w%,%Showvar3%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd1 x+5 yp-2 w350 r5, %ACvar4%
		Gui,ConfigEdit:Add, Text, Center xm yp+101 w%Text_w%,说明
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd2 x+5 yp-2 w350 r4 -WantReturn, %ACvar5%
	}Else If (ConfigEdit_Flag=2){
		Gui,ConfigEdit:Add, Text, Center xm yp+30 w%Text_w%, %Showvar1%
		Gui,ConfigEdit:Add, DropDownList, HwndAdvanced_Config_Edit_Hwnd x+5 yp-2 w120, %groupNameList%
		GuiControl, Choose, %Advanced_Config_Edit_Hwnd%, % groupNameObj[ACvar2]+1
		tempVar := SubStr(Showvar2, -2,2)
		If (tempVar="s-")
			tempVar1 := "+default",tempVar2 := ""
		Else
			tempVar2 := "+default",tempVar1 := ""
		Gui, ConfigEdit:Add, Button, %tempVar1% w50 h25 xm+300 yp ggOperation_Flag_HotString, 热字串
		Gui, ConfigEdit:Add, Button, %tempVar2% w50 h25 xm+360 yp ggOperation_Flag_HotKey, 热键
		Gui,ConfigEdit:Add, Text, HwndAdvanced_Config_Edit_Text0 Center xm yp+35 w%Text_w%,%Showvar2%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd0 x+5 yp-2 w350 r3, %ACvar3%
		Gui,ConfigEdit:Add, Text, Center xm yp+69 w%Text_w%,%Showvar3%
		Gui,ConfigEdit:Add, DropDownList, HwndAdvanced_Config_Edit_Hwnd1 x+5 yp-2 w120, %OperationState%
		GuiControl, Choose, %Advanced_Config_Edit_Hwnd1%, % TransformStateReverse(OperationState,ACvar4)+1
		Gui,ConfigEdit:Add, Text, Center xm yp+35 w%Text_w%,说明
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd2 x+5 yp-2 w350 r4 -WantReturn, %ACvar5%
	}Else If (ConfigEdit_Flag=3){
		Gui,ConfigEdit:Add, Button, xm+350 yp-5 vButton11 ggAdvanced_Default, 恢复默认
		Gui,ConfigEdit:Add, Text, Center xm yp+35 w%Text_w%,%Showvar1%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd x+5 yp-2 w350 r2, %ACvar2%
		Gui,ConfigEdit:Add, Text, Center xm yp+50 w%Text_w%, %Showvar2%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd0 x+5 yp-2 w350 r2, %ACvar3%
		GuiControl, Hide, %Advanced_Config_Edit_Hwnd%
		GuiControl, Hide, %Advanced_Config_Edit_Hwnd0%
		Gui,ConfigEdit:Add, Text, Center xm yp-46 w%Text_w%,%Showvar3%
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd1 x+5 yp-2 w350 r5, %ACvar4%
		Gui,ConfigEdit:Add, Text, Center xm yp+105 w%Text_w%,说明
		Gui,ConfigEdit:Add, Edit, HwndAdvanced_Config_Edit_Hwnd2 x+5 yp-2 w350 r5 -WantReturn +ReadOnly, %ACvar5%
	}
	Gui,ConfigEdit:Font
	Gui,ConfigEdit:Add,Button,Default xm+140 y+25 w75 ggSetAdvancedConfig,保存(&S)
	Gui,ConfigEdit:Add,Button,x+20 w75 GgSet_Cancel,取消(&C)
	Gui,ConfigEdit:Show,,%title%
Return

gAdvanced_Config:
	if (A_GuiEvent="DoubleClick" && A_EventInfo>0){
		RunRowNumber := A_EventInfo
		Gui, ListView, %A_GuiControl%
		LV_GetText(ACvar1,RunRowNumber,1)
		LV_GetText(ACvar2,RunRowNumber,2)
		LV_GetText(ACvar3,RunRowNumber,3)
		LV_GetText(ACvar4,RunRowNumber,4)
		LV_GetText(ACvar5,RunRowNumber,5)
		If (A_GuiControl="AdvancedConfig")
			gosub,Label_AdvancedConfig_Var
		Else If (A_GuiControl="ahkGroupWin")
			gosub,Label_ahkGroupWin_Var
		Else If (A_GuiControl="CustomOperation")
			gosub,Label_CustomOperation_Var
		gosub, Menu_AdvancedConfigEdit_Gui
	}
Return

gAdvanced_Default:
	Switch RunRowNumber
	{
		Case 1:tempVar:="..\RunAny\RunAnyConfig.ini"
		Case 2:tempVar:=1
		Case 3:tempVar:="1|全局窗口"
		Case 4:tempVar:="Code.exe"
		Case 5:tempVar:="60|编辑器"
		Case 6:tempVar:=1
		Case 7:tempVar:="2|1"
		Case 8:tempVar:="333434|dfe3e3|02ecfb|ff0000"
		Case 9:tempVar:="KBLAutoSwitch（%权限%）`n%启动时间%`n版本：%版本%`n自动切换统计：%自动切换次数%"
		Case 10:tempVar:=30
	}
	GuiControl,, %Advanced_Config_Edit_Hwnd1%, %tempVar%
Return

gSetAdvancedConfig:
	Gui,55:Default
	GuiControlGet, OutputVar,, %Advanced_Config_Edit_Hwnd%
	GuiControlGet, OutputVar0,, %Advanced_Config_Edit_Hwnd0%
	GuiControlGet, OutputVar1,, %Advanced_Config_Edit_Hwnd1%
	GuiControlGet, OutputVar2,, %Advanced_Config_Edit_Hwnd2%
	OutputVar := StrReplace(OutputVar,"`n"),OutputVar0 := StrReplace(OutputVar0,"`n"),OutputVar2 := StrReplace(OutputVar2,"`n")
	If !(ConfigEdit_Flag=3 && OutputVar="托盘提示内容")
		OutputVar1 := StrReplace(OutputVar1,"`n")
	If (substr(Showvar,1,2)="添加" && ConfigEdit_Flag=1 && !groupNumObj.HasKey(NewOrder) && groupNameObj.HasKey(OutputVar)){
		FocusNum := LVFocusNum(2,OutputVar)
	}Else If (OutputVar!=""){
		If (!LV_GetText(tempVar, RunRowNumber , 1)){
			LV_Add(,RunRowNumber)
			LV_Modify(RunRowNumber, "Col1",NewOrder)
			FocusNum := NewOrder
		}Else
			FocusNum := RunRowNumber
		LV_Modify(RunRowNumber, "Col2",OutputVar)
		GuiControlGet, tempVar ,, %Advanced_Config_Edit_Text0%
		tempVar := SubStr(tempVar, -2,2)
		If (tempVar="s-" || tempVar="k-")
			LV_Modify(RunRowNumber, "Col3", tempVar . OutputVar0)
		Else
			LV_Modify(RunRowNumber, "Col3",OutputVar0)
		LV_Modify(RunRowNumber, "Col4",OutputVar1)
		LV_Modify(RunRowNumber, "Col5",OutputVar2)
	}
	Gui,ConfigEdit:Destroy
	gosub, Label_Update_ListView
	If (ConfigEdit_Flag=1){
		Gui, ListView, ahkGroupWin
	}Else If (ConfigEdit_Flag=2){
		Gui, ListView, CustomOperation
	}Else If (ConfigEdit_Flag=3){
		Gui, ListView, AdvancedConfig
	}
	LV_Modify(FocusNum, "+Focus +Select +Vis")
Return

gSet_Cancel:
	Gui,Destroy
return

gOperation_Flag_HotString:
	GuiControlGet, OutputVar ,, %Advanced_Config_Group_Hwnd%
	GuiControl,, %Advanced_Config_Group_Hwnd%, % StrReplace(OutputVar, "热键", "热字串")
	GuiControl,, %Advanced_Config_Edit_Text0%, 热字串(s-)
Return

gOperation_Flag_HotKey:
	GuiControlGet, OutputVar ,, %Advanced_Config_Group_Hwnd%
	GuiControl,, %Advanced_Config_Group_Hwnd%, % StrReplace(OutputVar, "热字串", "热键")
	GuiControl,, %Advanced_Config_Edit_Text0%, 热键(k-)
Return

LVFocusNum(col,val) {
	Loop % LV_GetCount()
	{
	    LV_GetText(OutputVar, A_Index, col)
	    if (OutputVar=val)
	        Return A_Index
	}
}

Label_ahkGroupWin_Var:
	ConfigEdit_Flag := 1
	ConfigEdit_h := 295
	Text_w := 50
	Showvar := "窗口状态"
	Showvar1 := "窗口组"
	Showvar2 := "状态"
	Showvar3 := "内容"
	Showvar4 := ACvar3 . "：" StrSplit(Trim(ACvar4,"|"), "|").Length() . "： | 分隔"
	title := "高级窗口"
Return

Label_CustomOperation_Var:
	ConfigEdit_Flag := 2
	ConfigEdit_h := 250
	Text_w := 60
	Showvar := "高级操作"
	Showvar1 := "窗口组"
	Showvar2 := SubStr(ACvar3, 1, 2)="s-"?"热字串(s-)":"热键(k-)"
	Showvar3 := "操作"
	Showvar4 := (SubStr(ACvar3, 1, 2)="s-"?"热字串":"热键") . "：" StrSplit(Trim(ACvar3,"|"), "|").Length() . "： | 分隔"
	ACvar3 := SubStr(ACvar3, 3)
	title := "高级窗口"
Return

Label_AdvancedConfig_Var:
	ConfigEdit_Flag := 3
	ConfigEdit_h := 237
	Text_w := 50
	Showvar := ACvar2
	Showvar1 := ""
	Showvar2 := ""
	Showvar3 := A_Space "值"
	Showvar4 := ACvar3
	title := "高级配置"
Return

Label_Update_ListView:
	Gui, ListView, ahkGroupWin
	Custom_Win_Group_temp := getListViewData("自定义窗口组")
	Gui, ListView, CustomOperation
	Custom_Hotstring_temp := getListViewData("自定义操作")
	global groupNameList := "无",groupNameObj := Object(),groupNumObj := Object()
	groupNameObj["无"] := 0
	groupNumObj[0] := "无"
	Loop, parse, Custom_Win_Group_temp, `n, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=")
		groupNameList .= "|" MyVar[2]
		groupNameObj[MyVar[2]] := MyVar[1]
		groupNumObj[MyVar[1]] := MyVar[2]
	}
	ListViewUpdate_Custom_Win_Group(Custom_Win_Group_temp)
	ListViewUpdate_Custom_Hotstring(Custom_Hotstring_temp)
	ListViewUpdate_Custom_Advanced_Config()
Return

TarHotFun:
	TarHotFunFlag := 2
	TarHotVal := A_ThisHotkey
	If (SubStr(TarHotVal, 1, 6)=":*XB0:"){
		TarHotVal := SubStr(TarHotVal, 7)
		TarHotFunFlag := 1
	}
	Switch % TarFunList[TarHotVal]
	{
		Case 1: Gosub, Set_Chinese
		Case 2: Gosub, Set_ChineseEnglish
		Case 3: Gosub, Set_English
		Case 4: Gosub, Toggle_CN_CNEN
		Case 5: Gosub, Toggle_CN_EN
		Case 6: Gosub, Reset_KBL
	}
	TarHotFunFlag := 0
Return

KblCustomContext(Group, Key:="") {
	Return WinActive("ahk_group " Group) && !WinActive("ahk_group DisableHotKeyAppList_ahk_group")
}

KblCustomAction(Action, Key:="") {
	setKBLlLayout(Action-1)
}

BoundHotkey(Key, Action) {
	Labels := ["Set_Chinese","Set_ChineseEnglish","Set_English","Toggle_CN_CNEN","Toggle_CN_EN","Reset_KBL"]
	If (Action<1 || Action>6)
		Return
	If (SubStr(Key,-2)=" Up") {
		Down := SubStr(Key,1,StrLen(Key)-3)
		Hotkey, %Down%, ImeTapPress
	}
	Hotkey, %Key%, % Labels[Action]
}

ImeTapPress:
	RememberImeTap()
Return

Label_Click_showSwitch:
	If (A_Cursor!="IBeam") {
		If (ImeNow()-LastAutomaticTip>140)
			SetTimer, Label_Hide_All, -100
		Return
	}
	MouseGetPos,,, ClickWindow
	If WinActive("ahk_group Left_Mouse_ShowKBL_Up_WinGroup")
		KeyWait, LButton
	SetTimer, KblClickShow, % OSVersion<=7 ? -100 : -25
Return

KblClickShow() {
	global ClickWindow
	If (ClickWindow && ClickWindow=DllCall("GetForegroundWindow","Ptr"))
		showSwitch(,,1)
}

monitorChange(ByRef wParam,ByRef lParam) {
    SetTimer, Menu_Reload, -1000
}

getDisplayPos(X=0, Y=0, W=0, H=0) {
	WinGetPos, WinX, WinY, , , A
	MonitorNum := getMonitorNum(WinX,WinY)
	SysGet, Mon, MonitorWorkArea, MonitorNum
	MonWidth := MonRight-MonLeft
	MonHeight := MonBottom-MonTop
	X := MonLeft+MonWidth*X*0.01
	Y := MonTop+MonHeight*Y*0.01
	X := Max(MonLeft,Min(X,MonRight-W-10))
	Y := Max(MonTop,Min(Y,MonBottom-H-10))
	return {x:X, y:Y}
}

getMonitorNum(X,Y) {
    Loop,% MonitorAreaObjects.Length()
    {
        If (X>=MonitorAreaObjects[A_Index][1] && X<MonitorAreaObjects[A_Index][3] && Y>=MonitorAreaObjects[A_Index][2] && Y<MonitorAreaObjects[A_Index][4])
	Return A_Index
    }
    Return 1
}

Add_To_Cn:
	AddToKBLWin("中文窗口","中文窗口,英文窗口,英文输入法窗口")
Return

Add_To_CnEn:
	AddToKBLWin("英文窗口","中文窗口,英文窗口,英文输入法窗口")
Return

Add_To_En:
	AddToKBLWin("英文输入法窗口","中文窗口,英文窗口,英文输入法窗口")
Return

Remove_From_All:
	AddToKBLWin("","中文窗口,英文窗口,英文输入法窗口")
Return

Set_Chinese:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(0)
Return

Set_ChineseEnglish:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(1)
Return

Set_English:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(2)
Return

Toggle_CN_CNEN:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(3)
Return

Toggle_CN_EN:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(4)
Return

Display_KBL:
	showSwitch(,,1)
Return

Reset_KBL:
	Critical, 20
	If IsImeTapHotkey()
		setKBLlLayout(5)
Return

Stop_KBLAS:
	Suspend, Permit
	Gosub, Menu_Stop
Return

Get_KeyBoard:
	Target := CaptureImeTarget()
	Observed := ReadImeState(Target)
	If (!Observed.Lang)
		Return
	InputLocaleID := Format("{1:#x}", Observed.Lang)
	Raw := Observed.HKL & 0xFFFFFFFF
	RawHKL := Format("{1:#x}", Raw)
	Clipboard := Raw=0x08040804 || Raw=0x04090409 ? InputLocaleID : RawHKL
	MsgBox, 语言 ID：%InputLocaleID%`n原始 HKL：%RawHKL%`n`n已按原版规则复制布局号
Return

getINIItem(TarWin:="") {
	Prev_DetectHiddenWindows := A_DetectHiddenWindows
	DetectHiddenWindows off
	item_key_val := Object()
	TarWin := TarWin=""?"A":TarWin
	WinGet, ahk_value, ProcessName, %TarWin%
	If (ahk_value = "taskmgr.exe"){
		item_key := "任务管理器"
		item_val = ahk_exe taskmgr.exe
		item_regex := item_val
	}Else If (ahk_value = "explorer.exe"){
		WinGetClass, ahk_value, %TarWin%
		If (ahk_value="CabinetWClass")
			item_key := "文件资源管理器"
		Else
			item_key := SubStr(ahk_value, 1, StrLen(ahk_value))
		item_val = ahk_class %ahk_value% ahk_exe explorer.exe
		item_regex := item_val
	}Else If (ahk_value = "ApplicationFrameHost.exe"){
		WinGetTitle uwp_title, %TarWin%
		startPos := InStr(uwp_title,"-",,0)+1
		item_key := SubStr(uwp_title, startPos)
		item_val = uwp %item_key%
		item_regex := item_val
	}Else{
		item_key := SubStr(ahk_value, 1, StrLen(ahk_value)-4)
		item_val = ahk_exe %ahk_value%
		item_regex := item_val "-|-" ahk_value
	}
	item_key_val[0] := item_key
	item_key_val[1] := item_val
	item_key_val[2] := item_regex
	DetectHiddenWindows %Prev_DetectHiddenWindows%
	Return item_key_val
}

IsHasSameRegExStr(Content,Value) {
	RegExStr:=""
	Loop, parse, Content, `n, `r
	{
		If (euqalPos := InStr(A_LoopField, "=")){
			ReadyKey := SubStr(A_LoopField,1,euqalPos-1)
			ReadyValue := SubStr(A_LoopField,euqalPos+1)
		}Else{
			ReadyKey := ""
			ReadyValue := A_LoopField
		}
		word_array := StrSplit(Value, "-|-")
		For K, V in word_array {
			If (ReadyValue=V)
				RegExStr .= "|\n" A_LoopField "|" A_LoopField "\n|" A_LoopField
		}
	}
	RegExStr := Trim(RegExStr,"|")
	return RegExStr=""?RegExStr:"(" RegExStr ")"
}

GetRealItem_key(Section,item_key) {
	original_item_key := item_key
	Loop
	{
		IniRead, res, %INI%, %Section%, %item_key%
		If (res!="ERROR"){
			item_key := original_item_key "_重名" A_Index
		}Else{
			Return item_key
		}
	}
}

AddToKBLWin(KBLName,KBLList,TarWin:="") {
	Critical, 30
	Item := getINIItem(TarWin)
	If (Item[0]="")
		Return
	Stage := 0
	Try {
		Stage := KblBeginIni()
		For _, Section in StrSplit(KBLList,",") {
			IniRead, Old, % Stage.Path, %Section%
			Found := IsHasSameRegExStr(Old,Item[2])
			If (Section=KBLName) {
				If (!Found)
					KblWriteIni(Stage.Path,Section,Item[1],GetRealItem_key(Section,Item[0]))
			} Else If (Found) {
				Text := ""
				Loop, Parse, Old, `n, `r
					If !IsHasSameRegExStr(A_LoopField,Item[2])
						Text .= A_LoopField "`n"
				KblWriteIni(Stage.Path,Section,Trim(Text,"`n"))
			}
		}
		If (KblCommitIni(Stage)!=Stage.Stamp)
			SetTimer, Menu_Reload, -350
		showToolTip(KBLName="" ? "已从输入法窗口组移除。" : "窗口已归入「" KBLName "」。", State_ShowTime)
	} Catch Error {
		showToolTip(Error.Message, 2400)
	} Finally {
		KblDiscardIni(Stage)
	}
}

Label_ReadCustomKBLWinGroup:
	Loop, parse, Custom_Win_Group, `n, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=")
		groupName := MyVar[2]
		groupState := MyVar[3]
		Switch groupState
		{
			Case 1:Custom_Win_Group_Cn .= "`n-" groupName
			Case 2:Custom_Win_Group_CnEn .= "`n-" groupName
			Case 3:Custom_Win_Group_En .= "`n-" groupName
		}
		Custom_Win_Group_Cn := Trim(Custom_Win_Group_Cn," `t`n")
		Custom_Win_Group_CnEn := Trim(Custom_Win_Group_CnEn," `t`n")
		Custom_Win_Group_En := Trim(Custom_Win_Group_En," `t`n")
	}
Return

Label_ReadExistIcoStyles:
	global ExistIcoStyles := ""
	Loop Files, %A_ScriptDir%\Icos\*, D
		ExistIcoStyles := ExistIcoStyles "|" A_LoopFileName
	if (!InStr(ExistIcoStyles "|", "|" Tray_Display_Style "|"))
		Tray_Display_Style := StrSplit(ExistIcoStyles,"|")[2]
	ExistIcoStyles := Trim(ExistIcoStyles,"|")
Return

Label_ReadExistCurStyles:
	global ExistCurStyles := ""
	Loop Files, %A_ScriptDir%\Curs\*, D
		ExistCurStyles := ExistCurStyles "|" A_LoopFileName
	if (!InStr(ExistCurStyles "|", "|" Cur_Launch_Style "|"))
		Cur_Launch_Style := StrSplit(ExistCurStyles,"|")[2]
	ExistCurStyles := Trim(ExistCurStyles,"|")
Return

Label_ReadExistEXEIcos:
	global RunAnyEvFullPath := ""
	If !InStr(Open_Ext, "RunAnyConfig.ini")
		Return
	IniRead, RunAEvFullPathIniDir, % GetAbsPath(Open_Ext), Config, RunAEvFullPathIniDir, %A_Space%
		If (RunAEvFullPathIniDir="")
			RunAnyEvFullPath := A_AppData "\RunAny\RunAnyEvFullPath.ini"
		Else
			RunAnyEvFullPath := GetAbsPath(RunAEvFullPathIniDir) "\RunAnyEvFullPath.ini"
		If (!FileExist(RunAnyEvFullPath))
			RunAnyEvFullPath := ""
Return

Receive_WM_COPYDATA(wParam, lParam, Msg, Hwnd) {
	If (Hwnd!=A_ScriptHwnd || !lParam)
		Return 0
	Size := NumGet(lParam+A_PtrSize, "UInt"), Address := NumGet(lParam+2*A_PtrSize, "Ptr")
	If (!Address || Size<4 || Size>256 || Mod(Size,2) || NumGet(Address+Size-2,"UShort")!=0)
		Return 0
	Action := StrGet(Address, (Size//2)-1, "UTF-16")
	Return Remote_Dyna_Run(Action)
}

Remote_Dyna_Run(Action) {
	If !RegExMatch(Action,"i)^(Set_Chinese|Set_ChineseEnglish|Set_English|Toggle_CN_CNEN|Toggle_CN_EN|Display_KBL|Reset_KBL|Stop_KBLAS|Get_KeyBoard|Add_To_Cn|Add_To_CnEn|Add_To_En|Remove_From_All|Menu_Stop|Menu_Reload|Menu_Exit|Label_KBLState_Detect|Label_Shell_KBLSwitch|Label_SetTimer_ResetKBL)$")
		Return 0
	If (Action="Label_Shell_KBLSwitch" || Action="Label_SetTimer_ResetKBL")
		Action := "Reset_KBL"
	Gosub, %Action%
	Return 1
}

Send_WM_COPYDATA(ByRef StringToSend, ByRef TargetScriptTitle, wParam:=0) {
    VarSetCapacity(CopyDataStruct, 3*A_PtrSize, 0)

    SizeInBytes := (StrLen(StringToSend) + 1) * (A_IsUnicode ? 2 : 1)
    NumPut(SizeInBytes, CopyDataStruct, A_PtrSize)
    NumPut(&StringToSend, CopyDataStruct, 2*A_PtrSize)
    Prev_DetectHiddenWindows := A_DetectHiddenWindows
    Prev_TitleMatchMode := A_TitleMatchMode
    DetectHiddenWindows On
    SetTitleMatchMode 2
    TimeOutTime := 4000

    SendMessage, 0x004A, %wParam%, &CopyDataStruct,, %TargetScriptTitle%
    DetectHiddenWindows %Prev_DetectHiddenWindows%
    SetTitleMatchMode %Prev_TitleMatchMode%
    return ErrorLevel
}

FilePathRun(FilePath) {
	FileGetAttrib, Attributes, %FilePath%
	If InStr(Attributes, "D")
		FileExt := "folder"
	Else{
		SplitPath, FilePath,,, FileExt
		If (FileExt="")
			FileExt := SubStr(FilePath,InStr(FilePath, ".",,0))
		If (FileExt="lnk"){
			FileGetShortcut, %FilePath%, FilePath
			SplitPath, FilePath,,, FileExt
			If (FileExt="")
				FileExt := SubStr(FilePath,InStr(FilePath, ".",,0))
		}
	}
	FilePathOpenExe := openExtRunList[FileExt]
	FilePathOpenExe_Parm := openExtRunList_Parm[FileExt]
	try
		Run, %FilePathOpenExe% %FilePathOpenExe_Parm% "%FilePath%"
	Catch{
		Try
			Run, "%FilePath%"
		Catch
			Run, "%A_ScriptDir%"
	}
}

ReadExtRunList(Open_Ext,openExtList:="") {
	openExtListObj := Object()
	Loop, parse, openExtList, |
	    openExtListObj[A_LoopField]:=1
	if (openExtListObj.Count()=0)
        openExtListObj := 0
    Open_Ext_Abs := GetAbsPath(Open_Ext)
    SplitPath, Open_Ext_Abs, OutFileName
    If (OutFileName="RunAnyConfig.ini")
        ReadExtRunList_RA(Open_Ext_Abs,openExtListObj)
    Return openExtRunList.Count()
}

ReadExtRunList_RA(openExtConfig,openExtListObj) {
    IniRead, openExtVar, %openExtConfig%, OpenExt
    openExtVar := StrReplace(openExtVar, "`%A_ScriptDir`%", "`%A_WorkingDir`%")
    SplitPath, openExtConfig, OutFileName, OutDir
    WorkingDirOld := A_WorkingDir
    SetWorkingDir, %OutDir%
    Loop, parse, openExtVar, `n, `r
    {
        File_Open_Exe_Parm := ""
        itemList := StrSplit(A_LoopField,"=",,2)
        File_Open_Exe := itemList[1]
        File_Open_Exe_Parm_Pos := InStr(File_Open_Exe, ".exe ")
        If (File_Open_Exe_Parm_Pos!=0){
            File_Open_Exe_Parm := SubStr(File_Open_Exe, File_Open_Exe_Parm_Pos+5)
            File_Open_Exe := SubStr(File_Open_Exe, 1, File_Open_Exe_Parm_Pos+3)
        }
        File_Open_Exe := GetOpenExe(File_Open_Exe,openExtConfig)
        If (File_Open_Exe!=""){
            Loop, parse,% itemList[2], %A_Space%
            {
	if (openExtListObj!=0 && openExtListObj.Count()=0)
		Break
                extLoopField:=RegExReplace(A_LoopField,"^\.","")
                If(extLoopField="http" or extLoopField="https" or extLoopField="www" or extLoopField="ftp")
                    extLoopField := "html"
                if (openExtListObj=0 || openExtListObj.HasKey(extLoopField)){
	openExtRunList[extLoopField] := File_Open_Exe
	openExtRunList_Parm[extLoopField] := File_Open_Exe_Parm
	openExtListObj.Delete(extLoopField)
                }
            }
        }
    }
    SetWorkingDir %WorkingDirOld%
    WorkingDirOld := A_WorkingDir
}

GetOpenExe(Open_Exe,RunAnyConfigPath) {
    IniRead, RunAEvFullPathIniDir, %RunAnyConfigPath%, Config, RunAEvFullPathIniDir, %A_Space%
    If (RunAEvFullPathIniDir="")
        RunAnyEvFullPath := A_AppData "\RunAny\RunAnyEvFullPath.ini"
    Else{
        Transform, RunAnyEvFullPath, Deref, % RunAEvFullPathIniDir
        RunAnyEvFullPath := RunAnyEvFullPath "\RunAnyEvFullPath.ini"
    }
    If (Open_Exe="")
        Return Open_Exe
    Open_Exe_Abs := GetAbsPath(Open_Exe)
    If !FileExist(Open_Exe_Abs)
        IniRead, Open_Exe, %RunAnyEvFullPath%, FullPath, %Open_Exe%, %Open_Exe%
    Else
        Open_Exe := Open_Exe_Abs
    Return Open_Exe
}

GetAbsPath(filePath) {
    Transform, filePath, Deref, %filePath%
    SplitPath, filePath, OutFileName, OutDir
    WorkingDirOld := A_WorkingDir
    SetWorkingDir, %OutDir%
    filePath := A_WorkingDir "\" OutFileName
    SetWorkingDir %WorkingDirOld%
    WorkingDirOld := A_WorkingDir
    Return filePath
}

GetCaret(Byref CaretX="", Byref CaretY="") {
	static init
	CoordMode, Caret, Screen
	Loop 2
	{
		CaretX:=A_CaretX, CaretY:=A_CaretY
		If (CaretX or CaretY)
			Break
		Else
			Sleep 10
	}
	If WinActive("ahk_group GetCaretSleep_ahk_group") {
		LoopCount := 10
	}Else
		LoopCount := 1
	if (!CaretX or !CaretY){
		Loop %LoopCount%
		{
			Try {
				if (!init)
					init:=DllCall("GetProcAddress", "Ptr", DllCall("LoadLibrary", "Str", "oleacc", "Ptr"), "AStr", "AccessibleObjectFromWindow", "Ptr")
				VarSetCapacity(IID,16), idObject:=OBJID_CARET:=0xFFFFFFF8
				, NumPut(idObject==0xFFFFFFF0?0x0000000000020400:0x11CF3C3D618736E0, IID, "Int64")
				, NumPut(idObject==0xFFFFFFF0?0x46000000000000C0:0x719B3800AA000C81, IID, 8, "Int64")
				if DllCall(init, "Ptr",WinExist("A"), "UInt",idObject, "Ptr",&IID, "Ptr*",pacc)=0 {
					Acc:=ComObject(9,pacc,1), ObjAddRef(pacc)
					, Acc.accLocation(ComObj(0x4003,&x:=0), ComObj(0x4003,&y:=0)
					, ComObj(0x4003,&w:=0), ComObj(0x4003,&h:=0), ChildId:=0)
					, CaretX:=NumGet(x,0,"int"), CaretY:=NumGet(y,0,"int"),ObjRelease(pacc)
				}
			}
			If (CaretX or CaretY)
				Break
			Else
				Sleep 20
		}
	}
	return {x:CaretX, y:CaretY}
}

getINISwitchWindows(INIVar:="",groupName:="",Delimiters:="`n") {
	Loop, parse, INIVar, %Delimiters%, `r
	{
		MyVar := StrSplit(Trim(A_LoopField), "=",,2)
		MyVar_Key := MyVar[1]
		MyVar_Val := MyVar[2]
		If (MyVar_Key="")
			continue
		If (MyVar_Val="")
			MyVar_Val := MyVar_Key
		prefix := SubStr(MyVar_Val, 1, 4)
		If (MyVar_Val="AllGlobalWin")
			GroupAdd, %groupName%
		Else If (groupNameObj.HasKey(MyVar_Val))
			GroupAdd, %groupName%, ahk_group%A_Space%%MyVar_Val%
		Else If (prefix="uwp "){
			uwp_app := SubStr(MyVar_Val, 5)
			GroupAdd, %groupName%, ahk_exe ApplicationFrameHost.exe, %uwp_app%
			GroupAdd, %groupName%, %uwp_app%
		}Else If (!InStr(MyVar_Val, A_Space) && SubStr(MyVar_Val, -3)=".exe")
	    	GroupAdd, %groupName%, ahk_exe %MyVar_Val%
	    Else
	    	GroupAdd, %groupName%, %MyVar_Val%
	}
}

showToolTip(Msg="", ShowTime=1000) {
	ToolTip, %Msg%
	SetTimer, Timer_Remove_ToolTip, % -Max(1,ShowTime)
	Return

	Timer_Remove_ToolTip:
		SetTimer, Timer_Remove_ToolTip, Off
		ToolTip
	Return
}

getCurPath(Cur_Style:="",CurSize:=1080,CurName:="") {
	If (!CurSize)
		CurPath := A_ScriptDir "\Curs\" Cur_Style "\" CurName
	Else
		CurPath := A_ScriptDir "\Curs\" Cur_Style "\" CurSize "\" CurName
	if FileExist(CurPath ".ani")
	CurPath := CurPath ".ani"
    Else
	CurPath := CurPath ".cur"
    Return CurPath
}

; 命令行和实例生命周期。只有获得交接凭证的子进程才会初始化常驻功能。
KblDispatch() {
	global KblLife, APPVersion, INI, Launch_Admin
	Count := A_Args.Length()
	Arg := Count ? A_Args[1] : ""
	If (Count=1 && (Arg="-v" || Arg="--version")) {
		KblPrint(APPVersion)
		ExitApp, 0
	}
	If (Count=1 && (Arg="-h" || Arg="--help")) {
		KblPrint("KBLAutoSwitch " APPVersion "`n无参数：启动或重启`n--start：确保运行`n-r, --restart：重启`n-q, --quit：退出`n-s, --status：查询`n-v, --version：版本`n-h, --help：帮助`n退出码：0 成功；1 无实例；2 参数错误；3 转场忙；4 控制失败；5 超时。")
		ExitApp, 0
	}
	If (Arg="--_apply-update" && Count=1) {
		KblApplyUpdate()
		ExitApp, 4
	}
	Try {
		KblLife := KblLifeContext(A_ScriptFullPath)
		If (Arg="--_resident" && Count=3) {
			KblAcceptTicket(A_Args[2], A_Args[3])
			KblPrepareIni()
			Return
		}
		If (Count>1 || (Count && !RegExMatch(Arg,"i)^(--start|-r|--restart|-q|--quit|-s|--status)$")))
			Throw Exception("无效参数；请用 --help 查看。", -1, 2)
		Running := KblFindInstance(KblLife)
		If (Arg="-s" || Arg="--status") {
			If (Running) {
				KblPrint("running pid=" Running.Pid)
				ExitApp, 0
			}
			KblPrint("not running (no ready instance)")
			ExitApp, 1
		}
		If (Arg="--start" && Running)
			ExitApp, 0
		Quit := Arg="-q" || Arg="--quit"
		WantAdmin := !Quit && KblAdminSetting()
		If (WantAdmin && !A_IsAdmin) {
			If (Arg="-r" || Arg="--restart")
				Throw Exception("配置要求管理员权限；请以同等级权限运行重启命令。", -1, 4)
			RunWait, % "*RunAs " KblCommand(KblLife.Path, ArgsQuote(Arg)), %A_ScriptDir%, UseErrorLevel
			If (ErrorLevel!="ERROR")
				ExitApp, %ErrorLevel%
			If (Arg!="")
				Throw Exception("未能以管理员权限启动。", -1, 4)
			MsgBox, 49, KBLAutoSwitch, 管理员启动未完成。是否以普通权限继续？`n管理员窗口中的输入法切换可能受限。
			IfMsgBox, Cancel
				ExitApp, 4
		}
		KblLife.Gate := KblAcquire(KblLife.Key ".transition", 0, 3)
		If (Arg!="--start" || !KblFindInstance(KblLife)) {
			KblStopInstance(KblLife)
			If (!Quit)
				KblStartResident(KblLife)
		}
		KblRelease(KblLife.Gate)
		ExitApp, 0
	} Catch Error {
		Code := Error.Extra>=2 && Error.Extra<=5 ? Error.Extra : 4
		KblPrint(Error.Message, 1)
		ExitApp, %Code%
	}
}

KblLifeContext(Path) {
	Path := KblCanonicalPath(Path)
	StringLower, Identity, Path
	Key := "KBLAutoSwitch.Lifecycle." KblSha256(&Identity, StrLen(Identity)*2)
	Message := DllCall("RegisterWindowMessageW", "WStr", Key ".Quit", "UInt")
	If (!Message)
		Throw Exception("无法注册实例控制消息。", -1, 4)
	Return {Path:Path, Key:Key, Message:Message, StopMs:8000, StartMs:15000}
}

KblCanonicalPath(Path) {
	File := DllCall("CreateFileW", "WStr", Path, "UInt", 0, "UInt", 7, "Ptr", 0, "UInt", 3, "UInt", 0, "Ptr", 0, "Ptr")
	If (File!=-1) {
		VarSetCapacity(Buf, 65536, 0)
		Len := DllCall("GetFinalPathNameByHandleW", "Ptr", File, "Ptr", &Buf, "UInt", 32768, "UInt", 0, "UInt")
		DllCall("CloseHandle", "Ptr", File)
		If (Len>0 && Len<32768) {
			Name := StrGet(&Buf, Len, "UTF-16")
			If (SubStr(Name,1,8)="\\?\UNC\")
				Return "\\" SubStr(Name,9)
			If (SubStr(Name,1,4)="\\?\")
				Return SubStr(Name,5)
		}
	}
	Return Path
}

KblAcquire(Name, Ms:=0, BusyCode:=5) {
	Lock := DllCall("CreateMutexW", "Ptr", 0, "Int", 0, "WStr", "Local\" Name, "Ptr")
	If (!Lock)
		Throw Exception("无法打开实例锁：" A_LastError, -1, 4)
	Result := DllCall("WaitForSingleObject", "Ptr", Lock, "UInt", Ms, "UInt")
	If (Result=0 || Result=0x80)
		Return Lock
	Error := A_LastError
	DllCall("CloseHandle", "Ptr", Lock)
	Throw Exception(Result=0x102 ? "实例转场忙或等待超时。" : "无法获取实例锁：" Error, -1, Result=0x102 ? BusyCode : 4)
}

KblRelease(Lock) {
	DllCall("ReleaseMutex", "Ptr", Lock)
	DllCall("CloseHandle", "Ptr", Lock)
}

KblFindInstance(Life, ExpectedPid:=0) {
	Hwnd := 0
	While (Hwnd := DllCall("FindWindowExW", "Ptr", 0, "Ptr", Hwnd, "WStr", "AutoHotkey", "Ptr", 0, "Ptr")) {
		If !DllCall("GetPropW", "Ptr", Hwnd, "WStr", Life.Key, "Ptr")
			Continue
		DllCall("GetWindowThreadProcessId", "Ptr", Hwnd, "UInt*", Pid, "UInt")
		If (Pid && (!ExpectedPid || Pid=ExpectedPid))
			Return {Hwnd:Hwnd, Pid:Pid}
	}
	Return 0
}

KblStopInstance(Life) {
	Old := KblFindInstance(Life)
	If (IsObject(Old)) {
		Proc := DllCall("OpenProcess", "UInt", 0x100000, "Int", 0, "UInt", Old.Pid, "Ptr")
		If (!Proc && A_LastError!=87)
			Throw Exception("无法打开旧实例 pid=" Old.Pid "，请核对权限。", -1, 4)
		If (Proc) {
			Try {
				Check := KblFindInstance(Life, Old.Pid)
				If (IsObject(Check)) {
					Tick := DllCall("GetTickCount", "UInt")
					OK := DllCall("PostMessageW", "Ptr", Check.Hwnd, "UInt", Life.Message, "UPtr", 1, "UPtr", Tick)
					If (!OK && A_LastError!=1400)
						Throw Exception("旧实例未接受退出请求：" A_LastError, -1, 4)
				}
				Status := DllCall("WaitForSingleObject", "Ptr", Proc, "UInt", Life.StopMs, "UInt")
				If (Status!=0)
					Throw Exception("旧实例未退出 pid=" Old.Pid, -1, Status=0x102 ? 5 : 4)
			} Finally {
				DllCall("CloseHandle", "Ptr", Proc)
			}
		}
	}
	; 特殊情况：进程正在退出而窗口已销毁，仍必须等常驻锁释放。
	KblRelease(KblAcquire(Life.Key ".resident", Life.StopMs))
}

KblStartResident(Life) {
	Token := KblNonce()
	Event := DllCall("CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "WStr", "Local\" Life.Key ".start." Token, "Ptr")
	If (!Event)
		Throw Exception("无法创建启动就绪事件。", -1, 4)
	Cancel := DllCall("CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "WStr", "Local\" Life.Key ".cancel." Token, "Ptr")
	If (!Cancel) {
		DllCall("CloseHandle", "Ptr", Event)
		Throw Exception("无法创建启动取消事件。", -1, 4)
	}
	Proc := 0, Complete := 0
	Try {
		Cmd := KblCommand(Life.Path, "--_resident " Token " " KblPid())
		SplitPath, % Life.Path,, Dir
		Run, %Cmd%, %Dir%, UseErrorLevel, Pid
		If (ErrorLevel="ERROR" || !Pid)
			Throw Exception("无法启动新实例：" A_LastError, -1, 4)
		Proc := DllCall("OpenProcess", "UInt", 0x100000, "Int", 0, "UInt", Pid, "Ptr")
		If (!Proc)
			Throw Exception("新实例在初始化前已退出。", -1, 4)
		VarSetCapacity(Handles, A_PtrSize*2, 0)
		NumPut(Event, Handles, 0, "Ptr"), NumPut(Proc, Handles, A_PtrSize, "Ptr")
		Result := DllCall("WaitForMultipleObjects", "UInt", 2, "Ptr", &Handles, "Int", 0, "UInt", Life.StartMs, "UInt")
		If (Result=0 && KblFindInstance(Life, Pid) && DllCall("WaitForSingleObject", "Ptr", Proc, "UInt", 0, "UInt")=0x102) {
			Complete := 1
			Return Pid
		}
		Throw Exception(Result=0x102 ? "新实例未在期限内报告就绪。" : "新实例初始化失败。", -1, Result=0x102 ? 5 : 4)
	} Finally {
		If (!Complete && Proc) {
			DllCall("SetEvent", "Ptr", Cancel)
			DllCall("WaitForSingleObject", "Ptr", Proc, "UInt", 600, "UInt")
		}
		If (Proc)
			DllCall("CloseHandle", "Ptr", Proc)
		DllCall("CloseHandle", "Ptr", Event), DllCall("CloseHandle", "Ptr", Cancel)
	}
}

KblAcceptTicket(Token, Pid) {
	global KblLife
	If (!RegExMatch(Token,"i)^[a-f0-9]{32}$") || !RegExMatch(Pid,"^[1-9]\d{0,9}$"))
		Throw Exception("无效启动凭证。", -1, 2)
	KblLife.Event := DllCall("OpenEventW", "UInt", 2, "Int", 0, "WStr", "Local\" KblLife.Key ".start." Token, "Ptr")
	KblLife.Cancel := DllCall("OpenEventW", "UInt", 0x100000, "Int", 0, "WStr", "Local\" KblLife.Key ".cancel." Token, "Ptr")
	KblLife.Parent := DllCall("OpenProcess", "UInt", 0x100000, "Int", 0, "UInt", Pid, "Ptr")
	If (!KblLife.Event || !KblStartupControllerAlive())
		Throw Exception("启动控制端已退出或不存在。", -1, 4)
	KblLife.Resident := KblAcquire(KblLife.Key ".resident", 0, 3)
}

KblStartupControllerAlive() {
	global KblLife
	Return KblLife.Parent && KblLife.Cancel && DllCall("WaitForSingleObject", "Ptr", KblLife.Parent, "UInt", 0, "UInt")=0x102
		&& DllCall("WaitForSingleObject", "Ptr", KblLife.Cancel, "UInt", 0, "UInt")=0x102
}

KblPublishReady() {
	global KblLife, KblReady
	OnMessage(KblLife.Message, "KblOnQuit")
	If (KblStartupControllerAlive() && DllCall("SetPropW", "Ptr", A_ScriptHwnd, "WStr", KblLife.Key, "Ptr", 1)) {
		KblReady := 1
		If (KblStartupControllerAlive() && DllCall("SetEvent", "Ptr", KblLife.Event)) {
			DllCall("CloseHandle", "Ptr", KblLife.Parent), DllCall("CloseHandle", "Ptr", KblLife.Event)
			DllCall("CloseHandle", "Ptr", KblLife.Cancel)
			KblLife.Parent := 0, KblLife.Event := 0, KblLife.Cancel := 0
			Return
		}
	}
	ExitApp, 4
}

KblOnQuit(Action, SentAt, Msg, Hwnd) {
	global KblLife
	If (Hwnd=A_ScriptHwnd && Action=1 && ((DllCall("GetTickCount", "UInt")-SentAt) & 0xFFFFFFFF)<KblLife.StopMs)
		ExitApp, 0
	Return 0
}

KblRestartFromTray() {
	global KblRestartAfter, KblUpdater
	If (IsObject(KblUpdater) && KblUpdater.State="installing")
		Return
	If (ImeNow()<KblRestartAfter)
		Return
	KblRestartAfter := ImeNow()+3000
	; 无参数与手动启动同义，也适用刚刚修改过的管理员设置。
	Run, % KblCommand(A_ScriptFullPath), %A_ScriptDir%, UseErrorLevel
	If (ErrorLevel="ERROR")
		KblPrint("无法启动重启程序：" A_LastError, 1)
}

KblCommand(Path, Args:="") {
	SplitPath, Path,,, Ext
	Prefix := Ext="ahk" ? ArgsQuote(A_AhkPath) " /ErrorStdOut " : ""
	Return Prefix ArgsQuote(Path) (Args="" ? "" : " " Args)
}

ArgsQuote(Value) {
	Return Value="" ? "" : Chr(34) Value Chr(34)
}

KblPid() {
	Return DllCall("GetCurrentProcessId", "UInt")
}

KblNonce() {
	VarSetCapacity(Guid, 16, 0)
	If DllCall("ole32\CoCreateGuid", "Ptr", &Guid, "Int")
		Throw Exception("无法创建临时操作标识。")
	Token := ""
	Loop, 16
		Token .= Format("{:02x}", NumGet(Guid,A_Index-1,"UChar"))
	Return Token
}

KblSha256(Address, Bytes) {
	Size := 32, VarSetCapacity(Digest, Size, 0)
	If !DllCall("Crypt32\CryptHashCertificate2", "WStr", "SHA256", "UInt", 0, "Ptr", 0, "Ptr", Address, "UInt", Bytes, "Ptr", &Digest, "UInt*", Size)
		Throw Exception("无法计算 SHA-256。")
	Key := ""
	Loop, %Size%
		Key .= Format("{:02x}", NumGet(Digest, A_Index-1, "UChar"))
	Return Key
}

KblPrint(Message, Error:=0) {
	Try FileAppend, % Message "`n", % Error ? "**" : "*", UTF-8-RAW
}

KblUnhandled(Error) {
	global KblReady
	KblPrint("运行错误（第 " Error.Line " 行）：" Error.Message, 1)
	If (!KblReady)
		ExitApp, 4
	Return 1
}

; 配置继续由 Windows Profile API 读取。可识别的旧编码转换为 UTF-16LE，原字节单独备份。
KblReadFile(Path, ByRef Bytes, Limit) {
	File := FileOpen(Path, "r", "CP0")
	If (!IsObject(File))
		Throw Exception("无法读取文件：" Path)
	Try {
		Len := File.Length
		If (Len<1 || Len>Limit)
			Throw Exception("文件大小无效：" Path)
		VarSetCapacity(Bytes, Len+2, 0)
		File.Pos := 0
		If (File.RawRead(Bytes, Len)!=Len)
			Throw Exception("文件没有读完整：" Path)
		Return Len
	} Finally {
		File.Close()
	}
}

KblDecodeBytes(Ptr, Len, Cp) {
	Chars := DllCall("MultiByteToWideChar", "UInt", Cp, "UInt", 8, "Ptr", Ptr, "Int", Len, "Ptr", 0, "Int", 0, "Int")
	If (!Chars)
		Return ""
	VarSetCapacity(Wide, (Chars+1)*2, 0)
	If !DllCall("MultiByteToWideChar", "UInt", Cp, "UInt", 8, "Ptr", Ptr, "Int", Len, "Ptr", &Wide, "Int", Chars, "Int")
		Return ""
	If (Cp!=65001) {
		VarSetCapacity(Check, Len+1, 0)
		Used := 0
		Count := DllCall("WideCharToMultiByte", "UInt", Cp, "UInt", 0x400, "Ptr", &Wide, "Int", Chars
			, "Ptr", &Check, "Int", Len, "Ptr", 0, "Int*", Used, "Int")
		If (Count!=Len || Used || DllCall("ntdll\RtlCompareMemory", "Ptr", Ptr, "Ptr", &Check, "UPtr", Len, "UPtr")!=Len)
			Return ""
	}
	Text := StrGet(&Wide, Chars, "UTF-16")
	Return StrLen(Text)=Chars ? Text : ""
}

KblIniLooksValid(Text, Legacy:=0) {
	If (Text="" || RegExMatch(Text,"[\x00-\x08\x0B\x0C\x0E-\x1F]"))
		Return 0
	Sections := 0
	Loop, Parse, Text, `n, `r
	{
		Line := Trim(A_LoopField, " `t")
		If (Line="" || SubStr(Line,1,1)=";" || SubStr(Line,1,1)="#")
			Continue
		If RegExMatch(Line,"^\[[^\[\]\r\n]+\]\s*(?:;.*)?$")
			Sections++
		Else If (!Sections || !RegExMatch(Line,"^[^=\[\]]+="))
			Return 0
	}
	Return Sections && (!Legacy || !RegExMatch(Text,"[^\x00-\x7F]")
		|| RegExMatch(Text,"m)(*ANYCRLF)^[ \t]*\[(基本设置|热键设置|高级设置|信息变量|特殊热键|中文窗口|英文窗口)\]"))
}

KblIniDecode(Path) {
	Len := KblReadFile(Path, Bytes, 1048576)
	Hash := KblSha256(&Bytes, Len), Sig := NumGet(Bytes, 0, "UShort")
	If (Sig=0xFEFF || Sig=0xFFFE) {
		If (Len<6 || Mod(Len,2))
			Throw Exception("Unicode INI 已截断；文件未被覆盖。")
		Chars := (Len-2)//2
		If (Sig=0xFFFE) {
			Loop, %Chars% {
				Offset := A_Index*2, Val := NumGet(Bytes, Offset, "UShort")
				NumPut((Val>>8)|((Val&255)<<8), Bytes, Offset, "UShort")
			}
		}
		Text := StrGet(&Bytes+2, Chars, "UTF-16")
		If (StrLen(Text)=Chars && KblIniLooksValid(Text)
			&& DllCall("WideCharToMultiByte", "UInt",65001, "UInt",0x80, "Ptr",&Bytes+2, "Int",Chars, "Ptr",0, "Int",0, "Ptr",0, "Ptr",0, "Int"))
			Return {Text:Text, Hash:Hash, Wide:Sig=0xFEFF}
	} Else If (Sig=0xBBEF && NumGet(Bytes, 2, "UChar")=0xBF) {
		Text := KblDecodeBytes(&Bytes+3, Len-3, 65001)
		If KblIniLooksValid(Text)
			Return {Text:Text, Hash:Hash, Wide:0}
		; 有 BOM 的损坏文件不能回退到 ANSI，否则可能把 PR 产生的混合字节写死。
	} Else {
		Cp := DllCall("GetACP", "UInt"), Choices := Cp!=936 && Cp!=65001 ? [65001,936,Cp] : [65001,936]
		Selected := ""
		For _, CodePage in Choices {
			Text := KblDecodeBytes(&Bytes, Len, CodePage)
			If !KblIniLooksValid(Text, 1)
				Continue
			If (Selected!="" && !(Selected==Text))
				Throw Exception("INI 编码有多种解释；文件未被覆盖。")
			Selected := Text
		}
		If (Selected!="")
			Return {Text:Selected, Hash:Hash, Wide:0}
	}
	Throw Exception("INI 无法可靠解码或结构无效；文件未被覆盖。请检查 KBLAutoSwitch.ini 的编码。")
}

KblAdminSetting() {
	global INI
	If (!FileExist(INI))
		Return 1
	Data := KblIniDecode(INI)
	If (Data.Wide) {
		IniRead, Setting, %INI%, 基本设置, 管理员启动, 1
		Return Setting=1
	}
	InBasic := 0
	Loop, Parse, % Data.Text, `n, `r
	{
		Line := Trim(A_LoopField, " `t")
		If (SubStr(Line,1,1)="[")
			InBasic := RegExMatch(Line,"^\[基本设置\]")
		Else If (InBasic && RegExMatch(Line,"^管理员启动[ \t]*=[ \t]*""?([01])""?[ \t]*$", Value))
			Return Value1=1
	}
	Return 1
}

KblIniFingerprint(Path) {
	If !FileExist(Path)
		Return "missing"
	Len := KblReadFile(Path, Bytes, 1048576)
	Return KblSha256(&Bytes, Len)
}

KblWriteWideIni(Path, Text) {
	File := FileOpen(Path, "w", "UTF-16")
	If (!IsObject(File))
		Throw Exception("无法创建临时配置文件。")
	Try {
		If (File.Write(Text)!=StrLen(Text)*2)
			Throw Exception("临时配置未写完整。")
	} Finally {
		File.Close()
	}
}

KblPrepareIni() {
	global INI, KblLoadedIniStamp
	Stamp := KblIniFingerprint(INI)
	If (Stamp="missing") {
		KblReplaceIniText(KblDefaultIni(), Stamp, "")
	} Else {
		Data := KblIniDecode(INI)
		If (!Data.Wide)
			KblReplaceIniText(Data.Text, Data.Hash, "encoding")
	}
	KblLoadedIniStamp := KblIniFingerprint(INI)
}

KblReplaceIniText(Text, Stamp, Reason) {
	global INI
	Stage := {Path:INI ".tmp." KblNonce(), Stamp:Stamp}
	Try {
		KblWriteWideIni(Stage.Path, Text)
		Bak := ""
		If (Reason!="" && Stamp!="missing") {
			Bak := INI "." Reason "." A_Now "-" SubStr(KblNonce(),1,8) ".bak"
			FileCopy, %INI%, %Bak%
			If (ErrorLevel || KblIniFingerprint(Bak)!=Stamp)
				Throw Exception("原配置备份未通过验证。")
		}
		KblCommitIni(Stage)
		Return Bak
	} Finally {
		KblDiscardIni(Stage)
	}
}

KblBeginIni() {
	global INI, KblLoadedIniStamp
	Stage := {Path:INI ".tmp." KblNonce(), Stamp:KblLoadedIniStamp}
	If (KblIniFingerprint(INI)!=Stage.Stamp)
		Throw Exception("配置已由其他程序修改。请等待自动重载后重试。")
	Try {
		FileCopy, %INI%, % Stage.Path
		If (ErrorLevel || KblIniFingerprint(Stage.Path)!=Stage.Stamp)
			Throw Exception("无法安全复制当前配置。")
		Return Stage
	} Catch Error {
		KblDiscardIni(Stage)
		Throw Error
	}
}

KblWriteIni(Path, Section, Value, Key:="") {
	If (Key="") {
		Lines := ""
		Loop, Parse, Value, `n, `r
		{
			Line := Trim(A_LoopField," `t")
			If (Line!="")
				Lines .= (InStr(Line,"=") ? Line : Line "=" Line) "`n"
		}
		IniWrite, % Trim(Lines,"`n"), %Path%, %Section%
	}
	Else
		IniWrite, %Value%, %Path%, %Section%, %Key%
	If (ErrorLevel)
		Throw Exception("保存配置失败：" Section (Key="" ? "" : "/" Key))
}

KblCommitIni(Stage) {
	global INI
	DllCall("WritePrivateProfileStringW", "Ptr",0, "Ptr",0, "Ptr",0, "WStr",Stage.Path)
	Data := KblIniDecode(Stage.Path)
	If (!Data.Wide || KblIniFingerprint(INI)!=Stage.Stamp)
		Throw Exception("配置在保存期间变化，或临时配置验证失败。")
	Flags := Stage.Stamp="missing" ? 8 : 9
	If !DllCall("MoveFileExW", "WStr", Stage.Path, "WStr", INI, "UInt", Flags)
		Throw Exception("配置替换失败：" A_LastError)
	DllCall("WritePrivateProfileStringW", "Ptr",0, "Ptr",0, "Ptr",0, "WStr",INI)
	Return Data.Hash
}

KblDiscardIni(Stage) {
	If (IsObject(Stage) && FileExist(Stage.Path))
		Try FileDelete, % Stage.Path
}

KblMonitorConfig() {
	global INI, KblLoadedIniStamp, KblRejectedIniStamp, SystemUsesLightTheme, KblUpdater
	If (IsObject(KblUpdater) && KblUpdater.State="installing")
		Return
	Try {
		Stamp := KblIniFingerprint(INI)
		Theme := ""
		Try RegRead, Theme, HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Themes\Personalize, SystemUsesLightTheme
		If (Stamp=KblLoadedIniStamp && Theme=SystemUsesLightTheme)
			Return
		If (Stamp=KblRejectedIniStamp && Theme=SystemUsesLightTheme)
			Return
		Try {
			If (Stamp!="missing")
				KblIniDecode(INI)
		} Catch {
			KblRejectedIniStamp := Stamp
			Return
		}
		KblRestartFromTray()
	} Catch {
		; 配置暂不可读时继续使用已加载的设置，下次轮询再检查。
		Return
	}
}

KblAutostart() {
	global Auto_Launch
	SplitPath, A_ScriptName,,,, Name
	Entry := "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Run"
	RegRead, Old, %Entry%, %Name%
	Target := KblCommand(A_ScriptFullPath, "--start")
	If (Old=Target)
		Owned := 1
	Else If (A_IsCompiled && (Trim(Old,Chr(34))=A_ScriptFullPath || Old=ArgsQuote(A_ScriptFullPath) " --start"))
		Owned := 1
	Else
		Owned := 0
	; 同名的另一份安装不属于当前实例，不能替它修改自启。
	If (Old!="" && !Owned)
		Return
	If (Auto_Launch=1 && Old!=Target)
		RegWrite, REG_SZ, %Entry%, %Name%, %Target%
	Else If (Auto_Launch=0 && Owned)
		RegDelete, %Entry%, %Name%
}

KblDefaultIni() {
	Text =
(Join`r`n `% `
[基本设置]
开机自启=0
管理员启动=1
自动切换=1
默认输入法=1
切换提示=4
切换提示时间=1500
切换提示文字大小=15,30
切换提示透明度=235,180
切换提示偏移=0,0
切换提示固定位置=50,30
托盘图标显示=1
托盘图标显示输入法=1
托盘图标双击=2
鼠标指针显示输入法=1
鼠标指针对应分辨率=0
[热键屏蔽窗口列表]
[切换屏蔽窗口列表]
[切换提示屏蔽窗口列表]
窗口切换=ahk_class MultitaskingViewFrame
[二次切换屏蔽窗口列表]
TC新建文件夹=ahk_class TCOMBOINPUT
TC搜索=ahk_class TFindFile
TC快搜=ahk_class TQUICKSEARCH
[焦点控件切换窗口列表]
Xshell=ahk_exe Xshell.exe
Steam=ahk_exe Steam.exe
有道词典=ahk_exe YoudaoDict.exe
[热键设置]
添加至中文窗口=
添加至英文(中文)窗口=
添加至英文输入法窗口=
移除从中英文窗口=
切换中文=
切换英文(中文)=
切换英文输入法=
切换中英文(中文)=
切换中英文输入法=
显示当前输入法=
重置当前输入法=
停止自动切换=
获取输入法IME代码=
[特殊热键]
左Shift=1
右Shift=2
左Ctrl=0
右Ctrl=0
左Alt=0
右Alt=0
[高级设置]
内部关联=..\RunAny\RunAnyConfig.ini
快捷键兼容=1
左键点击输入位置显示输入法状态=1|全局窗口
左键弹起后提示输入法状态生效窗口=Code.exe
定时重置输入法=60|编辑器
切换重置大小写=1
上屏字符内容=2|1
提示颜色=333434|dfe3e3|02ecfb|ff0000
托盘提示内容=KBLAutoSwitch（%权限%）`n%启动时间%`n版本：%版本%`n最新版本：%最新版本%`n自动切换统计：%自动切换次数%
自动检查更新=30
[自定义窗口组]
1=全局窗口=0=AllGlobalWin=全局窗口组
2=编辑器=2=sublime_text.exe|Code.exe=编辑器窗口组
3=不重置大小写组=1=RunAny_SearchBar ahk_exe RunAny.exe=切换窗口不重置大小写
4=TC=2=ahk_exe TOTALCMD.exe|TotalCMD64.exe=TC
[自定义操作]
1=2=s-; |# =1=ahk、py注释切换中文
2=2=k-~Enter|~Esc=6=回车、Esc切换英文
3=4=k-~F2|~F7|~^s=1=TC切换中文
4=4=k-~Enter|~Esc=6=TC回车或ESC重置输入法
[中文窗口]
win搜索栏=ahk_exe SearchApp.exe
OneNote for Windows 10=uwp  OneNote for Windows 10
[英文窗口]
win桌面=ahk_class WorkerW ahk_exe explorer.exe
win桌面=ahk_class Progman ahk_exe explorer.exe
文件资源管理器=ahk_class CabinetWClass ahk_exe explorer.exe
cmd=ahk_exe cmd.exe
任务管理器=ahk_exe taskmgr.exe
[英文输入法窗口]
死亡细胞=ahk_exe deadcells.exe
闹钟和时钟=uwp 闹钟和时钟
[信息变量]
最近检查更新日期=2000-01-01 00:00:00
)
	Return Text "`r`n"
}

; 只查询维护仓库的正式 Release。网络工作在子进程中，不阻塞热键和状态轮询。
KblInitUpdater() {
	global INI, KblUpdater, KblReleases, KblWiki, KblRepo, 最新版本
	KblRepo := "https://github.com/HaleShaw/KBLAutoSwitch", KblReleases := KblRepo "/releases", KblWiki := KblRepo "/wiki"
	Kind := !A_IsCompiled ? "KBLAutoSwitch.ahk" : (A_PtrSize=8 ? "KBLAutoSwitch-x64.exe" : "KBLAutoSwitch-x86.exe")
	IniRead, Tag, %INI%, 信息变量, 最近发布版本, %A_Space%
	IniRead, Date, %INI%, 信息变量, 最近发布日期, %A_Space%
	Valid := KblParseVersion(Tag,1) && RegExMatch(Date,"^\d{4}-\d{2}-\d{2}$")
	KblUpdater := {State:"idle", Kind:Kind, Job:0, View:0, NextCheck:0, CacheTag:Valid ? Tag : "", CacheDate:Valid ? Date : ""}
	最新版本 := Valid ? Tag : "尚未检查"
}

KblParseVersion(Value, Tag:=0) {
	If (Tag && SubStr(Value,1,1)!="v")
		Return 0
	Value := Tag ? SubStr(Value,2) : Value
	If !RegExMatch(Value,"^(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})$", Match)
		Return 0
	Return [Match1+0,Match2+0,Match3+0]
}

KblIsNewer(Tag, Current) {
	Left := KblParseVersion(Tag,1), Right := KblParseVersion(Current)
	If (!IsObject(Left) || !IsObject(Right))
		Return 0
	Loop, 3
		If (Left[A_Index]!=Right[A_Index])
			Return Left[A_Index]>Right[A_Index]
	Return 0
}

KblUpdateAuto() {
	global AutoCheckUpdate, LatestCheckDateTime, KblUpdater, KblReady
	If (!KblReady || AutoCheckUpdate<=0 || KblUpdater.View || IsObject(KblUpdater.Job) || ImeNow()<KblUpdater.NextCheck)
		Return
	Since := A_Now
	Last := RegExReplace(LatestCheckDateTime,"[^0-9]")
	If RegExMatch(Last,"^\d{14}$") {
		EnvSub, Since, %Last%, Days
		If (Since!="" && Since>=0 && Since<AutoCheckUpdate)
			Return
	}
	KblRunUpdateJob("check")
}

KblSaveRelease(Tag, Date) {
	global KblLoadedIniStamp, LatestCheckDateTime, KblUpdater, 最新版本
	KblUpdater.CacheTag := Tag, KblUpdater.CacheDate := Date, 最新版本 := Tag
	FormatTime, Stamp,, yyyy-MM-dd HH:mm:ss
	Critical, 30
	Stage := 0
	Try {
		Stage := KblBeginIni()
		KblWriteIni(Stage.Path,"信息变量",Stamp,"最近检查更新日期")
		KblWriteIni(Stage.Path,"信息变量",Tag,"最近发布版本")
		KblWriteIni(Stage.Path,"信息变量",Date,"最近发布日期")
		KblLoadedIniStamp := KblCommitIni(Stage)
		LatestCheckDateTime := Stamp
	} Catch {
		; 缓存写入失败不影响本次检查结果。
	} Finally {
		KblDiscardIni(Stage)
	}
	SetTimer, Label_Change_TrayTip, -100
}

KblTempDir(Parent, Prefix) {
	Dir := Parent "\" Prefix KblNonce()
	If !DllCall("CreateDirectoryW", "WStr", Dir, "Ptr", 0, "Int")
		Throw Exception("无法创建更新暂存目录：" A_LastError)
	Return Dir
}

KblDropJob(Job) {
	If !IsObject(Job)
		Return
	If (Job.Handle) {
		; 只清理本次启动并持有句柄的后台下载进程，不按名称结束进程。
		If (DllCall("WaitForSingleObject","Ptr",Job.Handle,"UInt",0,"UInt")=0x102) {
			DllCall("TerminateProcess","Ptr",Job.Handle,"UInt",1)
			DllCall("WaitForSingleObject","Ptr",Job.Handle,"UInt",200,"UInt")
		}
		DllCall("CloseHandle","Ptr",Job.Handle), Job.Handle := 0
	}
	If (Job.Dir!="") {
		For _, Name in ["request.txt","result.tmp","result.txt","asset.part"]
			Try FileDelete, % Job.Dir "\" Name
		Try FileRemoveDir, % Job.Dir
	}
}

KblRunUpdateJob(Mode) {
	global KblUpdater
	If (IsObject(KblUpdater.Job) || KblUpdater.State="installing")
		Return
	Job := {Mode:Mode, Started:ImeNow(), Handle:0, Dir:""}
	KblUpdater.NextCheck := ImeNow()+3600000
	Try {
		Job.Dir := KblTempDir(A_Temp,"KBLAutoSwitch-job-")
		If (Mode="download") {
			Release := KblUpdater.Release
			If (!IsObject(Release) || !KblReleaseDownloadable(Release))
				Throw Exception("没有可验证的兼容文件。")
			KblWriteText(Job.Dir "\request.txt", Release.Tag "`r`n" Release.Size "`r`n" Release.Digest "`r`n" Release.Sum)
		}
		PS := "$Mode = " KblPsLiteral(Mode) "`r`n$JobDir = " KblPsLiteral(Job.Dir) "`r`n$Kind = " KblPsLiteral(KblUpdater.Kind) "`r`n" KblNetworkWorker()
		Exe := A_WinDir "\System32\WindowsPowerShell\v1.0\powershell.exe"
		Cmd := ArgsQuote(Exe) " -NoLogo -NoProfile -NonInteractive -EncodedCommand " KblBase64(PS)
		If (StrLen(Cmd)>30000)
			Throw Exception("网络任务命令过长。")
		Job.Handle := KblStartNetworkProcess(Exe, Cmd)
		KblUpdater.Job := Job
		KblUpdater.State := Mode="check" ? "checking" : "downloading"
		SetTimer, KblUpdatePollLabel, 200
		KblRenderUpdate()
	} Catch Error {
		KblDropJob(Job)
		KblUpdateError(Error.Message, Mode)
	}
}

KblStartNetworkProcess(Exe, Command) {
	; AHK v1 的 Run 不能可靠启动 16 KiB 以上的命令。直接取得本次子进程句柄，取消时无需根据 PID 查找。
	Chars := StrLen(Command)+1
	VarSetCapacity(CommandLine, Chars*2, 0)
	StrPut(Command, &CommandLine, Chars, "UTF-16")
	Size := A_PtrSize=8 ? 104 : 68
	VarSetCapacity(Startup, Size, 0), NumPut(Size, Startup, 0, "UInt")
	VarSetCapacity(Process, 2*A_PtrSize+8, 0)
	If !DllCall("CreateProcessW", "WStr", Exe, "Ptr", &CommandLine, "Ptr",0, "Ptr",0, "Int",0
		, "UInt",0x08000000, "Ptr",0, "WStr",A_ScriptDir, "Ptr",&Startup, "Ptr",&Process)
		Throw Exception("无法启动 Windows PowerShell 网络任务（Windows 错误 " A_LastError "）。")
	DllCall("CloseHandle", "Ptr", NumGet(Process,A_PtrSize,"Ptr"))
	Return NumGet(Process,0,"Ptr")
}

KblPsLiteral(Value) {
	Return "'" StrReplace(Value,"'","''") "'"
}

KblBase64(Text) {
	Size := 0, Flags := 0x40000001
	If !DllCall("Crypt32\CryptBinaryToStringW","Ptr",&Text,"UInt",StrLen(Text)*2,"UInt",Flags,"Ptr",0,"UInt*",Size)
		Throw Exception("无法创建网络任务参数。")
	VarSetCapacity(Result, Size*2, 0)
	If !DllCall("Crypt32\CryptBinaryToStringW","Ptr",&Text,"UInt",StrLen(Text)*2,"UInt",Flags,"Ptr",&Result,"UInt*",Size)
		Throw Exception("无法编码网络任务参数。")
	Return StrGet(&Result,"UTF-16")
}

KblWriteText(Path, Text) {
	File := FileOpen(Path,"w","UTF-8-RAW")
	If (!IsObject(File))
		Throw Exception("无法写入更新暂存文件。")
	Try {
		If (File.Write(Text)!=StrPut(Text,"UTF-8")-1)
			Throw Exception("更新暂存文件未写完整。")
	} Finally {
		File.Close()
	}
}

KblUpdatePoll() {
	global KblUpdater
	Job := KblUpdater.Job
	If !IsObject(Job) {
		SetTimer, KblUpdatePollLabel, Off
		Return
	}
	If (DllCall("WaitForSingleObject","Ptr",Job.Handle,"UInt",0,"UInt")=0x102) {
		If (ImeNow()-Job.Started>(Job.Mode="check" ? 28000 : 180000)) {
			KblUpdater.Job := 0
			KblDropJob(Job)
			KblUpdateError("网络任务超时。", Job.Mode)
		} Else If (Job.Mode="download")
			KblRenderProgress(Job)
		Return
	}
	DllCall("CloseHandle","Ptr",Job.Handle), Job.Handle := 0, KblUpdater.Job := 0
	SetTimer, KblUpdatePollLabel, Off
	Preserve := 0
	Try {
		Len := KblReadFile(Job.Dir "\result.txt", Bytes, 4096)
		Raw := KblDecodeBytes(&Bytes,Len,65001)
		Lines := StrSplit(Trim(Raw,"`r`n"), "`n", "`r")
		If (Lines[1]="error" && Lines.Length()=2)
			Throw Exception(KblNetworkErrorMessage(Lines[2]))
		If (Job.Mode="check")
			KblAcceptRelease(Lines)
		Else If (Lines[1]="verified" && Lines.Length()=2) {
			Release := KblUpdater.Release
			If (Release.Digest!="-" && !(Release.Digest==Lines[2]))
				Throw Exception("下载校验值与发布记录不符。")
			KblValidateAsset(Job.Dir "\asset.part", KblUpdater.Kind, Release.Tag, Release.Size, Lines[2])
			KblUpdater.State := "verified", KblUpdater.Verified := {Job:Job, Hash:Lines[2]}, Preserve := 1
		} Else
			Throw Exception("下载任务未返回有效校验结果。")
	} Catch Error {
		KblUpdateError(Error.Message, Job.Mode)
	} Finally {
		If (!Preserve)
			KblDropJob(Job)
	}
	KblRenderUpdate()
}

KblNetworkErrorMessage(Code) {
	Messages := {"rate-limit":"GitHub 拒绝请求或触发限流，请稍后重试。", "network":"无法连接 GitHub，请检查网络或系统代理。"
		, "timeout":"访问 GitHub 超时。", "sha256-mismatch":"下载文件的 SHA-256 与发布记录不符。"
		, "size-mismatch":"下载大小与发布记录不符。", "invalid-sha256-list":"找不到唯一可用的发布校验值。"
		, "invalid-release-tag":"发布标签不符合 v主.次.补丁 规范。", "invalid-response":"GitHub 响应不可解析。"}
	Return Messages.HasKey(Code) ? Messages[Code] : "更新任务失败（" (RegExMatch(Code,"^[A-Za-z0-9-]{1,45}$") ? Code : "格式错误") "）。"
}

KblAcceptRelease(Lines) {
	global KblUpdater, APPVersion
	If (Lines[1]="none" && Lines.Length()=1) {
		KblUpdater.State := "none", KblUpdater.Release := 0
		Return
	}
	If (Lines[1]!="release" || Lines.Length()!=7 || !KblParseVersion(Lines[2],1) || !RegExMatch(Lines[3],"^\d{4}-\d{2}-\d{2}$")
		|| (Lines[4]!="-" && !(Lines[4]==KblUpdater.Kind)) || !RegExMatch(Lines[5],"^\d{1,8}$") || Lines[5]>33554432
		|| !RegExMatch(Lines[6],"^(-|[a-f0-9]{64})$") || !RegExMatch(Lines[7],"^[01]$"))
		Throw Exception("发布元数据格式无效。")
	KblUpdater.Release := {Tag:Lines[2], Date:Lines[3], Name:Lines[4], Size:Lines[5]+0, Digest:Lines[6], Sum:Lines[7]}
	KblUpdater.State := KblIsNewer(Lines[2],APPVersion) ? "available" : "current"
	KblSaveRelease(Lines[2], Lines[3])
	If (!KblUpdater.View && KblUpdater.State="available")
		TrayTip, KBLAutoSwitch, % "发现新版本 " Lines[2] "。请从托盘菜单检查更新。", 8, 1
}

KblReleaseDownloadable(Release) {
	Return IsObject(Release) && Release.Name!="-" && Release.Size>0 && (Release.Digest!="-" || Release.Sum=1)
}

KblUpdateError(Message, Mode) {
	global KblUpdater
	KblUpdater.State := "error", KblUpdater.Error := Message, KblUpdater.Retry := Mode
	KblRenderUpdate()
}

KblValidateAsset(Path, Kind, Tag, Length, Hash) {
	Len := KblReadFile(Path, Bytes, 33554432)
	If (Len!=Length || !RegExMatch(Hash,"^[a-f0-9]{64}$") || !(KblSha256(&Bytes, Len)==Hash))
		Throw Exception("暂存文件大小或 SHA-256 校验失败。")
	V := KblParseVersion(Tag,1)
	If (!IsObject(V))
		Throw Exception("发布版本无效。")
	If (Kind="KBLAutoSwitch.ahk") {
		If (Len<64 || NumGet(Bytes,0,"UShort")!=0xBBEF || NumGet(Bytes,2,"UChar")!=0xBF)
			Throw Exception("脚本不是 UTF-8 BOM 格式。")
		Text := KblDecodeBytes(&Bytes+3,Len-3,65001)
		If (!RegExMatch(Text,"m)(*ANYCRLF)^#Requires AutoHotkey v1\.") || !RegExMatch(Text,"m)(*ANYCRLF)^[ \t]*global APPVersion[ \t]*:=[ \t]*""([0-9.]+)""", Match) || !(("v" Match1)==Tag))
			Throw Exception("脚本格式或版本与发布记录不符。")
	} Else {
		Expected := Kind="KBLAutoSwitch-x64.exe" ? 0x8664 : Kind="KBLAutoSwitch-x86.exe" ? 0x14c : 0
		PE := Len>=64 ? NumGet(Bytes,0x3c,"UInt") : 0
		If (!Expected || !PE || PE>Len-26 || NumGet(Bytes,0,"UShort")!=0x5A4D || NumGet(Bytes,PE,"UInt")!=0x4550
			|| NumGet(Bytes,PE+4,"UShort")!=Expected || !(NumGet(Bytes,PE+22,"UShort") & 2) || (NumGet(Bytes,PE+22,"UShort") & 0x2000))
			Throw Exception("发布文件不是相同位数的 Windows 可执行程序。")
		FileGetVersion, Actual, %Path%
		If (!(Actual==(SubStr(Tag,2) ".0")))
			Throw Exception("可执行文件的版本资源与发布标签不符。")
	}
}

; 关于和更新均使用原生窗口，不依赖 WebView2。
KblShowAbout() {
	global APPVersion, KblUpdater, KblRepo, KblWiki, FontType
	Gui, KblAbout:Destroy
	Gui, KblAbout:New, +AlwaysOnTop +ToolWindow, 关于 KBLAutoSwitch
	Gui, KblAbout:Margin, 24, 16
	Gui, KblAbout:Font, s18 w600, %FontType%
	Gui, KblAbout:Add, Text, w396, KBLAutoSwitch
	Gui, KblAbout:Font, s10 w400 c444444, %FontType%
	Gui, KblAbout:Add, Text, w396, 按窗口规则切换输入法，并提示当前的中英文状态。
	Gui, KblAbout:Add, Text, w396 y+14, % "当前版本    " APPVersion
	Shown := KblUpdater.State="none" ? "暂无正式发布" : (KblUpdater.CacheTag="" ? "尚未检查" : KblUpdater.CacheTag "（" KblUpdater.CacheDate "）")
	Gui, KblAbout:Add, Text, w396, % "最新发布    " Shown
	Gui, KblAbout:Add, Text, w396, 原作者       tong`n维护          HaleShaw
	Gui, KblAbout:Add, Link, w396, % "项目仓库    <a href=""" KblRepo """>HaleShaw/KBLAutoSwitch</a>"
	Gui, KblAbout:Add, Text, 0x10 w396 h2 y+14
	Gui, KblAbout:Add, Link, w396 y+12, % "<a href=""" KblWiki """>帮助文档</a>"
	Gui, KblAbout:Show
}

KblOpenUpdate() {
	global APPVersion, KblUpdater, KblReleases, FontType
	If (!KblUpdater.View) {
		Gui, KblUpdate:New, +AlwaysOnTop +ToolWindow, KBLAutoSwitch 检查更新
		Gui, KblUpdate:Margin, 22, 15
		Gui, KblUpdate:Font, s16 w600, %FontType%
		Gui, KblUpdate:Add, Text, w440 hwndH1, 检查更新
		Gui, KblUpdate:Font, s10 w400 c444444, %FontType%
		Gui, KblUpdate:Add, Text, w440 h62 hwndH2, % "当前版本 " APPVersion
		Gui, KblUpdate:Add, Progress, w440 h9 Range0-100 hwndH3, 0
		Gui, KblUpdate:Add, Text, w440 h25 hwndH4
		Gui, KblUpdate:Add, Link, w440 h24, % "<a href=""" KblReleases """>查看发布页与更新说明</a>"
		Gui, KblUpdate:Add, Button, w186 h32 gKblUpdatePrimary hwndH5 Default, 检查更新
		Gui, KblUpdate:Add, Button, x+10 w100 h32 gKblUpdateClose hwndH6, 关闭
		KblUpdater.View := {Title:H1, Details:H2, Bar:H3, Progress:H4, Primary:H5, Close:H6}
	}
	If (KblUpdater.State="idle" || KblUpdater.State="none" || KblUpdater.State="current" || (KblUpdater.State="error" && KblUpdater.Retry="check"))
		KblRunUpdateJob("check")
	KblRenderUpdate()
	Gui, KblUpdate:Show
}

KblRenderUpdate() {
	global KblUpdater, APPVersion
	V := KblUpdater.View
	If !IsObject(V)
		Return
	State := KblUpdater.State, Release := KblUpdater.Release, Enabled := 1, Button := "重新检查"
	Extra := "", Title := "检查更新"
	Switch State {
		Case "checking": Title := "正在检查", Extra := "正在读取 GitHub Releases…", Button := "请稍候", Enabled := 0
		Case "none": Title := "暂无正式发布", Extra := "维护仓库还没有可用的正式 Release。"
		Case "current": Title := "无需更新", Extra := "最新发布：" Release.Tag "（" Release.Date "）"
		Case "available", "downloading", "verified", "installing":
			Extra := "最新发布：" Release.Tag "（" Release.Date "）"
			If (State="available") {
				Title := "有可用更新"
				If KblReleaseDownloadable(Release)
					Extra .= "`n可下载 " Release.Name " · " KblBytesLabel(Release.Size), Button := "下载更新"
				Else
					Extra .= "`n没有匹配且可校验的发布资产，请查看发布页。"
			} Else If (State="downloading")
				Title := "正在下载", Button := "正在校验或下载", Enabled := 0
			Else If (State="verified")
				Title := "下载已校验", Extra .= "`n确认后备份旧版本与配置，并安装重启。", Button := "安装并重启"
			Else
				Title := "正在交接实例", Extra .= "`n安装程序将关闭当前窗口。", Button := "请稍候", Enabled := 0
		Case "error": Title := "更新未完成", Extra := KblUpdater.Error, Button := "重试"
	}
	GuiControl, KblUpdate:, % V.Title, %Title%
	GuiControl, KblUpdate:, % V.Details, % "当前版本：" APPVersion "`n" Extra
	GuiControl, KblUpdate:, % V.Primary, %Button%
	GuiControl, % "KblUpdate:" (Enabled ? "Enable" : "Disable"), % V.Primary
	GuiControl, KblUpdate:, % V.Close, % (State="downloading" || State="checking") ? "取消" : "关闭"
	If (State="downloading")
		KblRenderProgress(KblUpdater.Job)
	Else {
		GuiControl, KblUpdate:, % V.Bar, % (State="verified" || State="installing") ? 100 : 0
		GuiControl, KblUpdate:, % V.Progress, % State="verified" ? "大小、版本和 SHA-256 校验通过。" : ""
	}
}

KblRenderProgress(Job) {
	global KblUpdater
	V := KblUpdater.View, Total := KblUpdater.Release.Size
	If (!IsObject(V) || !IsObject(Job) || Total<=0)
		Return
	FileGetSize, Done, % Job.Dir "\asset.part"
	Elapsed := Max(0.2,(ImeNow()-Job.Started)/1000), Speed := Done/Elapsed
	Percent := Min(100,Floor(Done*100/Total))
	Remaining := Speed>0 ? Ceil(Max(0,Total-Done)/Speed) " 秒" : "—"
	Info := KblBytesLabel(Done) " / " KblBytesLabel(Total) "   " Percent "%   " KblBytesLabel(Speed) "/s   已用 " Floor(Elapsed) " 秒 · 剩余 " Remaining
	GuiControl, KblUpdate:, % V.Bar, %Percent%
	GuiControl, KblUpdate:, % V.Progress, %Info%
}

KblBytesLabel(Size) {
	Return Size>=1048576 ? Format("{:.1f} MB",Size/1048576) : Format("{:.1f} KB",Size/1024)
}

KblUpdatePollLabel:
	KblUpdatePoll()
Return

KblUpdatePrimary:
	If (KblUpdater.State="available" && KblReleaseDownloadable(KblUpdater.Release))
		KblRunUpdateJob("download")
	Else If (KblUpdater.State="verified")
		KblInstallConfirmed()
	Else If (KblUpdater.State="error")
		KblRunUpdateJob(KblUpdater.Retry)
	Else
		KblRunUpdateJob("check")
Return

KblUpdateGuiEscape:
KblUpdateGuiClose:
KblUpdateClose:
	If (KblUpdater.State="installing")
		Return
	If IsObject(KblUpdater.Job) {
		Job := KblUpdater.Job, KblUpdater.Job := 0
		SetTimer, KblUpdatePollLabel, Off
		KblDropJob(Job)
		KblUpdater.State := Job.Mode="download" ? "available" : "idle"
	}
	If IsObject(KblUpdater.Verified) {
		KblDropJob(KblUpdater.Verified.Job), KblUpdater.Verified := 0
		KblUpdater.State := "available"
	}
	Gui, KblUpdate:Destroy
	KblUpdater.View := 0
Return

KblAboutGuiEscape:
KblAboutGuiClose:
	Gui, KblAbout:Destroy
Return

; 安装单独交接：先校验、备份，再退出旧进程；替换或启动失败时恢复备份。
KblInstallConfirmed() {
	global KblUpdater, APPVersion, KblLife, KblInstallWatch, KblInstallHandle
	Verified := KblUpdater.Verified, Release := KblUpdater.Release
	If (!IsObject(Verified) || !KblIsNewer(Release.Tag,APPVersion))
		Return
	MsgBox, 49, 安装并重启, % "安装 " Release.Tag " 并重启 KBLAutoSwitch？`n现有 INI 不会被发布文件覆盖，旧版本与配置会先备份。"
	IfMsgBox, Cancel
		Return
	Stage := ""
	Try {
		Target := KblLife.Path
		SplitPath, Target, Name, Dir, Ext
		Source := Verified.Job.Dir "\asset.part"
		KblValidateAsset(Source,KblUpdater.Kind,Release.Tag,Release.Size,Verified.Hash)
		Stage := KblTempDir(Dir,".kbl-update-")
		Helper := Stage "\worker." Ext
		FileCopy, %Target%, %Helper%
		If (ErrorLevel)
			Throw Exception("无法复制安装执行程序。")
		FileCopy, %Source%, % Stage "\payload.bin"
		If (ErrorLevel)
			Throw Exception("无法复制已下载的文件。")
		OldLen := KblReadFile(Helper, Bytes, 33554432)
		OldHash := KblSha256(&Bytes,OldLen)
		KblWriteText(Stage "\manifest.txt", Name "`r`n" OldHash "`r`n" Release.Tag "`r`n" Release.Size "`r`n" Verified.Hash)
		KblUpdater.State := "installing", KblInstallWatch := Stage
		Run, % KblCommand(Helper,"--_apply-update"), %Stage%, UseErrorLevel, Pid
		If (ErrorLevel="ERROR")
			Throw Exception("无法启动安装程序。")
		KblInstallHandle := DllCall("OpenProcess","UInt",0x100000,"Int",0,"UInt",Pid,"Ptr")
		KblDropJob(Verified.Job), KblUpdater.Verified := 0
		SetTimer, KblWatchInstall, 350
		KblRenderUpdate()
	} Catch Error {
		If (Stage!="")
			KblCleanUpdateStage(Stage)
		KblDropJob(Verified.Job), KblUpdater.Verified := 0
		KblUpdateError(Error.Message, "check")
	}
}

KblWatchInstall() {
	global KblInstallWatch, KblInstallHandle
	File := KblInstallWatch "\outcome.txt"
	If (!FileExist(File) && KblInstallHandle && DllCall("WaitForSingleObject","Ptr",KblInstallHandle,"UInt",0,"UInt")=0x102)
		Return
	SetTimer, KblWatchInstall, Off
	If (KblInstallHandle)
		DllCall("CloseHandle","Ptr",KblInstallHandle), KblInstallHandle := 0
	Result := ""
	Try FileRead, Result, *P65001 %File%
	KblUpdateError(Result="" ? "安装程序提前退出，未返回结果。" : Trim(Result,"`r`n"), "check")
}

KblApplyUpdate() {
	global APPVersion
	Stage := A_ScriptDir, Life := 0, Gate := 0, Replaced := 0, Stopped := 0, Target := "", Backup := ""
	If !RegExMatch(Stage,"i)\\\.kbl-update-[a-f0-9]{32}$")
		ExitApp, 2
	Try {
		Len := KblReadFile(Stage "\manifest.txt", Bytes, 2048)
		Lines := StrSplit(Trim(KblDecodeBytes(&Bytes,Len,65001),"`r`n"),"`n","`r")
		Name := Lines[1], Tag := Lines[3], Size := Lines[4], Hash := Lines[5], OldHash := Lines[2]
		If (Lines.Length()!=5 || !RegExMatch(Name,"i)^[^\\/:*?""<>|\x00-\x1F]+\.(exe|ahk)$", M)
			|| !RegExMatch(OldHash,"^[a-f0-9]{64}$") || !RegExMatch(Size,"^[1-9]\d{0,7}$") || !KblIsNewer(Tag,APPVersion)
			|| ((M1="exe")!=!!A_IsCompiled))
			Throw Exception("安装清单不正确。")
		SplitPath, Stage,, Parent
		Target := Parent "\" Name, IniPath := Parent "\KBLAutoSwitch.ini"
		Life := KblLifeContext(Target)
		If (Life.Path!=Target)
			Throw Exception("安装目标不是同一目录中的常规文件。")
		Gate := KblAcquire(Life.Key ".transition",0,3)
		Payload := Stage "\payload.bin"
		Kind := !A_IsCompiled ? "KBLAutoSwitch.ahk" : (A_PtrSize=8 ? "KBLAutoSwitch-x64.exe" : "KBLAutoSwitch-x86.exe")
		KblValidateAsset(Payload, Kind, Tag, Size, Hash)
		If (KblBinaryHash(Target)!=OldHash || KblBinaryHash(A_ScriptFullPath)!=OldHash)
			Throw Exception("安装前的程序文件已改变。")
		Attr := FileExist(Target)
		If (!Attr || InStr(Attr,"R") || InStr(Attr,"L"))
			Throw Exception("目标只读或不是普通文件，未执行替换。")
		Root := Parent "\KBLAutoSwitch-backups"
		FileCreateDir, %Root%
		Backup := KblTempDir(Root, APPVersion "-" A_Now "-")
		BakFile := Backup "\" Name
		FileCopy, %Target%, %BakFile%
		If (ErrorLevel || KblBinaryHash(BakFile)!=OldHash)
			Throw Exception("旧程序备份未通过验证。")
		If FileExist(IniPath) {
			IniHash := KblIniDecode(IniPath).Hash, BakIni := Backup "\KBLAutoSwitch.ini"
			FileCopy, %IniPath%, %BakIni%
			If (ErrorLevel || KblIniFingerprint(BakIni)!=IniHash)
				Throw Exception("配置备份未通过验证。")
		}
		KblStopInstance(Life), Stopped := 1
		If (KblBinaryHash(Target)!=OldHash || KblBinaryHash(Payload)!=Hash)
			Throw Exception("程序或暂存文件在交接期间改变。")
		If !DllCall("MoveFileExW","WStr",Payload,"WStr",Target,"UInt",9)
			Throw Exception("无法替换程序：" A_LastError)
		Replaced := 1
		KblStartResident(Life)
		Try KblWriteText(Stage "\outcome.txt", "ok")
		Code := 0
	} Catch Error {
		Reason := Error.Message, Code := 4
		If (Stopped) {
			Try {
				If (Replaced) {
					KblStopInstance(Life)
					Restore := Stage "\restore.bin"
					FileCopy, %BakFile%, %Restore%
					If (ErrorLevel || KblBinaryHash(Restore)!=OldHash || !DllCall("MoveFileExW","WStr",Restore,"WStr",Target,"UInt",9))
						Throw Exception("无法恢复程序备份。")
				}
				KblStartResident(Life)
				Reason .= "`n已恢复旧版并确认运行。"
			} Catch Rollback {
				Reason .= "`n恢复未完成：" Rollback.Message
			}
		}
		If (Backup!="")
			Reason .= "`n备份：" Backup
		Try KblWriteText(Stage "\outcome.txt", Reason)
		If (Stopped) {
			MsgBox, 48, KBLAutoSwitch 更新未完成, %Reason%, 12
		}
	} Finally {
		If (Gate)
			KblRelease(Gate)
	}
	ExitApp, %Code%
}

KblBinaryHash(Path) {
	Len := KblReadFile(Path, Data, 33554432)
	Return KblSha256(&Data, Len)
}

KblCleanUpdateStage(Stage) {
	If !RegExMatch(Stage,"i)\\\.kbl-update-[a-f0-9]{32}$")
		Return
	For _, Name in ["worker.ahk","worker.exe","manifest.txt","payload.bin","restore.bin","outcome.txt"]
		Try FileDelete, % Stage "\" Name
	Try FileRemoveDir, %Stage%
}

KblCleanupUpdateStages() {
	; 只清理已结束且可删除执行文件的同目录暂存，不删除备份。
	Loop, Files, %A_ScriptDir%\.kbl-update-*, D
	{
		Stage := A_LoopFileFullPath
		If (!FileExist(Stage "\outcome.txt") || InStr(A_LoopFileAttrib,"L"))
			Continue
		Try FileDelete, % Stage "\worker.exe"
		If (FileExist(Stage "\worker.exe"))
			Continue
		KblCleanUpdateStage(Stage)
	}
}

KblNetworkWorker() {
	Text =
(Join`r`n `% `
$ErrorActionPreference = 'Stop'
$repo = 'https://github.com/HaleShaw/KBLAutoSwitch/releases/download/'
$api = 'https://api.github.com/repos/HaleShaw/KBLAutoSwitch/releases/latest'
$maxSize = 32MB
$utf8 = New-Object System.Text.UTF8Encoding($false, $true)
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
function Result([string[]]$Lines) {
    $temp = Join-Path $JobDir 'result.tmp'
    [IO.File]::WriteAllLines($temp, $Lines, $utf8)
    [IO.File]::Move($temp, (Join-Path $JobDir 'result.txt'))
}
function Request([string]$Url) {
    $req = [Net.WebRequest]::Create($Url)
    $req.UserAgent = 'KBLAutoSwitch-Release-Client'
    $req.Accept = if ($Url -ceq $api) { 'application/vnd.github+json' } else { 'application/octet-stream' }
    $req.Timeout = 12000
    $req.ReadWriteTimeout = 12000
    $req.MaximumAutomaticRedirections = 5
    $req.AllowAutoRedirect = $Url -cne $api
    $res = $req.GetResponse()
    if ($res.ResponseUri.Scheme -cne 'https' -or $res.StatusCode -ne 200) { $res.Dispose(); throw 'invalid-response' }
    $res
}
function Transfer($Response, [IO.Stream]$Destination, [long]$Limit) {
    if ($Response.ContentLength -gt $Limit) { throw 'too-large' }
    $stream = $Response.GetResponseStream()
    try {
        $buf = New-Object byte[] 65536
        [long]$total = 0
        while ($n = $stream.Read($buf, 0, $buf.Length)) {
            $total += $n
            if ($total -gt $Limit) { throw 'too-large' }
            $Destination.Write($buf, 0, $n)
            $Destination.Flush()
        }
        if ($Response.ContentLength -ge 0 -and $Response.ContentLength -ne $total) { throw 'size-mismatch' }
    } finally { $stream.Dispose() }
}
function Text([string]$Url, [long]$Limit) {
    $res = Request $Url
    $mem = New-Object IO.MemoryStream
    try {
        Transfer $res $mem $Limit
        $utf8.GetString($mem.ToArray()).TrimStart([char]0xFEFF)
    } finally { $res.Dispose(); $mem.Dispose() }
}
function VersionTag([string]$Tag) { $Tag -cmatch '^v(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})$' }
function AssetUrl([string]$Tag, [string]$Name) { $repo + $Tag + '/' + $Name }
function CheckRelease($json) {
    $tag = [string]$json.tag_name
    if ($json.draft -or $json.prerelease) { Result @('none'); return }
    if (!(VersionTag $tag)) { throw 'invalid-release-tag' }
    $date = ([DateTimeOffset]::Parse([string]$json.published_at, [Globalization.CultureInfo]::InvariantCulture)).UtcDateTime.ToString('yyyy-MM-dd')
    $match = @($json.assets | Where-Object { $_.name -ceq $Kind })
    if ($match.Count -eq 0) { Result @('release',$tag,$date,'-', '0','-','0'); return }
    if ($match.Count -ne 1) { throw 'duplicate-asset' }
    $asset = $match[0]
    if ($asset.browser_download_url -cne (AssetUrl $tag $Kind) -or $asset.size -le 0 -or $asset.size -gt $maxSize -or $asset.state -cne 'uploaded') { throw 'invalid-asset' }
    $digest = '-'
    if ([string]$asset.digest -cmatch '^sha256:([0-9a-fA-F]{64})$') { $digest = $Matches[1].ToLowerInvariant() }
    $sum = @($json.assets | Where-Object { $_.name -ceq 'SHA256SUMS.txt' -and $_.browser_download_url -ceq (AssetUrl $tag 'SHA256SUMS.txt') -and $_.state -ceq 'uploaded' })
    $hasSum = if ($sum.Count -eq 1) { '1' } else { '0' }
    Result @('release', $tag, $date, $Kind, ([string]$asset.size), $digest, $hasSum)
}
function FetchAsset {
    $lines = [IO.File]::ReadAllLines((Join-Path $JobDir 'request.txt'), $utf8)
    if ($lines.Length -ne 4) { throw 'invalid-download-request' }
    $tag, $sizeStr, $digest, $useSum = $lines
    if (!(VersionTag $tag) -or $sizeStr -cnotmatch '^[1-9][0-9]{0,7}$') { throw 'invalid-download-request' }
    $len = [long]$sizeStr
    if ($len -gt $maxSize) { throw 'invalid-download-request' }
    if ($digest -cnotmatch '^[0-9a-f]{64}$') {
        if ($useSum -cne '1') { throw 'missing-sha256' }
        $sums = Text (AssetUrl $tag 'SHA256SUMS.txt') 65536
        $pat = '^([0-9a-fA-F]{64})[ \t]+\*?' + [Regex]::Escape($Kind) + '[ \t]*$'
        $matchesFound = @($sums -split '\r?\n' | ForEach-Object { if ($_ -cmatch $pat) { $Matches[1].ToLowerInvariant() } })
        if ($matchesFound.Count -ne 1) { throw 'invalid-sha256-list' }
        $digest = $matchesFound[0]
    }
    $temp = Join-Path $JobDir 'asset.part'
    $res = Request (AssetUrl $tag $Kind)
    try {
        $out = [IO.File]::Open($temp, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::Read)
        try { Transfer $res $out $len } finally { $out.Dispose() }
    } finally { $res.Dispose() }
    if ((Get-Item -LiteralPath $temp).Length -ne $len) { throw 'size-mismatch' }
    $crypto = [Security.Cryptography.SHA256]::Create()
    $file = [IO.File]::OpenRead($temp)
    try { $sha = [BitConverter]::ToString($crypto.ComputeHash($file)).Replace('-', '').ToLowerInvariant() }
    finally { $file.Dispose(); $crypto.Dispose() }
    if ($sha -cne $digest) { throw 'sha256-mismatch' }
    Result @('verified', $sha)
}
try {
    if ($Kind -cnotmatch '^KBLAutoSwitch(?:\.ahk|-x(?:86|64)\.exe)$') { throw 'invalid-asset-kind' }
    if ($Mode -ceq 'check') { CheckRelease ((Text $api 1MB) | ConvertFrom-Json) }
    elseif ($Mode -ceq 'download') { FetchAsset }
    else { throw 'invalid-action' }
} catch [Net.WebException] {
    $code = 0
    if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode; $_.Exception.Response.Dispose() }
    if ($Mode -ceq 'check' -and $code -eq 404) { Result @('none') }
    elseif ($code -in 403,429) { Result @('error','rate-limit') }
    elseif ($code -gt 0) { Result @('error', ('http-' + $code)) }
    elseif ($_.Exception.Status -eq [Net.WebExceptionStatus]::Timeout) { Result @('error','timeout') }
    else { Result @('error','network') }
} catch {
    $code = [string]$_.Exception.Message
    if ($code -cnotmatch '^[a-z0-9-]{3,40}$') { $code = 'invalid-response' }
    Result @('error',$code)
}
)
	Return Text
}
