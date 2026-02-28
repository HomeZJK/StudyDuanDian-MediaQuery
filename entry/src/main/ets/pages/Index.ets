import { widthBreakPointType } from '../utils/WidthBreakPointType'
import { WindowInfo, WindowUtil } from '../utils/WindowUtil'
import { JSON } from '@kit.ArkTS'

@Entry
@Component
struct Index {

  mainWindowInfo:WindowInfo = AppStorage.get<WindowUtil>('windowUtil')?.mainWindowInfo as WindowInfo
  infoArray:number[] = [0,1,2,3,4,5,6,7]
  //滚动条
  listScroller:ListScroller = new ListScroller()

  build() {
    Scroll(this.listScroller){
      Column(){
        Row(){
          Text('网格布局')
            .fontSize(24)
        }
        .width('100%')
        .margin({bottom:12})
        Grid(){
          ForEach(this.infoArray.slice(new widthBreakPointType(4,2,0,0).getValue(this.mainWindowInfo.widthBp)),
            (item:number) => {
              GridItem(){
                Row(){
                }
                .width('100%')
                //宽高比，等比缩放，自适应布局
                .aspectRatio(1.8)
                .borderRadius(16)
                .backgroundColor('#f00')

              }
            },
            (item:number, index:number) => JSON.stringify(item + index)
          )
        }
        .rowsGap(10)
        .width('100%')
        //分行列
        .columnsTemplate(`${new widthBreakPointType(2,3,4,4).getValue(this.mainWindowInfo.widthBp)},1fr`)
      }
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Center)
    .scrollBar(BarState.Off)
  }
}

/*
在columnsTemplate属性方法中，我们再次实例化了widthBreakPointType，并根据设备断点信息，决定需要渲染几列，最终时四列
* 其中使用repeat()，可以传入两个参数，抵押表示渲染几列，第二个表示每列的宽度
 */