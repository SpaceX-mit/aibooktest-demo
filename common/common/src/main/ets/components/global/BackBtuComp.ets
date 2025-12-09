/**
 * 回退按钮
 */

@ComponentV2
export struct BackBtuComp {
  @Consumer('navPathStack') navPathStack: NavPathStack = new NavPathStack();

  build() {
    Button({ type: ButtonType.Circle }) {
      Image($r('app.media.icon_back'))
        .size({ width: 60, height: 60 })
        .objectFit(ImageFit.Contain)
    }
    .backgroundColor(Color.Transparent)
    .clickEffect({ level: ClickEffectLevel.LIGHT })
    .id('back')
    .alignRules({
      top: { anchor: '__container__', align: VerticalAlign.Top },
      left: { anchor: '__container__', align: HorizontalAlign.Start }
    })
    .offset({ top: 10, left: 40 })
    .zIndex(1)
    .onClick(() => {
      this.navPathStack.pop(1);
    })
  }
}