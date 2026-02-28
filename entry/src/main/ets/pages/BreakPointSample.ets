import { BreakPointState, BreakPointSystem } from '../utils/MediaQuery'

@Entry
@Component
struct BreakPointSample {
  @State compStr:BreakPointState<string> = BreakPointState.of({sm:'sm', md:'md', lg:'lg'})
  @State compImg:BreakPointState<Resource> = BreakPointState.of({sm:$r('app.media.foreground'),md:$r('app.media.startIcon'),lg:$r('app.media.background')})

  aboutToAppear(): void {
    BreakPointSystem.getInstance().attach(this.compStr)
    BreakPointSystem.getInstance().attach(this.compImg)
    BreakPointSystem.getInstance().start()
    console.log(this.compStr.value);
  }
  aboutToDisappear(): void {
    BreakPointSystem.getInstance().stop()
  }
  build() {
    Flex({direction:FlexDirection.Column,alignItems:ItemAlign.Center}){
      Column()
        .height(100)
        .width(100)
        .backgroundImage(this.compImg.value)
        .backgroundImagePosition(Alignment.Center)
        .backgroundImageSize(ImageSize.Contain)
      Text(this.compStr.value)
        .fontSize(24)
        .margin(10)
      // Text('比比拉布')
    }
    .width(`100%`)
    .height(`100%`)

  }

}