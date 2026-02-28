//ImmersiveType 沉浸式窗口类型枚举
import { window } from "@kit.ArkUI";
import { hilog } from "@kit.PerformanceAnalysisKit";

export enum ImmersiveType {
  NORMAL, //非沉浸式窗口，自由多窗模式
  IMMERSIVE, //沉浸式窗口，自由多窗模式
  FULLSCREEN_IMMERSIVE //全屏沉浸式窗口，全屏模式
}

//WindowInfo 当前窗口示例信息类，保存当前窗口的各类信息和尺寸数据
@Observed
export class WindowInfo {
  //windowStatusType 表示窗口模式枚举，默认设置为UNDEFINED未定义
  public windowStatusType: window.WindowStatusType = window.WindowStatusType.UNDEFINED
  //isImmersive 表示当前窗口是否为沉浸式窗口，默认设置为否
  public isImmersive: ImmersiveType = ImmersiveType.NORMAL
  //orientation 显示设备当前显示的方向枚举，UNSPECIFIED表示未定义方向
  //注意：orientation分窗口侧，和屏幕侧两种情况，两者没有直接关联关系
  public orientation: window.Orientation = window.Orientation.UNSPECIFIED
  //windowSize窗口宽高尺寸，获取到尺寸单位px
  public windowSize: window.Size = { width: 0, height: 0 }
  //width/ height breakPoint 获取宽和高的断点信息
  public widthBp: WidthBreakpoint = WidthBreakpoint.WIDTH_XS
  public heightBp: HeightBreakpoint = HeightBreakpoint.HEIGHT_SM
  //窗口沉浸式的避让区域（为实现沉浸式布局需要的信息）
  //AvoidSystem 表示系统默认区域，通常表示状态栏区域，悬浮窗状态下的应用主窗口中的三点控制栏区域
  public AvoidSystem?: window.AvoidArea
  //AvoidNavigationIndicator 表示底部导航区域，根据用户设置，可能表示导航条或三键导航栏
  public AvoidNavigationIndicator?: window.AvoidArea
  //表示挖孔区域
  public AvoidCutout?: window.AvoidArea
  //AvoidSystemGesture 表示侧边返回手势区域，当前所有设备均无此类型避让区
  public AvoidSystemGesture?: window.AvoidArea
  //AvoidKeyboard 表示固定软键盘区域
  public AvoidKeyboard?: window.AvoidArea
}

//工具类封装
export class WindowUtil {
  public uiContext?: UIContext;
  public mainWindow: window.Window;
  public mainWindowInfo: WindowInfo = new WindowInfo()

  constructor(mainWindowInfo: window.Window) {
    this.mainWindow = mainWindowInfo
  }

  //获取当前窗口中的UI上下文环境
  setUIContext() {
    try {
      this.uiContext = this.mainWindow.getUIContext()
    } catch (e) {
      hilog.error(0x0000, 'TestLog', '获取UI上下文失败' + e)
    }
  }

  //当前窗口断点发生变化时的监听回调
  public onWindowSizeChange: (windowSize: window.Size) => void = (windowSize: window.Size) => {
    this.mainWindowInfo.windowSize = windowSize
    this.mainWindowInfo.widthBp = this.uiContext!.getWindowWidthBreakpoint()
    this.mainWindowInfo.heightBp = this.uiContext!.getWindowHeightBreakpoint()
  }

  //updateWindowInfo，用于获取窗口各类信息，（只演示断点部分）
  updateWindowInfo(): void {
    try {
      //....要获取windowUtil
      this.mainWindowInfo.widthBp = this.uiContext!.getWindowWidthBreakpoint()
      this.mainWindowInfo.heightBp = this.uiContext!.getWindowHeightBreakpoint()
      this.mainWindow.on('windowSizeChange', this.onWindowSizeChange)
    } catch (e) {
      hilog.error(0x0000, 'TestLog', '监听窗口尺寸失败' + e)
    }
  }

  //设置当前主窗口中的上方状态栏和底部导航栏区域是否显示
  //注意1：调用生效后，并不表示状态栏和底部导航区域的显示或隐藏已经完成
  //注意2：子窗口调用后不生效
  //注意3：主窗口在非全屏/最大化模式下配置不生效，进入全屏/最大化时配置生效
  setSystemBarEnabled(isVisible: boolean) {
    this.mainWindow.setSpecificSystemBarEnabled('status', isVisible)
    this.mainWindow.setSpecificSystemBarEnabled('navigationIndicator', isVisible)
  }

  //recover方法，把窗口从全屏模式恢复到自由多窗模式，并恢复到进入模式之前的大小和位置
  recover(): void {
    try {
      if (this.mainWindow.getWindowStatus() === window.WindowStatusType.FULL_SCREEN) {
        //恢复
        this.mainWindow.recover()
      }
    } catch (e) {
      hilog.error(0x0000, 'TestLog', '恢复失败' + e)
    }
  }

  //setImmersiveType 根据type实参值，设置
  // 上下的tabs看不见了，不代表沉浸式窗口设置完了，要把内容撑上去
  setImmersiveType(type:ImmersiveType){
    try {
      if (type === ImmersiveType.NORMAL) {
        //如果时NORMAL，就关闭沉浸式导航
        this.mainWindow.setWindowLayoutFullScreen(false)
        //关闭沉浸式窗口的同时，隐藏主窗口的状态栏和底部导航区域
        this.setSystemBarEnabled(true)
        //设置窗口标题栏是否可见，对存在标题栏和三键区的窗口形态生效
        this.mainWindow.setWindowDecorVisible(true)
        this.recover
      }else if (type === ImmersiveType.IMMERSIVE){
        //开启沉浸式
        this.mainWindow.setWindowLayoutFullScreen(true)
        this.setSystemBarEnabled(true)
        this.mainWindow.setWindowDecorVisible(false)
        this.recover

      }else if (type === ImmersiveType.FULLSCREEN_IMMERSIVE) {
        //开启沉浸式
        this.mainWindow.setWindowLayoutFullScreen(true)
        //判断当前主窗口是否时自由多窗模式最大化或者处于自由窗口模式同时窗口标题栏高度不为0，如果是把当前主窗口直接设置为全屏模式
        //注意：最大化不是全屏
        if (this.mainWindow.getWindowStatus() === window.WindowStatusType.MAXIMIZE || (this.mainWindow.getWindowStatus() === window.WindowStatusType.FLOATING && this.mainWindow.getWindowDecorHeight() !== 0)) {
          //maximize 不传参的情况下，默认将窗口最大化并进入全屏模式
          this.mainWindow.maximize()
        }
        this.setSystemBarEnabled(false)
        //进入全屏之后，把窗口的标题栏隐藏（针对平板和2in1，和部分支持自由多窗的设备
        this.mainWindow.setWindowDecorVisible(false)
      }
      //当完成窗口类型设置后，把设置好的状态类型记录到窗口信息类的实例中
      this.mainWindowInfo.isImmersive = type
    }catch (e){
      hilog.error(0x0000, 'TestLog', '恢复失败' + e)
    }
  }
}