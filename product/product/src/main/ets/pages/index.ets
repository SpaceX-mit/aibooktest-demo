import { router } from '@kit.ArkUI'


@Entry
@ComponentV2
struct Index {
  async aboutToAppear(): Promise<void> {
    router.replaceUrl({ url: "pages/Main", params: { firstRegister: false } });
  }

  build() {
    Column()
      .width('100%')
      .height('100%')
      .expandSafeArea()
      .backgroundImage($r('app.media.reading_companion_bg'))
      .backgroundImagePosition(Alignment.Center)
      .backgroundImageSize(ImageSize.Cover)
  }
}
