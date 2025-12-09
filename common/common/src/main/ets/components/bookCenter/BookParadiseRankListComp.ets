import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookThemeCategory } from "common/src/main/ets/models/BookThemeCategory"

import { MarketThemeBookListParams } from "common/src/main/ets/views/bookCenter/MarketThemeBookListView"
import { EVENT_ID, NAV_PATH } from "../../enums"
import { BookInfoModel } from "../../models"
import { emitter } from "@kit.BasicServicesKit"
import { bookThemeUtil } from "../../utils/BookThemeUtil"

/**
 * 绘本乐园排行榜组件
 */
@ComponentV2
export struct BookParadiseRankListComp {
  @Consumer('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Param @Require bookThemeCategory:BookThemeCategory
  @Param @Require topTitle: string
  @Param @Require bookRankList: BookInfoModel[]
  private eventLottie: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_CENTER_LOTTIE_EVENT, priority: emitter.EventPriority.IMMEDIATE };

  private scroller: Scroller = new Scroller()


  @Monitor('bookRankList')
  onBookThemeListChange(){
    if (this.bookRankList.length > 0) {
      this.scroller.scrollEdge(Edge.Start)
    }
  }

  build() {
    Column({ space: 20 }) {
      Row(){
        Blank().layoutWeight(1)

        Row({ space: 10 }) {
          Image($r('app.media.icon_ranklist_left_wing'))
            .width(120)
            .objectFit(ImageFit.Contain)

          Text(bookThemeUtil.getThemeTileNameResourceStr(this.topTitle))
            .fontColor('#FFF1A3')
            .fontSize(28)
            .fontFamily(FONT_NAME)

          Image($r('app.media.icon_ranklist_right_wing'))
            .width(120)
            .objectFit(ImageFit.Contain)
        }
        .padding({ top: 20, bottom: 20 })

        Row(){
          Blank().layoutWeight(1)
          // 更多按钮
          Row({ space: 10 }) {
            Text("更多")
              .fontSize(24)
              .fontFamily(FONT_NAME)
              .fontColor('#FFFFFF')
              .fontWeight(FontWeight.Bold)

            Image($r('app.media.icon_right_arrow'))
              .width(27)
              .objectFit(ImageFit.Contain)
          }
          .borderRadius(50)
          .height(50)
          .backgroundColor('#8CCC52')
          .padding({ left: 18, right: 18 })
          .margin({right:60})
          .onClick(() => {
            // 展开子页面
            let params: MarketThemeBookListParams = {
              themeId: this.bookThemeCategory.themeId,
              themeTitle: this.bookThemeCategory.themeTitle
            }
            this.navPathStack.pushPath({name:NAV_PATH.MARKET_THEME_BOOK_LIST, param:params})
          })
        }
        .layoutWeight(1)

      }


      List({ space: 40, scroller:this.scroller }) {
        ForEach(this.bookRankList.slice(0, 3), (item: BookInfoModel, index) => {
          ListItem() {
            // BookParadiseRankItemComp({rankNumber:index, bookInfo:item})
            //   .margin({
            //     left:index === 0? 60:0,
            //     right:(index === 2 || index === this.bookRankList.length-1) ? 50:0
            //   })
          }
        })
      }
      .onScrollStart(()=>{
        emitter.emit(this.eventLottie, { data: { eventType: 'pause' } });
      })
      .onScrollStop(()=>{
        emitter.emit(this.eventLottie, { data: { eventType: 'resume' } });
      })
      .listDirection(Axis.Horizontal)
      .scrollBar(BarState.Off)
      .width(FULL_SCREEN)
      .height(408)
    }
    .width(FULL_SCREEN)
    .height(408)
  }
}