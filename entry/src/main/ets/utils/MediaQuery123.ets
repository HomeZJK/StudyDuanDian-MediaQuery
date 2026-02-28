import { mediaquery } from '@kit.ArkUI';

/*
断点类型枚举
 */
export type BreakpointType = 'xs' | 'sm' | 'md' | 'lg' | 'xl' | 'xxl';

/*
定义了断点接口
 */
export interface Breakpoint {
  //定义了BreakpointType类型的name
  name: BreakpointType
  //屏幕的大小
  size: number
  //定义了MediaQueryListener类型的监听mediaQueryListener，是一个可选的
  mediaQueryListener?: mediaquery.MediaQueryListener
}
/*
定义了叫BreakpointSystem的类，类里面有这个类的静态实例
 */
export class BreakpointSystem {
  private static instance: BreakpointSystem;
  //定义了不可修改的断点设置，是集合类型
  private readonly breakpoints: Breakpoint[] = [
    { name: 'xs', size: 0 },
    { name: 'sm', size: 320 },
    { name: 'md', size: 600 },
    { name: 'lg', size: 840 }
  ]
  //定义了Set集合,这个集合是非K-V集合，且具有唯一性，且限制了这个集合的类型为BreakpointState，又由于BreakpointState里的元素类型也是泛型类型，类型不确定，所以这里的BreakpointState的约束为Obj
  private states: Set<BreakpointState<Object>>;

  //构造器，实例化这个Set集合
  private constructor() {
    this.states = new Set();
  }

  //实例化这个类的静态实例
  public static getInstance(): BreakpointSystem {
    //如果这个实例不存在，那么就初始化一个（单例模式）
    if (!BreakpointSystem.instance) {
      BreakpointSystem.instance = new BreakpointSystem();
    }
    return BreakpointSystem.instance;
  }

  //添加
  public attach(state: BreakpointState<Object>): void {
    this.states.add(state);
  }

  //删除
  public detach(state: BreakpointState<Object>): void {
    this.states.delete(state);
  }


  public start() {
    this.breakpoints.forEach((breakpoint: Breakpoint, index) => {
      let condition: string;
      if (index === this.breakpoints.length - 1) {
        condition = `(${breakpoint.size}vp<=width)`;
      } else {
        condition = `(${breakpoint.size}vp<=width<${this.breakpoints[index + 1].size}vp)`;
      }
      let uiContext = AppStorage.get('uiContext') as UIContext;
      breakpoint.mediaQueryListener = uiContext.getMediaQuery().matchMediaSync(condition);
      if (breakpoint.mediaQueryListener.matches) {
        this.updateAllState(breakpoint.name);
      }
      breakpoint.mediaQueryListener.on('change', (mediaQueryResult) => {
        if (mediaQueryResult.matches) {
          this.updateAllState(breakpoint.name);
        }
      });
    })
  }

  private updateAllState(type: BreakpointType): void {
    this.states.forEach(state => state.update(type));
  }

  public stop() {
    this.breakpoints.forEach((breakpoint: Breakpoint) => {
      if (breakpoint.mediaQueryListener) {
        breakpoint.mediaQueryListener.off('change');
      }
    })
    this.states.clear();
  }
}

export interface BreakpointOptions<T> {
  xs?: T;
  sm?: T;
  md?: T;
  lg?: T;
  xl?: T;
  xxl?: T;
}

export class BreakpointState<T extends Object> {
  public value: T | undefined = undefined;
  private options: BreakpointOptions<T>;

  constructor(options: BreakpointOptions<T>) {
    this.options = options;
  }

  static of<T extends Object>(options: BreakpointOptions<T>): BreakpointState<T> {
    return new BreakpointState(options);
  }

  public update(type: BreakpointType): void {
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