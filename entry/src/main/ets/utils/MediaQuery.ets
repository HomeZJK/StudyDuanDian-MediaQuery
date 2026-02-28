import { Type } from '@ohos.arkui.StateManagement'
import { mediaquery } from '@kit.ArkUI'

export type BreakPointType = 'xs' | 'sm' | 'md' | 'lg' | 'xl' | 'xxl'

export interface BreakPoint {
  name: BreakPointType
  size: number
  mediaQueryListener?: mediaquery.MediaQueryListener
}

export interface BreakpointOptions<T> {
  xs?: T;
  sm?: T;
  md?: T;
  lg?: T;
  xl?: T;
  xxl?: T;
}

//Obj代表所有的数据类型都可以
export class BreakPointState<T extends Object> {
  value: T | undefined = undefined
  private options: BreakpointOptions<T>

  constructor(opt: BreakpointOptions<T>) {
    this.options = opt
  }

  static of<T extends Object>(options: BreakpointOptions<T>) {
    //每个对象中都有一个或n个 BreakpointOptions 里面的东西（xs，mdxl...
    return new BreakPointState(options)
  }

  update(type: BreakPointType) {
    if (type === 'xs') {
      this.value = this.options.xs;
    } else if (type === 'sm') {
      this.value = this.options.sm;
    } else if (type === 'md') {
      this.value = this.options.md;
    } else if (type === 'lg') {
      this.value = this.options.lg;
    } else if (type === 'xl') {
      this.value = this.options.xl;
    } else if (type === 'xxl') {
      this.value = this.options.xxl;
    } else {
      this.value = undefined;
    }
  }
}

export class BreakPointSystem {
  private static instance: BreakPointSystem
  private readonly breakPoints: BreakPoint[] = [
    { name: 'xs', size: 0 },
    { name: 'sm', size: 320 },
    { name: 'md', size: 600 },
    { name: 'lg', size: 840 }
  ]
  private states: Set<BreakPointState<Object>>

  private constructor() {
    this.states = new Set()
  }

  static getInstance(): BreakPointSystem {
    if (!BreakPointSystem.instance) {
      BreakPointSystem.instance = new BreakPointSystem()
    }
    return BreakPointSystem.instance
  }

  attach(state: BreakPointState<Object>) {
    this.states.add(state)
  }

  detach(state: BreakPointState<Object>) {
    this.states.delete(state)
  }

  start() {
    this.breakPoints.forEach((breakPoint: BreakPoint, index) => {
      let condition: string
      //媒体逻辑范围操作符 + 断点获取设备尺寸范围
      if (index === this.breakPoints.length - 1) {
        condition = `(${breakPoint.size}vp<=width)`
      } else { //如果不是第一个
        condition = `(${breakPoint.size}vp<=width<${this.breakPoints[index+1].size}vp)`
      }
      //获取上下文
      let uiContext = AppStorage.get('uiContext') as UIContext
      //创建监听
      breakPoint.mediaQueryListener = uiContext.getMediaQuery().matchMediaSync(condition)
      //开启监听
      if (breakPoint.mediaQueryListener.matches) {
        this.updateAllState(breakPoint.name)
      }
      breakPoint.mediaQueryListener.on('change', (mediaQueryResult) => {
        if (mediaQueryResult.matches) {
          this.updateAllState(breakPoint.name)
        }
      })
    })
  }

  updateAllState(type: BreakPointType) {
    this.states.forEach((state): void => state.update(type))
  }

  stop() {
    this.breakPoints.forEach((breakPoint: BreakPoint, index) => {
      if (breakPoint.mediaQueryListener) {
        breakPoint.mediaQueryListener.off('change')
      }
    })
    this.states.clear()
  }
}