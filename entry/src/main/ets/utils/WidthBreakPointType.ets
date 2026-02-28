export class widthBreakPointType<T>{
  sm:T;
  md:T;
  lg:T;
  xl:T;
  constructor(sm:T,md:T,lg:T,xl:T) {
    this.sm = sm
    this.md = md
    this.lg = lg
    this.xl = xl
  }

  //根据传入的断点信息返回一个值
  getValue(widthBp:WidthBreakpoint):T{
    if (widthBp === WidthBreakpoint.WIDTH_XS || widthBp === WidthBreakpoint.WIDTH_SM) {
      return this.sm
    }
    if (widthBp === WidthBreakpoint.WIDTH_MD) {
      return this.md
    }
    if (widthBp === WidthBreakpoint.WIDTH_LG) {
      return this.lg
    }else {
      return this.xl
    }
  }
}

/*
关于WidthBreakPointType类中的示例字段，可以理解成，在不同尺寸设备下，返回的实际数据,由于无法确定，我们会在什么地方使用这些字段中的数据用于设置什么东西，多以采用了泛型，而其中的getValue方法，就是根据WindowUtil类中获取的当前主窗口断点信息，来返回对应的widthBreakPointType，...信息
 */