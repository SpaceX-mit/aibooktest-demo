import { BookParadiseThemesComp } from "common/src/main/ets/components/bookCenter/BookParadiseThemesComp";
import { BookThemeCategory } from "common/src/main/ets/models/BookThemeCategory";
import { BookParadiseRankListComp } from "common/src/main/ets/components/bookCenter/BookParadiseRankListComp";
import { BookInfoModel } from "../../models";
import { bookService } from "../../http";
import { ENUMS, HTTP } from "common";
import { BookMarketListItem, BookMarketListResponse, ThemeListResponse } from "common/src/main/ets/http/ApiModel";
import { emitter } from "@kit.BasicServicesKit";
import { EVENT_ID } from "../../enums";
import { bookResourceUtil } from "../../utils/BookResourceUtil";

const FULL_SCREEN: string = '100%';

/**
 * 绘本乐园一级页面
 */
@ComponentV2
export struct PictureBookParadiseView {
  @Consumer('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Local bookThemeList: BookThemeCategory[] = []
  scroller: Scroller = new Scroller()
  @Local selectedThemeIndex: number = -1
  @Local showResult: boolean = false
  @Local isClickSelect: boolean = false

  private eventLottie: emitter.InnerEvent = { eventId: EVENT_ID.BOOK_CENTER_LOTTIE_EVENT, priority: emitter.EventPriority.IMMEDIATE };

  aboutToAppear(): void {
    bookService.requestThemeList().then(async (re:HTTP.CustomResponse<ThemeListResponse>)=>{
      // logger.info('zfy requestThemeList success:' + JSON.stringify(re.data));
      if (!re.data) {
        this.showResult = true
        return
      }

      re.data.themes.forEach(item => {
        let themeCategory = BookThemeCategory.parseFromThemeItem(item)
        this.bookThemeList.push(themeCategory)
        // this.requestThemeBookTopK(themeCategory)
      })

      if (this.bookThemeList.length > 0) {
        this.selectedThemeIndex = 0
      }
      this.showResult = true
    })

    this.showResult = true
  }

  localBookDeletedEventCallback = (data: emitter.EventData) => {
    // logger.info(LOG_TAG.BOOK, 'LocalPictureBooksView receive LOCAL_BOOK_DELETED event')
    this.onSelectedThemeChanged()
  }

  aboutToDisappear(): void {
  }
  
  @Monitor('selectedThemeIndex')
  onSelectedThemeChanged(){
    if (this.selectedThemeIndex >= 0 && this.bookThemeList.length > this.selectedThemeIndex) {
      this.requestThemeBookTopK(this.bookThemeList[this.selectedThemeIndex])
    }
  }

  requestThemeBookTopK(themeCategory: BookThemeCategory){
    bookService.requestThemeBookTopKList(themeCategory.themeId).then(async (re:HTTP.CustomResponse<BookMarketListResponse>)=>{
      // logger.info('zfy requestThemeBookTopKList success:' + JSON.stringify(re.data));
      if (!re.data) {
        return
      }
      themeCategory.bookList=[]
      for (let index = 0; index < re.data.books.length && index < 3; index++) {
        const element:BookMarketListItem = re.data?.books[index];

        let bookInfo:BookInfoModel = await bookResourceUtil.parseFromBookMarketListItem(element)
        themeCategory.bookList.push(bookInfo)
      }
      if (themeCategory.bookList.length > 0 && this.isClickSelect) {
        setTimeout(()=>{
          this.scroller.scrollEdge(Edge.Bottom)
        },500)
      }
      // logger.info('zfy requestThemeBookTopKList length:' + themeCategory.bookList.length);
    })
  }

  build() {
    if (this.showResult){
      if (this.bookThemeList.length >0) {
        Scroll(this.scroller) {
          Column() {
            BookParadiseThemesComp({
              bookThemeList: this.bookThemeList, event: (index: number) => {
                this.selectedThemeIndex = index
                this.scroller.scrollEdge(Edge.Bottom);
                this.isClickSelect = true
              }
            }).margin({ top: 140 })
              .clip(false)

            if (this.bookThemeList.length > 0 && this.selectedThemeIndex < this.bookThemeList.length && this.bookThemeList[this.selectedThemeIndex]?.bookList.length>0) {
              BookParadiseRankListComp({
                bookThemeCategory: this.bookThemeList[this.selectedThemeIndex],
                topTitle: this.bookThemeList[this.selectedThemeIndex].themeTitle,
                bookRankList: this.bookThemeList[this.selectedThemeIndex].bookList
              }).margin({ top: 50 ,bottom:100 })
            }

          }
          .width(FULL_SCREEN)
        }
        .onScrollStart(()=>{
          emitter.emit(this.eventLottie, { data: { eventType: 'pause' } });
        })
        .onScrollStop(()=>{
          emitter.emit(this.eventLottie, { data: { eventType: 'resume' } });
        })
        .align(Alignment.Top)
        .alignSelf(ItemAlign.Start)
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .scrollable(ScrollDirection.Vertical)
      } else {
        Row() {
          Text($r('app.string.no_content'))
            .fontSize(80)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF7B2E')
            .fontFamily(ENUMS.FONT_NAME.BALOO_BHAI_REGULAR)
            .textShadow({ radius: 5, color: 'rgba(79, 0, 0, 0.25)' })
        }
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center)

      }
    }

  }
}