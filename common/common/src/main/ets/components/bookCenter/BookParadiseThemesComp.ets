import { BookParadiseThemeItemComp } from "common/src/main/ets/components/bookCenter/BookParadiseThemeItemComp";
import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookThemeCategory } from "common/src/main/ets/models/BookThemeCategory"
import { emitter } from "@kit.BasicServicesKit";
import { EVENT_ID } from "../../enums";

/**
 * 绘本乐园主题组件
 */
@ComponentV2
export struct BookParadiseThemesComp {
  @Param @Require bookThemeList: BookThemeCategory[]
  @Event event: (index: number) => void;
  private eventLottie: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_CENTER_LOTTIE_EVENT, priority: emitter.EventPriority.IMMEDIATE };

  build() {
    Column({ space: 40 }) {
      Row({ space: 10 }) {
        Image($r('app.media.icon_book_theme_title_icon'))
          .width(50)
          .height(50)
          .objectFit(ImageFit.Contain)

        Text($r('app.string.picture_book_theme'))
          .fontSize(24)
          .fontFamily(FONT_NAME)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')

      }
      .width(FULL_SCREEN)
      .padding({ left: 60, right: 60 })

      List({ space: 40 }) {
        ForEach(this.bookThemeList, (item: BookThemeCategory, index) => {
          ListItem() {
            BookParadiseThemeItemComp({ themeCategory: item })
              .onClick(() => {
                this.event(index)
              })
          }
        })
      }
      .listDirection(Axis.Horizontal)
      .scrollBar(BarState.Off)
      .width(FULL_SCREEN)
      .height(360)
      .clip(false)
      .padding({ left: 60, right: 60 })
      // .clip(false)
      .onScrollStart(()=>{
        emitter.emit(this.eventLottie, { data: { eventType: 'pause' } });
      })
      .onScrollStop(()=>{
        emitter.emit(this.eventLottie, { data: { eventType: 'resume' } });
      })
    }
    .width(FULL_SCREEN)
  }
}