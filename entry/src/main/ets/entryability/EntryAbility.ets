import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { ImmersiveType, WindowUtil } from '../utils/WindowUtil';


export default class EntryAbility extends UIAbility {
  windowUtil?:WindowUtil
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {

  }



  onWindowStageCreate(windowStage: window.WindowStage): void {
    //getMainWindowSync(): Window
    // 获取该WindowStage实例下的主窗口，该接口为同步调用。
    this.windowUtil = new WindowUtil(windowStage.getMainWindowSync())
    AppStorage.setOrCreate('windowUtil', this.windowUtil)
    windowStage.loadContent('pages/BreakPointSample', (err) => {
      AppStorage.setOrCreate('uiContext', windowStage.getMainWindowSync().getUIContext())
      this.windowUtil?.setUIContext()
      this.windowUtil?.setImmersiveType(ImmersiveType.IMMERSIVE)
      this.windowUtil?.updateWindowInfo()
    });
  }







}