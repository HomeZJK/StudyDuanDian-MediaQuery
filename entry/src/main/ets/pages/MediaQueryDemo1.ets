import { mediaquery, window } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'

@Entry
@Component
//横竖屏切换，切换时改变颜色
struct MediaQueryDemo1{
  @State color:string = '#f00'
  @State text:string = 'haha'

  //当设备横屏时条件成立
  //创建一个监听器
  listener:mediaquery.MediaQueryListener = this.getUIContext().getMediaQuery().matchMediaSync('(orientation:landscape)')
  //当条件满足时要触发回调
  onPortrait(mediaQueryResult:mediaquery.MediaQueryResult){
    if (mediaQueryResult.matches) {
      this.color = '0f0'
      this.text = '比比拉布'
    }else {
      this.color = '#f00'
      this.text = 'haha'
    }
  }
  aboutToAppear(): void {
    this.listener.on('change', (mediaqueryResult:mediaquery.MediaQueryResult) => {
      this.onPortrait(mediaqueryResult)
    })
  }
  aboutToDisappear(): void {
    this.listener.off('change')
  }

  //改变设备横竖屏状态函数，改窗口方向
  private changeOrientation(isLandsCaps:boolean){
    //获取上下文信息
    let context:common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext
    window.getLastWindow(context).then((lastWindow) => {
      //设置窗口方向,true就横，false就竖
      lastWindow.setPreferredOrientation(isLandsCaps ? window.Orientation.LANDSCAPE : window.Orientation.PORTRAIT)
    })
  }
  build() {
    Column({space:50}){
      Text(this.text)
        .fontSize(50)
        .fontColor(this.color)
      Button('LANDSCAPE')
        .onClick(() => {
          this.changeOrientation(true)
        })
      Button('换回来')
        .onClick(() => {
          this.changeOrientation(false)
        })
    }

  }
}

/**
 * 媒体查询的使用小结：
 * 1.MediaQueryListener创建监听器并设置监听条件
 * 2.创建监听器，触发执行时的回调函数
 * 3.开启监听
 */