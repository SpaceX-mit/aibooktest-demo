import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookInfoModelV1 } from "../../models"
import { BookDownloadState } from "common/src/main/ets/models/BookInfo"
import { EVENT_ID } from "../../enums"
import { emitter } from "@kit.BasicServicesKit"
import { bookResourceUtil } from "../../utils/BookResourceUtil"
import { bookThemeUtil } from "../../utils/BookThemeUtil"

/**
 * 绘本封面组件
 */
@Reusable
@Component
export struct BookCoverCompV1 {
  @StorageLink('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Prop bookInfoV1: BookInfoModelV1;
  @Prop showThemeTag: string = '';
  @State angle: number = 0;
  @Prop isShowTheme: boolean = true
  @State isListScrolling: number = 0
  //是否已加载完成目标图片
  @State isImageLoadComplete: number = 0
  private lastTime: number = 0
  private isAppear: boolean = false

  async aboutToAppear(): Promise<void> {
    // logger.info('zfy BookCoverCompV1 aboutToAppear. ' + this.bookInfoV1.title)

    const eventBookDownload: emitter.InnerEvent =
      { eventId: EVENT_ID.BOOK_DOWNLOAD, priority: emitter.EventPriority.IMMEDIATE }
    emitter.on(eventBookDownload, this.bookDownloadEventCallback)

    const eventBookDownloadProcess: emitter.InnerEvent =
      { eventId: EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE, priority: emitter.EventPriority.IMMEDIATE }
    emitter.on(eventBookDownloadProcess, this.bookDownloadProgressEventCallback)

    const eventListScrollStateChange: emitter.InnerEvent =
      { eventId: EVENT_ID.LIST_SCROLL_STATE_CHANGE, priority: emitter.EventPriority.IMMEDIATE }
    emitter.on(eventListScrollStateChange, this.listScrollStateChangeEventCallback)
  }

  bookDownloadEventCallback = (data: emitter.EventData) => {
    if (data.data) {
      let book_id = data.data.book_id as string
      if (book_id === this.bookInfoV1.book_id) {
        // logger.info(LOG_TAG.BOOK, 'zfy BookCoverCompV1 receive BOOK_DOWNLOAD event:'+JSON.stringify(data))
        let success = data.data.success as boolean
        if (success) {
          //资源下载成功
          this.bookInfoV1.downloaded = BookDownloadState.DOWNLOADED
        } else {
          //资源下载失败
          this.bookInfoV1.downloaded = BookDownloadState.DOWNLOAD_FAIL
        }
      }
    }
  }
  bookDownloadProgressEventCallback = (data: emitter.EventData) => {
    if (data.data) {
      let book_id = data.data.book_id as string
      if (book_id === this.bookInfoV1.book_id) {
        // logger.info(LOG_TAG.BOOK, 'zfy BookCoverCompV1 receive BOOK_DOWNLOAD_PROCESS_CHANGE event:'+JSON.stringify(data))
        let progress = data.data.progress as number
        this.bookInfoV1.downloadProgress = progress
      }
    }
  }
  listScrollStateChangeEventCallback = (data: emitter.EventData) => {
    if (data.data) {
      this.isListScrolling = data.data.isScrolling as boolean ? 1 : 0
    }
  }

  aboutToDisappear(): void {
    emitter.off(EVENT_ID.BOOK_DOWNLOAD, this.bookDownloadEventCallback)
    emitter.off(EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE, this.bookDownloadProgressEventCallback)
    emitter.off(EVENT_ID.LIST_SCROLL_STATE_CHANGE, this.listScrollStateChangeEventCallback)
  }

  async aboutToReuse(params: Record<string, ESObject>): Promise<void> {
    let bookInfoNew = params['bookInfoV1'] as BookInfoModelV1
    // logger.info('zfy BookCoverCompV1 aboutToReuse. bookSimpleInfo=' + bookResourceUtil.getSimpleInfoString(bookInfoNew))
    this.bookInfoV1 = bookInfoNew
    this.showThemeTag = params['showThemeTag'] as string
    this.isShowTheme = params['isShowTheme'] as boolean || true
    this.isImageLoadComplete = 0
    this.isListScrolling = params['isListScrolling'] as number || 1
    // logger.info('zfy BookCoverCompV1 aboutToReuse. isListScrolling=' + params['isListScrolling'])
  }

  getDownloadStateIcon(bookInfo: BookInfoModelV1): ResourceStr {
    let iconRes: ResourceStr
    switch (bookInfo.downloaded) {
      case BookDownloadState.NO_DOWNLOAD:
        iconRes = $r('app.media.icon_book_state_cloud')
        break
      case BookDownloadState.DOWNLOAD_FAIL:
        iconRes = $r('app.media.icon_book_state_download_fail')
        break
      default:
        iconRes = ''
    }
    return iconRes
  }

  //绘本操作
  async bookOptionFun(): Promise<void> {

  }

  build() {
    Stack() {
      Image((!this.isListScrolling || this.isImageLoadComplete === 1) && bookResourceUtil.getBookShowCover(this.bookInfoV1) || $r('app.media.icon_default_book_cover'))
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .objectFit(ImageFit.Cover)
        .borderRadius({
          topLeft: 10,
          bottomLeft: 10,
          topRight: 40,
          bottomRight: 40
        })
        .onComplete((event) => {
          // console.log('zfy image onComplete '+event?.width+"*"+event?.height)
          if (event?.width === 330 && event.height === 370) {
            //使用的是默认图片
            return
          }
          this.isImageLoadComplete = 1
        })
        .onError(() => {

        })

      if (this.isImageLoadComplete === 1){
        Column() {
          if (this.isShowTheme && this.bookInfoV1.themesKeys?.length > 0) {
            // Row() {
            Text(bookThemeUtil.getThemeTileNameResourceStr(this.showThemeTag || this.bookInfoV1.themesKeys[0]))
              .height(40)
              .textAlign(TextAlign.Start)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 10, right: 15 })
              .fontSize(16)
              .fontColor('#FFF')
              .fontFamily(FONT_NAME)
              .backgroundColor(bookThemeUtil.getThemeColorValue(this.showThemeTag || this.bookInfoV1.themesKeys[0]))
              .borderRadius({ topLeft: 10, bottomRight: 40 })
              .clip(false)
          }

          Blank().layoutWeight(1)

          Row() {
            Image((this.bookInfoV1.type === 'dynamic') ? $r('app.media.icon_book_type_video') :
            $r('app.media.icon_book_type_picture'))
              .width(40)
              .height(40)
              .objectFit(ImageFit.Contain)
              .syncLoad(true)

            Stack({ alignContent: Alignment.Center }) {
              if (this.bookInfoV1.downloaded === BookDownloadState.DOWNLOADING) {
                Image($r('app.media.icon_book_download_progress'))
                  .width(50)
                  .height(50)
                  .objectFit(ImageFit.Cover)
                  .rotate({ angle: this.angle })
                  .animation({
                    duration: 3000,
                    iterations: -1,
                    playMode: PlayMode.Normal,
                    curve: Curve.Linear
                  })
                  .onAppear(() => {
                    this.angle = 360
                  })
                  .onDisAppear(() => {
                    this.angle = 0
                  })

                Text(Math.floor(this.bookInfoV1.downloadProgress) + '%')
                  .fontSize(18)
                  .fontColor('#FFF')
                  .fontFamily(FONT_NAME)
              } else if (this.bookInfoV1.downloaded === BookDownloadState.DOWNLOAD_FAIL ||
                this.bookInfoV1.downloaded === BookDownloadState.NO_DOWNLOAD) {
                Image(this.getDownloadStateIcon(this.bookInfoV1))
                  .width(50)
                  .height(50)
                  .objectFit(ImageFit.Cover)
              }
            }
            .width(50)
            .height(50)
          }
          .width(FULL_SCREEN)
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })

        }
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .alignItems(HorizontalAlign.Start)
      }

    }
    .borderRadius({
      topLeft: 10,
      bottomLeft: 10,
      topRight: 40,
      bottomRight: 40
    })
    .padding({ right: 10 })
    .backgroundColor(this.isImageLoadComplete === 1 ?'#FFF':Color.Transparent)
    // .backgroundImage($r("app.media.icon_book_cover_bg"))
    .backgroundImageSize(ImageSize.Contain)
    .width(FULL_SCREEN)
    .height(FULL_SCREEN)
    .onAppear(() => {
      this.isAppear = true
    })
    .onClick(() => {
      if (this.isAppear && this.isImageLoadComplete === 1) {
        this.bookOptionFun()
      }
    })
  }
}