import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookInfoModelV1 } from "../../models"
import { LengthMetrics } from "@kit.ArkUI"
import { BookCoverCompV1 } from "./BookCoverCompV1"

/**
 * 绘本列表子页面item组件V1
 */
@Reusable
@Component
export struct BookListSubItemComp {
  @Prop bookList: BookInfoModelV1[]
  @Prop showThemeTag: string = ''

  aboutToAppear(): void {

  }

  aboutToReuse(params: Record<string, ESObject>): void {
    const bookListNew = params['bookList'] as BookInfoModelV1[]
    this.bookList = bookListNew
    // logger.info('zfy BookListSubItemComp aboutToReuse. '+bookListNew.map(obj=>obj.title))
    this.showThemeTag = params['showThemeTag'] as string
  }

  @Builder
  bookItemComp(bookInfo: BookInfoModelV1) {
    Column() {
      BookCoverCompV1({ bookInfoV1: bookInfo, showThemeTag: this.showThemeTag })
        .width(285)
        .height(309)

      Image($r('app.media.icon_book_bottom_shadow'))
        .width(285)
        .height(23)
        .objectFit(ImageFit.Contain)

      Row() {
        Text(bookInfo.title || bookInfo.book_id)
          .width(280)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(18)
          .fontFamily(FONT_NAME)
          .fontColor('#004A3D')
          .fontWeight(FontWeight.Bold)
          .padding({ left: 5, right: 5 })
          .textAlign(TextAlign.Center)
          .lineSpacing(LengthMetrics.vp(2))
      }
      .width(280)
      .height(50)
      .backgroundImage($r('app.media.icon_local_book_title_bg'))
      .backgroundImageSize(ImageSize.FILL)
      .margin({ top: 17 })
      .justifyContent(FlexAlign.Center)
    }
    .width(285)
    .height(408)
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Image($r('app.media.icon_book_category_bottom_bg'))
        .height(124)
        .width(FULL_SCREEN)
        .objectFit(ImageFit.Fill)

      Row({ space: 65 }) {
        ForEach(this.bookList, (item: BookInfoModelV1, index) => {
          this.bookItemComp(item)
        })
      }
      .width(FULL_SCREEN)
      .height(408)
      .padding({ left: 70 })
      .justifyContent(FlexAlign.Start)
    }
    .width(FULL_SCREEN)
  }
}