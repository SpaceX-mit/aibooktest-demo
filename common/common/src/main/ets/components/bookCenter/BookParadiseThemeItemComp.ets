import { ENUMS } from "common"
import { FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookThemeCategory } from "common/src/main/ets/models/BookThemeCategory"

@ComponentV2
export struct BookParadiseThemeItemComp {
  @Param @Require themeCategory: BookThemeCategory

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Image(this.themeCategory.themeCover)
        .width(260)
        .height(360)
        .objectFit(ImageFit.Contain)

      Text("主题名称")
        .fontColor('#FFF')
        .fontSize(36)
        .margin({ top: 20 })
        .fontFamily(ENUMS.FONT_NAME.BERKSHIRE_SWASH_REGULAR)
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Center)
        .textOverflow({ overflow: TextOverflow.None })
        .clip(false)
        .textShadow({ radius: 5, color: 'rgba(79, 0, 0, 0.25)' })
        .width(FULL_SCREEN)
        .padding({ left: 5, right: 5 })
    }
    .width(260)
    .height(360)
  }
}